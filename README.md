# Detox

> Arrête avec tes potes, et vois ce qui t'aide vraiment.

Une app mobile pour décrocher du snus, de la clope, de la vape, de la beuh, de l'alcool, du porno, du sucre… et garder de bonnes habitudes. Elle compte le temps tenu, montre dans un calendrier les jours de sport et les rechutes, et en tire les tendances : quand ça craque, si le sport aide, si ça va mieux. Une rechute remet le compteur à zéro, **jamais** l'XP ni l'historique.

## Captures

<table>
  <tr>
    <th>Aujourd'hui</th><th>Suivi</th><th>Tendances</th>
  </tr>
  <tr>
    <td><img src="docs/screenshots/today.png" width="260" alt="Temps tenu, engagement du jour et 7 derniers jours"></td>
    <td><img src="docs/screenshots/tracking.png" width="260" alt="Calendrier du mois : sport et rechutes"></td>
    <td><img src="docs/screenshots/trends.png" width="260" alt="Moments difficiles, effet du sport et évolution"></td>
  </tr>
  <tr>
    <th>Groupe</th><th>Page d'un joueur</th><th>Thème sombre</th>
  </tr>
  <tr>
    <td><img src="docs/screenshots/group.png" width="260" alt="Classement de la semaine et activité du groupe"></td>
    <td><img src="docs/screenshots/player.png" width="260" alt="Compteur, calendrier et tendances d’un autre joueur"></td>
    <td><img src="docs/screenshots/today-dark.png" width="260" alt="L’écran Aujourd’hui en sombre"></td>
  </tr>
  <tr>
    <th>Noter une rechute</th><th>Corriger un jour</th><th>Une addiction</th>
  </tr>
  <tr>
    <td><img src="docs/screenshots/relapse.png" width="260" alt="Addiction, moment, note et partage"></td>
    <td><img src="docs/screenshots/day.png" width="260" alt="Sport, rechutes et envies d’un jour passé"></td>
    <td><img src="docs/screenshots/addiction.png" width="260" alt="Record, économies, paliers et santé"></td>
  </tr>
</table>

<sub>Rendues par la CI à partir des vrais écrans, avec des données inventées (workflow <code>Screenshots</code>, test <code>test/screenshots</code>).</sub>

## Fonctionnalités

- **Aujourd'hui** : temps tenu par addiction et record, engagement du jour, 7 derniers jours d'un coup d'œil, un seul bouton pour noter un sport, une rechute ou une envie
- **Suivi** : calendrier du mois (sport, rechutes), filtres, et correction d'un jour passé (les séries sont recalculées, sans XP)
- **Tendances** : jours et heures difficiles, rechutes avec et sans sport, évolution par rapport au mois d'avant. Une tendance n'est annoncée que si les données suffisent
- **Habitudes** : sport (fait ou pas), sommeil, pas, eau, méditation, lecture, sans écran, perso. Pas, sommeil et sport se remplissent avec **Health Connect**
- **Une addiction** : argent économisé, unités évitées, prochain palier, étapes santé avec sources citées
- **Groupe** : classement de la semaine et depuis le début, activité en temps réel avec deux réactions, page complète de chaque joueur
- **Confidentialité** : l'historique n'est visible qu'après accord ; notes, envies, addictions privées et rechutes non partagées restent cachées ; un profil privé ne montre que pseudo, niveau et XP
- **Réglages** : clair, sombre ou automatique, rappels à 9 h et 20 h, don TWINT, suppression du compte
- **Badges et niveaux**, **mises à jour dans l'app**, **remontée des plantages** (30 jours, workflow `Supabase db push`, mode `errors-log`)

L'XP, les niveaux, les paliers, les badges et l'activité du groupe sont calculés **côté serveur** par des fonctions et triggers Postgres, avec des plafonds journaliers.

## Stack

Flutter · Dart 3 · Riverpod (codegen) · go_router · freezed / json_serializable · Supabase (Auth OTP, Postgres + RLS, Realtime, pg_cron, Edge Functions, Storage) · Firebase Cloud Messaging · Health Connect · police Hanken Grotesk (licence OFL)

## Structure

```
lib/
├── main.dart, app.dart
├── core/           env, client Supabase, router, thème, l10n, session, utils
├── features/
│   ├── auth/         domain · data · presentation
│   ├── onboarding/
│   ├── today/        écran Aujourd'hui
│   ├── tracking/     calendrier, tendances, corrections
│   ├── community/    classement, activité, pages des joueurs
│   ├── addictions/
│   ├── quests/       habitudes
│   ├── cravings/     envies
│   ├── gamification/ XP, niveaux, badges
│   ├── health/       Health Connect
│   ├── health_timeline/
│   ├── notifications/
│   ├── profile/
│   ├── settings/
│   └── updates/      mises à jour dans l'app
└── shared/         widgets communs

supabase/
├── migrations/     schéma, fonctions de gamification, RLS / grants / realtime / cron
├── functions/push/ envoi FCM (Edge Function)
├── seed.sql        3 users fictifs pour le dev local
└── templates/      email OTP
```

Règles du projet : voir [`CLAUDE.md`](CLAUDE.md). Mise en route (Supabase, Android, iOS) : voir [`SETUP.md`](SETUP.md).

## Commandes

```bash
flutter pub get
dart run build_runner build -d          # codegen (freezed, riverpod, json)
flutter analyze && dart analyze         # dart analyze exécute riverpod_lint
flutter test
flutter run --dart-define-from-file=env.json

supabase start && supabase db reset     # DB locale + seed (Docker requis)
tool/sql_tests/run.sh                   # tests SQL anti-triche (Postgres local, vars PG*)
```

## Roadmap

- **V1** : compteurs, envies, habitudes, engagement du jour, badges, classement.
- **V2** : notifications, Health Connect, étapes santé, suppression du compte.
- **V3** : refonte complète, calendrier, tendances, pages des joueurs, thème clair.
- **Ensuite** : défis entre joueurs, réduction progressive, version iPhone (HealthKit).

## Licence

[MIT](LICENSE.md) © 2026 Valentino Di Donato (NeatLovin).

---

<p align="center"><img src="assets/brand/logo.png" width="48" alt=""><br><sub>Développé par <a href="https://github.com/NeatLovin">NeatLovin</a></sub></p>
