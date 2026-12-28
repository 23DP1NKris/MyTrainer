import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_lv.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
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
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('lv'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In lv, this message translates to:
  /// **'MyTrainer'**
  String get appTitle;

  /// No description provided for @email.
  ///
  /// In lv, this message translates to:
  /// **'E-pasta adrese'**
  String get email;

  /// No description provided for @password.
  ///
  /// In lv, this message translates to:
  /// **'Parole'**
  String get password;

  /// No description provided for @passwordRepeat.
  ///
  /// In lv, this message translates to:
  /// **'Paroles atkārtojums'**
  String get passwordRepeat;

  /// No description provided for @username.
  ///
  /// In lv, this message translates to:
  /// **'Lietotājvārds'**
  String get username;

  /// No description provided for @signIn.
  ///
  /// In lv, this message translates to:
  /// **'Pieslēgties'**
  String get signIn;

  /// No description provided for @signUp.
  ///
  /// In lv, this message translates to:
  /// **'Reģistrēties'**
  String get signUp;

  /// No description provided for @createAccount.
  ///
  /// In lv, this message translates to:
  /// **'Izveidot kontu'**
  String get createAccount;

  /// No description provided for @noAccount.
  ///
  /// In lv, this message translates to:
  /// **'Nav konta? Reģistrējies'**
  String get noAccount;

  /// No description provided for @haveAccount.
  ///
  /// In lv, this message translates to:
  /// **'Jau ir konts? Pieslēdzies'**
  String get haveAccount;

  /// No description provided for @forgotPassword.
  ///
  /// In lv, this message translates to:
  /// **'Aizmirsi paroli?'**
  String get forgotPassword;

  /// No description provided for @resetPasswordTitle.
  ///
  /// In lv, this message translates to:
  /// **'Paroles atjaunošana'**
  String get resetPasswordTitle;

  /// No description provided for @resetPasswordIntro.
  ///
  /// In lv, this message translates to:
  /// **'Ievadi savu e-pasta adresi, un mēs nosūtīsim paroles atjaunošanas saiti.'**
  String get resetPasswordIntro;

  /// No description provided for @sendResetLink.
  ///
  /// In lv, this message translates to:
  /// **'Nosūtīt saiti'**
  String get sendResetLink;

  /// No description provided for @signUpCheckEmail.
  ///
  /// In lv, this message translates to:
  /// **'Konts izveidots. Apstiprini e-pasta adresi ar saiti, ko nosūtījām, un tad pieslēdzies.'**
  String get signUpCheckEmail;

  /// No description provided for @cancel.
  ///
  /// In lv, this message translates to:
  /// **'Atcelt'**
  String get cancel;

  /// No description provided for @save.
  ///
  /// In lv, this message translates to:
  /// **'Saglabāt'**
  String get save;

  /// No description provided for @retry.
  ///
  /// In lv, this message translates to:
  /// **'Mēģināt vēlreiz'**
  String get retry;

  /// No description provided for @close.
  ///
  /// In lv, this message translates to:
  /// **'Aizvērt'**
  String get close;

  /// No description provided for @delete.
  ///
  /// In lv, this message translates to:
  /// **'Dzēst'**
  String get delete;

  /// No description provided for @yes.
  ///
  /// In lv, this message translates to:
  /// **'Jā'**
  String get yes;

  /// No description provided for @no.
  ///
  /// In lv, this message translates to:
  /// **'Nē'**
  String get no;

  /// No description provided for @notSet.
  ///
  /// In lv, this message translates to:
  /// **'Nav norādīts'**
  String get notSet;

  /// No description provided for @profile.
  ///
  /// In lv, this message translates to:
  /// **'Profils'**
  String get profile;

  /// No description provided for @editProfile.
  ///
  /// In lv, this message translates to:
  /// **'Labot profilu'**
  String get editProfile;

  /// No description provided for @completeProfileTitle.
  ///
  /// In lv, this message translates to:
  /// **'Aizpildi profilu'**
  String get completeProfileTitle;

  /// No description provided for @completeProfileIntro.
  ///
  /// In lv, this message translates to:
  /// **'Lai aprēķinātu tavus uztura mērķus, mums vajag dažus datus par tevi. Tos varēsi mainīt jebkurā laikā.'**
  String get completeProfileIntro;

  /// No description provided for @personalData.
  ///
  /// In lv, this message translates to:
  /// **'Personas dati'**
  String get personalData;

  /// No description provided for @gender.
  ///
  /// In lv, this message translates to:
  /// **'Dzimums'**
  String get gender;

  /// No description provided for @genderMale.
  ///
  /// In lv, this message translates to:
  /// **'Vīrietis'**
  String get genderMale;

  /// No description provided for @genderFemale.
  ///
  /// In lv, this message translates to:
  /// **'Sieviete'**
  String get genderFemale;

  /// No description provided for @birthDate.
  ///
  /// In lv, this message translates to:
  /// **'Dzimšanas datums'**
  String get birthDate;

  /// No description provided for @ageYears.
  ///
  /// In lv, this message translates to:
  /// **'{years} g.'**
  String ageYears(int years);

  /// No description provided for @height.
  ///
  /// In lv, this message translates to:
  /// **'Augums'**
  String get height;

  /// No description provided for @weight.
  ///
  /// In lv, this message translates to:
  /// **'Ķermeņa svars'**
  String get weight;

  /// No description provided for @activityLevel.
  ///
  /// In lv, this message translates to:
  /// **'Fiziskās aktivitātes līmenis'**
  String get activityLevel;

  /// No description provided for @activityLow.
  ///
  /// In lv, this message translates to:
  /// **'Zems'**
  String get activityLow;

  /// No description provided for @activityModerate.
  ///
  /// In lv, this message translates to:
  /// **'Vidējs'**
  String get activityModerate;

  /// No description provided for @activityHigh.
  ///
  /// In lv, this message translates to:
  /// **'Augsts'**
  String get activityHigh;

  /// No description provided for @activityVeryHigh.
  ///
  /// In lv, this message translates to:
  /// **'Ļoti augsts'**
  String get activityVeryHigh;

  /// No description provided for @weightGoal.
  ///
  /// In lv, this message translates to:
  /// **'Svara mērķis'**
  String get weightGoal;

  /// No description provided for @goalLose.
  ///
  /// In lv, this message translates to:
  /// **'Samazināt svaru'**
  String get goalLose;

  /// No description provided for @goalMaintain.
  ///
  /// In lv, this message translates to:
  /// **'Uzturēt svaru'**
  String get goalMaintain;

  /// No description provided for @goalGain.
  ///
  /// In lv, this message translates to:
  /// **'Palielināt svaru'**
  String get goalGain;

  /// No description provided for @workoutsPerWeek.
  ///
  /// In lv, this message translates to:
  /// **'Plānoto treniņu skaits nedēļā'**
  String get workoutsPerWeek;

  /// No description provided for @leaderboardConsent.
  ///
  /// In lv, this message translates to:
  /// **'Piekrišana dalībai rezultātu tabulā'**
  String get leaderboardConsent;

  /// No description provided for @leaderboardConsentHint.
  ///
  /// In lv, this message translates to:
  /// **'Tavs lietotājvārds un disciplīnas indekss būs redzams citiem lietotājiem.'**
  String get leaderboardConsentHint;

  /// No description provided for @unitCm.
  ///
  /// In lv, this message translates to:
  /// **'cm'**
  String get unitCm;

  /// No description provided for @unitKg.
  ///
  /// In lv, this message translates to:
  /// **'kg'**
  String get unitKg;

  /// No description provided for @nutritionGoals.
  ///
  /// In lv, this message translates to:
  /// **'Uztura mērķi'**
  String get nutritionGoals;

  /// No description provided for @nutritionGoalsNone.
  ///
  /// In lv, this message translates to:
  /// **'Mērķi tiks aprēķināti pēc profila saglabāšanas.'**
  String get nutritionGoalsNone;

  /// No description provided for @kcalValue.
  ///
  /// In lv, this message translates to:
  /// **'{value} kcal'**
  String kcalValue(int value);

  /// No description provided for @gramsValue.
  ///
  /// In lv, this message translates to:
  /// **'{value} g'**
  String gramsValue(int value);

  /// No description provided for @mlValue.
  ///
  /// In lv, this message translates to:
  /// **'{value} ml'**
  String mlValue(int value);

  /// No description provided for @energy.
  ///
  /// In lv, this message translates to:
  /// **'Enerģētiskā vērtība'**
  String get energy;

  /// No description provided for @protein.
  ///
  /// In lv, this message translates to:
  /// **'Olbaltumvielas'**
  String get protein;

  /// No description provided for @carbs.
  ///
  /// In lv, this message translates to:
  /// **'Ogļhidrāti'**
  String get carbs;

  /// No description provided for @fat.
  ///
  /// In lv, this message translates to:
  /// **'Tauki'**
  String get fat;

  /// No description provided for @water.
  ///
  /// In lv, this message translates to:
  /// **'Ūdens'**
  String get water;

  /// No description provided for @settings.
  ///
  /// In lv, this message translates to:
  /// **'Iestatījumi'**
  String get settings;

  /// No description provided for @language.
  ///
  /// In lv, this message translates to:
  /// **'Valoda'**
  String get language;

  /// No description provided for @languageLatvian.
  ///
  /// In lv, this message translates to:
  /// **'Latviešu'**
  String get languageLatvian;

  /// No description provided for @languageEnglish.
  ///
  /// In lv, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @account.
  ///
  /// In lv, this message translates to:
  /// **'Konts'**
  String get account;

  /// No description provided for @changePassword.
  ///
  /// In lv, this message translates to:
  /// **'Mainīt paroli'**
  String get changePassword;

  /// No description provided for @currentPassword.
  ///
  /// In lv, this message translates to:
  /// **'Pašreizējā parole'**
  String get currentPassword;

  /// No description provided for @newPassword.
  ///
  /// In lv, this message translates to:
  /// **'Jaunā parole'**
  String get newPassword;

  /// No description provided for @signOut.
  ///
  /// In lv, this message translates to:
  /// **'Izrakstīties'**
  String get signOut;

  /// No description provided for @deleteAccount.
  ///
  /// In lv, this message translates to:
  /// **'Dzēst kontu'**
  String get deleteAccount;

  /// No description provided for @deleteAccountConfirm.
  ///
  /// In lv, this message translates to:
  /// **'Vai tiešām dzēst kontu un visus datus?'**
  String get deleteAccountConfirm;

  /// No description provided for @deleteAccountWarning.
  ///
  /// In lv, this message translates to:
  /// **'Šo darbību nevar atsaukt.'**
  String get deleteAccountWarning;

  /// No description provided for @roleModerator.
  ///
  /// In lv, this message translates to:
  /// **'Moderators'**
  String get roleModerator;

  /// No description provided for @roleAdmin.
  ///
  /// In lv, this message translates to:
  /// **'Administrators'**
  String get roleAdmin;

  /// No description provided for @profileSaved.
  ///
  /// In lv, this message translates to:
  /// **'Profils saglabāts.'**
  String get profileSaved;

  /// No description provided for @profileSavedGoalsUpdated.
  ///
  /// In lv, this message translates to:
  /// **'Profils saglabāts. Uztura mērķi pārrēķināti.'**
  String get profileSavedGoalsUpdated;

  /// No description provided for @passwordChanged.
  ///
  /// In lv, this message translates to:
  /// **'Parole nomainīta.'**
  String get passwordChanged;

  /// No description provided for @homeGreeting.
  ///
  /// In lv, this message translates to:
  /// **'Sveiki, {username}!'**
  String homeGreeting(String username);

  /// No description provided for @homeTodayGoals.
  ///
  /// In lv, this message translates to:
  /// **'Tavi dienas mērķi'**
  String get homeTodayGoals;

  /// No description provided for @dbDemo.
  ///
  /// In lv, this message translates to:
  /// **'Datubāzes demo'**
  String get dbDemo;

  /// No description provided for @errField.
  ///
  /// In lv, this message translates to:
  /// **'Lauks “{field}” aizpildīts nepareizi: {rule}.'**
  String errField(String field, String rule);

  /// No description provided for @ruleRequired.
  ///
  /// In lv, this message translates to:
  /// **'obligāts lauks'**
  String get ruleRequired;

  /// No description provided for @ruleEmail.
  ///
  /// In lv, this message translates to:
  /// **'jāatbilst formātam vārds@domēns.lv, bez atstarpēm, līdz 100 rakstzīmēm'**
  String get ruleEmail;

  /// No description provided for @rulePassword.
  ///
  /// In lv, this message translates to:
  /// **'8–64 rakstzīmes bez atstarpēm, vismaz viens lielais burts, viens mazais burts un viens cipars'**
  String get rulePassword;

  /// No description provided for @rulePasswordMatch.
  ///
  /// In lv, this message translates to:
  /// **'parolēm jāsakrīt'**
  String get rulePasswordMatch;

  /// No description provided for @ruleUsername.
  ///
  /// In lv, this message translates to:
  /// **'3–20 rakstzīmes; atļauti burti, cipari, punkts un pasvītra'**
  String get ruleUsername;

  /// No description provided for @ruleAge.
  ///
  /// In lv, this message translates to:
  /// **'lietotājam jābūt no 14 līdz 100 gadu vecumam'**
  String get ruleAge;

  /// No description provided for @ruleIntRange.
  ///
  /// In lv, this message translates to:
  /// **'vesels skaitlis no {min} līdz {max}'**
  String ruleIntRange(int min, int max);

  /// No description provided for @ruleWeight.
  ///
  /// In lv, this message translates to:
  /// **'skaitlis no 30,0 līdz 300,0 ar ne vairāk kā vienu zīmi aiz komata'**
  String get ruleWeight;

  /// No description provided for @ruleCurrentPassword.
  ///
  /// In lv, this message translates to:
  /// **'parole nav pareiza'**
  String get ruleCurrentPassword;

  /// No description provided for @errTaken.
  ///
  /// In lv, this message translates to:
  /// **'Konts ar šādu e-pasta adresi vai lietotājvārdu jau pastāv.'**
  String get errTaken;

  /// No description provided for @errBadLogin.
  ///
  /// In lv, this message translates to:
  /// **'Nepareiza e-pasta adrese vai parole.'**
  String get errBadLogin;

  /// No description provided for @errBlocked.
  ///
  /// In lv, this message translates to:
  /// **'Jūsu konts ir bloķēts. Iemesls: {reason}.'**
  String errBlocked(String reason);

  /// No description provided for @errEmailNotConfirmed.
  ///
  /// In lv, this message translates to:
  /// **'E-pasta adrese vēl nav apstiprināta. Atver saiti, ko nosūtījām uz tavu e-pastu.'**
  String get errEmailNotConfirmed;

  /// No description provided for @errNoPermission.
  ///
  /// In lv, this message translates to:
  /// **'Jums nav tiesību veikt šo darbību.'**
  String get errNoPermission;

  /// No description provided for @errServer.
  ///
  /// In lv, this message translates to:
  /// **'Serveris neatbild. Mēģiniet vēlreiz vēlāk.'**
  String get errServer;

  /// No description provided for @msgResetSent.
  ///
  /// In lv, this message translates to:
  /// **'Ja konts ar šo e-pasta adresi pastāv, uz to ir nosūtīta paroles atjaunošanas saite.'**
  String get msgResetSent;

  /// No description provided for @errLoadProfile.
  ///
  /// In lv, this message translates to:
  /// **'Neizdevās ielādēt profilu.'**
  String get errLoadProfile;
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
      <String>['en', 'lv'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'lv':
      return AppLocalizationsLv();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
