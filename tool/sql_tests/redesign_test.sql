-- Redesign tests (migration 20270101200000_redesign.sql): relapses added,
-- moved and removed in the past, habit corrections, another player's activity.

\o /dev/null
set client_min_messages = notice;

create schema t5;
grant usage on schema t5 to authenticated, anon;

create function t5.eq(actual anyelement, expected anyelement, label text)
returns void language plpgsql as $$
begin
  if actual is distinct from expected then
    raise exception 'FAIL %: expected %, got %', label, expected, actual;
  end if;
  raise notice 'ok   %', label;
end;
$$;
create function t5.fails(p_sql text, p_expected text, label text)
returns void language plpgsql as $$
begin
  begin
    execute p_sql;
  exception when others then
    if sqlstate = p_expected or sqlerrm = p_expected then
      raise notice 'ok   %', label;
      return;
    end if;
    raise exception 'FAIL %: expected error %, got % (%)', label, p_expected, sqlstate, sqlerrm;
  end;
  raise exception 'FAIL %: expected error %, but it succeeded', label, p_expected;
end;
$$;
create function t5.login(p_user uuid) returns void language sql as $$
  select set_config('request.jwt.claim.sub', p_user::text, false);
$$;
create function t5.days(p interval) returns int language sql as $$
  select floor(extract(epoch from p) / 86400)::int;
$$;
-- Streak length, record and paid days of an addiction, in days.
create function t5.state(p_id uuid) returns int[] language sql security definer as $$
  select array[
    round(extract(epoch from (now() - streak_started_at)) / 86400)::int,
    round(best_streak_seconds / 86400.0)::int,
    awarded_clean_days
  ] from public.addictions where id = p_id;
$$;
create function t5.xp(p_user uuid) returns bigint language sql security definer as $$
  select coalesce(sum(amount_xp), 0)::bigint from public.xp_ledger where user_id = p_user;
$$;
create function t5.feed(p_user uuid, p_type text) returns bigint language sql security definer as $$
  select count(*) from public.feed_events where user_id = p_user and type = p_type;
$$;
grant execute on all functions in schema t5 to authenticated, anon;

create table t5.ids (key text primary key, id uuid);
grant select, insert on t5.ids to authenticated;
create function t5.id(p_key text) returns uuid language sql security definer as $$
  select id from t5.ids where key = p_key;
$$;
grant execute on function t5.id(text) to authenticated, anon;

-- A (public), B (public), P (private).
insert into auth.users (id, email) values
  ('ffffffff-0000-0000-0000-00000000000a', 'ra@test'),
  ('ffffffff-0000-0000-0000-00000000000b', 'rb@test'),
  ('ffffffff-0000-0000-0000-00000000000c', 'rp@test');
insert into public.profiles (id, username, is_private) values
  ('ffffffff-0000-0000-0000-00000000000a', 'red_a', false),
  ('ffffffff-0000-0000-0000-00000000000b', 'red_b', false),
  ('ffffffff-0000-0000-0000-00000000000c', 'red_p', true);

set role authenticated;
select t5.login('ffffffff-0000-0000-0000-00000000000a');
insert into public.addictions (type, label, unit_label) values ('snus', 'Snus', 'sachets');
insert into public.addictions (type, label, unit_label, is_private) values ('porn', 'Secret', 'sessions', true);
insert into public.daily_quests (type, label, unit_label, target) values
  ('sport', 'Sport', 'min', 30), ('water', 'Eau', 'verres', 8);
reset role;
insert into t5.ids select 'snus', id from public.addictions where label = 'Snus';
insert into t5.ids select 'secret', id from public.addictions where label = 'Secret';
insert into t5.ids select 'sport', id from public.daily_quests where type = 'sport';
insert into t5.ids select 'water', id from public.daily_quests where type = 'water';
-- Quit 40 days ago, current streak of 40 days, all paid.
update public.addictions set
  quit_started_at = now() - interval '40 days' - interval '1 hour',
  streak_started_at = now() - interval '40 days' - interval '1 hour',
  awarded_clean_days = 40, best_streak_seconds = 0
where user_id = 'ffffffff-0000-0000-0000-00000000000a';

-- 1. Relapse inside the current streak: as always ----------------------------------
set role authenticated;
select t5.login('ffffffff-0000-0000-0000-00000000000a');
insert into t5.ids select 'r10', public.add_relapse(t5.id('snus'), now() - interval '10 days', '  en soirée ', true);
select t5.eq(t5.state(t5.id('snus')), array[10, 30, 10], 'a relapse 10 days ago resets the streak, keeps paid days paid');
select t5.eq((select note from public.relapses where id = t5.id('r10')), 'en soirée', 'the note is trimmed');
select t5.eq(t5.feed('ffffffff-0000-0000-0000-00000000000a', 'relapse'), 1::bigint, 'and is shared in the feed');

-- 2. Relapse before the current streak: history only ---------------------------------
insert into t5.ids select 'r30', public.add_relapse(t5.id('snus'), now() - interval '30 days', null, true);
select t5.eq(t5.state(t5.id('snus')), array[10, 20, 10], 'the past only changes the record');
select t5.eq(t5.feed('ffffffff-0000-0000-0000-00000000000a', 'relapse'), 1::bigint, 'nothing is posted for the past');
reset role;
select t5.eq((select count(*) from public.xp_ledger where reason = 'relapse'
  and user_id = 'ffffffff-0000-0000-0000-00000000000a'), 1::bigint, 'and no HP is lost');
set role authenticated;
select t5.fails($$insert into public.relapses (addiction_id, occurred_at) values (t5.id('snus'), now() - interval '20 days')$$,
  'relapse_before_streak', 'the flag does not leak: older builds keep their rule');
select t5.fails($$select public.add_relapse(t5.id('snus'), now() - interval '60 days')$$, 'relapse_before_quit', 'not before quitting');
select t5.fails($$select public.add_relapse(t5.id('snus'), now() + interval '1 day')$$, 'relapse_in_future', 'not in the future');

-- 3. Move and remove -----------------------------------------------------------------
select public.update_relapse(t5.id('r10'), now() - interval '5 days', 'corrigé', true);
select t5.eq(t5.state(t5.id('snus')), array[5, 25, 5], 'moving the last relapse moves the streak');
select t5.eq(t5.feed('ffffffff-0000-0000-0000-00000000000a', 'relapse'), 1::bigint, 'the feed event stays');
select public.update_relapse(t5.id('r10'), now() - interval '5 days', 'corrigé', false);
select t5.eq(t5.feed('ffffffff-0000-0000-0000-00000000000a', 'relapse'), 0::bigint, 'unsharing removes the feed event');

create temp table before_xp as select t5.xp('ffffffff-0000-0000-0000-00000000000a') as xp;
select public.delete_relapse(t5.id('r10'));
select t5.eq(t5.state(t5.id('snus')), array[30, 10, 30], 'removing it brings the former streak back');
reset role;
select private.award_addiction_days(id, now()) from public.addictions where label = 'Snus';
select t5.eq(t5.xp('ffffffff-0000-0000-0000-00000000000a'), (select xp from before_xp),
  'days and milestones already paid are not paid again');
set role authenticated;
select public.delete_relapse(t5.id('r30'));
select t5.eq(t5.state(t5.id('snus')), array[40, 0, 41],
  'without relapse the streak starts at the quit date (paid days round up, never twice)');

select t5.login('ffffffff-0000-0000-0000-00000000000b');
select t5.fails($$select public.add_relapse(t5.id('snus'), now())$$, 'addiction_not_found', 'not on someone else''s addiction');
select t5.login('ffffffff-0000-0000-0000-00000000000a');
insert into t5.ids select 'shared', public.add_relapse(t5.id('snus'), now() - interval '20 days', 'note privée', true);
insert into t5.ids select 'unshared', public.add_relapse(t5.id('snus'), now() - interval '15 days', null, false);
insert into t5.ids select 'secret_r', public.add_relapse(t5.id('secret'), now() - interval '3 days', null, true);
select t5.login('ffffffff-0000-0000-0000-00000000000b');
select t5.fails($$select public.delete_relapse(t5.id('shared'))$$, 'relapse_not_found', 'nor delete their relapses');
select t5.fails($$select public.update_relapse(t5.id('shared'), now(), null, false)$$, 'relapse_not_found', 'nor move them');
reset role;
set role anon;
select t5.fails($$select public.add_relapse(t5.id('snus'), now())$$, '42501', 'anon cannot add a relapse');
reset role;

-- 4. Habits in the past ----------------------------------------------------------------
set role authenticated;
select t5.login('ffffffff-0000-0000-0000-00000000000a');
create temp table before_xp2 as select t5.xp('ffffffff-0000-0000-0000-00000000000a') as xp;
select t5.eq((public.set_quest_day(t5.id('sport'), private_day, 30)).done, true, 'a past sport day can be set')
  from (select (now() at time zone 'Europe/Zurich')::date - 12 as private_day) d;
select t5.eq(t5.xp('ffffffff-0000-0000-0000-00000000000a'), (select xp from before_xp2), 'without any XP');
select public.set_quest_day(t5.id('sport'), (now() at time zone 'Europe/Zurich')::date - 13, 30);
select t5.eq((public.set_quest_day(t5.id('sport'), (now() at time zone 'Europe/Zurich')::date - 13, 0)).done, false, 'and unset');
select public.set_quest_day(t5.id('water'), (now() at time zone 'Europe/Zurich')::date - 12, 8);
select t5.fails($$select public.set_quest_day(t5.id('sport'), (now() at time zone 'Europe/Zurich')::date, 30)$$,
  'quest_day_out_of_range', 'today goes through log_quest');
select t5.login('ffffffff-0000-0000-0000-00000000000b');
select t5.fails($$select public.set_quest_day(t5.id('sport'), current_date - 5, 30)$$, 'quest_not_found', 'not someone else''s habit');

-- 5. What others see ---------------------------------------------------------------------
select t5.fails($$select public.player_activity('ffffffff-0000-0000-0000-00000000000a')$$, 'history_not_shared',
  'the history stays hidden until the player agreed');
select t5.login('ffffffff-0000-0000-0000-00000000000a');
update public.profiles set history_visible = true where id = 'ffffffff-0000-0000-0000-00000000000a';
select t5.login('ffffffff-0000-0000-0000-00000000000b');
create temp table seen as select public.player_activity('ffffffff-0000-0000-0000-00000000000a') as j;
select t5.eq(jsonb_array_length((select j -> 'relapses' from seen)), 1, 'only the shared relapse of a public addiction');
select t5.eq((select j -> 'relapses' -> 0 ->> 'addiction_id' from seen), t5.id('snus')::text, 'on the right addiction');
select t5.eq((select j::text like '%note%' or j::text like '%Secret%' or j::text like '%' || t5.id('secret')::text || '%' from seen), false,
  'no note, no private addiction');
select t5.eq(jsonb_array_length((select j -> 'sport_days' from seen)), 1, 'sport days, not the other habits');
select t5.eq((select count(*) from public.relapses), 0::bigint, 'the relapses table itself stays owner-only');
-- Sport of the week and its feed line.
select t5.login('ffffffff-0000-0000-0000-00000000000a');
select public.log_quest(t5.id('sport'), 30);
select public.log_quest(t5.id('sport'), 45);
select t5.eq(t5.feed('ffffffff-0000-0000-0000-00000000000a', 'sport_done'), 1::bigint, 'sport done today is posted once');
select public.log_quest(t5.id('sport'), 0);
select t5.eq(t5.feed('ffffffff-0000-0000-0000-00000000000a', 'sport_done'), 0::bigint, 'and removed when unticked');
select public.log_quest(t5.id('sport'), 30);
select public.log_quest(t5.id('water'), 8);
select t5.eq(t5.feed('ffffffff-0000-0000-0000-00000000000a', 'sport_done'), 1::bigint, 'other habits post nothing');
select t5.login('ffffffff-0000-0000-0000-00000000000b');
select t5.eq((select sport_days >= 1 from public.sport_week() where user_id = 'ffffffff-0000-0000-0000-00000000000a'), true,
  'the group sees the sport days of the week');
select t5.eq((select sport_days from public.sport_week() where user_id = 'ffffffff-0000-0000-0000-00000000000b'), 0, 'one''s own row is always there');
select t5.eq((select count(*) from public.sport_week() where user_id = 'ffffffff-0000-0000-0000-00000000000c'), 0::bigint,
  'a private player is left out');
select t5.fails($$select public.player_activity('ffffffff-0000-0000-0000-00000000000c')$$, 'profile_private', 'a private profile shows nothing');
select t5.fails($$select public.player_activity(gen_random_uuid())$$, 'player_not_found', 'unknown player');
update public.profiles set history_visible = false where id = 'ffffffff-0000-0000-0000-00000000000a';
reset role;
select t5.eq((select history_visible from public.profiles where username = 'red_a'), true, 'nobody changes someone else''s choice');
set role anon;
select t5.fails($$select public.player_activity('ffffffff-0000-0000-0000-00000000000a')$$, '42501', 'anon sees nothing');
reset role;
