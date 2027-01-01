import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_fr.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'generated/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegates.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        ...GlobalMaterialLocalizations.delegates,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[Locale('fr')];

  /// No description provided for @appTitle.
  ///
  /// In fr, this message translates to:
  /// **'Detox'**
  String get appTitle;

  /// No description provided for @commonRetry.
  ///
  /// In fr, this message translates to:
  /// **'Réessayer'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In fr, this message translates to:
  /// **'Annuler'**
  String get commonCancel;

  /// No description provided for @commonSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer'**
  String get commonSave;

  /// No description provided for @commonContinue.
  ///
  /// In fr, this message translates to:
  /// **'Continuer'**
  String get commonContinue;

  /// No description provided for @commonRequired.
  ///
  /// In fr, this message translates to:
  /// **'Requis'**
  String get commonRequired;

  /// No description provided for @commonInvalidNumber.
  ///
  /// In fr, this message translates to:
  /// **'Nombre invalide'**
  String get commonInvalidNumber;

  /// No description provided for @errorGeneric.
  ///
  /// In fr, this message translates to:
  /// **'Ça n’a pas marché. Réessaie dans un instant.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In fr, this message translates to:
  /// **'Pas de connexion. Vérifie ton réseau.'**
  String get errorNetwork;

  /// No description provided for @errorInvalidOtp.
  ///
  /// In fr, this message translates to:
  /// **'Code invalide ou expiré.'**
  String get errorInvalidOtp;

  /// No description provided for @errorOtpRateLimit.
  ///
  /// In fr, this message translates to:
  /// **'Trop de demandes. Attends un peu avant de redemander un code.'**
  String get errorOtpRateLimit;

  /// No description provided for @errorUsernameTaken.
  ///
  /// In fr, this message translates to:
  /// **'Ce pseudo est déjà pris.'**
  String get errorUsernameTaken;

  /// No description provided for @errorUsernameInvalid.
  ///
  /// In fr, this message translates to:
  /// **'3 à 20 caractères : lettres, chiffres, . _ -'**
  String get errorUsernameInvalid;

  /// No description provided for @errorRelapseInFuture.
  ///
  /// In fr, this message translates to:
  /// **'Cette date est dans le futur.'**
  String get errorRelapseInFuture;

  /// No description provided for @errorQuitDateInFuture.
  ///
  /// In fr, this message translates to:
  /// **'La date d’arrêt ne peut pas être dans le futur.'**
  String get errorQuitDateInFuture;

  /// No description provided for @errorAddictionArchived.
  ///
  /// In fr, this message translates to:
  /// **'Cette addiction est archivée.'**
  String get errorAddictionArchived;

  /// No description provided for @errorTooManyAddictions.
  ///
  /// In fr, this message translates to:
  /// **'6 addictions maximum, dont 2 personnalisées. Archives-en une pour en ajouter une autre.'**
  String get errorTooManyAddictions;

  /// No description provided for @authEmailLabel.
  ///
  /// In fr, this message translates to:
  /// **'Ton email'**
  String get authEmailLabel;

  /// No description provided for @authEmailInvalid.
  ///
  /// In fr, this message translates to:
  /// **'Email invalide'**
  String get authEmailInvalid;

  /// No description provided for @authSendCode.
  ///
  /// In fr, this message translates to:
  /// **'Recevoir mon code'**
  String get authSendCode;

  /// No description provided for @authCodeSentTo.
  ///
  /// In fr, this message translates to:
  /// **'Code envoyé à {email}'**
  String authCodeSentTo(String email);

  /// No description provided for @authCodeLabel.
  ///
  /// In fr, this message translates to:
  /// **'Code à 6 chiffres'**
  String get authCodeLabel;

  /// No description provided for @authCodeInvalidFormat.
  ///
  /// In fr, this message translates to:
  /// **'Le code fait 6 chiffres'**
  String get authCodeInvalidFormat;

  /// No description provided for @authVerify.
  ///
  /// In fr, this message translates to:
  /// **'Valider'**
  String get authVerify;

  /// No description provided for @authResend.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer le code'**
  String get authResend;

  /// No description provided for @authResendIn.
  ///
  /// In fr, this message translates to:
  /// **'Renvoyer dans {seconds} s'**
  String authResendIn(int seconds);

  /// No description provided for @authCodeResent.
  ///
  /// In fr, this message translates to:
  /// **'Nouveau code envoyé'**
  String get authCodeResent;

  /// No description provided for @authChangeEmail.
  ///
  /// In fr, this message translates to:
  /// **'Changer d’email'**
  String get authChangeEmail;

  /// No description provided for @onboardingStep.
  ///
  /// In fr, this message translates to:
  /// **'Étape {current} sur {total}'**
  String onboardingStep(int current, int total);

  /// No description provided for @onboardingProfileTitle.
  ///
  /// In fr, this message translates to:
  /// **'Choisis ton pseudo'**
  String get onboardingProfileTitle;

  /// No description provided for @onboardingUsernameLabel.
  ///
  /// In fr, this message translates to:
  /// **'Pseudo'**
  String get onboardingUsernameLabel;

  /// No description provided for @onboardingUsernameAvailable.
  ///
  /// In fr, this message translates to:
  /// **'Ce pseudo est libre.'**
  String get onboardingUsernameAvailable;

  /// No description provided for @onboardingAddictionsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Tu arrêtes quoi ?'**
  String get onboardingAddictionsTitle;

  /// No description provided for @onboardingAddictionsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Une ou plusieurs addictions. Tout se modifie plus tard.'**
  String get onboardingAddictionsSubtitle;

  /// No description provided for @onboardingSelectAtLeastOne.
  ///
  /// In fr, this message translates to:
  /// **'Choisis au moins une addiction.'**
  String get onboardingSelectAtLeastOne;

  /// No description provided for @onboardingFinish.
  ///
  /// In fr, this message translates to:
  /// **'Commencer'**
  String get onboardingFinish;

  /// No description provided for @addictionLabelField.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get addictionLabelField;

  /// No description provided for @addictionUnitField.
  ///
  /// In fr, this message translates to:
  /// **'Unité'**
  String get addictionUnitField;

  /// No description provided for @addictionUnitCostField.
  ///
  /// In fr, this message translates to:
  /// **'Coût par unité (CHF)'**
  String get addictionUnitCostField;

  /// No description provided for @addictionBaselineField.
  ///
  /// In fr, this message translates to:
  /// **'Consommation par jour'**
  String get addictionBaselineField;

  /// No description provided for @addictionPrivateToggle.
  ///
  /// In fr, this message translates to:
  /// **'Addiction privée'**
  String get addictionPrivateToggle;

  /// No description provided for @addictionPrivateHint.
  ///
  /// In fr, this message translates to:
  /// **'Le groupe ne la verra jamais.'**
  String get addictionPrivateHint;

  /// No description provided for @addictionQuitDateField.
  ///
  /// In fr, this message translates to:
  /// **'Date d’arrêt'**
  String get addictionQuitDateField;

  /// No description provided for @addictionFormNewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle addiction'**
  String get addictionFormNewTitle;

  /// No description provided for @addictionFormEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l’addiction'**
  String get addictionFormEditTitle;

  /// No description provided for @addictionTypeLabel.
  ///
  /// In fr, this message translates to:
  /// **'{type, select, porn{Porno} snus{Snus} cigarette{Cigarette} vape{Vape} weed{Beuh} alcohol{Alcool} sugar{Sucre} other{Autre}}'**
  String addictionTypeLabel(String type);

  /// No description provided for @playerLevel.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {level}'**
  String playerLevel(int level);

  /// No description provided for @homeNoAddictions.
  ///
  /// In fr, this message translates to:
  /// **'Tu ne suis aucune addiction pour l’instant.'**
  String get homeNoAddictions;

  /// No description provided for @homeAddAddiction.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une addiction'**
  String get homeAddAddiction;

  /// No description provided for @durationDays.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{0 jour} =1{1 jour} other{{count} jours}}'**
  String durationDays(int count);

  /// No description provided for @relapseNoteLabel.
  ///
  /// In fr, this message translates to:
  /// **'Une note, si tu veux'**
  String get relapseNoteLabel;

  /// No description provided for @relapseNoteHint.
  ///
  /// In fr, this message translates to:
  /// **'En soirée, après le repas…'**
  String get relapseNoteHint;

  /// No description provided for @relapseSharePrivateHint.
  ///
  /// In fr, this message translates to:
  /// **'Le groupe verra une rechute, sans savoir laquelle.'**
  String get relapseSharePrivateHint;

  /// No description provided for @leaderboardXp.
  ///
  /// In fr, this message translates to:
  /// **'{xp} XP'**
  String leaderboardXp(int xp);

  /// No description provided for @feedTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui s’est passé'**
  String get feedTitle;

  /// No description provided for @feedEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Rien pour l’instant.'**
  String get feedEmpty;

  /// No description provided for @feedJoined.
  ///
  /// In fr, this message translates to:
  /// **'a rejoint le groupe'**
  String get feedJoined;

  /// No description provided for @feedMilestone.
  ///
  /// In fr, this message translates to:
  /// **'{days, plural, =1{a tenu 1 jour} other{a tenu {days} jours}} sans rechute ({label})'**
  String feedMilestone(int days, String label);

  /// No description provided for @feedLevelUp.
  ///
  /// In fr, this message translates to:
  /// **'passe au niveau {level}'**
  String feedLevelUp(int level);

  /// No description provided for @feedRelapse.
  ///
  /// In fr, this message translates to:
  /// **'a partagé une rechute ({label})'**
  String feedRelapse(String label);

  /// No description provided for @timeAgoNow.
  ///
  /// In fr, this message translates to:
  /// **'À l’instant'**
  String get timeAgoNow;

  /// No description provided for @timeAgoMinutes.
  ///
  /// In fr, this message translates to:
  /// **'Il y a {n} min'**
  String timeAgoMinutes(int n);

  /// No description provided for @timeAgoHours.
  ///
  /// In fr, this message translates to:
  /// **'Il y a {n} h'**
  String timeAgoHours(int n);

  /// No description provided for @timeAgoDays.
  ///
  /// In fr, this message translates to:
  /// **'{n, plural, =1{Hier} other{Il y a {n} jours}}'**
  String timeAgoDays(int n);

  /// No description provided for @profileEdit.
  ///
  /// In fr, this message translates to:
  /// **'Changer de pseudo'**
  String get profileEdit;

  /// No description provided for @profileUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Pseudo mis à jour'**
  String get profileUpdated;

  /// No description provided for @errorTooManyQuests.
  ///
  /// In fr, this message translates to:
  /// **'8 habitudes maximum. Archives-en une pour en ajouter une autre.'**
  String get errorTooManyQuests;

  /// No description provided for @errorQuestDayOutOfRange.
  ///
  /// In fr, this message translates to:
  /// **'Ce jour ne peut plus être modifié.'**
  String get errorQuestDayOutOfRange;

  /// No description provided for @errorQuestArchived.
  ///
  /// In fr, this message translates to:
  /// **'Cette habitude est archivée.'**
  String get errorQuestArchived;

  /// No description provided for @errorCravingInFuture.
  ///
  /// In fr, this message translates to:
  /// **'L’envie ne peut pas être dans le futur.'**
  String get errorCravingInFuture;

  /// No description provided for @errorCravingTooOld.
  ///
  /// In fr, this message translates to:
  /// **'Tu peux noter les envies des 7 derniers jours seulement.'**
  String get errorCravingTooOld;

  /// No description provided for @errorTooManyMotivations.
  ///
  /// In fr, this message translates to:
  /// **'5 raisons maximum.'**
  String get errorTooManyMotivations;

  /// No description provided for @pledgeButton.
  ///
  /// In fr, this message translates to:
  /// **'Je m’engage pour aujourd’hui'**
  String get pledgeButton;

  /// No description provided for @pledgeDone.
  ///
  /// In fr, this message translates to:
  /// **'Engagé pour aujourd’hui'**
  String get pledgeDone;

  /// No description provided for @cravingTriggerLabel.
  ///
  /// In fr, this message translates to:
  /// **'{trigger, select, stress{Stress} boredom{Ennui} party{Soirée} after_meal{Après le repas} morning{Au réveil} screen{Écran} social{Avec des potes} tired{Fatigue} other{Autre}}'**
  String cravingTriggerLabel(String trigger);

  /// No description provided for @cravingSavedXp.
  ///
  /// In fr, this message translates to:
  /// **'Envie notée, bien joué. {xp} XP de plus'**
  String cravingSavedXp(int xp);

  /// No description provided for @cravingSaved.
  ///
  /// In fr, this message translates to:
  /// **'Envie notée, bien joué'**
  String get cravingSaved;

  /// No description provided for @feedPledge.
  ///
  /// In fr, this message translates to:
  /// **'s’engage pour la journée'**
  String get feedPledge;

  /// No description provided for @feedBadge.
  ///
  /// In fr, this message translates to:
  /// **'a obtenu le badge « {badge} »'**
  String feedBadge(String badge);

  /// No description provided for @feedQuestsAllDone.
  ///
  /// In fr, this message translates to:
  /// **'a tenu toutes ses habitudes du jour'**
  String get feedQuestsAllDone;

  /// No description provided for @badgesTitle.
  ///
  /// In fr, this message translates to:
  /// **'Badges'**
  String get badgesTitle;

  /// No description provided for @badgeName.
  ///
  /// In fr, this message translates to:
  /// **'{badge, select, first_pledge{Premier engagement} pledge_streak_7{Parole tenue} first_resist{Première victoire} resist_10{Mur de briques} sos_first{Appel à l’aide} helper{Pote en or} streak_7{Une semaine} streak_30{Un mois} streak_90{Trois mois} comeback{Comeback} quest_streak_7{Régulier} level_5{Niveau 5} level_10{Niveau 10} other{Badge}}'**
  String badgeName(String badge);

  /// No description provided for @badgeDescription.
  ///
  /// In fr, this message translates to:
  /// **'{badge, select, first_pledge{S’engager une première fois.} pledge_streak_7{S’engager 7 jours d’affilée.} first_resist{Noter une première envie tenue.} resist_10{Tenir face à 10 envies.} sos_first{Tenir bon grâce à l’ancien bouton SOS.} helper{Soutenir 5 fois un pote avec l’ancien bouton SOS.} streak_7{7 jours sans rechute.} streak_30{30 jours sans rechute.} streak_90{90 jours sans rechute.} comeback{30 jours sans rechute après une rechute.} quest_streak_7{Tenir une habitude 7 jours d’affilée.} level_5{Atteindre le niveau 5.} level_10{Atteindre le niveau 10.} other{}}'**
  String badgeDescription(String badge);

  /// No description provided for @questTypeLabel.
  ///
  /// In fr, this message translates to:
  /// **'{type, select, water{Eau} sport{Sport} sleep{Sommeil} steps{Pas} meditation{Méditation} reading{Lecture} no_screen{Sans écran} other{Personnalisée}}'**
  String questTypeLabel(String type);

  /// No description provided for @commonDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get commonDelete;

  /// No description provided for @commonEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier'**
  String get commonEdit;

  /// No description provided for @leaderboardEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Personne dans le groupe pour l’instant.'**
  String get leaderboardEmpty;

  /// No description provided for @errorProfilePrivate.
  ///
  /// In fr, this message translates to:
  /// **'Ce profil est privé.'**
  String get errorProfilePrivate;

  /// No description provided for @errorPlayerNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Joueur introuvable.'**
  String get errorPlayerNotFound;

  /// No description provided for @playerPrivate.
  ///
  /// In fr, this message translates to:
  /// **'Le profil de {username} est privé.'**
  String playerPrivate(String username);

  /// No description provided for @playerPrivateBody.
  ///
  /// In fr, this message translates to:
  /// **'Ce profil est privé. Seuls son pseudo, son niveau et son XP sont visibles.'**
  String get playerPrivateBody;

  /// No description provided for @playerNoAddictions.
  ///
  /// In fr, this message translates to:
  /// **'Aucune addiction publique.'**
  String get playerNoAddictions;

  /// No description provided for @profilePrivateToggle.
  ///
  /// In fr, this message translates to:
  /// **'Profil privé'**
  String get profilePrivateToggle;

  /// No description provided for @profilePrivateOn.
  ///
  /// In fr, this message translates to:
  /// **'Le groupe voit seulement ton pseudo, ton niveau et ton XP.'**
  String get profilePrivateOn;

  /// No description provided for @profilePrivateOff.
  ///
  /// In fr, this message translates to:
  /// **'Le groupe voit tes compteurs, tes jours de sport et les rechutes que tu partages.'**
  String get profilePrivateOff;

  /// No description provided for @onboardingPrefsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Derniers réglages'**
  String get onboardingPrefsTitle;

  /// No description provided for @onboardingPrefsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Tout se modifie plus tard dans ton profil.'**
  String get onboardingPrefsSubtitle;

  /// No description provided for @updateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Une nouvelle version est disponible'**
  String get updateTitle;

  /// No description provided for @updateInstall.
  ///
  /// In fr, this message translates to:
  /// **'Installer'**
  String get updateInstall;

  /// No description provided for @updateLater.
  ///
  /// In fr, this message translates to:
  /// **'Plus tard'**
  String get updateLater;

  /// No description provided for @updateDownloadHint.
  ///
  /// In fr, this message translates to:
  /// **'Téléchargement lancé. Ouvre le fichier depuis la notification pour installer, tes données sont conservées.'**
  String get updateDownloadHint;

  /// No description provided for @updateOpenFailed.
  ///
  /// In fr, this message translates to:
  /// **'Impossible d’ouvrir le lien de mise à jour.'**
  String get updateOpenFailed;

  /// No description provided for @healthTitle.
  ///
  /// In fr, this message translates to:
  /// **'Health Connect'**
  String get healthTitle;

  /// No description provided for @healthBody.
  ///
  /// In fr, this message translates to:
  /// **'Remplit tes pas, ton sommeil et ton sport.'**
  String get healthBody;

  /// No description provided for @healthConnect.
  ///
  /// In fr, this message translates to:
  /// **'Connecter'**
  String get healthConnect;

  /// No description provided for @healthInstall.
  ///
  /// In fr, this message translates to:
  /// **'Installer'**
  String get healthInstall;

  /// No description provided for @healthDenied.
  ///
  /// In fr, this message translates to:
  /// **'Accès refusé. Tu peux toujours noter à la main.'**
  String get healthDenied;

  /// No description provided for @healthConnected.
  ///
  /// In fr, this message translates to:
  /// **'Connecté'**
  String get healthConnected;

  /// No description provided for @notifyRemindersToggle.
  ///
  /// In fr, this message translates to:
  /// **'Notifications'**
  String get notifyRemindersToggle;

  /// No description provided for @notifyRemindersHint.
  ///
  /// In fr, this message translates to:
  /// **'Engagement à {pledge} h, habitudes à {quests} h.'**
  String notifyRemindersHint(int pledge, int quests);

  /// No description provided for @timelineBodyTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui change dans ton corps'**
  String get timelineBodyTitle;

  /// No description provided for @timelineProgressTitle.
  ///
  /// In fr, this message translates to:
  /// **'Les étapes'**
  String get timelineProgressTitle;

  /// No description provided for @timelineSource.
  ///
  /// In fr, this message translates to:
  /// **'Source : {source}'**
  String timelineSource(String source);

  /// No description provided for @timelineInMinutes.
  ///
  /// In fr, this message translates to:
  /// **'dans {count} min'**
  String timelineInMinutes(int count);

  /// No description provided for @timelineInHours.
  ///
  /// In fr, this message translates to:
  /// **'dans {count} h'**
  String timelineInHours(int count);

  /// No description provided for @timelineInDays.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{dans 1 jour} other{dans {count} jours}}'**
  String timelineInDays(int count);

  /// No description provided for @timelineAfterMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{count} min'**
  String timelineAfterMinutes(int count);

  /// No description provided for @timelineAfterHours.
  ///
  /// In fr, this message translates to:
  /// **'{count} h'**
  String timelineAfterHours(int count);

  /// No description provided for @timelineAfterDays.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 jour} other{{count} jours}}'**
  String timelineAfterDays(int count);

  /// No description provided for @timelineAfterWeeks.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 semaine} other{{count} semaines}}'**
  String timelineAfterWeeks(int count);

  /// No description provided for @timelineAfterMonths.
  ///
  /// In fr, this message translates to:
  /// **'{count} mois'**
  String timelineAfterMonths(int count);

  /// No description provided for @timelineAfterYears.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 an} other{{count} ans}}'**
  String timelineAfterYears(int count);

  /// No description provided for @alcoholSafetyNote.
  ///
  /// In fr, this message translates to:
  /// **'Si tu bois beaucoup tous les jours, ne t’arrête pas d’un coup sans en parler à un médecin : le sevrage d’alcool peut être dangereux.'**
  String get alcoholSafetyNote;

  /// No description provided for @brandDevelopedBy.
  ///
  /// In fr, this message translates to:
  /// **'Développé par NeatLovin'**
  String get brandDevelopedBy;

  /// No description provided for @donateBody.
  ///
  /// In fr, this message translates to:
  /// **'Detox est gratuite et sans pub. Si elle t’aide, tu peux soutenir son développement par TWINT, du montant que tu veux.'**
  String get donateBody;

  /// No description provided for @donateSteps.
  ///
  /// In fr, this message translates to:
  /// **'Dans TWINT : Envoyer, puis colle ce numéro.'**
  String get donateSteps;

  /// No description provided for @donateCopy.
  ///
  /// In fr, this message translates to:
  /// **'Copier le numéro'**
  String get donateCopy;

  /// No description provided for @donateCopied.
  ///
  /// In fr, this message translates to:
  /// **'Numéro copié'**
  String get donateCopied;

  /// No description provided for @leaderboardWeekTab.
  ///
  /// In fr, this message translates to:
  /// **'Semaine'**
  String get leaderboardWeekTab;

  /// No description provided for @leaderboardAllTimeTab.
  ///
  /// In fr, this message translates to:
  /// **'Depuis le début'**
  String get leaderboardAllTimeTab;

  /// No description provided for @feedWeekWinner.
  ///
  /// In fr, this message translates to:
  /// **'termine la semaine en tête avec {xp} XP'**
  String feedWeekWinner(int xp);

  /// No description provided for @feedWeekWinnerTie.
  ///
  /// In fr, this message translates to:
  /// **'termine la semaine en tête, ex æquo, avec {xp} XP'**
  String feedWeekWinnerTie(int xp);

  /// No description provided for @errorOwnEvent.
  ///
  /// In fr, this message translates to:
  /// **'Tu ne peux pas réagir à ton propre événement.'**
  String get errorOwnEvent;

  /// No description provided for @errorInvalidReaction.
  ///
  /// In fr, this message translates to:
  /// **'Cette réaction n’est pas possible ici.'**
  String get errorInvalidReaction;

  /// No description provided for @errorEventNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cet événement n’est plus visible.'**
  String get errorEventNotFound;

  /// No description provided for @commonClose.
  ///
  /// In fr, this message translates to:
  /// **'Fermer'**
  String get commonClose;

  /// No description provided for @commonLess.
  ///
  /// In fr, this message translates to:
  /// **'Moins'**
  String get commonLess;

  /// No description provided for @commonMore.
  ///
  /// In fr, this message translates to:
  /// **'Plus'**
  String get commonMore;

  /// No description provided for @navToday.
  ///
  /// In fr, this message translates to:
  /// **'Aujourd’hui'**
  String get navToday;

  /// No description provided for @navTracking.
  ///
  /// In fr, this message translates to:
  /// **'Suivi'**
  String get navTracking;

  /// No description provided for @navGroup.
  ///
  /// In fr, this message translates to:
  /// **'Groupe'**
  String get navGroup;

  /// No description provided for @errorRelapseBeforeQuit.
  ///
  /// In fr, this message translates to:
  /// **'Cette date est avant le jour où tu as arrêté.'**
  String get errorRelapseBeforeQuit;

  /// No description provided for @errorRelapseNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cette rechute n’existe plus.'**
  String get errorRelapseNotFound;

  /// No description provided for @errorHistoryNotShared.
  ///
  /// In fr, this message translates to:
  /// **'Cet historique n’est pas partagé.'**
  String get errorHistoryNotShared;

  /// No description provided for @streakDays.
  ///
  /// In fr, this message translates to:
  /// **'{days, plural, =1{1 jour} other{{days} jours}} {hours} h'**
  String streakDays(int days, int hours);

  /// No description provided for @streakHours.
  ///
  /// In fr, this message translates to:
  /// **'{hours} h {minutes} min'**
  String streakHours(int hours, int minutes);

  /// No description provided for @streakMinutes.
  ///
  /// In fr, this message translates to:
  /// **'{minutes} min'**
  String streakMinutes(int minutes);

  /// No description provided for @durationHours.
  ///
  /// In fr, this message translates to:
  /// **'{count} h'**
  String durationHours(int count);

  /// No description provided for @weekdayLetter.
  ///
  /// In fr, this message translates to:
  /// **'{day, select, 0{L} 1{M} 2{M} 3{J} 4{V} 5{S} other{D}}'**
  String weekdayLetter(String day);

  /// No description provided for @weekdayName.
  ///
  /// In fr, this message translates to:
  /// **'{day, select, 0{lundi} 1{mardi} 2{mercredi} 3{jeudi} 4{vendredi} 5{samedi} other{dimanche}}'**
  String weekdayName(String day);

  /// No description provided for @homeOpenProfile.
  ///
  /// In fr, this message translates to:
  /// **'Ouvrir ton profil'**
  String get homeOpenProfile;

  /// No description provided for @homeWithoutSince.
  ///
  /// In fr, this message translates to:
  /// **'Sans {label} depuis'**
  String homeWithoutSince(String label);

  /// No description provided for @homeWithout.
  ///
  /// In fr, this message translates to:
  /// **'Sans {label}'**
  String homeWithout(String label);

  /// No description provided for @homeFirstStreak.
  ///
  /// In fr, this message translates to:
  /// **'C’est ta première série.'**
  String get homeFirstStreak;

  /// No description provided for @homeNewRecord.
  ///
  /// In fr, this message translates to:
  /// **'C’est ton record.'**
  String get homeNewRecord;

  /// No description provided for @homeRecord.
  ///
  /// In fr, this message translates to:
  /// **'Ton record est de {record}.'**
  String homeRecord(String record);

  /// No description provided for @homeWeekTitle.
  ///
  /// In fr, this message translates to:
  /// **'7 derniers jours'**
  String get homeWeekTitle;

  /// No description provided for @legendRelapse.
  ///
  /// In fr, this message translates to:
  /// **'Rechute'**
  String get legendRelapse;

  /// No description provided for @legendSport.
  ///
  /// In fr, this message translates to:
  /// **'Sport fait'**
  String get legendSport;

  /// No description provided for @legendGoal.
  ///
  /// In fr, this message translates to:
  /// **'Objectif atteint'**
  String get legendGoal;

  /// No description provided for @gridDone.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun jour sur 7} =1{1 jour sur 7} other{{count} jours sur 7}}'**
  String gridDone(int count);

  /// No description provided for @gridRelapses.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun jour de rechute} =1{1 jour de rechute} other{{count} jours de rechute}}'**
  String gridRelapses(int count);

  /// No description provided for @noteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Noter'**
  String get noteTitle;

  /// No description provided for @noteSport.
  ///
  /// In fr, this message translates to:
  /// **'Sport'**
  String get noteSport;

  /// No description provided for @noteSportHint.
  ///
  /// In fr, this message translates to:
  /// **'C’est fait pour aujourd’hui'**
  String get noteSportHint;

  /// No description provided for @noteSportAlready.
  ///
  /// In fr, this message translates to:
  /// **'Déjà noté aujourd’hui'**
  String get noteSportAlready;

  /// No description provided for @noteSportSaved.
  ///
  /// In fr, this message translates to:
  /// **'Sport noté pour aujourd’hui'**
  String get noteSportSaved;

  /// No description provided for @noteRelapse.
  ///
  /// In fr, this message translates to:
  /// **'Rechute'**
  String get noteRelapse;

  /// No description provided for @noteRelapseHint.
  ///
  /// In fr, this message translates to:
  /// **'Le compteur repart de zéro'**
  String get noteRelapseHint;

  /// No description provided for @noteCraving.
  ///
  /// In fr, this message translates to:
  /// **'Envie'**
  String get noteCraving;

  /// No description provided for @noteCravingHint.
  ///
  /// In fr, this message translates to:
  /// **'J’ai eu envie et j’ai tenu'**
  String get noteCravingHint;

  /// No description provided for @notePastDay.
  ///
  /// In fr, this message translates to:
  /// **'Noter un jour passé'**
  String get notePastDay;

  /// No description provided for @relapseIntro.
  ///
  /// In fr, this message translates to:
  /// **'Ton compteur repart de zéro. Ton XP et ton historique ne bougent pas.'**
  String get relapseIntro;

  /// No description provided for @relapseIntroPast.
  ///
  /// In fr, this message translates to:
  /// **'Tes séries sont recalculées à partir de cette date. Ton XP ne bouge pas.'**
  String get relapseIntroPast;

  /// No description provided for @relapseEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Rechute ({label})'**
  String relapseEditTitle(String label);

  /// No description provided for @relapseNow.
  ///
  /// In fr, this message translates to:
  /// **'Maintenant'**
  String get relapseNow;

  /// No description provided for @relapseEarlier.
  ///
  /// In fr, this message translates to:
  /// **'Plus tôt'**
  String get relapseEarlier;

  /// No description provided for @relapseShare.
  ///
  /// In fr, this message translates to:
  /// **'Partager avec le groupe'**
  String get relapseShare;

  /// No description provided for @relapseShareHint.
  ///
  /// In fr, this message translates to:
  /// **'Ta note reste privée.'**
  String get relapseShareHint;

  /// No description provided for @relapseSave.
  ///
  /// In fr, this message translates to:
  /// **'Enregistrer la rechute'**
  String get relapseSave;

  /// No description provided for @relapseSaved.
  ///
  /// In fr, this message translates to:
  /// **'C’est noté. Tu repars d’ici.'**
  String get relapseSaved;

  /// No description provided for @relapseUpdated.
  ///
  /// In fr, this message translates to:
  /// **'Rechute modifiée'**
  String get relapseUpdated;

  /// No description provided for @relapseDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Rechute supprimée'**
  String get relapseDeleted;

  /// No description provided for @relapseDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette rechute'**
  String get relapseDelete;

  /// No description provided for @relapseDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer cette rechute ?'**
  String get relapseDeleteTitle;

  /// No description provided for @relapseDeleteBody.
  ///
  /// In fr, this message translates to:
  /// **'Ton compteur et ton record seront recalculés sans elle.'**
  String get relapseDeleteBody;

  /// No description provided for @cravingReasons.
  ///
  /// In fr, this message translates to:
  /// **'Pourquoi tu arrêtes'**
  String get cravingReasons;

  /// No description provided for @cravingStrength.
  ///
  /// In fr, this message translates to:
  /// **'Force de l’envie'**
  String get cravingStrength;

  /// No description provided for @cravingLight.
  ///
  /// In fr, this message translates to:
  /// **'Légère'**
  String get cravingLight;

  /// No description provided for @cravingMedium.
  ///
  /// In fr, this message translates to:
  /// **'Moyenne'**
  String get cravingMedium;

  /// No description provided for @cravingStrong.
  ///
  /// In fr, this message translates to:
  /// **'Forte'**
  String get cravingStrong;

  /// No description provided for @cravingContext.
  ///
  /// In fr, this message translates to:
  /// **'Le contexte, si tu veux'**
  String get cravingContext;

  /// No description provided for @cravingSave.
  ///
  /// In fr, this message translates to:
  /// **'J’ai tenu'**
  String get cravingSave;

  /// No description provided for @habitTargetToday.
  ///
  /// In fr, this message translates to:
  /// **'Objectif du jour : {target}'**
  String habitTargetToday(String target);

  /// No description provided for @habitReached.
  ///
  /// In fr, this message translates to:
  /// **'Objectif atteint'**
  String get habitReached;

  /// No description provided for @habitNewTitle.
  ///
  /// In fr, this message translates to:
  /// **'Nouvelle habitude'**
  String get habitNewTitle;

  /// No description provided for @habitEditTitle.
  ///
  /// In fr, this message translates to:
  /// **'Modifier l’habitude'**
  String get habitEditTitle;

  /// No description provided for @habitNameField.
  ///
  /// In fr, this message translates to:
  /// **'Nom'**
  String get habitNameField;

  /// No description provided for @habitTargetField.
  ///
  /// In fr, this message translates to:
  /// **'Objectif par jour'**
  String get habitTargetField;

  /// No description provided for @habitUnitField.
  ///
  /// In fr, this message translates to:
  /// **'Unité'**
  String get habitUnitField;

  /// No description provided for @habitArchive.
  ///
  /// In fr, this message translates to:
  /// **'Archiver cette habitude'**
  String get habitArchive;

  /// No description provided for @habitYesNo.
  ///
  /// In fr, this message translates to:
  /// **'Fait ou pas fait'**
  String get habitYesNo;

  /// No description provided for @habitYesNoHint.
  ///
  /// In fr, this message translates to:
  /// **'Tu notes simplement si c’est fait ou pas.'**
  String get habitYesNoHint;

  /// No description provided for @habitsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Tu ne suis aucune habitude pour l’instant.'**
  String get habitsEmpty;

  /// No description provided for @habitsAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une habitude'**
  String get habitsAdd;

  /// No description provided for @habitsLimit.
  ///
  /// In fr, this message translates to:
  /// **'{max} habitudes maximum.'**
  String habitsLimit(int max);

  /// No description provided for @habitsHint.
  ///
  /// In fr, this message translates to:
  /// **'Elles apparaissent sur l’écran Aujourd’hui. Le sport est aussi suivi dans le calendrier.'**
  String get habitsHint;

  /// No description provided for @trackingPreviousMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois précédent'**
  String get trackingPreviousMonth;

  /// No description provided for @trackingNextMonth.
  ///
  /// In fr, this message translates to:
  /// **'Mois suivant'**
  String get trackingNextMonth;

  /// No description provided for @trackingSport.
  ///
  /// In fr, this message translates to:
  /// **'Sport'**
  String get trackingSport;

  /// No description provided for @trackingSportDone.
  ///
  /// In fr, this message translates to:
  /// **'Sport fait'**
  String get trackingSportDone;

  /// No description provided for @trackingRelapseCount.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 rechute} other{{count} rechutes}}'**
  String trackingRelapseCount(int count);

  /// No description provided for @trackingCleanDays.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun jour sans rechute} =1{1 jour sans rechute} other{{count} jours sans rechute}}'**
  String trackingCleanDays(int count);

  /// No description provided for @trackingSportDays.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun avec sport} =1{1 avec sport} other{{count} avec sport}}'**
  String trackingSportDays(int count);

  /// No description provided for @trackingSportOnly.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{aucun jour de sport} =1{1 jour de sport} other{{count} jours de sport}}'**
  String trackingSportOnly(int count);

  /// No description provided for @dayRelapse.
  ///
  /// In fr, this message translates to:
  /// **'Rechute ({label}) à {time}'**
  String dayRelapse(String label, String time);

  /// No description provided for @dayCraving.
  ///
  /// In fr, this message translates to:
  /// **'Envie tenue ({label}) à {time}'**
  String dayCraving(String label, String time);

  /// No description provided for @dayEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Rien de noté ce jour-là.'**
  String get dayEmpty;

  /// No description provided for @dayAddRelapse.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une rechute'**
  String get dayAddRelapse;

  /// No description provided for @dayNoXp.
  ///
  /// In fr, this message translates to:
  /// **'Corriger un jour passé met à jour tes stats. Ça ne donne pas d’XP.'**
  String get dayNoXp;

  /// No description provided for @trendMomentsQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Quand est-ce que je craque ?'**
  String get trendMomentsQuestion;

  /// No description provided for @trendMomentsQuestionOther.
  ///
  /// In fr, this message translates to:
  /// **'Quels moments sont difficiles ?'**
  String get trendMomentsQuestionOther;

  /// No description provided for @trendMomentsNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune rechute ces 12 dernières semaines.'**
  String get trendMomentsNone;

  /// No description provided for @trendMomentsFew.
  ///
  /// In fr, this message translates to:
  /// **'Trop peu de rechutes pour voir une tendance.'**
  String get trendMomentsFew;

  /// No description provided for @trendMomentsBoth.
  ///
  /// In fr, this message translates to:
  /// **'Surtout le {day}, et {slot}.'**
  String trendMomentsBoth(String day, String slot);

  /// No description provided for @trendMomentsDay.
  ///
  /// In fr, this message translates to:
  /// **'Surtout le {day}.'**
  String trendMomentsDay(String day);

  /// No description provided for @trendMomentsSlot.
  ///
  /// In fr, this message translates to:
  /// **'Surtout {slot}.'**
  String trendMomentsSlot(String slot);

  /// No description provided for @trendMomentsSpread.
  ///
  /// In fr, this message translates to:
  /// **'Aucun moment ne ressort vraiment.'**
  String get trendMomentsSpread;

  /// No description provided for @trendSlot.
  ///
  /// In fr, this message translates to:
  /// **'{slot, select, 0{la nuit, avant 6 h} 1{le matin} 2{l’après-midi} other{après 18 h}}'**
  String trendSlot(String slot);

  /// No description provided for @trendHour.
  ///
  /// In fr, this message translates to:
  /// **'{hour} h'**
  String trendHour(int hour);

  /// No description provided for @trendMomentsLegend.
  ///
  /// In fr, this message translates to:
  /// **'Rechutes par jour et par heure, sur {weeks} semaines.'**
  String trendMomentsLegend(int weeks);

  /// No description provided for @trendMomentsNeeds.
  ///
  /// In fr, this message translates to:
  /// **'Une tendance s’affiche à partir de {count} rechutes sur 12 semaines.'**
  String trendMomentsNeeds(int count);

  /// No description provided for @trendSportQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Est-ce que le sport m’aide ?'**
  String get trendSportQuestion;

  /// No description provided for @trendSportQuestionOther.
  ///
  /// In fr, this message translates to:
  /// **'Est-ce que le sport l’aide ?'**
  String get trendSportQuestionOther;

  /// No description provided for @trendSportFewer.
  ///
  /// In fr, this message translates to:
  /// **'Tu craques moins les jours de sport.'**
  String get trendSportFewer;

  /// No description provided for @trendSportFewerOther.
  ///
  /// In fr, this message translates to:
  /// **'Moins de rechutes les jours de sport.'**
  String get trendSportFewerOther;

  /// No description provided for @trendSportMore.
  ///
  /// In fr, this message translates to:
  /// **'Tu craques plus les jours de sport.'**
  String get trendSportMore;

  /// No description provided for @trendSportMoreOther.
  ///
  /// In fr, this message translates to:
  /// **'Plus de rechutes les jours de sport.'**
  String get trendSportMoreOther;

  /// No description provided for @trendSportSame.
  ///
  /// In fr, this message translates to:
  /// **'Pas de vraie différence pour l’instant.'**
  String get trendSportSame;

  /// No description provided for @trendSportFew.
  ///
  /// In fr, this message translates to:
  /// **'Pas encore assez de jours pour le dire.'**
  String get trendSportFew;

  /// No description provided for @trendWithSport.
  ///
  /// In fr, this message translates to:
  /// **'Avec sport'**
  String get trendWithSport;

  /// No description provided for @trendWithoutSport.
  ///
  /// In fr, this message translates to:
  /// **'Sans sport'**
  String get trendWithoutSport;

  /// No description provided for @trendRatio.
  ///
  /// In fr, this message translates to:
  /// **'{relapses} sur {days} jours'**
  String trendRatio(int relapses, int days);

  /// No description provided for @trendSportChance.
  ///
  /// In fr, this message translates to:
  /// **'Jours de rechute sur les {days} derniers jours. Avec si peu de jours, ça peut être le hasard.'**
  String trendSportChance(int days);

  /// No description provided for @trendSportLegend.
  ///
  /// In fr, this message translates to:
  /// **'Jours de rechute sur les {days} derniers jours.'**
  String trendSportLegend(int days);

  /// No description provided for @trendEvolutionQuestion.
  ///
  /// In fr, this message translates to:
  /// **'Est-ce que ça va mieux ?'**
  String get trendEvolutionQuestion;

  /// No description provided for @trendEvolutionQuestionOther.
  ///
  /// In fr, this message translates to:
  /// **'Et par rapport au mois dernier ?'**
  String get trendEvolutionQuestionOther;

  /// No description provided for @trendEvolutionEarly.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =0{Aucune rechute ces 30 derniers jours.} =1{1 rechute ces 30 derniers jours.} other{{count} rechutes ces 30 derniers jours.}}'**
  String trendEvolutionEarly(int count);

  /// No description provided for @trendEvolutionFewer.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 rechute de moins que le mois d’avant.} other{{count} rechutes de moins que le mois d’avant.}}'**
  String trendEvolutionFewer(int count);

  /// No description provided for @trendEvolutionMore.
  ///
  /// In fr, this message translates to:
  /// **'{count, plural, =1{1 rechute de plus que le mois d’avant.} other{{count} rechutes de plus que le mois d’avant.}}'**
  String trendEvolutionMore(int count);

  /// No description provided for @trendEvolutionSame.
  ///
  /// In fr, this message translates to:
  /// **'Autant de rechutes que le mois d’avant.'**
  String get trendEvolutionSame;

  /// No description provided for @trendEvolutionNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune rechute depuis deux mois.'**
  String get trendEvolutionNone;

  /// No description provided for @trendEvolutionLegend.
  ///
  /// In fr, this message translates to:
  /// **'Rechutes par semaine.'**
  String get trendEvolutionLegend;

  /// No description provided for @leaderboardWeekPeriod.
  ///
  /// In fr, this message translates to:
  /// **'Jusqu’à dimanche soir'**
  String get leaderboardWeekPeriod;

  /// No description provided for @leaderboardAllTimePeriod.
  ///
  /// In fr, this message translates to:
  /// **'Joueur'**
  String get leaderboardAllTimePeriod;

  /// No description provided for @leaderboardSportColumn.
  ///
  /// In fr, this message translates to:
  /// **'Sport'**
  String get leaderboardSportColumn;

  /// No description provided for @leaderboardLevelColumn.
  ///
  /// In fr, this message translates to:
  /// **'Niveau'**
  String get leaderboardLevelColumn;

  /// No description provided for @leaderboardXpColumn.
  ///
  /// In fr, this message translates to:
  /// **'XP'**
  String get leaderboardXpColumn;

  /// No description provided for @rankSemantics.
  ///
  /// In fr, this message translates to:
  /// **'{rank}, {name}'**
  String rankSemantics(int rank, String name);

  /// No description provided for @feedSportDone.
  ///
  /// In fr, this message translates to:
  /// **'a fait son sport'**
  String get feedSportDone;

  /// No description provided for @reactionBravo.
  ///
  /// In fr, this message translates to:
  /// **'Bravo'**
  String get reactionBravo;

  /// No description provided for @reactionSupport.
  ///
  /// In fr, this message translates to:
  /// **'Soutien'**
  String get reactionSupport;

  /// No description provided for @playerRecord.
  ///
  /// In fr, this message translates to:
  /// **'Record'**
  String get playerRecord;

  /// No description provided for @playerXpTotal.
  ///
  /// In fr, this message translates to:
  /// **'XP au total'**
  String get playerXpTotal;

  /// No description provided for @playerHistoryNotShared.
  ///
  /// In fr, this message translates to:
  /// **'{username} n’a pas encore choisi de montrer son historique.'**
  String playerHistoryNotShared(String username);

  /// No description provided for @playerShared.
  ///
  /// In fr, this message translates to:
  /// **'Tu vois ce que {username} partage avec le groupe. Ses notes et ses addictions privées restent cachées.'**
  String playerShared(String username);

  /// No description provided for @playerSharedMine.
  ///
  /// In fr, this message translates to:
  /// **'C’est ce que le groupe voit de toi. Tes notes, tes addictions privées et tes rechutes non partagées restent cachées.'**
  String get playerSharedMine;

  /// No description provided for @profileNone.
  ///
  /// In fr, this message translates to:
  /// **'Aucune'**
  String get profileNone;

  /// No description provided for @profileLevel.
  ///
  /// In fr, this message translates to:
  /// **'Niveau {level}, encore {left} XP avant le {next}'**
  String profileLevel(int level, int left, int next);

  /// No description provided for @profileTrackingSection.
  ///
  /// In fr, this message translates to:
  /// **'Ton suivi'**
  String get profileTrackingSection;

  /// No description provided for @profileSettingsSection.
  ///
  /// In fr, this message translates to:
  /// **'Réglages'**
  String get profileSettingsSection;

  /// No description provided for @profileAddictions.
  ///
  /// In fr, this message translates to:
  /// **'Addictions'**
  String get profileAddictions;

  /// No description provided for @profileHabits.
  ///
  /// In fr, this message translates to:
  /// **'Habitudes'**
  String get profileHabits;

  /// No description provided for @profileReasons.
  ///
  /// In fr, this message translates to:
  /// **'Mes raisons'**
  String get profileReasons;

  /// No description provided for @profileArchived.
  ///
  /// In fr, this message translates to:
  /// **'Archivées'**
  String get profileArchived;

  /// No description provided for @profileArchivedOn.
  ///
  /// In fr, this message translates to:
  /// **'Depuis le {date}'**
  String profileArchivedOn(String date);

  /// No description provided for @badgesCount.
  ///
  /// In fr, this message translates to:
  /// **'{unlocked} sur {total}'**
  String badgesCount(int unlocked, int total);

  /// No description provided for @badgesUnlocked.
  ///
  /// In fr, this message translates to:
  /// **'Obtenus'**
  String get badgesUnlocked;

  /// No description provided for @badgesLeft.
  ///
  /// In fr, this message translates to:
  /// **'À obtenir'**
  String get badgesLeft;

  /// No description provided for @levelReached.
  ///
  /// In fr, this message translates to:
  /// **'Tu passes au niveau {level}'**
  String levelReached(int level);

  /// No description provided for @reasonsEmpty.
  ///
  /// In fr, this message translates to:
  /// **'Note pourquoi tu arrêtes.'**
  String get reasonsEmpty;

  /// No description provided for @reasonsAdd.
  ///
  /// In fr, this message translates to:
  /// **'Ajouter une raison'**
  String get reasonsAdd;

  /// No description provided for @reasonsEdit.
  ///
  /// In fr, this message translates to:
  /// **'Modifier la raison'**
  String get reasonsEdit;

  /// No description provided for @reasonsExample.
  ///
  /// In fr, this message translates to:
  /// **'Avoir du souffle au foot'**
  String get reasonsExample;

  /// No description provided for @reasonsHint.
  ///
  /// In fr, this message translates to:
  /// **'Elles s’affichent quand tu notes une envie. Toi seul les vois.'**
  String get reasonsHint;

  /// No description provided for @appearanceTitle.
  ///
  /// In fr, this message translates to:
  /// **'Apparence'**
  String get appearanceTitle;

  /// No description provided for @appearanceMode.
  ///
  /// In fr, this message translates to:
  /// **'{mode, select, light{Clair} dark{Sombre} other{Automatique}}'**
  String appearanceMode(String mode);

  /// No description provided for @appearanceHint.
  ///
  /// In fr, this message translates to:
  /// **'Automatique suit le réglage de ton téléphone.'**
  String get appearanceHint;

  /// No description provided for @donateTitle.
  ///
  /// In fr, this message translates to:
  /// **'Soutenir l’app'**
  String get donateTitle;

  /// No description provided for @accountTitle.
  ///
  /// In fr, this message translates to:
  /// **'Compte'**
  String get accountTitle;

  /// No description provided for @accountEmail.
  ///
  /// In fr, this message translates to:
  /// **'Email'**
  String get accountEmail;

  /// No description provided for @accountSignOut.
  ///
  /// In fr, this message translates to:
  /// **'Se déconnecter'**
  String get accountSignOut;

  /// No description provided for @accountDelete.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer mon compte'**
  String get accountDelete;

  /// No description provided for @accountDeleteHint.
  ///
  /// In fr, this message translates to:
  /// **'Efface ton profil et toutes tes données.'**
  String get accountDeleteHint;

  /// No description provided for @accountDeleteTitle.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer ton compte ?'**
  String get accountDeleteTitle;

  /// No description provided for @accountDeleteBody.
  ///
  /// In fr, this message translates to:
  /// **'Ton profil, ton XP, tes badges, tes addictions, tes rechutes et tes habitudes seront effacés. Impossible de revenir en arrière.'**
  String get accountDeleteBody;

  /// No description provided for @accountDeleteConfirmLabel.
  ///
  /// In fr, this message translates to:
  /// **'Tape {word} pour confirmer'**
  String accountDeleteConfirmLabel(String word);

  /// No description provided for @accountDeleteConfirmButton.
  ///
  /// In fr, this message translates to:
  /// **'Supprimer'**
  String get accountDeleteConfirmButton;

  /// No description provided for @accountDeleted.
  ///
  /// In fr, this message translates to:
  /// **'Ton compte a été supprimé. Prends soin de toi.'**
  String get accountDeleted;

  /// No description provided for @accountVersion.
  ///
  /// In fr, this message translates to:
  /// **'{app}, build {build}'**
  String accountVersion(String app, int build);

  /// No description provided for @addictionNotFound.
  ///
  /// In fr, this message translates to:
  /// **'Cette addiction n’existe plus.'**
  String get addictionNotFound;

  /// No description provided for @addictionSaved.
  ///
  /// In fr, this message translates to:
  /// **'Économisé'**
  String get addictionSaved;

  /// No description provided for @addictionAvoided.
  ///
  /// In fr, this message translates to:
  /// **'Évité'**
  String get addictionAvoided;

  /// No description provided for @addictionNextMilestone.
  ///
  /// In fr, this message translates to:
  /// **'{days, plural, =1{Prochain palier : 1 jour} other{Prochain palier : {days} jours}}'**
  String addictionNextMilestone(int days);

  /// No description provided for @addictionMilestoneXp.
  ///
  /// In fr, this message translates to:
  /// **'{xp} XP de bonus'**
  String addictionMilestoneXp(int xp);

  /// No description provided for @addictionSince.
  ///
  /// In fr, this message translates to:
  /// **'Arrêt depuis le'**
  String get addictionSince;

  /// No description provided for @addictionVisibility.
  ///
  /// In fr, this message translates to:
  /// **'Visibilité'**
  String get addictionVisibility;

  /// No description provided for @addictionPrivate.
  ///
  /// In fr, this message translates to:
  /// **'Privée'**
  String get addictionPrivate;

  /// No description provided for @addictionPublic.
  ///
  /// In fr, this message translates to:
  /// **'Visible par le groupe'**
  String get addictionPublic;

  /// No description provided for @archiveAction.
  ///
  /// In fr, this message translates to:
  /// **'Archiver cette addiction'**
  String get archiveAction;

  /// No description provided for @archiveTitle.
  ///
  /// In fr, this message translates to:
  /// **'Archiver « {label} » ?'**
  String archiveTitle(String label);

  /// No description provided for @archiveBody.
  ///
  /// In fr, this message translates to:
  /// **'Le suivi s’arrête. Ton XP, ton niveau et ton historique restent.'**
  String get archiveBody;

  /// No description provided for @archiveConfirm.
  ///
  /// In fr, this message translates to:
  /// **'Archiver'**
  String get archiveConfirm;

  /// No description provided for @noticeTitle.
  ///
  /// In fr, this message translates to:
  /// **'Montrer ton suivi au groupe ?'**
  String get noticeTitle;

  /// No description provided for @noticeBody.
  ///
  /// In fr, this message translates to:
  /// **'Chaque joueur a maintenant une page avec son calendrier et ses tendances. Rien n’est visible tant que tu n’as pas choisi.'**
  String get noticeBody;

  /// No description provided for @noticeVisibleTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ce que les autres verront'**
  String get noticeVisibleTitle;

  /// No description provided for @noticeVisibleSport.
  ///
  /// In fr, this message translates to:
  /// **'Tes jours de sport'**
  String get noticeVisibleSport;

  /// No description provided for @noticeVisibleRelapses.
  ///
  /// In fr, this message translates to:
  /// **'Les rechutes que tu as partagées'**
  String get noticeVisibleRelapses;

  /// No description provided for @noticeVisibleRelapsesHint.
  ///
  /// In fr, this message translates to:
  /// **'Y compris les anciennes.'**
  String get noticeVisibleRelapsesHint;

  /// No description provided for @noticeHiddenTitle.
  ///
  /// In fr, this message translates to:
  /// **'Ce qui reste caché'**
  String get noticeHiddenTitle;

  /// No description provided for @noticeHiddenNotes.
  ///
  /// In fr, this message translates to:
  /// **'Tes notes et tes envies'**
  String get noticeHiddenNotes;

  /// No description provided for @noticeHiddenAddictions.
  ///
  /// In fr, this message translates to:
  /// **'Tes addictions privées'**
  String get noticeHiddenAddictions;

  /// No description provided for @noticeHiddenRelapses.
  ///
  /// In fr, this message translates to:
  /// **'Tes rechutes non partagées'**
  String get noticeHiddenRelapses;

  /// No description provided for @noticeLater.
  ///
  /// In fr, this message translates to:
  /// **'Tu peux changer d’avis à tout moment dans ton profil.'**
  String get noticeLater;

  /// No description provided for @noticeKeepVisible.
  ///
  /// In fr, this message translates to:
  /// **'Montrer mon suivi'**
  String get noticeKeepVisible;

  /// No description provided for @noticeGoPrivate.
  ///
  /// In fr, this message translates to:
  /// **'Passer en profil privé'**
  String get noticeGoPrivate;

  /// No description provided for @onboardingProfileSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'C’est le nom que le groupe verra.'**
  String get onboardingProfileSubtitle;

  /// No description provided for @onboardingHabitsTitle.
  ///
  /// In fr, this message translates to:
  /// **'Quelles habitudes tu veux suivre ?'**
  String get onboardingHabitsTitle;

  /// No description provided for @onboardingHabitsSubtitle.
  ///
  /// In fr, this message translates to:
  /// **'Tu les notes chaque jour. Tu peux aussi n’en choisir aucune.'**
  String get onboardingHabitsSubtitle;

  /// No description provided for @onboardingCustomHabitHint.
  ///
  /// In fr, this message translates to:
  /// **'Prendre l’air 15 min'**
  String get onboardingCustomHabitHint;

  /// No description provided for @trackingSummary.
  ///
  /// In fr, this message translates to:
  /// **'{summary}.'**
  String trackingSummary(String summary);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['fr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'fr':
      return AppLocalizationsFr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
