-- Detox — redesign 2027: history corrections (calendar), other players'
-- activity, sober notification texts.
-- Additive only: no column, row or function used by older builds is removed.

-- ---------------------------------------------------------------------------
-- 1. Visibility of the history
-- ---------------------------------------------------------------------------
-- Older builds only showed the current streak of other players. Sharing the
-- past (calendar, trends) needs the player's own go: null = not asked yet,
-- and nobody else sees their history until it is true.
alter table public.profiles add column history_visible boolean;
grant insert (history_visible), update (history_visible) on public.profiles to authenticated;

-- ---------------------------------------------------------------------------
-- 2. Corrections of the past
-- ---------------------------------------------------------------------------
-- Inserts made by add_relapse() for a date before the current streak must not
-- reset the streak, cost HP or post to the feed: a transaction-local flag,
-- out of reach of API clients, tells the triggers.
create function private.is_history_edit()
returns boolean
language sql
stable
set search_path = ''
as $$
  select coalesce(current_setting('detox.history_edit', true), '') = '1';
$$;

create or replace function private.on_relapse_before_insert()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_add public.addictions%rowtype;
begin
  select * into v_add from public.addictions where id = new.addiction_id;
  if not found or (auth.uid() is not null and v_add.user_id <> auth.uid()) then
    raise exception 'addiction_not_found' using errcode = 'P0001';
  end if;
  if v_add.archived_at is not null then
    raise exception 'addiction_archived' using errcode = 'P0001';
  end if;
  if new.occurred_at > now() + interval '1 minute' then
    raise exception 'relapse_in_future' using errcode = 'P0001';
  end if;
  if new.occurred_at < v_add.streak_started_at and not private.is_history_edit() then
    raise exception 'relapse_before_streak' using errcode = 'P0001';
  end if;
  new.user_id := v_add.user_id;
  return new;
end;
$$;

create or replace function private.on_relapse_insert()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_add public.addictions%rowtype;
  v_streak_seconds bigint;
  v_awarded_end timestamptz;
begin
  if private.is_history_edit() then
    return new;
  end if;

  -- Award the clean days earned before the relapse (the hourly job may lag).
  perform private.award_addiction_days(new.addiction_id, new.occurred_at);

  select * into v_add from public.addictions where id = new.addiction_id for update;
  v_streak_seconds := greatest(0, floor(extract(epoch from (new.occurred_at - v_add.streak_started_at))))::bigint;
  v_awarded_end := v_add.streak_started_at + v_add.awarded_clean_days * interval '24 hours';

  update public.addictions
  set best_streak_seconds = greatest(best_streak_seconds, v_streak_seconds),
      streak_started_at = new.occurred_at,
      awarded_clean_days = greatest(0, ceil(extract(epoch from (v_awarded_end - new.occurred_at)) / 86400))::int
  where id = v_add.id;

  -- A relapse never removes XP: it only costs HP.
  insert into public.xp_ledger (user_id, amount_xp, amount_hp, reason, ref_id)
  values (new.user_id, 0, -25, 'relapse', new.id);

  if new.shared then
    perform private.push_feed(
      new.user_id,
      'relapse',
      jsonb_build_object(
        'addiction_type', case when v_add.is_private then null else v_add.type end,
        'addiction_label', private.public_label(v_add.label, v_add.is_private),
        'streak_seconds', v_streak_seconds
      )
    );
  end if;
  return new;
end;
$$;

-- Streak and record as they follow from the relapses on file. The end of the
-- already paid days never moves, so no clean day is ever paid twice (rounded
-- up, with a minute of tolerance).
create function private.recompute_streak(p_addiction_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_add public.addictions%rowtype;
  v_start timestamptz;
  v_best bigint;
  v_awarded_end timestamptz;
begin
  select * into v_add from public.addictions where id = p_addiction_id for update;
  if not found then
    return;
  end if;

  select
    max(r.occurred_at),
    max(floor(extract(epoch from (r.occurred_at - r.previous))))::bigint
  into v_start, v_best
  from (
    select occurred_at,
           lag(occurred_at, 1, v_add.quit_started_at) over (order by occurred_at) as previous
    from public.relapses
    where addiction_id = p_addiction_id
  ) r;
  v_start := coalesce(v_start, v_add.quit_started_at);
  v_awarded_end := v_add.streak_started_at + v_add.awarded_clean_days * interval '24 hours';

  update public.addictions
  set streak_started_at = v_start,
      best_streak_seconds = greatest(0, coalesce(v_best, 0)),
      awarded_clean_days = greatest(0, ceil((extract(epoch from (v_awarded_end - v_start)) - 60) / 86400))::int
  where id = p_addiction_id;
end;
$$;

-- The caller's active addiction, or an error.
create function private.own_addiction(p_addiction_id uuid)
returns public.addictions
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_add public.addictions%rowtype;
begin
  if auth.uid() is null then
    raise exception 'not_authenticated' using errcode = 'P0001';
  end if;
  select * into v_add from public.addictions where id = p_addiction_id and user_id = auth.uid();
  if not found then
    raise exception 'addiction_not_found' using errcode = 'P0001';
  end if;
  if v_add.archived_at is not null then
    raise exception 'addiction_archived' using errcode = 'P0001';
  end if;
  return v_add;
end;
$$;

create function private.check_relapse_time(p_add public.addictions, p_occurred_at timestamptz)
returns void
language plpgsql
stable
set search_path = ''
as $$
begin
  if p_occurred_at is null or p_occurred_at > now() + interval '1 minute' then
    raise exception 'relapse_in_future' using errcode = 'P0001';
  end if;
  if p_occurred_at < p_add.quit_started_at then
    raise exception 'relapse_before_quit' using errcode = 'P0001';
  end if;
end;
$$;

-- Records a relapse at any date since the player quit. In the current streak
-- it behaves as always (streak reset, feed when shared); before it, only the
-- history and the record change.
create function public.add_relapse(
  p_addiction_id uuid,
  p_occurred_at timestamptz,
  p_note text default null,
  p_shared boolean default false
)
returns uuid
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_add public.addictions%rowtype := private.own_addiction(p_addiction_id);
  v_past boolean;
  v_id uuid;
begin
  perform private.check_relapse_time(v_add, p_occurred_at);
  v_past := p_occurred_at < v_add.streak_started_at;

  if v_past then
    perform set_config('detox.history_edit', '1', true);
  end if;
  insert into public.relapses (addiction_id, occurred_at, note, shared)
  values (p_addiction_id, p_occurred_at, nullif(btrim(p_note), ''), coalesce(p_shared, false))
  returning id into v_id;
  if v_past then
    perform set_config('detox.history_edit', '', true);
    perform private.recompute_streak(p_addiction_id);
  end if;
  return v_id;
end;
$$;

create function public.update_relapse(
  p_id uuid,
  p_occurred_at timestamptz,
  p_note text default null,
  p_shared boolean default false
)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_relapse public.relapses%rowtype;
  v_add public.addictions%rowtype;
begin
  select * into v_relapse from public.relapses where id = p_id and user_id = auth.uid();
  if not found then
    raise exception 'relapse_not_found' using errcode = 'P0001';
  end if;
  v_add := private.own_addiction(v_relapse.addiction_id);
  perform private.check_relapse_time(v_add, p_occurred_at);
  perform private.award_addiction_days(v_add.id, now());

  update public.relapses
  set occurred_at = p_occurred_at,
      note = nullif(btrim(p_note), ''),
      shared = coalesce(p_shared, false)
  where id = p_id;

  -- The feed event was written in the same transaction as the relapse.
  if v_relapse.shared and not coalesce(p_shared, false) then
    delete from public.feed_events
    where user_id = v_relapse.user_id and type = 'relapse' and created_at = v_relapse.created_at;
  end if;
  if p_occurred_at <> v_relapse.occurred_at then
    perform private.recompute_streak(v_add.id);
  end if;
end;
$$;

create function public.delete_relapse(p_id uuid)
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_relapse public.relapses%rowtype;
  v_add public.addictions%rowtype;
begin
  select * into v_relapse from public.relapses where id = p_id and user_id = auth.uid();
  if not found then
    raise exception 'relapse_not_found' using errcode = 'P0001';
  end if;
  v_add := private.own_addiction(v_relapse.addiction_id);
  perform private.award_addiction_days(v_add.id, now());

  delete from public.relapses where id = p_id;
  delete from public.feed_events
  where user_id = v_relapse.user_id and type = 'relapse' and created_at = v_relapse.created_at;
  perform private.recompute_streak(v_add.id);
end;
$$;

-- Sets a past day of a habit. Never pays XP (log_quest does, for today).
create function public.set_quest_day(p_quest_id uuid, p_day date, p_value numeric)
returns public.quest_logs
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_quest public.daily_quests%rowtype;
  v_log public.quest_logs%rowtype;
begin
  select * into v_quest from public.daily_quests where id = p_quest_id;
  if not found or v_quest.user_id is distinct from v_uid then
    raise exception 'quest_not_found' using errcode = 'P0001';
  end if;
  if v_quest.archived_at is not null then
    raise exception 'quest_archived' using errcode = 'P0001';
  end if;
  if p_day is null or p_day >= private.zurich_today() or p_day < private.zurich_today() - 365 then
    raise exception 'quest_day_out_of_range' using errcode = 'P0001';
  end if;
  if p_value is null or p_value < 0 then
    raise exception 'quest_invalid_value' using errcode = 'P0001';
  end if;

  insert into public.quest_logs (quest_id, user_id, day, value, done, updated_at)
  values (p_quest_id, v_uid, p_day, p_value, p_value >= v_quest.target, now())
  on conflict (quest_id, day) do update
    set value = excluded.value, done = excluded.done, updated_at = now()
  returning * into v_log;
  return v_log;
end;
$$;

-- ---------------------------------------------------------------------------
-- 3. Another player's activity
-- ---------------------------------------------------------------------------
-- Sport days, and the relapses they chose to share on non-private addictions.
-- Never a note, a private addiction or an unshared relapse. Same answer for
-- the player themself: it is what the others see.
create function public.player_activity(p_user_id uuid)
returns jsonb
language plpgsql
stable
security definer
set search_path = ''
as $$
declare
  v_uid uuid := auth.uid();
  v_profile public.profiles%rowtype;
begin
  if v_uid is null then
    raise exception 'not_authenticated' using errcode = 'P0001';
  end if;
  select * into v_profile from public.profiles where id = p_user_id;
  if not found then
    raise exception 'player_not_found' using errcode = 'P0001';
  end if;
  if p_user_id <> v_uid then
    if v_profile.is_private then
      raise exception 'profile_private' using errcode = 'P0001';
    end if;
    if v_profile.history_visible is not true then
      raise exception 'history_not_shared' using errcode = 'P0001';
    end if;
  end if;

  return jsonb_build_object(
    'relapses', coalesce((
      select jsonb_agg(jsonb_build_object(
        'addiction_id', r.addiction_id,
        'occurred_at', r.occurred_at
      ) order by r.occurred_at)
      from public.relapses r
      join public.addictions a on a.id = r.addiction_id
      where r.user_id = p_user_id
        and r.shared
        and not a.is_private
        and a.archived_at is null
        and r.occurred_at >= now() - interval '400 days'
    ), '[]'::jsonb),
    'sport_days', coalesce((
      select jsonb_agg(distinct l.day)
      from public.quest_logs l
      join public.daily_quests q on q.id = l.quest_id
      where l.user_id = p_user_id
        and q.type = 'sport'
        and l.done
        and l.day >= private.zurich_today() - 400
    ), '[]'::jsonb),
    'sport_since', (
      select min(q.created_at) from public.daily_quests q
      where q.user_id = p_user_id and q.type = 'sport'
    )
  );
end;
$$;

-- Sport days of the current week, for the group table. Only for players whose
-- activity the caller may see (see player_activity); the others are left out.
create function public.sport_week()
returns table (user_id uuid, sport_days int)
language sql
stable
security definer
set search_path = ''
as $$
  select p.id, count(distinct l.day)::int
  from public.profiles p
  left join public.daily_quests q on q.user_id = p.id and q.type = 'sport'
  left join public.quest_logs l on l.quest_id = q.id and l.done
    and l.day >= (private.zurich_week_start() at time zone 'Europe/Zurich')::date
  where auth.uid() is not null
    and (p.id = auth.uid() or (not p.is_private and p.history_visible))
  group by p.id;
$$;

-- Sport done today is worth a line in the feed: one per player and day, gone
-- when the player unticks it.
alter table public.feed_events drop constraint feed_events_type_check;
alter table public.feed_events add constraint feed_events_type_check check (type in (
  'joined', 'milestone', 'level_up', 'relapse',
  'pledge', 'badge', 'sos', 'sos_support', 'sos_resolved', 'quests_all_done',
  'week_winner', 'sport_done'
));

create function private.on_sport_log()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_was_done boolean := tg_op = 'UPDATE' and old.done;
begin
  if new.day <> private.zurich_today() or new.done = v_was_done
     or not exists (select 1 from public.daily_quests where id = new.quest_id and type = 'sport') then
    return new;
  end if;
  if not new.done then
    delete from public.feed_events
    where user_id = new.user_id and type = 'sport_done' and payload ->> 'day' = new.day::text;
  elsif not exists (
    select 1 from public.feed_events
    where user_id = new.user_id and type = 'sport_done' and payload ->> 'day' = new.day::text
  ) then
    perform private.push_feed(new.user_id, 'sport_done', jsonb_build_object('day', new.day));
  end if;
  return new;
end;
$$;

create trigger on_sport_log
  after insert or update of done on public.quest_logs
  for each row execute function private.on_sport_log();

-- ---------------------------------------------------------------------------
-- 4. Notification texts without emojis, in the words of the new app
-- ---------------------------------------------------------------------------
create or replace function private.send_reminders(p_now timestamptz default now())
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_local timestamp := p_now at time zone 'Europe/Zurich';
  v_day date := v_local::date;
  v_hour int := extract(hour from v_local)::int;
  v_target record;
begin
  -- Once per day and kind, even if the job runs twice in the same hour.
  if v_hour = 9 and not exists (
    select 1 from private.push_log
    where kind = 'reminder_pledge' and (created_at at time zone 'Europe/Zurich')::date = v_day
  ) then
    perform private.notify(
      'reminder_pledge',
      private.pledge_reminder_targets(v_day),
      'Ton engagement du jour',
      'Un geste pour tenir aujourd''hui, visible par le groupe.',
      jsonb_build_object('route', '/home')
    );
  end if;

  if v_hour = 20 and not exists (
    select 1 from private.push_log
    where kind = 'reminder_quests' and (created_at at time zone 'Europe/Zurich')::date = v_day
  ) then
    for v_target in select * from private.quest_reminder_targets(v_day) loop
      perform private.notify(
        'reminder_quests',
        array[v_target.user_id],
        'Ta journée n''est pas finie',
        case when v_target.left_count = 1
          then 'Il te reste une habitude à noter avant minuit.'
          else 'Il te reste ' || v_target.left_count || ' habitudes à noter avant minuit.'
        end,
        jsonb_build_object('route', '/home')
      );
    end loop;
  end if;
end;
$$;

create or replace function private.announce_week_winner()
returns void
language plpgsql
security definer
set search_path = ''
as $$
declare
  v_end timestamptz := private.zurich_week_start();
  v_start timestamptz := private.zurich_week_start(v_end - interval '1 day');
  v_xp bigint;
  v_winners uuid[];
  v_user uuid;
begin
  if exists (select 1 from private.week_winners where week_start = v_start) then
    return;
  end if;

  select max(x.xp) into v_xp
  from private.xp_between(v_start, v_end) x
  join public.profiles p on p.id = x.user_id;

  if coalesce(v_xp, 0) <= 0 then
    insert into private.week_winners (week_start) values (v_start);
    return;
  end if;

  select array_agg(x.user_id order by x.user_id) into v_winners
  from private.xp_between(v_start, v_end) x
  join public.profiles p on p.id = x.user_id
  where x.xp = v_xp;

  insert into private.week_winners (week_start, user_ids, xp)
  values (v_start, v_winners, v_xp);

  foreach v_user in array v_winners loop
    perform private.push_feed(v_user, 'week_winner', jsonb_build_object(
      'xp', v_xp,
      'tie', cardinality(v_winners) > 1
    ));
  end loop;

  perform private.notify(
    'week_winner',
    array(select p.id from public.profiles p where p.id = any (v_winners) and p.notify_reminders),
    'Tu as gagné la semaine',
    format('%s XP en 7 jours, le meilleur total du groupe.', v_xp),
    jsonb_build_object('route', '/community')
  );
end;
$$;

-- ---------------------------------------------------------------------------
-- 5. Grants
-- ---------------------------------------------------------------------------
revoke all on function
  public.add_relapse(uuid, timestamptz, text, boolean),
  public.update_relapse(uuid, timestamptz, text, boolean),
  public.delete_relapse(uuid),
  public.set_quest_day(uuid, date, numeric),
  public.player_activity(uuid),
  public.sport_week()
  from public, anon;
grant execute on function
  public.add_relapse(uuid, timestamptz, text, boolean),
  public.update_relapse(uuid, timestamptz, text, boolean),
  public.delete_relapse(uuid),
  public.set_quest_day(uuid, date, numeric),
  public.player_activity(uuid),
  public.sport_week()
  to authenticated;
revoke all on all functions in schema private from public, anon, authenticated;
