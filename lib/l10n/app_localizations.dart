import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_lv.dart';
import 'app_localizations_ru.dart';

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
    Locale('ru'),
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
  /// **'{years} g.'**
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

  /// No description provided for @navNutrition.
  ///
  /// In lv, this message translates to:
  /// **'Uzturs'**
  String get navNutrition;

  /// No description provided for @navTraining.
  ///
  /// In lv, this message translates to:
  /// **'Treniņi'**
  String get navTraining;

  /// No description provided for @navProgress.
  ///
  /// In lv, this message translates to:
  /// **'Progress'**
  String get navProgress;

  /// No description provided for @navScan.
  ///
  /// In lv, this message translates to:
  /// **'Fotografēt ēdienu vai skenēt svītrkodu'**
  String get navScan;

  /// No description provided for @offline.
  ///
  /// In lv, this message translates to:
  /// **'Nav savienojuma. Dati saglabāti telefonā.'**
  String get offline;

  /// No description provided for @today.
  ///
  /// In lv, this message translates to:
  /// **'Šodien'**
  String get today;

  /// No description provided for @yesterday.
  ///
  /// In lv, this message translates to:
  /// **'Vakar'**
  String get yesterday;

  /// No description provided for @previousDay.
  ///
  /// In lv, this message translates to:
  /// **'Iepriekšējā diena'**
  String get previousDay;

  /// No description provided for @nextDay.
  ///
  /// In lv, this message translates to:
  /// **'Nākamā diena'**
  String get nextDay;

  /// No description provided for @kcalLeft.
  ///
  /// In lv, this message translates to:
  /// **'kcal atlikušas'**
  String get kcalLeft;

  /// No description provided for @kcalOver.
  ///
  /// In lv, this message translates to:
  /// **'kcal pārsniegtas'**
  String get kcalOver;

  /// No description provided for @eatenOfGoal.
  ///
  /// In lv, this message translates to:
  /// **'{eaten} no {goal} kcal'**
  String eatenOfGoal(String eaten, String goal);

  /// No description provided for @targetZone.
  ///
  /// In lv, this message translates to:
  /// **'Mērķa zona'**
  String get targetZone;

  /// No description provided for @inTargetZone.
  ///
  /// In lv, this message translates to:
  /// **'Mērķa zonā'**
  String get inTargetZone;

  /// No description provided for @searchProducts.
  ///
  /// In lv, this message translates to:
  /// **'Meklēt produktu'**
  String get searchProducts;

  /// No description provided for @scanBarcode.
  ///
  /// In lv, this message translates to:
  /// **'Skenēt svītrkodu'**
  String get scanBarcode;

  /// No description provided for @mealBreakfast.
  ///
  /// In lv, this message translates to:
  /// **'Brokastis'**
  String get mealBreakfast;

  /// No description provided for @mealLunch.
  ///
  /// In lv, this message translates to:
  /// **'Pusdienas'**
  String get mealLunch;

  /// No description provided for @mealDinner.
  ///
  /// In lv, this message translates to:
  /// **'Vakariņas'**
  String get mealDinner;

  /// No description provided for @mealSnack.
  ///
  /// In lv, this message translates to:
  /// **'Uzkodas'**
  String get mealSnack;

  /// No description provided for @meal.
  ///
  /// In lv, this message translates to:
  /// **'Ēdienreize'**
  String get meal;

  /// No description provided for @addTo.
  ///
  /// In lv, this message translates to:
  /// **'Pievienot: {meal}'**
  String addTo(String meal);

  /// No description provided for @addProduct.
  ///
  /// In lv, this message translates to:
  /// **'Pievienot produktu'**
  String get addProduct;

  /// No description provided for @addWaterQuick.
  ///
  /// In lv, this message translates to:
  /// **'+250 ml'**
  String get addWaterQuick;

  /// No description provided for @addWaterCustom.
  ///
  /// In lv, this message translates to:
  /// **'Cits daudzums'**
  String get addWaterCustom;

  /// No description provided for @waterEntries.
  ///
  /// In lv, this message translates to:
  /// **'Ūdens ieraksti'**
  String get waterEntries;

  /// No description provided for @waterNone.
  ///
  /// In lv, this message translates to:
  /// **'Šajā dienā ūdens vēl nav reģistrēts.'**
  String get waterNone;

  /// No description provided for @amountMl.
  ///
  /// In lv, this message translates to:
  /// **'Daudzums, ml'**
  String get amountMl;

  /// No description provided for @add.
  ///
  /// In lv, this message translates to:
  /// **'Pievienot'**
  String get add;

  /// No description provided for @entryDeleted.
  ///
  /// In lv, this message translates to:
  /// **'Ieraksts izdzēsts.'**
  String get entryDeleted;

  /// No description provided for @undo.
  ///
  /// In lv, this message translates to:
  /// **'Atsaukt'**
  String get undo;

  /// No description provided for @edit.
  ///
  /// In lv, this message translates to:
  /// **'Labot'**
  String get edit;

  /// No description provided for @portionsShort.
  ///
  /// In lv, this message translates to:
  /// **'porc.'**
  String get portionsShort;

  /// No description provided for @recentProducts.
  ///
  /// In lv, this message translates to:
  /// **'Nesen lietotie'**
  String get recentProducts;

  /// No description provided for @recentNone.
  ///
  /// In lv, this message translates to:
  /// **'Šeit parādīsies produkti, ko esi pievienojis dienasgrāmatai. Sāc ar meklēšanu.'**
  String get recentNone;

  /// No description provided for @searchHint.
  ///
  /// In lv, this message translates to:
  /// **'Nosaukums vai ražotājs'**
  String get searchHint;

  /// No description provided for @msgProductNotFound.
  ///
  /// In lv, this message translates to:
  /// **'Produkts nav atrasts. Vai vēlaties to pievienot?'**
  String get msgProductNotFound;

  /// No description provided for @msgBarcodeNotFound.
  ///
  /// In lv, this message translates to:
  /// **'Produkts ar svītrkodu {code} nav atrasts. Pievienojiet to datubāzei.'**
  String msgBarcodeNotFound(String code);

  /// No description provided for @msgNeedsInternet.
  ///
  /// In lv, this message translates to:
  /// **'Šai funkcijai nepieciešams interneta savienojums.'**
  String get msgNeedsInternet;

  /// No description provided for @offlineResults.
  ///
  /// In lv, this message translates to:
  /// **'Nav interneta. Rāda šajā telefonā lietotos produktus.'**
  String get offlineResults;

  /// No description provided for @allCategories.
  ///
  /// In lv, this message translates to:
  /// **'Visas kategorijas'**
  String get allCategories;

  /// No description provided for @catDairy.
  ///
  /// In lv, this message translates to:
  /// **'Piena produkti'**
  String get catDairy;

  /// No description provided for @catMeatFish.
  ///
  /// In lv, this message translates to:
  /// **'Gaļa un zivis'**
  String get catMeatFish;

  /// No description provided for @catGrains.
  ///
  /// In lv, this message translates to:
  /// **'Graudaugi un maize'**
  String get catGrains;

  /// No description provided for @catVegFruit.
  ///
  /// In lv, this message translates to:
  /// **'Dārzeņi un augļi'**
  String get catVegFruit;

  /// No description provided for @catDrinks.
  ///
  /// In lv, this message translates to:
  /// **'Dzērieni'**
  String get catDrinks;

  /// No description provided for @catSweets.
  ///
  /// In lv, this message translates to:
  /// **'Saldumi un uzkodas'**
  String get catSweets;

  /// No description provided for @catReady.
  ///
  /// In lv, this message translates to:
  /// **'Gatavie ēdieni'**
  String get catReady;

  /// No description provided for @catOther.
  ///
  /// In lv, this message translates to:
  /// **'Citi'**
  String get catOther;

  /// No description provided for @per100.
  ///
  /// In lv, this message translates to:
  /// **'100 g'**
  String get per100;

  /// No description provided for @amount.
  ///
  /// In lv, this message translates to:
  /// **'Daudzums'**
  String get amount;

  /// No description provided for @unitG.
  ///
  /// In lv, this message translates to:
  /// **'g'**
  String get unitG;

  /// No description provided for @unitPortion.
  ///
  /// In lv, this message translates to:
  /// **'Porcijas ({grams} g)'**
  String unitPortion(int grams);

  /// No description provided for @addToDiary.
  ///
  /// In lv, this message translates to:
  /// **'Pievienot dienasgrāmatai'**
  String get addToDiary;

  /// No description provided for @saveChanges.
  ///
  /// In lv, this message translates to:
  /// **'Saglabāt izmaiņas'**
  String get saveChanges;

  /// No description provided for @ruleAmountG.
  ///
  /// In lv, this message translates to:
  /// **'no 1 līdz 5000 gramiem, ar ne vairāk kā vienu zīmi aiz komata'**
  String get ruleAmountG;

  /// No description provided for @ruleAmountPortion.
  ///
  /// In lv, this message translates to:
  /// **'no 0,5 līdz 20 porcijām, ar ne vairāk kā vienu zīmi aiz komata'**
  String get ruleAmountPortion;

  /// No description provided for @pendingApproval.
  ///
  /// In lv, this message translates to:
  /// **'Gaida apstiprinājumu'**
  String get pendingApproval;

  /// No description provided for @newProduct.
  ///
  /// In lv, this message translates to:
  /// **'Jauns produkts'**
  String get newProduct;

  /// No description provided for @productName.
  ///
  /// In lv, this message translates to:
  /// **'Produkta nosaukums'**
  String get productName;

  /// No description provided for @manufacturer.
  ///
  /// In lv, this message translates to:
  /// **'Ražotājs'**
  String get manufacturer;

  /// No description provided for @barcode.
  ///
  /// In lv, this message translates to:
  /// **'Svītrkods'**
  String get barcode;

  /// No description provided for @category.
  ///
  /// In lv, this message translates to:
  /// **'Kategorija'**
  String get category;

  /// No description provided for @servingSize.
  ///
  /// In lv, this message translates to:
  /// **'Porcijas lielums, g'**
  String get servingSize;

  /// No description provided for @energyKcal.
  ///
  /// In lv, this message translates to:
  /// **'Enerģētiskā vērtība, kcal'**
  String get energyKcal;

  /// No description provided for @optionalField.
  ///
  /// In lv, this message translates to:
  /// **'nav obligāts'**
  String get optionalField;

  /// No description provided for @nutritionPer100.
  ///
  /// In lv, this message translates to:
  /// **'Uzturvērtība 100 gramos'**
  String get nutritionPer100;

  /// No description provided for @submitProduct.
  ///
  /// In lv, this message translates to:
  /// **'Iesniegt pārbaudei'**
  String get submitProduct;

  /// No description provided for @newProductIntro.
  ///
  /// In lv, this message translates to:
  /// **'Produktu varēsi lietot uzreiz. Citi to redzēs pēc moderatora pārbaudes.'**
  String get newProductIntro;

  /// No description provided for @errBarcode.
  ///
  /// In lv, this message translates to:
  /// **'Svītrkods nav derīgs. Pārbaudiet ievadītos ciparus.'**
  String get errBarcode;

  /// No description provided for @errMacroSum.
  ///
  /// In lv, this message translates to:
  /// **'Olbaltumvielu, ogļhidrātu un tauku summa nevar pārsniegt 100 g.'**
  String get errMacroSum;

  /// No description provided for @msgProductSubmitted.
  ///
  /// In lv, this message translates to:
  /// **'Produkts nosūtīts moderatora pārbaudei.'**
  String get msgProductSubmitted;

  /// No description provided for @ruleDecimal.
  ///
  /// In lv, this message translates to:
  /// **'skaitlis no {min} līdz {max} ar ne vairāk kā vienu zīmi aiz komata'**
  String ruleDecimal(String min, String max);

  /// No description provided for @ruleLength.
  ///
  /// In lv, this message translates to:
  /// **'no {min} līdz {max} rakstzīmēm'**
  String ruleLength(int min, int max);

  /// No description provided for @ruleProductText.
  ///
  /// In lv, this message translates to:
  /// **'atļauti burti, cipari, atstarpes un simboli , . - % ( )'**
  String get ruleProductText;

  /// No description provided for @scanFood.
  ///
  /// In lv, this message translates to:
  /// **'Ēdiena foto'**
  String get scanFood;

  /// No description provided for @scanTitleFood.
  ///
  /// In lv, this message translates to:
  /// **'Nofotografē ēdienu no augšas'**
  String get scanTitleFood;

  /// No description provided for @scanTitleBarcode.
  ///
  /// In lv, this message translates to:
  /// **'Tēmē uz svītrkodu'**
  String get scanTitleBarcode;

  /// No description provided for @fromGallery.
  ///
  /// In lv, this message translates to:
  /// **'Izvēlēties no galerijas'**
  String get fromGallery;

  /// No description provided for @takePhoto.
  ///
  /// In lv, this message translates to:
  /// **'Uzņemt fotoattēlu'**
  String get takePhoto;

  /// No description provided for @enterBarcode.
  ///
  /// In lv, this message translates to:
  /// **'Ievadīt svītrkodu'**
  String get enterBarcode;

  /// No description provided for @flash.
  ///
  /// In lv, this message translates to:
  /// **'Zibspuldze'**
  String get flash;

  /// No description provided for @cameraDenied.
  ///
  /// In lv, this message translates to:
  /// **'Nav piekļuves kamerai. Atļauj to ierīces iestatījumos.'**
  String get cameraDenied;

  /// No description provided for @openSettings.
  ///
  /// In lv, this message translates to:
  /// **'Atvērt iestatījumus'**
  String get openSettings;

  /// No description provided for @recognising.
  ///
  /// In lv, this message translates to:
  /// **'Atpazīst ēdienu…'**
  String get recognising;

  /// No description provided for @recognitionTitle.
  ///
  /// In lv, this message translates to:
  /// **'Ēdiena atpazīšana'**
  String get recognitionTitle;

  /// No description provided for @recognisedFood.
  ///
  /// In lv, this message translates to:
  /// **'Atpazītais ēdiens'**
  String get recognisedFood;

  /// No description provided for @aiConfidence.
  ///
  /// In lv, this message translates to:
  /// **'MI ticamība: {percent} %'**
  String aiConfidence(int percent);

  /// No description provided for @aiApproximate.
  ///
  /// In lv, this message translates to:
  /// **'Vērtības ir aptuvenas. Pirms saglabāšanas tās var labot.'**
  String get aiApproximate;

  /// No description provided for @aiLowConfidence.
  ///
  /// In lv, this message translates to:
  /// **'Novērtējuma ticamība ir zema. Lūdzu, pārbaudiet un labojiet vērtības.'**
  String get aiLowConfidence;

  /// No description provided for @errNotRecognised.
  ///
  /// In lv, this message translates to:
  /// **'Ēdienu neizdevās atpazīt. Uzņemiet fotoattēlu vēlreiz vai pievienojiet produktu manuāli.'**
  String get errNotRecognised;

  /// No description provided for @errAiLimit.
  ///
  /// In lv, this message translates to:
  /// **'Sasniegts šodienas ēdiena atpazīšanas limits ({limit}). Mēģiniet rīt.'**
  String errAiLimit(String limit);

  /// No description provided for @errPhotoFormat.
  ///
  /// In lv, this message translates to:
  /// **'Fotoattēla formāts nav atbalstīts vai fails ir lielāks par 10 MB.'**
  String get errPhotoFormat;

  /// No description provided for @aiNotReady.
  ///
  /// In lv, this message translates to:
  /// **'Ēdiena atpazīšana serverī vēl nav ieslēgta.'**
  String get aiNotReady;

  /// No description provided for @editGoals.
  ///
  /// In lv, this message translates to:
  /// **'Labot uztura mērķus'**
  String get editGoals;

  /// No description provided for @waterGoal.
  ///
  /// In lv, this message translates to:
  /// **'Ūdens mērķis, ml'**
  String get waterGoal;

  /// No description provided for @goalsFromMacros.
  ///
  /// In lv, this message translates to:
  /// **'No uzturvielām: {kcal} kcal'**
  String goalsFromMacros(String kcal);

  /// No description provided for @msgGoalsMismatch.
  ///
  /// In lv, this message translates to:
  /// **'Uzturvielu kopējā enerģētiskā vērtība ({kcal} kcal) atšķiras no dienas mērķa. Vai tiešām saglabāt?'**
  String msgGoalsMismatch(String kcal);

  /// No description provided for @msgSaved.
  ///
  /// In lv, this message translates to:
  /// **'Dati saglabāti.'**
  String get msgSaved;

  /// No description provided for @useCalculated.
  ///
  /// In lv, this message translates to:
  /// **'Izmantot aprēķinātos'**
  String get useCalculated;

  /// No description provided for @energyShort.
  ///
  /// In lv, this message translates to:
  /// **'Enerģija, kcal'**
  String get energyShort;

  /// No description provided for @weekdaysShort.
  ///
  /// In lv, this message translates to:
  /// **'P,O,T,C,Pk,S,Sv'**
  String get weekdaysShort;

  /// No description provided for @trainingTitle.
  ///
  /// In lv, this message translates to:
  /// **'Treniņi'**
  String get trainingTitle;

  /// No description provided for @workoutsThisWeek.
  ///
  /// In lv, this message translates to:
  /// **'Šonedēļ'**
  String get workoutsThisWeek;

  /// No description provided for @workoutsOfPlan.
  ///
  /// In lv, this message translates to:
  /// **'{done} no {plan} treniņiem'**
  String workoutsOfPlan(int done, int plan);

  /// No description provided for @startFreeWorkout.
  ///
  /// In lv, this message translates to:
  /// **'Sākt brīvu treniņu'**
  String get startFreeWorkout;

  /// No description provided for @freeWorkout.
  ///
  /// In lv, this message translates to:
  /// **'Brīvs treniņš'**
  String get freeWorkout;

  /// No description provided for @continueWorkout.
  ///
  /// In lv, this message translates to:
  /// **'Turpināt treniņu'**
  String get continueWorkout;

  /// No description provided for @workoutInProgress.
  ///
  /// In lv, this message translates to:
  /// **'Notiek treniņš'**
  String get workoutInProgress;

  /// No description provided for @programs.
  ///
  /// In lv, this message translates to:
  /// **'Programmas'**
  String get programs;

  /// No description provided for @programsNone.
  ///
  /// In lv, this message translates to:
  /// **'Programmas parādīsies, kad telefons būs savienots ar serveri.'**
  String get programsNone;

  /// No description provided for @programsNoneFilter.
  ///
  /// In lv, this message translates to:
  /// **'Šim līmenim programmu vēl nav.'**
  String get programsNoneFilter;

  /// No description provided for @allLevels.
  ///
  /// In lv, this message translates to:
  /// **'Visi līmeņi'**
  String get allLevels;

  /// No description provided for @diffBeginner.
  ///
  /// In lv, this message translates to:
  /// **'Iesācējs'**
  String get diffBeginner;

  /// No description provided for @diffIntermediate.
  ///
  /// In lv, this message translates to:
  /// **'Vidējs'**
  String get diffIntermediate;

  /// No description provided for @diffAdvanced.
  ///
  /// In lv, this message translates to:
  /// **'Pieredzējis'**
  String get diffAdvanced;

  /// No description provided for @minutesShort.
  ///
  /// In lv, this message translates to:
  /// **'{n} min'**
  String minutesShort(int n);

  /// No description provided for @exerciseCount.
  ///
  /// In lv, this message translates to:
  /// **'{n, plural, zero{{n} vingrinājumu} one{{n} vingrinājums} other{{n} vingrinājumi}}'**
  String exerciseCount(int n);

  /// No description provided for @setCount.
  ///
  /// In lv, this message translates to:
  /// **'{n, plural, zero{{n} piegājienu} one{{n} piegājiens} other{{n} piegājieni}}'**
  String setCount(int n);

  /// No description provided for @startWorkout.
  ///
  /// In lv, this message translates to:
  /// **'Sākt treniņu'**
  String get startWorkout;

  /// No description provided for @replaceWorkoutTitle.
  ///
  /// In lv, this message translates to:
  /// **'Cits treniņš vēl nav pabeigts'**
  String get replaceWorkoutTitle;

  /// No description provided for @replaceWorkoutText.
  ///
  /// In lv, this message translates to:
  /// **'Ja sāksi jaunu, nepabeigtais treniņš ar visiem piegājieniem tiks dzēsts.'**
  String get replaceWorkoutText;

  /// No description provided for @discardAndStart.
  ///
  /// In lv, this message translates to:
  /// **'Dzēst un sākt jaunu'**
  String get discardAndStart;

  /// No description provided for @suggestion.
  ///
  /// In lv, this message translates to:
  /// **'Ieteikums'**
  String get suggestion;

  /// No description provided for @suggestionValue.
  ///
  /// In lv, this message translates to:
  /// **'{weight} kg × {reps}'**
  String suggestionValue(String weight, int reps);

  /// No description provided for @noChange.
  ///
  /// In lv, this message translates to:
  /// **'bez izmaiņām'**
  String get noChange;

  /// No description provided for @setNr.
  ///
  /// In lv, this message translates to:
  /// **'Nr.'**
  String get setNr;

  /// No description provided for @weightKg.
  ///
  /// In lv, this message translates to:
  /// **'Svars, kg'**
  String get weightKg;

  /// No description provided for @reps.
  ///
  /// In lv, this message translates to:
  /// **'Atk.'**
  String get reps;

  /// No description provided for @rpe.
  ///
  /// In lv, this message translates to:
  /// **'RPE'**
  String get rpe;

  /// No description provided for @rpeTitle.
  ///
  /// In lv, this message translates to:
  /// **'Cik grūts bija piegājiens?'**
  String get rpeTitle;

  /// No description provided for @rpeHint.
  ///
  /// In lv, this message translates to:
  /// **'1 – ļoti viegli, 10 – maksimāla piepūle'**
  String get rpeHint;

  /// No description provided for @rpeClear.
  ///
  /// In lv, this message translates to:
  /// **'Nenorādīt'**
  String get rpeClear;

  /// No description provided for @done.
  ///
  /// In lv, this message translates to:
  /// **'Izpildīts'**
  String get done;

  /// No description provided for @addSet.
  ///
  /// In lv, this message translates to:
  /// **'Pievienot piegājienu'**
  String get addSet;

  /// No description provided for @removeSet.
  ///
  /// In lv, this message translates to:
  /// **'Dzēst piegājienu'**
  String get removeSet;

  /// No description provided for @addExercise.
  ///
  /// In lv, this message translates to:
  /// **'Pievienot vingrinājumu'**
  String get addExercise;

  /// No description provided for @removeExercise.
  ///
  /// In lv, this message translates to:
  /// **'Noņemt vingrinājumu'**
  String get removeExercise;

  /// No description provided for @restTimer.
  ///
  /// In lv, this message translates to:
  /// **'Atpūta'**
  String get restTimer;

  /// No description provided for @restSkip.
  ///
  /// In lv, this message translates to:
  /// **'Izlaist'**
  String get restSkip;

  /// No description provided for @restDuration.
  ///
  /// In lv, this message translates to:
  /// **'Atpūtas ilgums'**
  String get restDuration;

  /// No description provided for @restOver.
  ///
  /// In lv, this message translates to:
  /// **'Atpūta beigusies'**
  String get restOver;

  /// No description provided for @restOverText.
  ///
  /// In lv, this message translates to:
  /// **'Laiks nākamajam piegājienam.'**
  String get restOverText;

  /// No description provided for @seconds.
  ///
  /// In lv, this message translates to:
  /// **'{n} s'**
  String seconds(int n);

  /// No description provided for @finishWorkout.
  ///
  /// In lv, this message translates to:
  /// **'Pabeigt treniņu'**
  String get finishWorkout;

  /// No description provided for @discardWorkout.
  ///
  /// In lv, this message translates to:
  /// **'Dzēst treniņu'**
  String get discardWorkout;

  /// No description provided for @discardWorkoutConfirm.
  ///
  /// In lv, this message translates to:
  /// **'Vai dzēst šo treniņu un visus tā piegājienus?'**
  String get discardWorkoutConfirm;

  /// No description provided for @errEmptyWorkout.
  ///
  /// In lv, this message translates to:
  /// **'Treniņā nav neviena izpildīta piegājiena, tāpēc to nevar saglabāt.'**
  String get errEmptyWorkout;

  /// No description provided for @workoutNotes.
  ///
  /// In lv, this message translates to:
  /// **'Treniņa piezīmes'**
  String get workoutNotes;

  /// No description provided for @ruleSetWeight.
  ///
  /// In lv, this message translates to:
  /// **'no 0 līdz 500 kg ar soli 0,25'**
  String get ruleSetWeight;

  /// No description provided for @exercisesTitle.
  ///
  /// In lv, this message translates to:
  /// **'Vingrinājumi'**
  String get exercisesTitle;

  /// No description provided for @searchExercises.
  ///
  /// In lv, this message translates to:
  /// **'Meklēt vingrinājumu'**
  String get searchExercises;

  /// No description provided for @exerciseNotFound.
  ///
  /// In lv, this message translates to:
  /// **'Tāda vingrinājuma katalogā nav.'**
  String get exerciseNotFound;

  /// No description provided for @allMuscles.
  ///
  /// In lv, this message translates to:
  /// **'Visas grupas'**
  String get allMuscles;

  /// No description provided for @muscleChest.
  ///
  /// In lv, this message translates to:
  /// **'Krūtis'**
  String get muscleChest;

  /// No description provided for @muscleBack.
  ///
  /// In lv, this message translates to:
  /// **'Mugura'**
  String get muscleBack;

  /// No description provided for @muscleShoulders.
  ///
  /// In lv, this message translates to:
  /// **'Pleci'**
  String get muscleShoulders;

  /// No description provided for @muscleArms.
  ///
  /// In lv, this message translates to:
  /// **'Rokas'**
  String get muscleArms;

  /// No description provided for @muscleLegs.
  ///
  /// In lv, this message translates to:
  /// **'Kājas'**
  String get muscleLegs;

  /// No description provided for @muscleCore.
  ///
  /// In lv, this message translates to:
  /// **'Vēders'**
  String get muscleCore;

  /// No description provided for @muscleFullBody.
  ///
  /// In lv, this message translates to:
  /// **'Viss ķermenis'**
  String get muscleFullBody;

  /// No description provided for @bodyweight.
  ///
  /// In lv, this message translates to:
  /// **'Ar ķermeņa svaru'**
  String get bodyweight;

  /// No description provided for @weighted.
  ///
  /// In lv, this message translates to:
  /// **'Ar papildsvaru'**
  String get weighted;

  /// No description provided for @workoutDone.
  ///
  /// In lv, this message translates to:
  /// **'Treniņš pabeigts'**
  String get workoutDone;

  /// No description provided for @duration.
  ///
  /// In lv, this message translates to:
  /// **'Ilgums'**
  String get duration;

  /// No description provided for @volume.
  ///
  /// In lv, this message translates to:
  /// **'Apjoms'**
  String get volume;

  /// No description provided for @volumeKg.
  ///
  /// In lv, this message translates to:
  /// **'{kg} kg'**
  String volumeKg(String kg);

  /// No description provided for @newRecords.
  ///
  /// In lv, this message translates to:
  /// **'Jauni personīgie rekordi'**
  String get newRecords;

  /// No description provided for @recordValue.
  ///
  /// In lv, this message translates to:
  /// **'1RM {after} kg, iepriekš {before} kg'**
  String recordValue(String after, String before);

  /// No description provided for @nextTime.
  ///
  /// In lv, this message translates to:
  /// **'Nākamajā reizē'**
  String get nextTime;

  /// No description provided for @backToTraining.
  ///
  /// In lv, this message translates to:
  /// **'Uz treniņiem'**
  String get backToTraining;

  /// No description provided for @history.
  ///
  /// In lv, this message translates to:
  /// **'Treniņu vēsture'**
  String get history;

  /// No description provided for @historyAll.
  ///
  /// In lv, this message translates to:
  /// **'Visa vēsture'**
  String get historyAll;

  /// No description provided for @historyNone.
  ///
  /// In lv, this message translates to:
  /// **'Vēl nav neviena pabeigta treniņa.'**
  String get historyNone;

  /// No description provided for @historyLocked.
  ///
  /// In lv, this message translates to:
  /// **'Piegājienus var labot 7 dienas pēc treniņa.'**
  String get historyLocked;

  /// No description provided for @editSet.
  ///
  /// In lv, this message translates to:
  /// **'Labot piegājienu'**
  String get editSet;

  /// No description provided for @noExercisesYet.
  ///
  /// In lv, this message translates to:
  /// **'Pievieno pirmo vingrinājumu, lai sāktu.'**
  String get noExercisesYet;

  /// No description provided for @setsDoneOf.
  ///
  /// In lv, this message translates to:
  /// **'{done} / {total}'**
  String setsDoneOf(int done, int total);

  /// No description provided for @statistics.
  ///
  /// In lv, this message translates to:
  /// **'Statistika'**
  String get statistics;

  /// No description provided for @leaderboard.
  ///
  /// In lv, this message translates to:
  /// **'Rezultātu tabula'**
  String get leaderboard;

  /// No description provided for @disciplineIndex.
  ///
  /// In lv, this message translates to:
  /// **'Disciplīnas indekss'**
  String get disciplineIndex;

  /// No description provided for @indexNutrition.
  ///
  /// In lv, this message translates to:
  /// **'Uzturs'**
  String get indexNutrition;

  /// No description provided for @indexTraining.
  ///
  /// In lv, this message translates to:
  /// **'Treniņi'**
  String get indexTraining;

  /// No description provided for @indexWater.
  ///
  /// In lv, this message translates to:
  /// **'Ūdens'**
  String get indexWater;

  /// No description provided for @indexPeriod7.
  ///
  /// In lv, this message translates to:
  /// **'Pēdējās 7 dienas'**
  String get indexPeriod7;

  /// No description provided for @indexPeriod30.
  ///
  /// In lv, this message translates to:
  /// **'Pēdējās 30 dienas'**
  String get indexPeriod30;

  /// No description provided for @indexSoon.
  ///
  /// In lv, this message translates to:
  /// **'Indekss tiks aprēķināts, kad būsiet reģistrējis datus vismaz 3 dienās.'**
  String get indexSoon;

  /// No description provided for @indexExplained.
  ///
  /// In lv, this message translates to:
  /// **'40 % uzturs, 40 % treniņi, 20 % ūdens. Aprēķina katru nakti.'**
  String get indexExplained;

  /// No description provided for @indexNoChange.
  ///
  /// In lv, this message translates to:
  /// **'bez izmaiņām'**
  String get indexNoChange;

  /// No description provided for @percentValue.
  ///
  /// In lv, this message translates to:
  /// **'{n} %'**
  String percentValue(int n);

  /// No description provided for @period7.
  ///
  /// In lv, this message translates to:
  /// **'7 dienas'**
  String get period7;

  /// No description provided for @period30.
  ///
  /// In lv, this message translates to:
  /// **'30 dienas'**
  String get period30;

  /// No description provided for @period90.
  ///
  /// In lv, this message translates to:
  /// **'90 dienas'**
  String get period90;

  /// No description provided for @period12m.
  ///
  /// In lv, this message translates to:
  /// **'12 mēneši'**
  String get period12m;

  /// No description provided for @notEnoughData.
  ///
  /// In lv, this message translates to:
  /// **'Nepietiek datu diagrammas attēlošanai'**
  String get notEnoughData;

  /// No description provided for @enterWeight.
  ///
  /// In lv, this message translates to:
  /// **'Ievadīt svaru'**
  String get enterWeight;

  /// No description provided for @weightHistory.
  ///
  /// In lv, this message translates to:
  /// **'Svara ieraksti'**
  String get weightHistory;

  /// No description provided for @weightNone.
  ///
  /// In lv, this message translates to:
  /// **'Svars vēl nav ievadīts.'**
  String get weightNone;

  /// No description provided for @weeklyVolume.
  ///
  /// In lv, this message translates to:
  /// **'Treniņu apjoms pa nedēļām'**
  String get weeklyVolume;

  /// No description provided for @weekOf.
  ///
  /// In lv, this message translates to:
  /// **'Nedēļa no {date}'**
  String weekOf(String date);

  /// No description provided for @oneRepMax.
  ///
  /// In lv, this message translates to:
  /// **'Aprēķinātais maksimālais svars (1RM)'**
  String get oneRepMax;

  /// No description provided for @exercise.
  ///
  /// In lv, this message translates to:
  /// **'Vingrinājums'**
  String get exercise;

  /// No description provided for @averagePerDay.
  ///
  /// In lv, this message translates to:
  /// **'Vidēji dienā'**
  String get averagePerDay;

  /// No description provided for @goalReachedDays.
  ///
  /// In lv, this message translates to:
  /// **'Mērķis sasniegts {n} no {total} dienām'**
  String goalReachedDays(int n, int total);

  /// No description provided for @averageNone.
  ///
  /// In lv, this message translates to:
  /// **'Šajā periodā uzturs nav reģistrēts.'**
  String get averageNone;

  /// No description provided for @averageOverDays.
  ///
  /// In lv, this message translates to:
  /// **'Vidējais rēķināts tikai par dienām ar uztura ierakstiem.'**
  String get averageOverDays;

  /// No description provided for @you.
  ///
  /// In lv, this message translates to:
  /// **'Jūs'**
  String get you;

  /// No description provided for @leaderboardEmpty.
  ///
  /// In lv, this message translates to:
  /// **'Tabulā vēl nav neviena lietotāja.'**
  String get leaderboardEmpty;

  /// No description provided for @savedTable.
  ///
  /// In lv, this message translates to:
  /// **'Saglabātā tabula, {date}'**
  String savedTable(String date);

  /// No description provided for @calculatedOn.
  ///
  /// In lv, this message translates to:
  /// **'Aprēķināts {date}'**
  String calculatedOn(String date);

  /// No description provided for @notListed.
  ///
  /// In lv, this message translates to:
  /// **'Tu redzi savu indeksu, bet citi to neredz.'**
  String get notListed;

  /// No description provided for @reminders.
  ///
  /// In lv, this message translates to:
  /// **'Atgādinājumi'**
  String get reminders;

  /// No description provided for @newReminder.
  ///
  /// In lv, this message translates to:
  /// **'Jauns atgādinājums'**
  String get newReminder;

  /// No description provided for @editReminder.
  ///
  /// In lv, this message translates to:
  /// **'Labot atgādinājumu'**
  String get editReminder;

  /// No description provided for @remindersNone.
  ///
  /// In lv, this message translates to:
  /// **'Atgādinājumu vēl nav. Tie darbojas arī bez interneta un netraucē, ja mērķis jau sasniegts.'**
  String get remindersNone;

  /// No description provided for @remindersFull.
  ///
  /// In lv, this message translates to:
  /// **'Var būt ne vairāk kā 10 atgādinājumu.'**
  String get remindersFull;

  /// No description provided for @reminderType.
  ///
  /// In lv, this message translates to:
  /// **'Veids'**
  String get reminderType;

  /// No description provided for @remWorkout.
  ///
  /// In lv, this message translates to:
  /// **'Treniņš'**
  String get remWorkout;

  /// No description provided for @remNutrition.
  ///
  /// In lv, this message translates to:
  /// **'Uztura reģistrēšana'**
  String get remNutrition;

  /// No description provided for @remWater.
  ///
  /// In lv, this message translates to:
  /// **'Ūdens'**
  String get remWater;

  /// No description provided for @reminderTime.
  ///
  /// In lv, this message translates to:
  /// **'Laiks'**
  String get reminderTime;

  /// No description provided for @reminderFirstTime.
  ///
  /// In lv, this message translates to:
  /// **'Pirmais paziņojums'**
  String get reminderFirstTime;

  /// No description provided for @weekdays.
  ///
  /// In lv, this message translates to:
  /// **'Nedēļas dienas'**
  String get weekdays;

  /// No description provided for @everyDay.
  ///
  /// In lv, this message translates to:
  /// **'Katru dienu'**
  String get everyDay;

  /// No description provided for @interval.
  ///
  /// In lv, this message translates to:
  /// **'Atkārtot līdz 22:00 ik pēc'**
  String get interval;

  /// No description provided for @hoursShort.
  ///
  /// In lv, this message translates to:
  /// **'{n} h'**
  String hoursShort(int n);

  /// No description provided for @everyHours.
  ///
  /// In lv, this message translates to:
  /// **'ik pēc {n} h'**
  String everyHours(int n);

  /// No description provided for @ruleWeekday.
  ///
  /// In lv, this message translates to:
  /// **'jāizvēlas vismaz viena diena'**
  String get ruleWeekday;

  /// No description provided for @deleteReminder.
  ///
  /// In lv, this message translates to:
  /// **'Dzēst atgādinājumu'**
  String get deleteReminder;

  /// No description provided for @msgNotificationsOff.
  ///
  /// In lv, this message translates to:
  /// **'Paziņojumi ir izslēgti. Atļaujiet tos ierīces iestatījumos, lai saņemtu atgādinājumus.'**
  String get msgNotificationsOff;

  /// No description provided for @notifWater.
  ///
  /// In lv, this message translates to:
  /// **'Laiks padzerties ūdeni! Šodien izdzerti {done} no {goal} ml.'**
  String notifWater(String done, String goal);

  /// No description provided for @notifWaterNoGoal.
  ///
  /// In lv, this message translates to:
  /// **'Laiks padzerties ūdeni! Šodien izdzerti {done} ml.'**
  String notifWaterNoGoal(String done);

  /// No description provided for @notifWorkout.
  ///
  /// In lv, this message translates to:
  /// **'Laiks treniņam! Šonedēļ pabeigti {done} no {plan} treniņiem.'**
  String notifWorkout(int done, int plan);

  /// No description provided for @notifNutrition.
  ///
  /// In lv, this message translates to:
  /// **'Pieraksti, ko apēdi! Šodien reģistrētas {done} no {goal} kcal.'**
  String notifNutrition(String done, String goal);

  /// No description provided for @notifNutritionNoGoal.
  ///
  /// In lv, this message translates to:
  /// **'Pieraksti, ko apēdi! Šodien reģistrētas {done} kcal.'**
  String notifNutritionNoGoal(String done);

  /// No description provided for @tagline.
  ///
  /// In lv, this message translates to:
  /// **'Uzturs un treniņi vienuviet'**
  String get tagline;

  /// No description provided for @signInGoogle.
  ///
  /// In lv, this message translates to:
  /// **'Turpināt ar Google'**
  String get signInGoogle;

  /// No description provided for @showPassword.
  ///
  /// In lv, this message translates to:
  /// **'Rādīt paroli'**
  String get showPassword;

  /// No description provided for @hidePassword.
  ///
  /// In lv, this message translates to:
  /// **'Slēpt paroli'**
  String get hidePassword;

  /// No description provided for @errTooManyAttempts.
  ///
  /// In lv, this message translates to:
  /// **'Pārāk daudz neveiksmīgu mēģinājumu. Mēģiniet vēlreiz pēc 15 minūtēm.'**
  String get errTooManyAttempts;

  /// No description provided for @newPasswordTitle.
  ///
  /// In lv, this message translates to:
  /// **'Jauna parole'**
  String get newPasswordTitle;

  /// No description provided for @privacyAccept.
  ///
  /// In lv, this message translates to:
  /// **'Esmu izlasījis un piekrītu privātuma politikai.'**
  String get privacyAccept;

  /// No description provided for @privacyRead.
  ///
  /// In lv, this message translates to:
  /// **'Lasīt privātuma politiku'**
  String get privacyRead;

  /// No description provided for @privacyRequired.
  ///
  /// In lv, this message translates to:
  /// **'Lai izveidotu kontu, jāpiekrīt privātuma politikai.'**
  String get privacyRequired;

  /// No description provided for @privacyTitle.
  ///
  /// In lv, this message translates to:
  /// **'Privātuma politika'**
  String get privacyTitle;

  /// No description provided for @privacyWhatTitle.
  ///
  /// In lv, this message translates to:
  /// **'Kādus datus glabājam'**
  String get privacyWhatTitle;

  /// No description provided for @privacyWhat.
  ///
  /// In lv, this message translates to:
  /// **'E-pasta adresi, lietotājvārdu, dzimumu, dzimšanas datumu, augumu, ķermeņa svaru, aktivitātes līmeni un mērķus, kā arī uztura, ūdens un treniņu ierakstus un savas treniņu programmas, ko pats ievadi.'**
  String get privacyWhat;

  /// No description provided for @privacyWhyTitle.
  ///
  /// In lv, this message translates to:
  /// **'Kāpēc tie vajadzīgi'**
  String get privacyWhyTitle;

  /// No description provided for @privacyWhy.
  ///
  /// In lv, this message translates to:
  /// **'Lai aprēķinātu uztura mērķus, svara ieteikumus treniņiem, statistiku un disciplīnas indeksu. Datus neizmantojam reklāmai un nepārdodam.'**
  String get privacyWhy;

  /// No description provided for @privacyPhotosTitle.
  ///
  /// In lv, this message translates to:
  /// **'Ēdiena fotoattēli'**
  String get privacyPhotosTitle;

  /// No description provided for @privacyPhotos.
  ///
  /// In lv, this message translates to:
  /// **'Fotoattēlu nosūtām mākslīgā intelekta pakalpojumam Claude (uzņēmums Anthropic) tikai tad, kad pats to uzņem vai izvēlies. Pirms nosūtīšanas no tā izdzēšam atrašanās vietu un citus metadatus. Mūsu serverī fotoattēlus neglabājam; Anthropic tos parasti izdzēš 30 dienu laikā. Ja pievieno piezīmi par ēdienu, nosūtām arī to.'**
  String get privacyPhotos;

  /// No description provided for @privacyOthersTitle.
  ///
  /// In lv, this message translates to:
  /// **'Ko redz citi'**
  String get privacyOthersTitle;

  /// No description provided for @privacyOthers.
  ///
  /// In lv, this message translates to:
  /// **'Rezultātu tabulā citi redz tikai lietotājvārdu un disciplīnas indeksu, un tikai tad, ja esi tam piekritis. Piekrišanu vari atsaukt jebkurā brīdī.'**
  String get privacyOthers;

  /// No description provided for @privacyWhereTitle.
  ///
  /// In lv, this message translates to:
  /// **'Kur dati atrodas'**
  String get privacyWhereTitle;

  /// No description provided for @privacyWhere.
  ///
  /// In lv, this message translates to:
  /// **'Datus glabājam Supabase mākoņa datubāzē un tavā telefonā. Tie tiek pārsūtīti šifrēti. Produktu uzturvērtības iegūstam arī no Open Food Facts; tai nosūtām tikai svītrkodu.'**
  String get privacyWhere;

  /// No description provided for @privacyRightsTitle.
  ///
  /// In lv, this message translates to:
  /// **'Tavas tiesības'**
  String get privacyRightsTitle;

  /// No description provided for @privacyRights.
  ///
  /// In lv, this message translates to:
  /// **'Datus vari apskatīt un labot lietotnē. Dzēšot kontu profilā, visi tavi dati no servera tiek izdzēsti uzreiz. Tev ir arī tiesības iesniegt sūdzību Datu valsts inspekcijā.'**
  String get privacyRights;

  /// No description provided for @goalsPageHint.
  ///
  /// In lv, this message translates to:
  /// **'Iepriekšējo dienu rezultātus vērtē pēc mērķiem, kas toreiz bija spēkā.'**
  String get goalsPageHint;

  /// No description provided for @notificationsTitle.
  ///
  /// In lv, this message translates to:
  /// **'Paziņojumi'**
  String get notificationsTitle;

  /// No description provided for @notificationsNone.
  ///
  /// In lv, this message translates to:
  /// **'Paziņojumu nav. Šeit uzzināsi, vai tavi iesniegtie produkti ir apstiprināti.'**
  String get notificationsNone;

  /// No description provided for @newCount.
  ///
  /// In lv, this message translates to:
  /// **'{n} jauni'**
  String newCount(int n);

  /// No description provided for @roleUser.
  ///
  /// In lv, this message translates to:
  /// **'Lietotājs'**
  String get roleUser;

  /// No description provided for @moderation.
  ///
  /// In lv, this message translates to:
  /// **'Moderācija'**
  String get moderation;

  /// No description provided for @moderationNone.
  ///
  /// In lv, this message translates to:
  /// **'Neviens produkts negaida pārbaudi.'**
  String get moderationNone;

  /// No description provided for @submittedBy.
  ///
  /// In lv, this message translates to:
  /// **'Iesniedza {name} {date}'**
  String submittedBy(String name, String date);

  /// No description provided for @deletedUser.
  ///
  /// In lv, this message translates to:
  /// **'dzēsts lietotājs'**
  String get deletedUser;

  /// No description provided for @warnBarcode.
  ///
  /// In lv, this message translates to:
  /// **'Svītrkods jau ir datubāzē'**
  String get warnBarcode;

  /// No description provided for @warnDuplicate.
  ///
  /// In lv, this message translates to:
  /// **'Iespējams dublikāts'**
  String get warnDuplicate;

  /// No description provided for @warnEnergy.
  ///
  /// In lv, this message translates to:
  /// **'Enerģētiskā vērtība neatbilst uzturvielām'**
  String get warnEnergy;

  /// No description provided for @noWarnings.
  ///
  /// In lv, this message translates to:
  /// **'Brīdinājumu nav'**
  String get noWarnings;

  /// No description provided for @approve.
  ///
  /// In lv, this message translates to:
  /// **'Apstiprināt'**
  String get approve;

  /// No description provided for @reject.
  ///
  /// In lv, this message translates to:
  /// **'Noraidīt'**
  String get reject;

  /// No description provided for @rejectionReason.
  ///
  /// In lv, this message translates to:
  /// **'Noraidīšanas iemesls'**
  String get rejectionReason;

  /// No description provided for @productApproved.
  ///
  /// In lv, this message translates to:
  /// **'Produkts apstiprināts.'**
  String get productApproved;

  /// No description provided for @productRejected.
  ///
  /// In lv, this message translates to:
  /// **'Produkts noraidīts.'**
  String get productRejected;

  /// No description provided for @errBarcodeExists.
  ///
  /// In lv, this message translates to:
  /// **'Produkts ar šo svītrkodu jau ir datubāzē.'**
  String get errBarcodeExists;

  /// No description provided for @approvedProducts.
  ///
  /// In lv, this message translates to:
  /// **'Apstiprinātie produkti'**
  String get approvedProducts;

  /// No description provided for @pendingProducts.
  ///
  /// In lv, this message translates to:
  /// **'Gaida pārbaudi'**
  String get pendingProducts;

  /// No description provided for @deleteProduct.
  ///
  /// In lv, this message translates to:
  /// **'Dzēst produktu'**
  String get deleteProduct;

  /// No description provided for @deleteProductConfirm.
  ///
  /// In lv, this message translates to:
  /// **'Vai dzēst šo produktu no datubāzes? Ieraksti lietotāju dienasgrāmatās saglabāsies.'**
  String get deleteProductConfirm;

  /// No description provided for @administration.
  ///
  /// In lv, this message translates to:
  /// **'Administrēšana'**
  String get administration;

  /// No description provided for @users.
  ///
  /// In lv, this message translates to:
  /// **'Lietotāji'**
  String get users;

  /// No description provided for @searchUsers.
  ///
  /// In lv, this message translates to:
  /// **'E-pasts vai lietotājvārds'**
  String get searchUsers;

  /// No description provided for @usersNone.
  ///
  /// In lv, this message translates to:
  /// **'Neviens lietotājs neatbilst meklējumam.'**
  String get usersNone;

  /// No description provided for @role.
  ///
  /// In lv, this message translates to:
  /// **'Loma'**
  String get role;

  /// No description provided for @status.
  ///
  /// In lv, this message translates to:
  /// **'Statuss'**
  String get status;

  /// No description provided for @statusActive.
  ///
  /// In lv, this message translates to:
  /// **'Aktīvs'**
  String get statusActive;

  /// No description provided for @statusBlocked.
  ///
  /// In lv, this message translates to:
  /// **'Bloķēts'**
  String get statusBlocked;

  /// No description provided for @registeredOn.
  ///
  /// In lv, this message translates to:
  /// **'Reģistrēts {date}'**
  String registeredOn(String date);

  /// No description provided for @block.
  ///
  /// In lv, this message translates to:
  /// **'Bloķēt kontu'**
  String get block;

  /// No description provided for @unblock.
  ///
  /// In lv, this message translates to:
  /// **'Atbloķēt kontu'**
  String get unblock;

  /// No description provided for @blockReason.
  ///
  /// In lv, this message translates to:
  /// **'Bloķēšanas iemesls'**
  String get blockReason;

  /// No description provided for @blockReasonHint.
  ///
  /// In lv, this message translates to:
  /// **'Šo tekstu redzēs bloķētais lietotājs.'**
  String get blockReasonHint;

  /// No description provided for @deleteUser.
  ///
  /// In lv, this message translates to:
  /// **'Dzēst lietotāju'**
  String get deleteUser;

  /// No description provided for @deleteUserConfirm.
  ///
  /// In lv, this message translates to:
  /// **'Vai dzēst lietotāju {name} un visus konta datus? Šo darbību nevar atsaukt.'**
  String deleteUserConfirm(String name);

  /// No description provided for @errOwnRole.
  ///
  /// In lv, this message translates to:
  /// **'Nevar noņemt administratora lomu pašam sev.'**
  String get errOwnRole;

  /// No description provided for @errExerciseUsed.
  ///
  /// In lv, this message translates to:
  /// **'Vingrinājums ir iekļauts treniņu programmās, tāpēc to nevar dzēst.'**
  String get errExerciseUsed;

  /// No description provided for @errNameTaken.
  ///
  /// In lv, this message translates to:
  /// **'Šāds nosaukums jau ir izmantots.'**
  String get errNameTaken;

  /// No description provided for @newProgram.
  ///
  /// In lv, this message translates to:
  /// **'Jauna programma'**
  String get newProgram;

  /// No description provided for @editProgram.
  ///
  /// In lv, this message translates to:
  /// **'Labot programmu'**
  String get editProgram;

  /// No description provided for @programName.
  ///
  /// In lv, this message translates to:
  /// **'Programmas nosaukums'**
  String get programName;

  /// No description provided for @programDescription.
  ///
  /// In lv, this message translates to:
  /// **'Apraksts'**
  String get programDescription;

  /// No description provided for @programMinutes.
  ///
  /// In lv, this message translates to:
  /// **'Ilgums, min'**
  String get programMinutes;

  /// No description provided for @difficulty.
  ///
  /// In lv, this message translates to:
  /// **'Grūtības līmenis'**
  String get difficulty;

  /// No description provided for @programExercises.
  ///
  /// In lv, this message translates to:
  /// **'Programmas vingrinājumi'**
  String get programExercises;

  /// No description provided for @ruleProgramExercises.
  ///
  /// In lv, this message translates to:
  /// **'programmā jābūt no 1 līdz 15 vingrinājumiem'**
  String get ruleProgramExercises;

  /// No description provided for @ruleRepsRange.
  ///
  /// In lv, this message translates to:
  /// **'mazākais atkārtojumu skaits nevar pārsniegt lielāko'**
  String get ruleRepsRange;

  /// No description provided for @setsCount.
  ///
  /// In lv, this message translates to:
  /// **'Piegājieni'**
  String get setsCount;

  /// No description provided for @repsFrom.
  ///
  /// In lv, this message translates to:
  /// **'Atk. no'**
  String get repsFrom;

  /// No description provided for @repsTo.
  ///
  /// In lv, this message translates to:
  /// **'Atk. līdz'**
  String get repsTo;

  /// No description provided for @deleteProgram.
  ///
  /// In lv, this message translates to:
  /// **'Dzēst programmu'**
  String get deleteProgram;

  /// No description provided for @deleteProgramConfirm.
  ///
  /// In lv, this message translates to:
  /// **'Vai dzēst šo programmu? Pabeigtie treniņi saglabāsies.'**
  String get deleteProgramConfirm;

  /// No description provided for @newExercise.
  ///
  /// In lv, this message translates to:
  /// **'Jauns vingrinājums'**
  String get newExercise;

  /// No description provided for @editExercise.
  ///
  /// In lv, this message translates to:
  /// **'Labot vingrinājumu'**
  String get editExercise;

  /// No description provided for @exerciseName.
  ///
  /// In lv, this message translates to:
  /// **'Vingrinājuma nosaukums'**
  String get exerciseName;

  /// No description provided for @muscleGroup.
  ///
  /// In lv, this message translates to:
  /// **'Galvenā muskuļu grupa'**
  String get muscleGroup;

  /// No description provided for @exerciseType.
  ///
  /// In lv, this message translates to:
  /// **'Veids'**
  String get exerciseType;

  /// No description provided for @weightStep.
  ///
  /// In lv, this message translates to:
  /// **'Svara palielinājuma solis, kg'**
  String get weightStep;

  /// No description provided for @deleteExercise.
  ///
  /// In lv, this message translates to:
  /// **'Dzēst vingrinājumu'**
  String get deleteExercise;

  /// No description provided for @deleteExerciseConfirm.
  ///
  /// In lv, this message translates to:
  /// **'Vai dzēst šo vingrinājumu?'**
  String get deleteExerciseConfirm;

  /// No description provided for @aiLimit.
  ///
  /// In lv, this message translates to:
  /// **'Bezmaksas plāns: ēdiena foto dienā'**
  String get aiLimit;

  /// No description provided for @aiLimitHint.
  ///
  /// In lv, this message translates to:
  /// **'MI pieprasījumi vienam lietotājam dienā. 0 izslēdz funkciju bezmaksas plānam.'**
  String get aiLimitHint;

  /// No description provided for @moveUp.
  ///
  /// In lv, this message translates to:
  /// **'Pārvietot augstāk'**
  String get moveUp;

  /// No description provided for @moveDown.
  ///
  /// In lv, this message translates to:
  /// **'Pārvietot zemāk'**
  String get moveDown;

  /// No description provided for @version.
  ///
  /// In lv, this message translates to:
  /// **'MyTrainer {v}'**
  String version(String v);

  /// No description provided for @errExerciseInWorkouts.
  ///
  /// In lv, this message translates to:
  /// **'Vingrinājums ir lietotāju pabeigtajos treniņos, tāpēc to nevar dzēst.'**
  String get errExerciseInWorkouts;

  /// No description provided for @privacyAgree.
  ///
  /// In lv, this message translates to:
  /// **'Piekrītu'**
  String get privacyAgree;

  /// No description provided for @sourcesTitle.
  ///
  /// In lv, this message translates to:
  /// **'Licences un avoti'**
  String get sourcesTitle;

  /// No description provided for @sourcesProductsTitle.
  ///
  /// In lv, this message translates to:
  /// **'Produktu dati'**
  String get sourcesProductsTitle;

  /// No description provided for @sourcesProducts.
  ///
  /// In lv, this message translates to:
  /// **'Produktu nosaukumi, uzturvērtības un svars daļēji ņemti no Rimi un Barbora interneta veikaliem, bet ātrās ēdināšanas produktu dati ir no McDonald\'s, Burger King, Hesburger un KFC mājaslapām Latvijā. Lietotne nav saistīta ar šiem uzņēmumiem, un dati var būt novecojuši, tāpēc pārbaudi iepakojumu. Daļa produktu datu ir no Open Food Facts (openfoodfacts.org). Datubāze pieejama ar Open Database License (ODbL), tās saturs ar Database Contents License. Bieži lietotu produktu bez zīmola uzturvērtības ņemtas no ASV Lauksaimniecības departamenta datubāzes FoodData Central, kas ir publiski brīvi pieejama (CC0).'**
  String get sourcesProducts;

  /// No description provided for @sourcesDesignTitle.
  ///
  /// In lv, this message translates to:
  /// **'Fonts un ikonas'**
  String get sourcesDesignTitle;

  /// No description provided for @sourcesDesign.
  ///
  /// In lv, this message translates to:
  /// **'Fonts Sofia Sans, SIL Open Font License 1.1. Ikonas Material Icons, Apache License 2.0.'**
  String get sourcesDesign;

  /// No description provided for @sourcesCodeTitle.
  ///
  /// In lv, this message translates to:
  /// **'Programmatūra'**
  String get sourcesCodeTitle;

  /// No description provided for @sourcesCode.
  ///
  /// In lv, this message translates to:
  /// **'Lietotne izmanto atvērtā koda bibliotēkas. Svītrkodus nolasa Google ML Kit. Runu atpazīst telefona runas pakalpojums ar bibliotēku speech_to_text (BSD 3-Clause licence).'**
  String get sourcesCode;

  /// No description provided for @sourcesAll.
  ///
  /// In lv, this message translates to:
  /// **'Visu licenču teksti'**
  String get sourcesAll;

  /// No description provided for @fromOpenFoodFacts.
  ///
  /// In lv, this message translates to:
  /// **'Dati: Open Food Facts, ODbL'**
  String get fromOpenFoodFacts;

  /// No description provided for @privacyContactTitle.
  ///
  /// In lv, this message translates to:
  /// **'Saziņa'**
  String get privacyContactTitle;

  /// No description provided for @privacyContact.
  ///
  /// In lv, this message translates to:
  /// **'Par personas datiem un šo politiku raksti uz {email}.'**
  String privacyContact(String email);

  /// No description provided for @languageRussian.
  ///
  /// In lv, this message translates to:
  /// **'Русский'**
  String get languageRussian;

  /// No description provided for @unitKcal.
  ///
  /// In lv, this message translates to:
  /// **'kcal'**
  String get unitKcal;

  /// No description provided for @unitMl.
  ///
  /// In lv, this message translates to:
  /// **'ml'**
  String get unitMl;

  /// No description provided for @kcalPer100.
  ///
  /// In lv, this message translates to:
  /// **'kcal / 100 g'**
  String get kcalPer100;

  /// No description provided for @restChannel.
  ///
  /// In lv, this message translates to:
  /// **'Atpūtas taimeris'**
  String get restChannel;

  /// No description provided for @notifApproved.
  ///
  /// In lv, this message translates to:
  /// **'Tavs produkts \"{name}\" ir apstiprināts.'**
  String notifApproved(String name);

  /// No description provided for @notifRejected.
  ///
  /// In lv, this message translates to:
  /// **'Tavs produkts \"{name}\" ir noraidīts. Iemesls: {reason}'**
  String notifRejected(String name, String reason);

  /// No description provided for @kcalPerPortion.
  ///
  /// In lv, this message translates to:
  /// **'kcal porcijā'**
  String get kcalPerPortion;

  /// No description provided for @unitPortionAbout.
  ///
  /// In lv, this message translates to:
  /// **'Porcijas (≈{grams} g)'**
  String unitPortionAbout(int grams);

  /// No description provided for @weightEstimated.
  ///
  /// In lv, this message translates to:
  /// **'Ražotājs nenorāda porcijas svaru, tāpēc grami ir aptuveni. Vienas porcijas uzturvērtība ir no ražotāja.'**
  String get weightEstimated;

  /// No description provided for @photoNote.
  ///
  /// In lv, this message translates to:
  /// **'Piezīme par ēdienu (nav obligāta)'**
  String get photoNote;

  /// No description provided for @photoNoteHint.
  ///
  /// In lv, this message translates to:
  /// **'Piem., puse porcijas, cepts sviestā'**
  String get photoNoteHint;

  /// No description provided for @eatenPart.
  ///
  /// In lv, this message translates to:
  /// **'Cik daudz apēdi?'**
  String get eatenPart;

  /// No description provided for @eatenAll.
  ///
  /// In lv, this message translates to:
  /// **'Visu'**
  String get eatenAll;

  /// No description provided for @recognisedItems.
  ///
  /// In lv, this message translates to:
  /// **'Kas ir fotoattēlā'**
  String get recognisedItems;

  /// No description provided for @productFound.
  ///
  /// In lv, this message translates to:
  /// **'Atrasts produktu sarakstā'**
  String get productFound;

  /// No description provided for @productFoundHint.
  ///
  /// In lv, this message translates to:
  /// **'Šīs vērtības ir precīzākas nekā aplēse no foto.'**
  String get productFoundHint;

  /// No description provided for @notifOffer.
  ///
  /// In lv, this message translates to:
  /// **'Vai atgādināt par ēdienreizēm, ūdeni un treniņiem? Laikus vari mainīt jebkurā brīdī.'**
  String get notifOffer;

  /// No description provided for @notifBlocked.
  ///
  /// In lv, this message translates to:
  /// **'Atgādinājumi ir iestatīti, bet tālrunis tos nerāda, jo paziņojumi nav atļauti.'**
  String get notifBlocked;

  /// No description provided for @notifTurnOn.
  ///
  /// In lv, this message translates to:
  /// **'Ieslēgt'**
  String get notifTurnOn;

  /// No description provided for @notifAllow.
  ///
  /// In lv, this message translates to:
  /// **'Atļaut paziņojumus'**
  String get notifAllow;

  /// No description provided for @notifNotNow.
  ///
  /// In lv, this message translates to:
  /// **'Ne tagad'**
  String get notifNotNow;

  /// No description provided for @remindersSuggested.
  ///
  /// In lv, this message translates to:
  /// **'Pievienot ieteiktos'**
  String get remindersSuggested;

  /// No description provided for @notifTest.
  ///
  /// In lv, this message translates to:
  /// **'Nosūtīt izmēģinājuma paziņojumu'**
  String get notifTest;

  /// No description provided for @notifTestText.
  ///
  /// In lv, this message translates to:
  /// **'Paziņojumi darbojas.'**
  String get notifTestText;

  /// No description provided for @notifAutostart.
  ///
  /// In lv, this message translates to:
  /// **'Ja atgādinājumi nepienāk, kad lietotne ir aizvērta, ierīces iestatījumos atļauj MyTrainer automātisko palaišanu. Tas bieži vajadzīgs Xiaomi, Redmi un POCO tālruņos.'**
  String get notifAutostart;

  /// No description provided for @voiceFood.
  ///
  /// In lv, this message translates to:
  /// **'Pastāsti, ko ēdi'**
  String get voiceFood;

  /// No description provided for @voiceFoodExample.
  ///
  /// In lv, this message translates to:
  /// **'Piemēram: 200 grami vārītu rīsu un divas vārītas olas'**
  String get voiceFoodExample;

  /// No description provided for @voiceSet.
  ///
  /// In lv, this message translates to:
  /// **'Ar balsi'**
  String get voiceSet;

  /// No description provided for @voiceSetExample.
  ///
  /// In lv, this message translates to:
  /// **'Piemēram: 80 kilogrami, 8 reizes'**
  String get voiceSetExample;

  /// No description provided for @voiceSetUnclear.
  ///
  /// In lv, this message translates to:
  /// **'Neizdevās saprast svaru un atkārtojumus.'**
  String get voiceSetUnclear;

  /// No description provided for @voiceMarkDone.
  ///
  /// In lv, this message translates to:
  /// **'Izpildīts'**
  String get voiceMarkDone;

  /// No description provided for @voiceListening.
  ///
  /// In lv, this message translates to:
  /// **'Klausos…'**
  String get voiceListening;

  /// No description provided for @voiceType.
  ///
  /// In lv, this message translates to:
  /// **'Pieskaries mikrofonam vai raksti'**
  String get voiceType;

  /// No description provided for @voiceSpeak.
  ///
  /// In lv, this message translates to:
  /// **'Runāt'**
  String get voiceSpeak;

  /// No description provided for @voiceStop.
  ///
  /// In lv, this message translates to:
  /// **'Beigt klausīties'**
  String get voiceStop;

  /// No description provided for @voiceContinue.
  ///
  /// In lv, this message translates to:
  /// **'Turpināt'**
  String get voiceContinue;

  /// No description provided for @voiceNote.
  ///
  /// In lv, this message translates to:
  /// **'Runu tekstā pārvērš telefona runas pakalpojums. Ierakstus mēs nesaņemam.'**
  String get voiceNote;

  /// No description provided for @voiceNoPermission.
  ///
  /// In lv, this message translates to:
  /// **'Nav piekļuves mikrofonam. Atļauj to ierīces iestatījumos vai raksti.'**
  String get voiceNoPermission;

  /// No description provided for @voiceNoLanguage.
  ///
  /// In lv, this message translates to:
  /// **'Šī telefona runas pakalpojums neatbalsta lietotnes valodu. Vari rakstīt.'**
  String get voiceNoLanguage;

  /// No description provided for @voiceNothing.
  ///
  /// In lv, this message translates to:
  /// **'Neko neizdevās sadzirdēt. Mēģini vēlreiz vai raksti.'**
  String get voiceNothing;

  /// No description provided for @voiceUnavailable.
  ///
  /// In lv, this message translates to:
  /// **'Runas atpazīšana šajā telefonā nav pieejama. Vari rakstīt.'**
  String get voiceUnavailable;

  /// No description provided for @voiceCheck.
  ///
  /// In lv, this message translates to:
  /// **'Pārbaudi pirms saglabāšanas'**
  String get voiceCheck;

  /// No description provided for @voiceHeard.
  ///
  /// In lv, this message translates to:
  /// **'Sadzirdēts:'**
  String get voiceHeard;

  /// No description provided for @voiceFromList.
  ///
  /// In lv, this message translates to:
  /// **'Produktu saraksts'**
  String get voiceFromList;

  /// No description provided for @voiceEstimate.
  ///
  /// In lv, this message translates to:
  /// **'MI novērtējums'**
  String get voiceEstimate;

  /// No description provided for @voiceChoose.
  ///
  /// In lv, this message translates to:
  /// **'Izvēlies produktu'**
  String get voiceChoose;

  /// No description provided for @voiceNoFood.
  ///
  /// In lv, this message translates to:
  /// **'Tekstā neizdevās atrast ēdienu. Pasaki to citādi.'**
  String get voiceNoFood;

  /// No description provided for @privacyVoiceTitle.
  ///
  /// In lv, this message translates to:
  /// **'Balss'**
  String get privacyVoiceTitle;

  /// No description provided for @privacyVoice.
  ///
  /// In lv, this message translates to:
  /// **'Kad pieskaries mikrofonam, runu tekstā pārvērš tava telefona runas pakalpojums, parasti Google, saskaņā ar savu privātuma politiku. Balss ierakstus mēs nesaņemam un neglabājam. Vienkāršus teikumus par ēdienu un treniņiem lietotne saprot pati. Ja neizdodas, teikuma tekstu nosūtām Anthropic mākslīgā intelekta pakalpojumam Claude; Anthropic to parasti dzēš 30 dienu laikā. Tāpat notiek ar uzrakstītu treniņa aprakstu.'**
  String get privacyVoice;

  /// No description provided for @logWorkout.
  ///
  /// In lv, this message translates to:
  /// **'Pierakstīt pabeigtu treniņu'**
  String get logWorkout;

  /// No description provided for @logText.
  ///
  /// In lv, this message translates to:
  /// **'Apraksti treniņu'**
  String get logText;

  /// No description provided for @logTextExample.
  ///
  /// In lv, this message translates to:
  /// **'Piemēram: spiešana guļus 3x8 80 kg, pietupieni 5x5 100'**
  String get logTextExample;

  /// No description provided for @logTextUnclear.
  ///
  /// In lv, this message translates to:
  /// **'Neizdevās saprast tekstu. Pasaki vai uzraksti vingrinājumu un atkārtojumus vēlreiz.'**
  String get logTextUnclear;

  /// No description provided for @logRead.
  ///
  /// In lv, this message translates to:
  /// **'Nolasīt tekstu'**
  String get logRead;

  /// No description provided for @logChoose.
  ///
  /// In lv, this message translates to:
  /// **'Kurš vingrinājums tas bija?'**
  String get logChoose;

  /// No description provided for @logUnknown.
  ///
  /// In lv, this message translates to:
  /// **'Vispirms izvēlies vingrinājumus atlikušajām rindām.'**
  String get logUnknown;

  /// No description provided for @logDuration.
  ///
  /// In lv, this message translates to:
  /// **'Ilgums, min'**
  String get logDuration;

  /// No description provided for @logSave.
  ///
  /// In lv, this message translates to:
  /// **'Saglabāt treniņu'**
  String get logSave;

  /// No description provided for @adLabel.
  ///
  /// In lv, this message translates to:
  /// **'Reklāma'**
  String get adLabel;

  /// No description provided for @adSample.
  ///
  /// In lv, this message translates to:
  /// **'Reklāmas vietas paraugs'**
  String get adSample;

  /// No description provided for @adRemove.
  ///
  /// In lv, this message translates to:
  /// **'Noņemt reklāmas'**
  String get adRemove;

  /// No description provided for @premiumPerMonth.
  ///
  /// In lv, this message translates to:
  /// **'mēnesī'**
  String get premiumPerMonth;

  /// No description provided for @premiumTeaser.
  ///
  /// In lv, this message translates to:
  /// **'Treniņu analīze, vairāk ēdiena foto un bez reklāmām'**
  String get premiumTeaser;

  /// No description provided for @premiumUntil.
  ///
  /// In lv, this message translates to:
  /// **'Premium līdz {date}'**
  String premiumUntil(String date);

  /// No description provided for @planFree.
  ///
  /// In lv, this message translates to:
  /// **'Bezmaksas'**
  String get planFree;

  /// No description provided for @planPhotos.
  ///
  /// In lv, this message translates to:
  /// **'Ēdiena foto dienā ar MI'**
  String get planPhotos;

  /// No description provided for @planSearch.
  ///
  /// In lv, this message translates to:
  /// **'Meklēšana, svītrkodi un dienasgrāmata'**
  String get planSearch;

  /// No description provided for @planTraining.
  ///
  /// In lv, this message translates to:
  /// **'Treniņi, gatavās un savas programmas, balss'**
  String get planTraining;

  /// No description provided for @premiumDemo.
  ///
  /// In lv, this message translates to:
  /// **'Demonstrācija: maksājuma nav, karte nav vajadzīga. Ieslēdzas uz vienu mēnesi un pati nepagarinās.'**
  String get premiumDemo;

  /// No description provided for @premiumStart.
  ///
  /// In lv, this message translates to:
  /// **'Izmēģināt Premium (demo)'**
  String get premiumStart;

  /// No description provided for @premiumStarted.
  ///
  /// In lv, this message translates to:
  /// **'Premium ir ieslēgts.'**
  String get premiumStarted;

  /// No description provided for @premiumEnded.
  ///
  /// In lv, this message translates to:
  /// **'Premium ir izslēgts.'**
  String get premiumEnded;

  /// No description provided for @privacyPremiumTitle.
  ///
  /// In lv, this message translates to:
  /// **'Premium un reklāmas'**
  String get privacyPremiumTitle;

  /// No description provided for @privacyPremium.
  ///
  /// In lv, this message translates to:
  /// **'Bezmaksas versijā redzami reklāmas vietu paraugi. Lietotnē nav reklāmu tīklu, un tiem dati netiek sūtīti. Premium pašlaik ir demonstrācija: maksājumu datus neprasām un glabājam tikai plāna sākumu un beigas.'**
  String get privacyPremium;

  /// No description provided for @planAds.
  ///
  /// In lv, this message translates to:
  /// **'Reklāmas'**
  String get planAds;

  /// No description provided for @subManage.
  ///
  /// In lv, this message translates to:
  /// **'Pārvaldīt abonementu'**
  String get subManage;

  /// No description provided for @subPlan.
  ///
  /// In lv, this message translates to:
  /// **'Tavs plāns'**
  String get subPlan;

  /// No description provided for @subSince.
  ///
  /// In lv, this message translates to:
  /// **'Sākts'**
  String get subSince;

  /// No description provided for @subUntil.
  ///
  /// In lv, this message translates to:
  /// **'Derīgs līdz'**
  String get subUntil;

  /// No description provided for @subRenewal.
  ///
  /// In lv, this message translates to:
  /// **'Pagarināšana'**
  String get subRenewal;

  /// No description provided for @subRenewalOff.
  ///
  /// In lv, this message translates to:
  /// **'Nepagarinās'**
  String get subRenewalOff;

  /// No description provided for @subPayment.
  ///
  /// In lv, this message translates to:
  /// **'Maksājums'**
  String get subPayment;

  /// No description provided for @subPaymentDemo.
  ///
  /// In lv, this message translates to:
  /// **'Demonstrācija, bez maksas'**
  String get subPaymentDemo;

  /// No description provided for @subPhotosToday.
  ///
  /// In lv, this message translates to:
  /// **'Ēdiena foto šodien'**
  String get subPhotosToday;

  /// No description provided for @subCompare.
  ///
  /// In lv, this message translates to:
  /// **'Salīdzināt plānus'**
  String get subCompare;

  /// No description provided for @subSeePremium.
  ///
  /// In lv, this message translates to:
  /// **'Apskatīt Premium'**
  String get subSeePremium;

  /// No description provided for @subCancel.
  ///
  /// In lv, this message translates to:
  /// **'Atcelt abonementu'**
  String get subCancel;

  /// No description provided for @subCancelConfirm.
  ///
  /// In lv, this message translates to:
  /// **'Vai atcelt Premium? Tā kā šī ir demonstrācija, plāns beigsies uzreiz.'**
  String get subCancelConfirm;

  /// No description provided for @ownPrograms.
  ///
  /// In lv, this message translates to:
  /// **'Manas programmas'**
  String get ownPrograms;

  /// No description provided for @ownProgramsNone.
  ///
  /// In lv, this message translates to:
  /// **'Saliec savu treniņu: izvēlies vingrinājumus, piegājienus un atkārtojumus.'**
  String get ownProgramsNone;

  /// No description provided for @ownProgramAdd.
  ///
  /// In lv, this message translates to:
  /// **'Izveidot programmu'**
  String get ownProgramAdd;

  /// No description provided for @ownProgramsFull.
  ///
  /// In lv, this message translates to:
  /// **'Var saglabāt līdz 30 savām programmām.'**
  String get ownProgramsFull;

  /// No description provided for @readyPrograms.
  ///
  /// In lv, this message translates to:
  /// **'Gatavās programmas'**
  String get readyPrograms;

  /// No description provided for @discard.
  ///
  /// In lv, this message translates to:
  /// **'Atmest'**
  String get discard;

  /// No description provided for @discardChanges.
  ///
  /// In lv, this message translates to:
  /// **'Vai aizvērt, nesaglabājot izmaiņas?'**
  String get discardChanges;

  /// No description provided for @removeSetShort.
  ///
  /// In lv, this message translates to:
  /// **'Noņemt'**
  String get removeSetShort;

  /// No description provided for @showRpe.
  ///
  /// In lv, this message translates to:
  /// **'Rādīt RPE (piepūli)'**
  String get showRpe;

  /// No description provided for @anaTitle.
  ///
  /// In lv, this message translates to:
  /// **'Treniņu analīze'**
  String get anaTitle;

  /// No description provided for @anaTeaser.
  ///
  /// In lv, this message translates to:
  /// **'Redzi, kuras muskuļu grupas atpaliek un kuros vingrinājumos kļūsti stiprāks.'**
  String get anaTeaser;

  /// No description provided for @anaSample.
  ///
  /// In lv, this message translates to:
  /// **'Paraugs'**
  String get anaSample;

  /// No description provided for @anaMuscles.
  ///
  /// In lv, this message translates to:
  /// **'Piegājieni nedēļā'**
  String get anaMuscles;

  /// No description provided for @anaMusclesHint.
  ///
  /// In lv, this message translates to:
  /// **'Vidēji pēdējās 4 nedēļās. Svītriņa rāda 4 nedēļas pirms tam.'**
  String get anaMusclesHint;

  /// No description provided for @anaLeast.
  ///
  /// In lv, this message translates to:
  /// **'Vismazāk trenēts: {muscle}'**
  String anaLeast(String muscle);

  /// No description provided for @anaGains.
  ///
  /// In lv, this message translates to:
  /// **'Spēka izmaiņas 90 dienās'**
  String get anaGains;

  /// No description provided for @anaGainsHint.
  ///
  /// In lv, this message translates to:
  /// **'Aprēķinātais maksimālais svars (1RM) pirmajā un pēdējā treniņu dienā.'**
  String get anaGainsHint;

  /// No description provided for @anaRecords.
  ///
  /// In lv, this message translates to:
  /// **'Labākie piegājieni'**
  String get anaRecords;

  /// No description provided for @anaNone.
  ///
  /// In lv, this message translates to:
  /// **'Analīze parādīsies pēc pirmajiem pierakstītajiem treniņiem.'**
  String get anaNone;

  /// No description provided for @premiumPerDay.
  ///
  /// In lv, this message translates to:
  /// **'Apmēram {price} dienā'**
  String premiumPerDay(String price);

  /// No description provided for @planAdsYes.
  ///
  /// In lv, this message translates to:
  /// **'Ir'**
  String get planAdsYes;

  /// No description provided for @planAdsNo.
  ///
  /// In lv, this message translates to:
  /// **'Nav'**
  String get planAdsNo;

  /// No description provided for @planIncluded.
  ///
  /// In lv, this message translates to:
  /// **'Iekļauts'**
  String get planIncluded;

  /// No description provided for @planNotIncluded.
  ///
  /// In lv, this message translates to:
  /// **'Nav iekļauts'**
  String get planNotIncluded;

  /// No description provided for @voiceAsking.
  ///
  /// In lv, this message translates to:
  /// **'Precizēju ar MI…'**
  String get voiceAsking;

  /// No description provided for @ovTitle.
  ///
  /// In lv, this message translates to:
  /// **'Progresīvā pārslodze'**
  String get ovTitle;

  /// No description provided for @ovTeaser.
  ///
  /// In lv, this message translates to:
  /// **'Svars, piegājieni un atkārtojumi nākamajiem četriem treniņiem pēc taviem rezultātiem.'**
  String get ovTeaser;

  /// No description provided for @ovHint.
  ///
  /// In lv, this message translates to:
  /// **'Tā būs, ja izpildīsi visus piegājienus. Pēc katra treniņa plāns tiek aprēķināts no jauna.'**
  String get ovHint;

  /// No description provided for @ovUp.
  ///
  /// In lv, this message translates to:
  /// **'Laiks lielākam svaram.'**
  String get ovUp;

  /// No description provided for @ovGrow.
  ///
  /// In lv, this message translates to:
  /// **'Turpini: vispirms vairāk atkārtojumu, tad vairāk svara.'**
  String get ovGrow;

  /// No description provided for @ovStalled.
  ///
  /// In lv, this message translates to:
  /// **'Trīs treniņus spēks nav audzis. Pievieno vienu piegājienu.'**
  String get ovStalled;

  /// No description provided for @ovStalledKeep.
  ///
  /// In lv, this message translates to:
  /// **'Trīs treniņus spēks nav audzis. Paturi svaru, līdz izdodas visi atkārtojumi.'**
  String get ovStalledKeep;

  /// No description provided for @ovLighter.
  ///
  /// In lv, this message translates to:
  /// **'Divreiz pietrūka atkārtojumu. Samazini svaru un audzē no jauna.'**
  String get ovLighter;

  /// No description provided for @ovNone.
  ///
  /// In lv, this message translates to:
  /// **'Plāns parādīsies pēc pirmā treniņa ar svaru.'**
  String get ovNone;

  /// No description provided for @ovStep.
  ///
  /// In lv, this message translates to:
  /// **'{n}. treniņš'**
  String ovStep(int n);

  /// No description provided for @quickAdd.
  ///
  /// In lv, this message translates to:
  /// **'Pievienot vēlreiz: {name}'**
  String quickAdd(String name);

  /// No description provided for @quickAdded.
  ///
  /// In lv, this message translates to:
  /// **'Pievienots: {name}'**
  String quickAdded(String name);

  /// No description provided for @oftenAt.
  ///
  /// In lv, this message translates to:
  /// **'{meal}: biežāk lietotie'**
  String oftenAt(String meal);

  /// No description provided for @sameAsYesterday.
  ///
  /// In lv, this message translates to:
  /// **'Tāpat kā vakar'**
  String get sameAsYesterday;

  /// No description provided for @sameAsDayBefore.
  ///
  /// In lv, this message translates to:
  /// **'Tāpat kā iepriekšējā dienā'**
  String get sameAsDayBefore;

  /// No description provided for @setDeleted.
  ///
  /// In lv, this message translates to:
  /// **'Piegājiens izdzēsts.'**
  String get setDeleted;

  /// No description provided for @exerciseDeleted.
  ///
  /// In lv, this message translates to:
  /// **'Vingrinājums noņemts.'**
  String get exerciseDeleted;

  /// No description provided for @workoutDeleted.
  ///
  /// In lv, this message translates to:
  /// **'Treniņš izdzēsts.'**
  String get workoutDeleted;

  /// No description provided for @deleteWorkout.
  ///
  /// In lv, this message translates to:
  /// **'Dzēst treniņu'**
  String get deleteWorkout;

  /// No description provided for @recapLast.
  ///
  /// In lv, this message translates to:
  /// **'Pagājusī nedēļa'**
  String get recapLast;

  /// No description provided for @recapThis.
  ///
  /// In lv, this message translates to:
  /// **'Šī nedēļa'**
  String get recapThis;

  /// No description provided for @recapWorkouts.
  ///
  /// In lv, this message translates to:
  /// **'Treniņi'**
  String get recapWorkouts;

  /// No description provided for @recapKcal.
  ///
  /// In lv, this message translates to:
  /// **'Kcal dienā'**
  String get recapKcal;

  /// No description provided for @recapOnTarget.
  ///
  /// In lv, this message translates to:
  /// **'Dienas mērķī'**
  String get recapOnTarget;

  /// No description provided for @recapBest.
  ///
  /// In lv, this message translates to:
  /// **'Labākais piegājiens'**
  String get recapBest;

  /// No description provided for @recapRecord.
  ///
  /// In lv, this message translates to:
  /// **'Jauns rekords'**
  String get recapRecord;

  /// No description provided for @firstFood.
  ///
  /// In lv, this message translates to:
  /// **'Pieraksti pirmo ēdienu'**
  String get firstFood;

  /// No description provided for @firstFoodText.
  ///
  /// In lv, this message translates to:
  /// **'Atrodi to sarakstā, pasaki balsī vai nofotografē.'**
  String get firstFoodText;

  /// No description provided for @firstWorkout.
  ///
  /// In lv, this message translates to:
  /// **'Sāc ar gatavu programmu'**
  String get firstWorkout;

  /// No description provided for @firstWorkoutText.
  ///
  /// In lv, this message translates to:
  /// **'Vingrinājumi un piegājieni jau ir salikti.'**
  String get firstWorkoutText;

  /// No description provided for @firstWorkoutAction.
  ///
  /// In lv, this message translates to:
  /// **'Atvērt iesācēju programmu'**
  String get firstWorkoutAction;

  /// No description provided for @firstProgress.
  ///
  /// In lv, this message translates to:
  /// **'Šeit redzēsi savu progresu'**
  String get firstProgress;

  /// No description provided for @firstProgressText.
  ///
  /// In lv, this message translates to:
  /// **'Sāc ar svaru. Pēc otrā ieraksta parādīsies līkne.'**
  String get firstProgressText;

  /// No description provided for @introTitle.
  ///
  /// In lv, this message translates to:
  /// **'Iepazīšanās ar lietotni'**
  String get introTitle;

  /// No description provided for @introSkip.
  ///
  /// In lv, this message translates to:
  /// **'Izlaist'**
  String get introSkip;

  /// No description provided for @introNext.
  ///
  /// In lv, this message translates to:
  /// **'Tālāk'**
  String get introNext;

  /// No description provided for @introStart.
  ///
  /// In lv, this message translates to:
  /// **'Sākt'**
  String get introStart;

  /// No description provided for @introFood.
  ///
  /// In lv, this message translates to:
  /// **'Pasaki, ko apēdi'**
  String get introFood;

  /// No description provided for @introFoodText.
  ///
  /// In lv, this message translates to:
  /// **'Vai nofotografē, vai noskenē. Kalorijas saskaitīs lietotne.'**
  String get introFoodText;

  /// No description provided for @introTraining.
  ///
  /// In lv, this message translates to:
  /// **'Katru reizi mazliet vairāk'**
  String get introTraining;

  /// No description provided for @introTrainingText.
  ///
  /// In lv, this message translates to:
  /// **'Lietotne iesaka svaru nākamajam treniņam.'**
  String get introTrainingText;

  /// No description provided for @introProgress.
  ///
  /// In lv, this message translates to:
  /// **'Redzi savu progresu'**
  String get introProgress;

  /// No description provided for @introProgressText.
  ///
  /// In lv, this message translates to:
  /// **'Svars, spēks un uzturs vienuviet, arī bez interneta.'**
  String get introProgressText;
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
      <String>['en', 'lv', 'ru'].contains(locale.languageCode);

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
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
