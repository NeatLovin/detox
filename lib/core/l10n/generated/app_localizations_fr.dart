// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for French (`fr`).
class AppLocalizationsFr extends AppLocalizations {
  AppLocalizationsFr([String locale = 'fr']) : super(locale);

  @override
  String get appTitle => 'Detox';

  @override
  String get commonRetry => 'Réessayer';

  @override
  String get commonCancel => 'Annuler';

  @override
  String get commonSave => 'Enregistrer';

  @override
  String get commonContinue => 'Continuer';

  @override
  String get commonRequired => 'Requis';

  @override
  String get commonInvalidNumber => 'Nombre invalide';

  @override
  String get errorGeneric => 'Ça n’a pas marché. Réessaie dans un instant.';

  @override
  String get errorNetwork => 'Pas de connexion. Vérifie ton réseau.';

  @override
  String get errorInvalidOtp => 'Code invalide ou expiré.';

  @override
  String get errorOtpRateLimit =>
      'Trop de demandes. Attends un peu avant de redemander un code.';

  @override
  String get errorUsernameTaken => 'Ce pseudo est déjà pris.';

  @override
  String get errorUsernameInvalid =>
      '3 à 20 caractères : lettres, chiffres, . _ -';

  @override
  String get errorRelapseInFuture => 'Cette date est dans le futur.';

  @override
  String get errorQuitDateInFuture =>
      'La date d’arrêt ne peut pas être dans le futur.';

  @override
  String get errorAddictionArchived => 'Cette addiction est archivée.';

  @override
  String get errorTooManyAddictions =>
      '6 addictions maximum, dont 2 personnalisées. Archives-en une pour en ajouter une autre.';

  @override
  String get authEmailLabel => 'Ton email';

  @override
  String get authEmailInvalid => 'Email invalide';

  @override
  String get authSendCode => 'Recevoir mon code';

  @override
  String authCodeSentTo(String email) {
    return 'Code envoyé à $email';
  }

  @override
  String get authCodeLabel => 'Code à 6 chiffres';

  @override
  String get authCodeInvalidFormat => 'Le code fait 6 chiffres';

  @override
  String get authVerify => 'Valider';

  @override
  String get authResend => 'Renvoyer le code';

  @override
  String authResendIn(int seconds) {
    return 'Renvoyer dans $seconds s';
  }

  @override
  String get authCodeResent => 'Nouveau code envoyé';

  @override
  String get authChangeEmail => 'Changer d’email';

  @override
  String onboardingStep(int current, int total) {
    return 'Étape $current sur $total';
  }

  @override
  String get onboardingProfileTitle => 'Choisis ton pseudo';

  @override
  String get onboardingUsernameLabel => 'Pseudo';

  @override
  String get onboardingUsernameAvailable => 'Ce pseudo est libre.';

  @override
  String get onboardingAddictionsTitle => 'Tu arrêtes quoi ?';

  @override
  String get onboardingAddictionsSubtitle =>
      'Une ou plusieurs addictions. Tout se modifie plus tard.';

  @override
  String get onboardingSelectAtLeastOne => 'Choisis au moins une addiction.';

  @override
  String get onboardingFinish => 'Commencer';

  @override
  String get addictionLabelField => 'Nom';

  @override
  String get addictionUnitField => 'Unité';

  @override
  String get addictionUnitCostField => 'Coût par unité (CHF)';

  @override
  String get addictionBaselineField => 'Consommation par jour';

  @override
  String get addictionPrivateToggle => 'Addiction privée';

  @override
  String get addictionPrivateHint => 'Le groupe ne la verra jamais.';

  @override
  String get addictionQuitDateField => 'Date d’arrêt';

  @override
  String get addictionFormNewTitle => 'Nouvelle addiction';

  @override
  String get addictionFormEditTitle => 'Modifier l’addiction';

  @override
  String addictionTypeLabel(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'porn': 'Porno',
      'snus': 'Snus',
      'cigarette': 'Cigarette',
      'vape': 'Vape',
      'weed': 'Beuh',
      'alcohol': 'Alcool',
      'sugar': 'Sucre',
      'other': 'Autre',
    });
    return '$_temp0';
  }

  @override
  String playerLevel(int level) {
    return 'Niveau $level';
  }

  @override
  String get homeNoAddictions => 'Tu ne suis aucune addiction pour l’instant.';

  @override
  String get homeAddAddiction => 'Ajouter une addiction';

  @override
  String durationDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
      zero: '0 jour',
    );
    return '$_temp0';
  }

  @override
  String get relapseNoteLabel => 'Une note, si tu veux';

  @override
  String get relapseNoteHint => 'En soirée, après le repas…';

  @override
  String get relapseSharePrivateHint =>
      'Le groupe verra une rechute, sans savoir laquelle.';

  @override
  String leaderboardXp(int xp) {
    return '$xp XP';
  }

  @override
  String get feedTitle => 'Ce qui s’est passé';

  @override
  String get feedEmpty => 'Rien pour l’instant.';

  @override
  String get feedJoined => 'a rejoint le groupe';

  @override
  String feedMilestone(int days, String label) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'a tenu $days jours',
      one: 'a tenu 1 jour',
    );
    return '$_temp0 sans rechute ($label)';
  }

  @override
  String feedLevelUp(int level) {
    return 'passe au niveau $level';
  }

  @override
  String feedRelapse(String label) {
    return 'a partagé une rechute ($label)';
  }

  @override
  String get timeAgoNow => 'À l’instant';

  @override
  String timeAgoMinutes(int n) {
    return 'Il y a $n min';
  }

  @override
  String timeAgoHours(int n) {
    return 'Il y a $n h';
  }

  @override
  String timeAgoDays(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: 'Il y a $n jours',
      one: 'Hier',
    );
    return '$_temp0';
  }

  @override
  String get profileEdit => 'Changer de pseudo';

  @override
  String get profileUpdated => 'Pseudo mis à jour';

  @override
  String get errorTooManyQuests =>
      '8 habitudes maximum. Archives-en une pour en ajouter une autre.';

  @override
  String get errorQuestDayOutOfRange => 'Ce jour ne peut plus être modifié.';

  @override
  String get errorQuestArchived => 'Cette habitude est archivée.';

  @override
  String get errorCravingInFuture => 'L’envie ne peut pas être dans le futur.';

  @override
  String get errorCravingTooOld =>
      'Tu peux noter les envies des 7 derniers jours seulement.';

  @override
  String get errorTooManyMotivations => '5 raisons maximum.';

  @override
  String get pledgeButton => 'Je m’engage pour aujourd’hui';

  @override
  String get pledgeDone => 'Engagé pour aujourd’hui';

  @override
  String cravingTriggerLabel(String trigger) {
    String _temp0 = intl.Intl.selectLogic(trigger, {
      'stress': 'Stress',
      'boredom': 'Ennui',
      'party': 'Soirée',
      'after_meal': 'Après le repas',
      'morning': 'Au réveil',
      'screen': 'Écran',
      'social': 'Avec des potes',
      'tired': 'Fatigue',
      'other': 'Autre',
    });
    return '$_temp0';
  }

  @override
  String cravingSavedXp(int xp) {
    return 'Envie notée, bien joué. $xp XP de plus';
  }

  @override
  String get cravingSaved => 'Envie notée, bien joué';

  @override
  String get feedPledge => 's’engage pour la journée';

  @override
  String feedBadge(String badge) {
    return 'a obtenu le badge « $badge »';
  }

  @override
  String get feedQuestsAllDone => 'a tenu toutes ses habitudes du jour';

  @override
  String get badgesTitle => 'Badges';

  @override
  String badgeName(String badge) {
    String _temp0 = intl.Intl.selectLogic(badge, {
      'first_pledge': 'Premier engagement',
      'pledge_streak_7': 'Parole tenue',
      'first_resist': 'Première victoire',
      'resist_10': 'Mur de briques',
      'sos_first': 'Appel à l’aide',
      'helper': 'Pote en or',
      'streak_7': 'Une semaine',
      'streak_30': 'Un mois',
      'streak_90': 'Trois mois',
      'comeback': 'Comeback',
      'quest_streak_7': 'Régulier',
      'level_5': 'Niveau 5',
      'level_10': 'Niveau 10',
      'other': 'Badge',
    });
    return '$_temp0';
  }

  @override
  String badgeDescription(String badge) {
    String _temp0 = intl.Intl.selectLogic(badge, {
      'first_pledge': 'S’engager une première fois.',
      'pledge_streak_7': 'S’engager 7 jours d’affilée.',
      'first_resist': 'Noter une première envie tenue.',
      'resist_10': 'Tenir face à 10 envies.',
      'sos_first': 'Tenir bon grâce à l’ancien bouton SOS.',
      'helper': 'Soutenir 5 fois un pote avec l’ancien bouton SOS.',
      'streak_7': '7 jours sans rechute.',
      'streak_30': '30 jours sans rechute.',
      'streak_90': '90 jours sans rechute.',
      'comeback': '30 jours sans rechute après une rechute.',
      'quest_streak_7': 'Tenir une habitude 7 jours d’affilée.',
      'level_5': 'Atteindre le niveau 5.',
      'level_10': 'Atteindre le niveau 10.',
      'other': '',
    });
    return '$_temp0';
  }

  @override
  String questTypeLabel(String type) {
    String _temp0 = intl.Intl.selectLogic(type, {
      'water': 'Eau',
      'sport': 'Sport',
      'sleep': 'Sommeil',
      'steps': 'Pas',
      'meditation': 'Méditation',
      'reading': 'Lecture',
      'no_screen': 'Sans écran',
      'other': 'Personnalisée',
    });
    return '$_temp0';
  }

  @override
  String get commonDelete => 'Supprimer';

  @override
  String get commonEdit => 'Modifier';

  @override
  String get leaderboardEmpty => 'Personne dans le groupe pour l’instant.';

  @override
  String get errorProfilePrivate => 'Ce profil est privé.';

  @override
  String get errorPlayerNotFound => 'Joueur introuvable.';

  @override
  String playerPrivate(String username) {
    return 'Le profil de $username est privé.';
  }

  @override
  String get playerPrivateBody =>
      'Ce profil est privé. Seuls son pseudo, son niveau et son XP sont visibles.';

  @override
  String get playerNoAddictions => 'Aucune addiction publique.';

  @override
  String get profilePrivateToggle => 'Profil privé';

  @override
  String get profilePrivateOn =>
      'Le groupe voit seulement ton pseudo, ton niveau et ton XP.';

  @override
  String get profilePrivateOff =>
      'Le groupe voit tes compteurs, tes jours de sport et les rechutes que tu partages.';

  @override
  String get onboardingPrefsTitle => 'Derniers réglages';

  @override
  String get onboardingPrefsSubtitle =>
      'Tout se modifie plus tard dans ton profil.';

  @override
  String get updateTitle => 'Une nouvelle version est disponible';

  @override
  String get updateInstall => 'Installer';

  @override
  String get updateLater => 'Plus tard';

  @override
  String get updateDownloadHint =>
      'Téléchargement lancé. Ouvre le fichier depuis la notification pour installer, tes données sont conservées.';

  @override
  String get updateOpenFailed => 'Impossible d’ouvrir le lien de mise à jour.';

  @override
  String get healthTitle => 'Health Connect';

  @override
  String get healthBody => 'Remplit tes pas, ton sommeil et ton sport.';

  @override
  String get healthConnect => 'Connecter';

  @override
  String get healthInstall => 'Installer';

  @override
  String get healthDenied => 'Accès refusé. Tu peux toujours noter à la main.';

  @override
  String get healthConnected => 'Connecté';

  @override
  String get notifyRemindersToggle => 'Notifications';

  @override
  String notifyRemindersHint(int pledge, int quests) {
    return 'Engagement à $pledge h, habitudes à $quests h.';
  }

  @override
  String get timelineBodyTitle => 'Ce qui change dans ton corps';

  @override
  String get timelineProgressTitle => 'Les étapes';

  @override
  String timelineSource(String source) {
    return 'Source : $source';
  }

  @override
  String timelineInMinutes(int count) {
    return 'dans $count min';
  }

  @override
  String timelineInHours(int count) {
    return 'dans $count h';
  }

  @override
  String timelineInDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'dans $count jours',
      one: 'dans 1 jour',
    );
    return '$_temp0';
  }

  @override
  String timelineAfterMinutes(int count) {
    return '$count min';
  }

  @override
  String timelineAfterHours(int count) {
    return '$count h';
  }

  @override
  String timelineAfterDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours',
      one: '1 jour',
    );
    return '$_temp0';
  }

  @override
  String timelineAfterWeeks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count semaines',
      one: '1 semaine',
    );
    return '$_temp0';
  }

  @override
  String timelineAfterMonths(int count) {
    return '$count mois';
  }

  @override
  String timelineAfterYears(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count ans',
      one: '1 an',
    );
    return '$_temp0';
  }

  @override
  String get alcoholSafetyNote =>
      'Si tu bois beaucoup tous les jours, ne t’arrête pas d’un coup sans en parler à un médecin : le sevrage d’alcool peut être dangereux.';

  @override
  String get brandDevelopedBy => 'Développé par NeatLovin';

  @override
  String get donateBody =>
      'Detox est gratuite et sans pub. Si elle t’aide, tu peux soutenir son développement par TWINT, du montant que tu veux.';

  @override
  String get donateSteps => 'Dans TWINT : Envoyer, puis colle ce numéro.';

  @override
  String get donateCopy => 'Copier le numéro';

  @override
  String get donateCopied => 'Numéro copié';

  @override
  String get leaderboardWeekTab => 'Semaine';

  @override
  String get leaderboardAllTimeTab => 'Depuis le début';

  @override
  String feedWeekWinner(int xp) {
    return 'termine la semaine en tête avec $xp XP';
  }

  @override
  String feedWeekWinnerTie(int xp) {
    return 'termine la semaine en tête, ex æquo, avec $xp XP';
  }

  @override
  String get errorOwnEvent => 'Tu ne peux pas réagir à ton propre événement.';

  @override
  String get errorInvalidReaction => 'Cette réaction n’est pas possible ici.';

  @override
  String get errorEventNotFound => 'Cet événement n’est plus visible.';

  @override
  String get commonClose => 'Fermer';

  @override
  String get commonLess => 'Moins';

  @override
  String get commonMore => 'Plus';

  @override
  String get navToday => 'Aujourd’hui';

  @override
  String get navTracking => 'Suivi';

  @override
  String get navGroup => 'Groupe';

  @override
  String get errorRelapseBeforeQuit =>
      'Cette date est avant le jour où tu as arrêté.';

  @override
  String get errorRelapseNotFound => 'Cette rechute n’existe plus.';

  @override
  String get errorHistoryNotShared => 'Cet historique n’est pas partagé.';

  @override
  String streakDays(int days, int hours) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: '$days jours',
      one: '1 jour',
    );
    return '$_temp0 $hours h';
  }

  @override
  String streakHours(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String streakMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String durationHours(int count) {
    return '$count h';
  }

  @override
  String weekdayLetter(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '0': 'L',
      '1': 'M',
      '2': 'M',
      '3': 'J',
      '4': 'V',
      '5': 'S',
      'other': 'D',
    });
    return '$_temp0';
  }

  @override
  String weekdayName(String day) {
    String _temp0 = intl.Intl.selectLogic(day, {
      '0': 'lundi',
      '1': 'mardi',
      '2': 'mercredi',
      '3': 'jeudi',
      '4': 'vendredi',
      '5': 'samedi',
      'other': 'dimanche',
    });
    return '$_temp0';
  }

  @override
  String get homeOpenProfile => 'Ouvrir ton profil';

  @override
  String homeWithoutSince(String label) {
    return 'Sans $label depuis';
  }

  @override
  String homeWithout(String label) {
    return 'Sans $label';
  }

  @override
  String get homeFirstStreak => 'C’est ta première série.';

  @override
  String get homeNewRecord => 'C’est ton record.';

  @override
  String homeRecord(String record) {
    return 'Ton record est de $record.';
  }

  @override
  String get homeWeekTitle => '7 derniers jours';

  @override
  String get legendRelapse => 'Rechute';

  @override
  String get legendSport => 'Sport fait';

  @override
  String get legendGoal => 'Objectif atteint';

  @override
  String gridDone(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours sur 7',
      one: '1 jour sur 7',
      zero: 'aucun jour sur 7',
    );
    return '$_temp0';
  }

  @override
  String gridRelapses(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de rechute',
      one: '1 jour de rechute',
      zero: 'aucun jour de rechute',
    );
    return '$_temp0';
  }

  @override
  String get noteTitle => 'Noter';

  @override
  String get noteSport => 'Sport';

  @override
  String get noteSportHint => 'C’est fait pour aujourd’hui';

  @override
  String get noteSportAlready => 'Déjà noté aujourd’hui';

  @override
  String get noteSportSaved => 'Sport noté pour aujourd’hui';

  @override
  String get noteRelapse => 'Rechute';

  @override
  String get noteRelapseHint => 'Le compteur repart de zéro';

  @override
  String get noteCraving => 'Envie';

  @override
  String get noteCravingHint => 'J’ai eu envie et j’ai tenu';

  @override
  String get notePastDay => 'Noter un jour passé';

  @override
  String get relapseIntro =>
      'Ton compteur repart de zéro. Ton XP et ton historique ne bougent pas.';

  @override
  String get relapseIntroPast =>
      'Tes séries sont recalculées à partir de cette date. Ton XP ne bouge pas.';

  @override
  String relapseEditTitle(String label) {
    return 'Rechute ($label)';
  }

  @override
  String get relapseNow => 'Maintenant';

  @override
  String get relapseEarlier => 'Plus tôt';

  @override
  String get relapseShare => 'Partager avec le groupe';

  @override
  String get relapseShareHint => 'Ta note reste privée.';

  @override
  String get relapseSave => 'Enregistrer la rechute';

  @override
  String get relapseSaved => 'C’est noté. Tu repars d’ici.';

  @override
  String get relapseUpdated => 'Rechute modifiée';

  @override
  String get relapseDeleted => 'Rechute supprimée';

  @override
  String get relapseDelete => 'Supprimer cette rechute';

  @override
  String get relapseDeleteTitle => 'Supprimer cette rechute ?';

  @override
  String get relapseDeleteBody =>
      'Ton compteur et ton record seront recalculés sans elle.';

  @override
  String get cravingReasons => 'Pourquoi tu arrêtes';

  @override
  String get cravingStrength => 'Force de l’envie';

  @override
  String get cravingLight => 'Légère';

  @override
  String get cravingMedium => 'Moyenne';

  @override
  String get cravingStrong => 'Forte';

  @override
  String get cravingContext => 'Le contexte, si tu veux';

  @override
  String get cravingSave => 'J’ai tenu';

  @override
  String habitTargetToday(String target) {
    return 'Objectif du jour : $target';
  }

  @override
  String get habitReached => 'Objectif atteint';

  @override
  String get habitNewTitle => 'Nouvelle habitude';

  @override
  String get habitEditTitle => 'Modifier l’habitude';

  @override
  String get habitNameField => 'Nom';

  @override
  String get habitTargetField => 'Objectif par jour';

  @override
  String get habitUnitField => 'Unité';

  @override
  String get habitArchive => 'Archiver cette habitude';

  @override
  String get habitYesNo => 'Fait ou pas fait';

  @override
  String get habitYesNoHint => 'Tu notes simplement si c’est fait ou pas.';

  @override
  String get habitsEmpty => 'Tu ne suis aucune habitude pour l’instant.';

  @override
  String get habitsAdd => 'Ajouter une habitude';

  @override
  String habitsLimit(int max) {
    return '$max habitudes maximum.';
  }

  @override
  String get habitsHint =>
      'Elles apparaissent sur l’écran Aujourd’hui. Le sport est aussi suivi dans le calendrier.';

  @override
  String get trackingPreviousMonth => 'Mois précédent';

  @override
  String get trackingNextMonth => 'Mois suivant';

  @override
  String get trackingSport => 'Sport';

  @override
  String get trackingSportDone => 'Sport fait';

  @override
  String trackingRelapseCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rechutes',
      one: '1 rechute',
    );
    return '$_temp0';
  }

  @override
  String trackingCleanDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours sans rechute',
      one: '1 jour sans rechute',
      zero: 'aucun jour sans rechute',
    );
    return '$_temp0';
  }

  @override
  String trackingSportDays(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count avec sport',
      one: '1 avec sport',
      zero: 'aucun avec sport',
    );
    return '$_temp0';
  }

  @override
  String trackingSportOnly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count jours de sport',
      one: '1 jour de sport',
      zero: 'aucun jour de sport',
    );
    return '$_temp0';
  }

  @override
  String dayRelapse(String label, String time) {
    return 'Rechute ($label) à $time';
  }

  @override
  String dayCraving(String label, String time) {
    return 'Envie tenue ($label) à $time';
  }

  @override
  String get dayEmpty => 'Rien de noté ce jour-là.';

  @override
  String get dayAddRelapse => 'Ajouter une rechute';

  @override
  String get dayNoXp =>
      'Corriger un jour passé met à jour tes stats. Ça ne donne pas d’XP.';

  @override
  String get trendMomentsQuestion => 'Quand est-ce que je craque ?';

  @override
  String get trendMomentsQuestionOther => 'Quels moments sont difficiles ?';

  @override
  String get trendMomentsNone => 'Aucune rechute ces 12 dernières semaines.';

  @override
  String get trendMomentsFew => 'Trop peu de rechutes pour voir une tendance.';

  @override
  String trendMomentsBoth(String day, String slot) {
    return 'Surtout le $day, et $slot.';
  }

  @override
  String trendMomentsDay(String day) {
    return 'Surtout le $day.';
  }

  @override
  String trendMomentsSlot(String slot) {
    return 'Surtout $slot.';
  }

  @override
  String get trendMomentsSpread => 'Aucun moment ne ressort vraiment.';

  @override
  String trendSlot(String slot) {
    String _temp0 = intl.Intl.selectLogic(slot, {
      '0': 'la nuit, avant 6 h',
      '1': 'le matin',
      '2': 'l’après-midi',
      'other': 'après 18 h',
    });
    return '$_temp0';
  }

  @override
  String trendHour(int hour) {
    return '$hour h';
  }

  @override
  String trendMomentsLegend(int weeks) {
    return 'Rechutes par jour et par heure, sur $weeks semaines.';
  }

  @override
  String trendMomentsNeeds(int count) {
    return 'Une tendance s’affiche à partir de $count rechutes sur 12 semaines.';
  }

  @override
  String get trendSportQuestion => 'Est-ce que le sport m’aide ?';

  @override
  String get trendSportQuestionOther => 'Est-ce que le sport l’aide ?';

  @override
  String get trendSportFewer => 'Tu craques moins les jours de sport.';

  @override
  String get trendSportFewerOther => 'Moins de rechutes les jours de sport.';

  @override
  String get trendSportMore => 'Tu craques plus les jours de sport.';

  @override
  String get trendSportMoreOther => 'Plus de rechutes les jours de sport.';

  @override
  String get trendSportSame => 'Pas de vraie différence pour l’instant.';

  @override
  String get trendSportFew => 'Pas encore assez de jours pour le dire.';

  @override
  String get trendWithSport => 'Avec sport';

  @override
  String get trendWithoutSport => 'Sans sport';

  @override
  String trendRatio(int relapses, int days) {
    return '$relapses sur $days jours';
  }

  @override
  String trendSportChance(int days) {
    return 'Jours de rechute sur les $days derniers jours. Avec si peu de jours, ça peut être le hasard.';
  }

  @override
  String trendSportLegend(int days) {
    return 'Jours de rechute sur les $days derniers jours.';
  }

  @override
  String get trendEvolutionQuestion => 'Est-ce que ça va mieux ?';

  @override
  String get trendEvolutionQuestionOther => 'Et par rapport au mois dernier ?';

  @override
  String trendEvolutionEarly(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rechutes ces 30 derniers jours.',
      one: '1 rechute ces 30 derniers jours.',
      zero: 'Aucune rechute ces 30 derniers jours.',
    );
    return '$_temp0';
  }

  @override
  String trendEvolutionFewer(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rechutes de moins que le mois d’avant.',
      one: '1 rechute de moins que le mois d’avant.',
    );
    return '$_temp0';
  }

  @override
  String trendEvolutionMore(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rechutes de plus que le mois d’avant.',
      one: '1 rechute de plus que le mois d’avant.',
    );
    return '$_temp0';
  }

  @override
  String get trendEvolutionSame => 'Autant de rechutes que le mois d’avant.';

  @override
  String get trendEvolutionNone => 'Aucune rechute depuis deux mois.';

  @override
  String get trendEvolutionLegend => 'Rechutes par semaine.';

  @override
  String get leaderboardWeekPeriod => 'Jusqu’à dimanche soir';

  @override
  String get leaderboardAllTimePeriod => 'Joueur';

  @override
  String get leaderboardSportColumn => 'Sport';

  @override
  String get leaderboardLevelColumn => 'Niveau';

  @override
  String get leaderboardXpColumn => 'XP';

  @override
  String rankSemantics(int rank, String name) {
    return '$rank, $name';
  }

  @override
  String get feedSportDone => 'a fait son sport';

  @override
  String get reactionBravo => 'Bravo';

  @override
  String get reactionSupport => 'Soutien';

  @override
  String get playerRecord => 'Record';

  @override
  String get playerXpTotal => 'XP au total';

  @override
  String playerHistoryNotShared(String username) {
    return '$username n’a pas encore choisi de montrer son historique.';
  }

  @override
  String playerShared(String username) {
    return 'Tu vois ce que $username partage avec le groupe. Ses notes et ses addictions privées restent cachées.';
  }

  @override
  String get playerSharedMine =>
      'C’est ce que le groupe voit de toi. Tes notes, tes addictions privées et tes rechutes non partagées restent cachées.';

  @override
  String get profileNone => 'Aucune';

  @override
  String profileLevel(int level, int left, int next) {
    return 'Niveau $level, encore $left XP avant le $next';
  }

  @override
  String get profileTrackingSection => 'Ton suivi';

  @override
  String get profileSettingsSection => 'Réglages';

  @override
  String get profileAddictions => 'Addictions';

  @override
  String get profileHabits => 'Habitudes';

  @override
  String get profileReasons => 'Mes raisons';

  @override
  String get profileArchived => 'Archivées';

  @override
  String profileArchivedOn(String date) {
    return 'Depuis le $date';
  }

  @override
  String badgesCount(int unlocked, int total) {
    return '$unlocked sur $total';
  }

  @override
  String get badgesUnlocked => 'Obtenus';

  @override
  String get badgesLeft => 'À obtenir';

  @override
  String levelReached(int level) {
    return 'Tu passes au niveau $level';
  }

  @override
  String get reasonsEmpty => 'Note pourquoi tu arrêtes.';

  @override
  String get reasonsAdd => 'Ajouter une raison';

  @override
  String get reasonsEdit => 'Modifier la raison';

  @override
  String get reasonsExample => 'Avoir du souffle au foot';

  @override
  String get reasonsHint =>
      'Elles s’affichent quand tu notes une envie. Toi seul les vois.';

  @override
  String get appearanceTitle => 'Apparence';

  @override
  String appearanceMode(String mode) {
    String _temp0 = intl.Intl.selectLogic(mode, {
      'light': 'Clair',
      'dark': 'Sombre',
      'other': 'Automatique',
    });
    return '$_temp0';
  }

  @override
  String get appearanceHint => 'Automatique suit le réglage de ton téléphone.';

  @override
  String get donateTitle => 'Soutenir l’app';

  @override
  String get accountTitle => 'Compte';

  @override
  String get accountEmail => 'Email';

  @override
  String get accountSignOut => 'Se déconnecter';

  @override
  String get accountDelete => 'Supprimer mon compte';

  @override
  String get accountDeleteHint => 'Efface ton profil et toutes tes données.';

  @override
  String get accountDeleteTitle => 'Supprimer ton compte ?';

  @override
  String get accountDeleteBody =>
      'Ton profil, ton XP, tes badges, tes addictions, tes rechutes et tes habitudes seront effacés. Impossible de revenir en arrière.';

  @override
  String accountDeleteConfirmLabel(String word) {
    return 'Tape $word pour confirmer';
  }

  @override
  String get accountDeleteConfirmButton => 'Supprimer';

  @override
  String get accountDeleted => 'Ton compte a été supprimé. Prends soin de toi.';

  @override
  String accountVersion(String app, int build) {
    return '$app, build $build';
  }

  @override
  String get addictionNotFound => 'Cette addiction n’existe plus.';

  @override
  String get addictionSaved => 'Économisé';

  @override
  String get addictionAvoided => 'Évité';

  @override
  String addictionNextMilestone(int days) {
    String _temp0 = intl.Intl.pluralLogic(
      days,
      locale: localeName,
      other: 'Prochain palier : $days jours',
      one: 'Prochain palier : 1 jour',
    );
    return '$_temp0';
  }

  @override
  String addictionMilestoneXp(int xp) {
    return '$xp XP de bonus';
  }

  @override
  String get addictionSince => 'Arrêt depuis le';

  @override
  String get addictionVisibility => 'Visibilité';

  @override
  String get addictionPrivate => 'Privée';

  @override
  String get addictionPublic => 'Visible par le groupe';

  @override
  String get archiveAction => 'Archiver cette addiction';

  @override
  String archiveTitle(String label) {
    return 'Archiver « $label » ?';
  }

  @override
  String get archiveBody =>
      'Le suivi s’arrête. Ton XP, ton niveau et ton historique restent.';

  @override
  String get archiveConfirm => 'Archiver';

  @override
  String get noticeTitle => 'Montrer ton suivi au groupe ?';

  @override
  String get noticeBody =>
      'Chaque joueur a maintenant une page avec son calendrier et ses tendances. Rien n’est visible tant que tu n’as pas choisi.';

  @override
  String get noticeVisibleTitle => 'Ce que les autres verront';

  @override
  String get noticeVisibleSport => 'Tes jours de sport';

  @override
  String get noticeVisibleRelapses => 'Les rechutes que tu as partagées';

  @override
  String get noticeVisibleRelapsesHint => 'Y compris les anciennes.';

  @override
  String get noticeHiddenTitle => 'Ce qui reste caché';

  @override
  String get noticeHiddenNotes => 'Tes notes et tes envies';

  @override
  String get noticeHiddenAddictions => 'Tes addictions privées';

  @override
  String get noticeHiddenRelapses => 'Tes rechutes non partagées';

  @override
  String get noticeLater =>
      'Tu peux changer d’avis à tout moment dans ton profil.';

  @override
  String get noticeKeepVisible => 'Montrer mon suivi';

  @override
  String get noticeGoPrivate => 'Passer en profil privé';

  @override
  String get onboardingProfileSubtitle => 'C’est le nom que le groupe verra.';

  @override
  String get onboardingHabitsTitle => 'Quelles habitudes tu veux suivre ?';

  @override
  String get onboardingHabitsSubtitle =>
      'Tu les notes chaque jour. Tu peux aussi n’en choisir aucune.';

  @override
  String get onboardingCustomHabitHint => 'Prendre l’air 15 min';

  @override
  String trackingSummary(String summary) {
    return '$summary.';
  }
}
