// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Latvian (`lv`).
class AppLocalizationsLv extends AppLocalizations {
  AppLocalizationsLv([String locale = 'lv']) : super(locale);

  @override
  String get appTitle => 'MyTrainer';

  @override
  String get email => 'E-pasta adrese';

  @override
  String get password => 'Parole';

  @override
  String get passwordRepeat => 'Paroles atkārtojums';

  @override
  String get username => 'Lietotājvārds';

  @override
  String get signIn => 'Pieslēgties';

  @override
  String get signUp => 'Reģistrēties';

  @override
  String get createAccount => 'Izveidot kontu';

  @override
  String get noAccount => 'Nav konta? Reģistrējies';

  @override
  String get haveAccount => 'Jau ir konts? Pieslēdzies';

  @override
  String get forgotPassword => 'Aizmirsi paroli?';

  @override
  String get resetPasswordTitle => 'Paroles atjaunošana';

  @override
  String get resetPasswordIntro =>
      'Ievadi savu e-pasta adresi, un mēs nosūtīsim paroles atjaunošanas saiti.';

  @override
  String get sendResetLink => 'Nosūtīt saiti';

  @override
  String get signUpCheckEmail =>
      'Konts izveidots. Apstiprini e-pasta adresi ar saiti, ko nosūtījām, un tad pieslēdzies.';

  @override
  String get cancel => 'Atcelt';

  @override
  String get save => 'Saglabāt';

  @override
  String get retry => 'Mēģināt vēlreiz';

  @override
  String get close => 'Aizvērt';

  @override
  String get delete => 'Dzēst';

  @override
  String get yes => 'Jā';

  @override
  String get no => 'Nē';

  @override
  String get notSet => 'Nav norādīts';

  @override
  String get profile => 'Profils';

  @override
  String get editProfile => 'Labot profilu';

  @override
  String get completeProfileTitle => 'Aizpildi profilu';

  @override
  String get completeProfileIntro =>
      'Lai aprēķinātu tavus uztura mērķus, mums vajag dažus datus par tevi. Tos varēsi mainīt jebkurā laikā.';

  @override
  String get personalData => 'Personas dati';

  @override
  String get gender => 'Dzimums';

  @override
  String get genderMale => 'Vīrietis';

  @override
  String get genderFemale => 'Sieviete';

  @override
  String get birthDate => 'Dzimšanas datums';

  @override
  String ageYears(int years) {
    return '$years g.';
  }

  @override
  String get height => 'Augums';

  @override
  String get weight => 'Ķermeņa svars';

  @override
  String get activityLevel => 'Fiziskās aktivitātes līmenis';

  @override
  String get activityLow => 'Zems';

  @override
  String get activityModerate => 'Vidējs';

  @override
  String get activityHigh => 'Augsts';

  @override
  String get activityVeryHigh => 'Ļoti augsts';

  @override
  String get weightGoal => 'Svara mērķis';

  @override
  String get goalLose => 'Samazināt svaru';

  @override
  String get goalMaintain => 'Uzturēt svaru';

  @override
  String get goalGain => 'Palielināt svaru';

  @override
  String get workoutsPerWeek => 'Plānoto treniņu skaits nedēļā';

  @override
  String get leaderboardConsent => 'Piekrišana dalībai rezultātu tabulā';

  @override
  String get leaderboardConsentHint =>
      'Tavs lietotājvārds un disciplīnas indekss būs redzams citiem lietotājiem.';

  @override
  String get unitCm => 'cm';

  @override
  String get unitKg => 'kg';

  @override
  String get nutritionGoals => 'Uztura mērķi';

  @override
  String get nutritionGoalsNone =>
      'Mērķi tiks aprēķināti pēc profila saglabāšanas.';

  @override
  String kcalValue(int value) {
    return '$value kcal';
  }

  @override
  String gramsValue(int value) {
    return '$value g';
  }

  @override
  String mlValue(int value) {
    return '$value ml';
  }

  @override
  String get energy => 'Enerģētiskā vērtība';

  @override
  String get protein => 'Olbaltumvielas';

  @override
  String get carbs => 'Ogļhidrāti';

  @override
  String get fat => 'Tauki';

  @override
  String get water => 'Ūdens';

  @override
  String get settings => 'Iestatījumi';

  @override
  String get language => 'Valoda';

  @override
  String get languageLatvian => 'Latviešu';

  @override
  String get languageEnglish => 'English';

  @override
  String get account => 'Konts';

  @override
  String get changePassword => 'Mainīt paroli';

  @override
  String get currentPassword => 'Pašreizējā parole';

  @override
  String get newPassword => 'Jaunā parole';

  @override
  String get signOut => 'Izrakstīties';

  @override
  String get deleteAccount => 'Dzēst kontu';

  @override
  String get deleteAccountConfirm => 'Vai tiešām dzēst kontu un visus datus?';

  @override
  String get deleteAccountWarning => 'Šo darbību nevar atsaukt.';

  @override
  String get roleModerator => 'Moderators';

  @override
  String get roleAdmin => 'Administrators';

  @override
  String get profileSaved => 'Profils saglabāts.';

  @override
  String get profileSavedGoalsUpdated =>
      'Profils saglabāts. Uztura mērķi pārrēķināti.';

  @override
  String get passwordChanged => 'Parole nomainīta.';

  @override
  String homeGreeting(String username) {
    return 'Sveiki, $username!';
  }

  @override
  String get homeTodayGoals => 'Tavi dienas mērķi';

  @override
  String get dbDemo => 'Datubāzes demo';

  @override
  String errField(String field, String rule) {
    return 'Lauks “$field” aizpildīts nepareizi: $rule.';
  }

  @override
  String get ruleRequired => 'obligāts lauks';

  @override
  String get ruleEmail =>
      'jāatbilst formātam vārds@domēns.lv, bez atstarpēm, līdz 100 rakstzīmēm';

  @override
  String get rulePassword =>
      '8–64 rakstzīmes bez atstarpēm, vismaz viens lielais burts, viens mazais burts un viens cipars';

  @override
  String get rulePasswordMatch => 'parolēm jāsakrīt';

  @override
  String get ruleUsername =>
      '3–20 rakstzīmes; atļauti burti, cipari, punkts un pasvītra';

  @override
  String get ruleAge => 'lietotājam jābūt no 14 līdz 100 gadu vecumam';

  @override
  String ruleIntRange(int min, int max) {
    return 'vesels skaitlis no $min līdz $max';
  }

  @override
  String get ruleWeight =>
      'skaitlis no 30,0 līdz 300,0 ar ne vairāk kā vienu zīmi aiz komata';

  @override
  String get ruleCurrentPassword => 'parole nav pareiza';

  @override
  String get errTaken =>
      'Konts ar šādu e-pasta adresi vai lietotājvārdu jau pastāv.';

  @override
  String get errBadLogin => 'Nepareiza e-pasta adrese vai parole.';

  @override
  String errBlocked(String reason) {
    return 'Jūsu konts ir bloķēts. Iemesls: $reason.';
  }

  @override
  String get errEmailNotConfirmed =>
      'E-pasta adrese vēl nav apstiprināta. Atver saiti, ko nosūtījām uz tavu e-pastu.';

  @override
  String get errNoPermission => 'Jums nav tiesību veikt šo darbību.';

  @override
  String get errServer => 'Serveris neatbild. Mēģiniet vēlreiz vēlāk.';

  @override
  String get msgResetSent =>
      'Ja konts ar šo e-pasta adresi pastāv, uz to ir nosūtīta paroles atjaunošanas saite.';

  @override
  String get errLoadProfile => 'Neizdevās ielādēt profilu.';
}
