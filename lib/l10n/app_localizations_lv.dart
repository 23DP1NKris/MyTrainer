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
    return '$years g.';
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

  @override
  String get navNutrition => 'Uzturs';

  @override
  String get navTraining => 'Treniņi';

  @override
  String get navProgress => 'Progress';

  @override
  String get navScan => 'Fotografēt ēdienu vai skenēt svītrkodu';

  @override
  String get offline => 'Nav savienojuma. Dati saglabāti telefonā.';

  @override
  String get today => 'Šodien';

  @override
  String get yesterday => 'Vakar';

  @override
  String get previousDay => 'Iepriekšējā diena';

  @override
  String get nextDay => 'Nākamā diena';

  @override
  String get kcalLeft => 'kcal atlikušas';

  @override
  String get kcalOver => 'kcal pārsniegtas';

  @override
  String eatenOfGoal(String eaten, String goal) {
    return '$eaten no $goal kcal';
  }

  @override
  String get targetZone => 'Mērķa zona';

  @override
  String get inTargetZone => 'Mērķa zonā';

  @override
  String get searchProducts => 'Meklēt produktu';

  @override
  String get scanBarcode => 'Skenēt svītrkodu';

  @override
  String get mealBreakfast => 'Brokastis';

  @override
  String get mealLunch => 'Pusdienas';

  @override
  String get mealDinner => 'Vakariņas';

  @override
  String get mealSnack => 'Uzkodas';

  @override
  String get meal => 'Ēdienreize';

  @override
  String addTo(String meal) {
    return 'Pievienot: $meal';
  }

  @override
  String get addProduct => 'Pievienot produktu';

  @override
  String get addWaterQuick => '+250 ml';

  @override
  String get addWaterCustom => 'Cits daudzums';

  @override
  String get waterEntries => 'Ūdens ieraksti';

  @override
  String get waterNone => 'Šajā dienā ūdens vēl nav reģistrēts.';

  @override
  String get amountMl => 'Daudzums, ml';

  @override
  String get add => 'Pievienot';

  @override
  String get entryDeleted => 'Ieraksts izdzēsts.';

  @override
  String get undo => 'Atsaukt';

  @override
  String get edit => 'Labot';

  @override
  String get portionsShort => 'porc.';

  @override
  String get recentProducts => 'Nesen lietotie';

  @override
  String get recentNone =>
      'Šeit parādīsies produkti, ko esi pievienojis dienasgrāmatai. Sāc ar meklēšanu.';

  @override
  String get searchHint => 'Nosaukums vai ražotājs';

  @override
  String get msgProductNotFound =>
      'Produkts nav atrasts. Vai vēlaties to pievienot?';

  @override
  String msgBarcodeNotFound(String code) {
    return 'Produkts ar svītrkodu $code nav atrasts. Pievienojiet to datubāzei.';
  }

  @override
  String get msgNeedsInternet =>
      'Šai funkcijai nepieciešams interneta savienojums.';

  @override
  String get offlineResults =>
      'Nav interneta. Rāda šajā telefonā lietotos produktus.';

  @override
  String get allCategories => 'Visas kategorijas';

  @override
  String get catDairy => 'Piena produkti';

  @override
  String get catMeatFish => 'Gaļa un zivis';

  @override
  String get catGrains => 'Graudaugi un maize';

  @override
  String get catVegFruit => 'Dārzeņi un augļi';

  @override
  String get catDrinks => 'Dzērieni';

  @override
  String get catSweets => 'Saldumi un uzkodas';

  @override
  String get catReady => 'Gatavie ēdieni';

  @override
  String get catOther => 'Citi';

  @override
  String get per100 => '100 g';

  @override
  String get amount => 'Daudzums';

  @override
  String get unitG => 'g';

  @override
  String unitPortion(int grams) {
    return 'Porcijas ($grams g)';
  }

  @override
  String get addToDiary => 'Pievienot dienasgrāmatai';

  @override
  String get saveChanges => 'Saglabāt izmaiņas';

  @override
  String get ruleAmountG =>
      'no 1 līdz 5000 gramiem, ar ne vairāk kā vienu zīmi aiz komata';

  @override
  String get ruleAmountPortion =>
      'no 0,5 līdz 20 porcijām, ar ne vairāk kā vienu zīmi aiz komata';

  @override
  String get pendingApproval => 'Gaida apstiprinājumu';

  @override
  String get newProduct => 'Jauns produkts';

  @override
  String get productName => 'Produkta nosaukums';

  @override
  String get manufacturer => 'Ražotājs';

  @override
  String get barcode => 'Svītrkods';

  @override
  String get category => 'Kategorija';

  @override
  String get servingSize => 'Porcijas lielums, g';

  @override
  String get energyKcal => 'Enerģētiskā vērtība, kcal';

  @override
  String get optionalField => 'nav obligāts';

  @override
  String get nutritionPer100 => 'Uzturvērtība 100 gramos';

  @override
  String get submitProduct => 'Iesniegt pārbaudei';

  @override
  String get newProductIntro =>
      'Produktu varēsi lietot uzreiz. Citi to redzēs pēc moderatora pārbaudes.';

  @override
  String get errBarcode =>
      'Svītrkods nav derīgs. Pārbaudiet ievadītos ciparus.';

  @override
  String get errMacroSum =>
      'Olbaltumvielu, ogļhidrātu un tauku summa nevar pārsniegt 100 g.';

  @override
  String get msgProductSubmitted => 'Produkts nosūtīts moderatora pārbaudei.';

  @override
  String ruleDecimal(String min, String max) {
    return 'skaitlis no $min līdz $max ar ne vairāk kā vienu zīmi aiz komata';
  }

  @override
  String ruleLength(int min, int max) {
    return 'no $min līdz $max rakstzīmēm';
  }

  @override
  String get ruleProductText =>
      'atļauti burti, cipari, atstarpes un simboli , . - % ( )';

  @override
  String get scanFood => 'Ēdiena foto';

  @override
  String get scanTitleFood => 'Nofotografē ēdienu no augšas';

  @override
  String get scanTitleBarcode => 'Tēmē uz svītrkodu';

  @override
  String get fromGallery => 'Izvēlēties no galerijas';

  @override
  String get takePhoto => 'Uzņemt fotoattēlu';

  @override
  String get enterBarcode => 'Ievadīt svītrkodu';

  @override
  String get flash => 'Zibspuldze';

  @override
  String get cameraDenied =>
      'Nav piekļuves kamerai. Atļauj to ierīces iestatījumos.';

  @override
  String get openSettings => 'Atvērt iestatījumus';

  @override
  String get recognising => 'Atpazīst ēdienu…';

  @override
  String get recognitionTitle => 'Ēdiena atpazīšana';

  @override
  String get recognisedFood => 'Atpazītais ēdiens';

  @override
  String aiConfidence(int percent) {
    return 'MI ticamība: $percent %';
  }

  @override
  String get aiApproximate =>
      'Vērtības ir aptuvenas. Pirms saglabāšanas tās var labot.';

  @override
  String get aiLowConfidence =>
      'Novērtējuma ticamība ir zema. Lūdzu, pārbaudiet un labojiet vērtības.';

  @override
  String get errNotRecognised =>
      'Ēdienu neizdevās atpazīt. Uzņemiet fotoattēlu vēlreiz vai pievienojiet produktu manuāli.';

  @override
  String errAiLimit(String limit) {
    return 'Sasniegts šodienas ēdiena atpazīšanas limits ($limit). Mēģiniet rīt.';
  }

  @override
  String get errPhotoFormat =>
      'Fotoattēla formāts nav atbalstīts vai fails ir lielāks par 10 MB.';

  @override
  String get aiNotReady => 'Ēdiena atpazīšana serverī vēl nav ieslēgta.';

  @override
  String get editGoals => 'Labot uztura mērķus';

  @override
  String get waterGoal => 'Ūdens mērķis, ml';

  @override
  String goalsFromMacros(String kcal) {
    return 'No uzturvielām: $kcal kcal';
  }

  @override
  String msgGoalsMismatch(String kcal) {
    return 'Uzturvielu kopējā enerģētiskā vērtība ($kcal kcal) atšķiras no dienas mērķa. Vai tiešām saglabāt?';
  }

  @override
  String get msgSaved => 'Dati saglabāti.';

  @override
  String get useCalculated => 'Izmantot aprēķinātos';

  @override
  String get energyShort => 'Enerģija, kcal';

  @override
  String get weekdaysShort => 'P,O,T,C,Pk,S,Sv';

  @override
  String get trainingTitle => 'Treniņi';

  @override
  String get workoutsThisWeek => 'Šonedēļ';

  @override
  String workoutsOfPlan(int done, int plan) {
    return '$done no $plan treniņiem';
  }

  @override
  String get startFreeWorkout => 'Sākt brīvu treniņu';

  @override
  String get freeWorkout => 'Brīvs treniņš';

  @override
  String get continueWorkout => 'Turpināt treniņu';

  @override
  String get workoutInProgress => 'Notiek treniņš';

  @override
  String get programs => 'Programmas';

  @override
  String get programsNone =>
      'Programmas parādīsies, kad telefons būs savienots ar serveri.';

  @override
  String get programsNoneFilter => 'Šim līmenim programmu vēl nav.';

  @override
  String get allLevels => 'Visi līmeņi';

  @override
  String get diffBeginner => 'Iesācējs';

  @override
  String get diffIntermediate => 'Vidējs';

  @override
  String get diffAdvanced => 'Pieredzējis';

  @override
  String minutesShort(int n) {
    return '$n min';
  }

  @override
  String exerciseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n vingrinājumi',
      one: '$n vingrinājums',
      zero: '$n vingrinājumu',
    );
    return '$_temp0';
  }

  @override
  String setCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n piegājieni',
      one: '$n piegājiens',
      zero: '$n piegājienu',
    );
    return '$_temp0';
  }

  @override
  String get startWorkout => 'Sākt treniņu';

  @override
  String get replaceWorkoutTitle => 'Cits treniņš vēl nav pabeigts';

  @override
  String get replaceWorkoutText =>
      'Ja sāksi jaunu, nepabeigtais treniņš ar visiem piegājieniem tiks dzēsts.';

  @override
  String get discardAndStart => 'Dzēst un sākt jaunu';

  @override
  String get suggestion => 'Ieteikums';

  @override
  String suggestionValue(String weight, int reps) {
    return '$weight kg × $reps';
  }

  @override
  String get noChange => 'bez izmaiņām';

  @override
  String get setNr => 'Nr.';

  @override
  String get weightKg => 'Svars, kg';

  @override
  String get reps => 'Atk.';

  @override
  String get rpe => 'RPE';

  @override
  String get rpeTitle => 'Cik grūts bija piegājiens?';

  @override
  String get rpeHint => '1 – ļoti viegli, 10 – maksimāla piepūle';

  @override
  String get rpeClear => 'Nenorādīt';

  @override
  String get done => 'Izpildīts';

  @override
  String get addSet => 'Pievienot piegājienu';

  @override
  String get removeSet => 'Dzēst piegājienu';

  @override
  String get addExercise => 'Pievienot vingrinājumu';

  @override
  String get removeExercise => 'Noņemt vingrinājumu';

  @override
  String get restTimer => 'Atpūta';

  @override
  String get restSkip => 'Izlaist';

  @override
  String get restDuration => 'Atpūtas ilgums';

  @override
  String get restOver => 'Atpūta beigusies';

  @override
  String get restOverText => 'Laiks nākamajam piegājienam.';

  @override
  String seconds(int n) {
    return '$n s';
  }

  @override
  String get finishWorkout => 'Pabeigt treniņu';

  @override
  String get discardWorkout => 'Dzēst treniņu';

  @override
  String get discardWorkoutConfirm =>
      'Vai dzēst šo treniņu un visus tā piegājienus?';

  @override
  String get errEmptyWorkout =>
      'Treniņā nav neviena izpildīta piegājiena, tāpēc to nevar saglabāt.';

  @override
  String get workoutNotes => 'Treniņa piezīmes';

  @override
  String get ruleSetWeight => 'no 0 līdz 500 kg ar soli 0,25';

  @override
  String get exercisesTitle => 'Vingrinājumi';

  @override
  String get searchExercises => 'Meklēt vingrinājumu';

  @override
  String get exerciseNotFound => 'Tāda vingrinājuma katalogā nav.';

  @override
  String get allMuscles => 'Visas grupas';

  @override
  String get muscleChest => 'Krūtis';

  @override
  String get muscleBack => 'Mugura';

  @override
  String get muscleShoulders => 'Pleci';

  @override
  String get muscleArms => 'Rokas';

  @override
  String get muscleLegs => 'Kājas';

  @override
  String get muscleCore => 'Vēders';

  @override
  String get muscleFullBody => 'Viss ķermenis';

  @override
  String get bodyweight => 'Ar ķermeņa svaru';

  @override
  String get weighted => 'Ar papildsvaru';

  @override
  String get workoutDone => 'Treniņš pabeigts';

  @override
  String get duration => 'Ilgums';

  @override
  String get volume => 'Apjoms';

  @override
  String volumeKg(String kg) {
    return '$kg kg';
  }

  @override
  String get newRecords => 'Jauni personīgie rekordi';

  @override
  String recordValue(String after, String before) {
    return '1RM $after kg, iepriekš $before kg';
  }

  @override
  String get nextTime => 'Nākamajā reizē';

  @override
  String get backToTraining => 'Uz treniņiem';

  @override
  String get history => 'Treniņu vēsture';

  @override
  String get historyAll => 'Visa vēsture';

  @override
  String get historyNone => 'Vēl nav neviena pabeigta treniņa.';

  @override
  String get historyLocked => 'Piegājienus var labot 7 dienas pēc treniņa.';

  @override
  String get editSet => 'Labot piegājienu';

  @override
  String get noExercisesYet => 'Pievieno pirmo vingrinājumu, lai sāktu.';

  @override
  String setsDoneOf(int done, int total) {
    return '$done / $total';
  }

  @override
  String get statistics => 'Statistika';

  @override
  String get leaderboard => 'Rezultātu tabula';

  @override
  String get disciplineIndex => 'Disciplīnas indekss';

  @override
  String get indexNutrition => 'Uzturs';

  @override
  String get indexTraining => 'Treniņi';

  @override
  String get indexWater => 'Ūdens';

  @override
  String get indexPeriod7 => 'Pēdējās 7 dienas';

  @override
  String get indexPeriod30 => 'Pēdējās 30 dienas';

  @override
  String get indexSoon =>
      'Indekss tiks aprēķināts, kad būsiet reģistrējis datus vismaz 3 dienās.';

  @override
  String get indexExplained =>
      '40 % uzturs, 40 % treniņi, 20 % ūdens. Aprēķina katru nakti.';

  @override
  String get indexNoChange => 'bez izmaiņām';

  @override
  String percentValue(int n) {
    return '$n %';
  }

  @override
  String get period7 => '7 dienas';

  @override
  String get period30 => '30 dienas';

  @override
  String get period90 => '90 dienas';

  @override
  String get period12m => '12 mēneši';

  @override
  String get notEnoughData => 'Nepietiek datu diagrammas attēlošanai';

  @override
  String get enterWeight => 'Ievadīt svaru';

  @override
  String get weightHistory => 'Svara ieraksti';

  @override
  String get weightNone => 'Svars vēl nav ievadīts.';

  @override
  String get weeklyVolume => 'Treniņu apjoms pa nedēļām';

  @override
  String weekOf(String date) {
    return 'Nedēļa no $date';
  }

  @override
  String get oneRepMax => 'Aprēķinātais maksimālais svars (1RM)';

  @override
  String get exercise => 'Vingrinājums';

  @override
  String get averagePerDay => 'Vidēji dienā';

  @override
  String goalReachedDays(int n, int total) {
    return 'Mērķis sasniegts $n no $total dienām';
  }

  @override
  String get averageNone => 'Šajā periodā uzturs nav reģistrēts.';

  @override
  String get averageOverDays =>
      'Vidējais rēķināts tikai par dienām ar uztura ierakstiem.';

  @override
  String get you => 'Jūs';

  @override
  String get leaderboardEmpty => 'Tabulā vēl nav neviena lietotāja.';

  @override
  String savedTable(String date) {
    return 'Saglabātā tabula, $date';
  }

  @override
  String calculatedOn(String date) {
    return 'Aprēķināts $date';
  }

  @override
  String get notListed => 'Tu redzi savu indeksu, bet citi to neredz.';

  @override
  String get reminders => 'Atgādinājumi';

  @override
  String get newReminder => 'Jauns atgādinājums';

  @override
  String get editReminder => 'Labot atgādinājumu';

  @override
  String get remindersNone =>
      'Atgādinājumu vēl nav. Tie darbojas arī bez interneta un netraucē, ja mērķis jau sasniegts.';

  @override
  String get remindersFull => 'Var būt ne vairāk kā 10 atgādinājumu.';

  @override
  String get reminderType => 'Veids';

  @override
  String get remWorkout => 'Treniņš';

  @override
  String get remNutrition => 'Uztura reģistrēšana';

  @override
  String get remWater => 'Ūdens';

  @override
  String get reminderTime => 'Laiks';

  @override
  String get reminderFirstTime => 'Pirmais paziņojums';

  @override
  String get weekdays => 'Nedēļas dienas';

  @override
  String get everyDay => 'Katru dienu';

  @override
  String get interval => 'Atkārtot līdz 22:00 ik pēc';

  @override
  String hoursShort(int n) {
    return '$n h';
  }

  @override
  String everyHours(int n) {
    return 'ik pēc $n h';
  }

  @override
  String get ruleWeekday => 'jāizvēlas vismaz viena diena';

  @override
  String get deleteReminder => 'Dzēst atgādinājumu';

  @override
  String get msgNotificationsOff =>
      'Paziņojumi ir izslēgti. Atļaujiet tos ierīces iestatījumos, lai saņemtu atgādinājumus.';

  @override
  String notifWater(String done, String goal) {
    return 'Laiks padzerties ūdeni! Šodien izdzerti $done no $goal ml.';
  }

  @override
  String notifWaterNoGoal(String done) {
    return 'Laiks padzerties ūdeni! Šodien izdzerti $done ml.';
  }

  @override
  String notifWorkout(int done, int plan) {
    return 'Laiks treniņam! Šonedēļ pabeigti $done no $plan treniņiem.';
  }

  @override
  String notifNutrition(String done, String goal) {
    return 'Pieraksti, ko apēdi! Šodien reģistrētas $done no $goal kcal.';
  }

  @override
  String notifNutritionNoGoal(String done) {
    return 'Pieraksti, ko apēdi! Šodien reģistrētas $done kcal.';
  }

  @override
  String get tagline => 'Uzturs un treniņi vienuviet';

  @override
  String get signInGoogle => 'Turpināt ar Google';

  @override
  String get showPassword => 'Rādīt paroli';

  @override
  String get hidePassword => 'Slēpt paroli';

  @override
  String get errTooManyAttempts =>
      'Pārāk daudz neveiksmīgu mēģinājumu. Mēģiniet vēlreiz pēc 15 minūtēm.';

  @override
  String get newPasswordTitle => 'Jauna parole';

  @override
  String get privacyAccept => 'Esmu izlasījis un piekrītu privātuma politikai.';

  @override
  String get privacyRead => 'Lasīt privātuma politiku';

  @override
  String get privacyRequired =>
      'Lai izveidotu kontu, jāpiekrīt privātuma politikai.';

  @override
  String get privacyTitle => 'Privātuma politika';

  @override
  String get privacyWhatTitle => 'Kādus datus glabājam';

  @override
  String get privacyWhat =>
      'E-pasta adresi, lietotājvārdu, dzimumu, dzimšanas datumu, augumu, ķermeņa svaru, aktivitātes līmeni un mērķus, kā arī uztura, ūdens un treniņu ierakstus un savas treniņu programmas, ko pats ievadi.';

  @override
  String get privacyWhyTitle => 'Kāpēc tie vajadzīgi';

  @override
  String get privacyWhy =>
      'Lai aprēķinātu uztura mērķus, svara ieteikumus treniņiem, statistiku un disciplīnas indeksu. Datus neizmantojam reklāmai un nepārdodam.';

  @override
  String get privacyPhotosTitle => 'Ēdiena fotoattēli';

  @override
  String get privacyPhotos =>
      'Fotoattēlu nosūtām mākslīgā intelekta pakalpojumam Claude (uzņēmums Anthropic) tikai tad, kad pats to uzņem vai izvēlies. Pirms nosūtīšanas no tā izdzēšam atrašanās vietu un citus metadatus. Mūsu serverī fotoattēlus neglabājam; Anthropic tos parasti izdzēš 30 dienu laikā. Ja pievieno piezīmi par ēdienu, nosūtām arī to.';

  @override
  String get privacyOthersTitle => 'Ko redz citi';

  @override
  String get privacyOthers =>
      'Rezultātu tabulā citi redz tikai lietotājvārdu un disciplīnas indeksu, un tikai tad, ja esi tam piekritis. Piekrišanu vari atsaukt jebkurā brīdī.';

  @override
  String get privacyWhereTitle => 'Kur dati atrodas';

  @override
  String get privacyWhere =>
      'Datus glabājam Supabase mākoņa datubāzē un tavā telefonā. Tie tiek pārsūtīti šifrēti. Produktu uzturvērtības iegūstam arī no Open Food Facts; tai nosūtām tikai svītrkodu.';

  @override
  String get privacyRightsTitle => 'Tavas tiesības';

  @override
  String get privacyRights =>
      'Datus vari apskatīt un labot lietotnē. Dzēšot kontu profilā, visi tavi dati no servera tiek izdzēsti uzreiz. Tev ir arī tiesības iesniegt sūdzību Datu valsts inspekcijā.';

  @override
  String get goalsPageHint =>
      'Iepriekšējo dienu rezultātus vērtē pēc mērķiem, kas toreiz bija spēkā.';

  @override
  String get notificationsTitle => 'Paziņojumi';

  @override
  String get notificationsNone =>
      'Paziņojumu nav. Šeit uzzināsi, vai tavi iesniegtie produkti ir apstiprināti.';

  @override
  String newCount(int n) {
    return '$n jauni';
  }

  @override
  String get roleUser => 'Lietotājs';

  @override
  String get moderation => 'Moderācija';

  @override
  String get moderationNone => 'Neviens produkts negaida pārbaudi.';

  @override
  String submittedBy(String name, String date) {
    return 'Iesniedza $name $date';
  }

  @override
  String get deletedUser => 'dzēsts lietotājs';

  @override
  String get warnBarcode => 'Svītrkods jau ir datubāzē';

  @override
  String get warnDuplicate => 'Iespējams dublikāts';

  @override
  String get warnEnergy => 'Enerģētiskā vērtība neatbilst uzturvielām';

  @override
  String get noWarnings => 'Brīdinājumu nav';

  @override
  String get approve => 'Apstiprināt';

  @override
  String get reject => 'Noraidīt';

  @override
  String get rejectionReason => 'Noraidīšanas iemesls';

  @override
  String get productApproved => 'Produkts apstiprināts.';

  @override
  String get productRejected => 'Produkts noraidīts.';

  @override
  String get errBarcodeExists => 'Produkts ar šo svītrkodu jau ir datubāzē.';

  @override
  String get approvedProducts => 'Apstiprinātie produkti';

  @override
  String get pendingProducts => 'Gaida pārbaudi';

  @override
  String get deleteProduct => 'Dzēst produktu';

  @override
  String get deleteProductConfirm =>
      'Vai dzēst šo produktu no datubāzes? Ieraksti lietotāju dienasgrāmatās saglabāsies.';

  @override
  String get administration => 'Administrēšana';

  @override
  String get users => 'Lietotāji';

  @override
  String get searchUsers => 'E-pasts vai lietotājvārds';

  @override
  String get usersNone => 'Neviens lietotājs neatbilst meklējumam.';

  @override
  String get role => 'Loma';

  @override
  String get status => 'Statuss';

  @override
  String get statusActive => 'Aktīvs';

  @override
  String get statusBlocked => 'Bloķēts';

  @override
  String registeredOn(String date) {
    return 'Reģistrēts $date';
  }

  @override
  String get block => 'Bloķēt kontu';

  @override
  String get unblock => 'Atbloķēt kontu';

  @override
  String get blockReason => 'Bloķēšanas iemesls';

  @override
  String get blockReasonHint => 'Šo tekstu redzēs bloķētais lietotājs.';

  @override
  String get deleteUser => 'Dzēst lietotāju';

  @override
  String deleteUserConfirm(String name) {
    return 'Vai dzēst lietotāju $name un visus konta datus? Šo darbību nevar atsaukt.';
  }

  @override
  String get errOwnRole => 'Nevar noņemt administratora lomu pašam sev.';

  @override
  String get errExerciseUsed =>
      'Vingrinājums ir iekļauts treniņu programmās, tāpēc to nevar dzēst.';

  @override
  String get errNameTaken => 'Šāds nosaukums jau ir izmantots.';

  @override
  String get newProgram => 'Jauna programma';

  @override
  String get editProgram => 'Labot programmu';

  @override
  String get programName => 'Programmas nosaukums';

  @override
  String get programDescription => 'Apraksts';

  @override
  String get programMinutes => 'Ilgums, min';

  @override
  String get difficulty => 'Grūtības līmenis';

  @override
  String get programExercises => 'Programmas vingrinājumi';

  @override
  String get ruleProgramExercises =>
      'programmā jābūt no 1 līdz 15 vingrinājumiem';

  @override
  String get ruleRepsRange =>
      'mazākais atkārtojumu skaits nevar pārsniegt lielāko';

  @override
  String get setsCount => 'Piegājieni';

  @override
  String get repsFrom => 'Atk. no';

  @override
  String get repsTo => 'Atk. līdz';

  @override
  String get deleteProgram => 'Dzēst programmu';

  @override
  String get deleteProgramConfirm =>
      'Vai dzēst šo programmu? Pabeigtie treniņi saglabāsies.';

  @override
  String get newExercise => 'Jauns vingrinājums';

  @override
  String get editExercise => 'Labot vingrinājumu';

  @override
  String get exerciseName => 'Vingrinājuma nosaukums';

  @override
  String get muscleGroup => 'Galvenā muskuļu grupa';

  @override
  String get exerciseType => 'Veids';

  @override
  String get weightStep => 'Svara palielinājuma solis, kg';

  @override
  String get deleteExercise => 'Dzēst vingrinājumu';

  @override
  String get deleteExerciseConfirm => 'Vai dzēst šo vingrinājumu?';

  @override
  String get aiLimit => 'Bezmaksas plāns: ēdiena foto dienā';

  @override
  String get aiLimitHint =>
      'MI pieprasījumi vienam lietotājam dienā. 0 izslēdz funkciju bezmaksas plānam.';

  @override
  String get moveUp => 'Pārvietot augstāk';

  @override
  String get moveDown => 'Pārvietot zemāk';

  @override
  String version(String v) {
    return 'MyTrainer $v';
  }

  @override
  String get errExerciseInWorkouts =>
      'Vingrinājums ir lietotāju pabeigtajos treniņos, tāpēc to nevar dzēst.';

  @override
  String get privacyAgree => 'Piekrītu';

  @override
  String get sourcesTitle => 'Licences un avoti';

  @override
  String get sourcesProductsTitle => 'Produktu dati';

  @override
  String get sourcesProducts =>
      'Produktu nosaukumi, uzturvērtības un svars daļēji ņemti no Rimi un Barbora interneta veikaliem, bet ātrās ēdināšanas produktu dati ir no McDonald\'s, Burger King, Hesburger un KFC mājaslapām Latvijā. Lietotne nav saistīta ar šiem uzņēmumiem, un dati var būt novecojuši, tāpēc pārbaudi iepakojumu. Daļa produktu datu ir no Open Food Facts (openfoodfacts.org). Datubāze pieejama ar Open Database License (ODbL), tās saturs ar Database Contents License. Bieži lietotu produktu bez zīmola uzturvērtības ņemtas no ASV Lauksaimniecības departamenta datubāzes FoodData Central, kas ir publiski brīvi pieejama (CC0).';

  @override
  String get sourcesDesignTitle => 'Fonts un ikonas';

  @override
  String get sourcesDesign =>
      'Fonts Sofia Sans, SIL Open Font License 1.1. Ikonas Material Icons, Apache License 2.0.';

  @override
  String get sourcesCodeTitle => 'Programmatūra';

  @override
  String get sourcesCode =>
      'Lietotne izmanto atvērtā koda bibliotēkas. Svītrkodus nolasa Google ML Kit. Runu atpazīst telefona runas pakalpojums ar bibliotēku speech_to_text (BSD 3-Clause licence).';

  @override
  String get sourcesAll => 'Visu licenču teksti';

  @override
  String get fromOpenFoodFacts => 'Dati: Open Food Facts, ODbL';

  @override
  String get privacyContactTitle => 'Saziņa';

  @override
  String privacyContact(String email) {
    return 'Par personas datiem un šo politiku raksti uz $email.';
  }

  @override
  String get languageRussian => 'Русский';

  @override
  String get unitKcal => 'kcal';

  @override
  String get unitMl => 'ml';

  @override
  String get kcalPer100 => 'kcal / 100 g';

  @override
  String get restChannel => 'Atpūtas taimeris';

  @override
  String notifApproved(String name) {
    return 'Tavs produkts \"$name\" ir apstiprināts.';
  }

  @override
  String notifRejected(String name, String reason) {
    return 'Tavs produkts \"$name\" ir noraidīts. Iemesls: $reason';
  }

  @override
  String get kcalPerPortion => 'kcal porcijā';

  @override
  String unitPortionAbout(int grams) {
    return 'Porcijas (≈$grams g)';
  }

  @override
  String get weightEstimated =>
      'Ražotājs nenorāda porcijas svaru, tāpēc grami ir aptuveni. Vienas porcijas uzturvērtība ir no ražotāja.';

  @override
  String get photoNote => 'Piezīme par ēdienu (nav obligāta)';

  @override
  String get photoNoteHint => 'Piem., puse porcijas, cepts sviestā';

  @override
  String get eatenPart => 'Cik daudz apēdi?';

  @override
  String get eatenAll => 'Visu';

  @override
  String get recognisedItems => 'Kas ir fotoattēlā';

  @override
  String get productFound => 'Atrasts produktu sarakstā';

  @override
  String get productFoundHint =>
      'Šīs vērtības ir precīzākas nekā aplēse no foto.';

  @override
  String get notifOffer =>
      'Vai atgādināt par ēdienreizēm, ūdeni un treniņiem? Laikus vari mainīt jebkurā brīdī.';

  @override
  String get notifBlocked =>
      'Atgādinājumi ir iestatīti, bet tālrunis tos nerāda, jo paziņojumi nav atļauti.';

  @override
  String get notifTurnOn => 'Ieslēgt';

  @override
  String get notifAllow => 'Atļaut paziņojumus';

  @override
  String get notifNotNow => 'Ne tagad';

  @override
  String get remindersSuggested => 'Pievienot ieteiktos';

  @override
  String get notifTest => 'Nosūtīt izmēģinājuma paziņojumu';

  @override
  String get notifTestText => 'Paziņojumi darbojas.';

  @override
  String get notifAutostart =>
      'Ja atgādinājumi nepienāk, kad lietotne ir aizvērta, ierīces iestatījumos atļauj MyTrainer automātisko palaišanu. Tas bieži vajadzīgs Xiaomi, Redmi un POCO tālruņos.';

  @override
  String get voiceFood => 'Pastāsti, ko ēdi';

  @override
  String get voiceFoodExample =>
      'Piemēram: 200 grami vārītu rīsu un divas vārītas olas';

  @override
  String get voiceSet => 'Ar balsi';

  @override
  String get voiceSetExample => 'Piemēram: 80 kilogrami, 8 reizes';

  @override
  String get voiceSetUnclear => 'Neizdevās saprast svaru un atkārtojumus.';

  @override
  String get voiceMarkDone => 'Izpildīts';

  @override
  String get voiceListening => 'Klausos…';

  @override
  String get voiceType => 'Pieskaries mikrofonam vai raksti';

  @override
  String get voiceSpeak => 'Runāt';

  @override
  String get voiceStop => 'Beigt klausīties';

  @override
  String get voiceContinue => 'Turpināt';

  @override
  String get voiceNote =>
      'Runu tekstā pārvērš telefona runas pakalpojums. Ierakstus mēs nesaņemam.';

  @override
  String get voiceNoPermission =>
      'Nav piekļuves mikrofonam. Atļauj to ierīces iestatījumos vai raksti.';

  @override
  String get voiceNoLanguage =>
      'Šī telefona runas pakalpojums neatbalsta lietotnes valodu. Vari rakstīt.';

  @override
  String get voiceNothing =>
      'Neko neizdevās sadzirdēt. Mēģini vēlreiz vai raksti.';

  @override
  String get voiceUnavailable =>
      'Runas atpazīšana šajā telefonā nav pieejama. Vari rakstīt.';

  @override
  String get voiceCheck => 'Pārbaudi pirms saglabāšanas';

  @override
  String get voiceHeard => 'Sadzirdēts:';

  @override
  String get voiceFromList => 'Produktu saraksts';

  @override
  String get voiceEstimate => 'MI novērtējums';

  @override
  String get voiceChoose => 'Izvēlies produktu';

  @override
  String get voiceNoFood => 'Tekstā neizdevās atrast ēdienu. Pasaki to citādi.';

  @override
  String get privacyVoiceTitle => 'Balss';

  @override
  String get privacyVoice =>
      'Kad pieskaries mikrofonam, runu tekstā pārvērš tava telefona runas pakalpojums, parasti Google, saskaņā ar savu privātuma politiku. Balss ierakstus mēs nesaņemam un neglabājam. Vienkāršus teikumus par ēdienu un treniņiem lietotne saprot pati. Ja neizdodas, teikuma tekstu nosūtām Anthropic mākslīgā intelekta pakalpojumam Claude; Anthropic to parasti dzēš 30 dienu laikā. Tāpat notiek ar uzrakstītu treniņa aprakstu.';

  @override
  String get logWorkout => 'Pierakstīt pabeigtu treniņu';

  @override
  String get logText => 'Apraksti treniņu';

  @override
  String get logTextExample =>
      'Piemēram: spiešana guļus 3x8 80 kg, pietupieni 5x5 100';

  @override
  String get logTextUnclear =>
      'Neizdevās saprast tekstu. Pasaki vai uzraksti vingrinājumu un atkārtojumus vēlreiz.';

  @override
  String get logRead => 'Nolasīt tekstu';

  @override
  String get logChoose => 'Kurš vingrinājums tas bija?';

  @override
  String get logUnknown =>
      'Vispirms izvēlies vingrinājumus atlikušajām rindām.';

  @override
  String get logDuration => 'Ilgums, min';

  @override
  String get logSave => 'Saglabāt treniņu';

  @override
  String get adLabel => 'Reklāma';

  @override
  String get adSample => 'Reklāmas vietas paraugs';

  @override
  String get adRemove => 'Noņemt reklāmas';

  @override
  String get premiumPerMonth => 'mēnesī';

  @override
  String get premiumTeaser =>
      'Treniņu analīze, vairāk ēdiena foto un bez reklāmām';

  @override
  String premiumUntil(String date) {
    return 'Premium līdz $date';
  }

  @override
  String get planFree => 'Bezmaksas';

  @override
  String get planPhotos => 'Ēdiena foto dienā ar MI';

  @override
  String get planSearch => 'Meklēšana, svītrkodi un dienasgrāmata';

  @override
  String get planTraining => 'Treniņi, gatavās un savas programmas, balss';

  @override
  String get premiumDemo =>
      'Demonstrācija: maksājuma nav, karte nav vajadzīga. Ieslēdzas uz vienu mēnesi un pati nepagarinās.';

  @override
  String get premiumStart => 'Izmēģināt Premium (demo)';

  @override
  String get premiumStarted => 'Premium ir ieslēgts.';

  @override
  String get premiumEnded => 'Premium ir izslēgts.';

  @override
  String get privacyPremiumTitle => 'Premium un reklāmas';

  @override
  String get privacyPremium =>
      'Bezmaksas versijā redzami reklāmas vietu paraugi. Lietotnē nav reklāmu tīklu, un tiem dati netiek sūtīti. Premium pašlaik ir demonstrācija: maksājumu datus neprasām un glabājam tikai plāna sākumu un beigas.';

  @override
  String get planAds => 'Reklāmas';

  @override
  String get subManage => 'Pārvaldīt abonementu';

  @override
  String get subPlan => 'Tavs plāns';

  @override
  String get subSince => 'Sākts';

  @override
  String get subUntil => 'Derīgs līdz';

  @override
  String get subRenewal => 'Pagarināšana';

  @override
  String get subRenewalOff => 'Nepagarinās';

  @override
  String get subPayment => 'Maksājums';

  @override
  String get subPaymentDemo => 'Demonstrācija, bez maksas';

  @override
  String get subPhotosToday => 'Ēdiena foto šodien';

  @override
  String get subCompare => 'Salīdzināt plānus';

  @override
  String get subSeePremium => 'Apskatīt Premium';

  @override
  String get subCancel => 'Atcelt abonementu';

  @override
  String get subCancelConfirm =>
      'Vai atcelt Premium? Tā kā šī ir demonstrācija, plāns beigsies uzreiz.';

  @override
  String get ownPrograms => 'Manas programmas';

  @override
  String get ownProgramsNone =>
      'Saliec savu treniņu: izvēlies vingrinājumus, piegājienus un atkārtojumus.';

  @override
  String get ownProgramAdd => 'Izveidot programmu';

  @override
  String get ownProgramsFull => 'Var saglabāt līdz 30 savām programmām.';

  @override
  String get readyPrograms => 'Gatavās programmas';

  @override
  String get discard => 'Atmest';

  @override
  String get discardChanges => 'Vai aizvērt, nesaglabājot izmaiņas?';

  @override
  String get removeSetShort => 'Noņemt';

  @override
  String get showRpe => 'Rādīt RPE (piepūli)';

  @override
  String get anaTitle => 'Treniņu analīze';

  @override
  String get anaTeaser =>
      'Redzi, kuras muskuļu grupas atpaliek un kuros vingrinājumos kļūsti stiprāks.';

  @override
  String get anaSample => 'Paraugs';

  @override
  String get anaMuscles => 'Piegājieni nedēļā';

  @override
  String get anaMusclesHint =>
      'Vidēji pēdējās 4 nedēļās. Svītriņa rāda 4 nedēļas pirms tam.';

  @override
  String anaLeast(String muscle) {
    return 'Vismazāk trenēts: $muscle';
  }

  @override
  String get anaGains => 'Spēka izmaiņas 90 dienās';

  @override
  String get anaGainsHint =>
      'Aprēķinātais maksimālais svars (1RM) pirmajā un pēdējā treniņu dienā.';

  @override
  String get anaRecords => 'Labākie piegājieni';

  @override
  String get anaNone =>
      'Analīze parādīsies pēc pirmajiem pierakstītajiem treniņiem.';

  @override
  String premiumPerDay(String price) {
    return 'Apmēram $price dienā';
  }

  @override
  String get planAdsYes => 'Ir';

  @override
  String get planAdsNo => 'Nav';

  @override
  String get planIncluded => 'Iekļauts';

  @override
  String get planNotIncluded => 'Nav iekļauts';

  @override
  String get voiceAsking => 'Precizēju ar MI…';

  @override
  String get ovTitle => 'Progresīvā pārslodze';

  @override
  String get ovTeaser =>
      'Svars, piegājieni un atkārtojumi nākamajiem četriem treniņiem pēc taviem rezultātiem.';

  @override
  String get ovHint =>
      'Tā būs, ja izpildīsi visus piegājienus. Pēc katra treniņa plāns tiek aprēķināts no jauna.';

  @override
  String get ovUp => 'Laiks lielākam svaram.';

  @override
  String get ovGrow =>
      'Turpini: vispirms vairāk atkārtojumu, tad vairāk svara.';

  @override
  String get ovStalled =>
      'Trīs treniņus spēks nav audzis. Pievieno vienu piegājienu.';

  @override
  String get ovStalledKeep =>
      'Trīs treniņus spēks nav audzis. Paturi svaru, līdz izdodas visi atkārtojumi.';

  @override
  String get ovLighter =>
      'Divreiz pietrūka atkārtojumu. Samazini svaru un audzē no jauna.';

  @override
  String get ovNone => 'Plāns parādīsies pēc pirmā treniņa ar svaru.';

  @override
  String ovStep(int n) {
    return '$n. treniņš';
  }

  @override
  String quickAdd(String name) {
    return 'Pievienot vēlreiz: $name';
  }

  @override
  String quickAdded(String name) {
    return 'Pievienots: $name';
  }

  @override
  String oftenAt(String meal) {
    return '$meal: biežāk lietotie';
  }

  @override
  String get sameAsYesterday => 'Tāpat kā vakar';

  @override
  String get sameAsDayBefore => 'Tāpat kā iepriekšējā dienā';

  @override
  String get setDeleted => 'Piegājiens izdzēsts.';

  @override
  String get exerciseDeleted => 'Vingrinājums noņemts.';

  @override
  String get workoutDeleted => 'Treniņš izdzēsts.';

  @override
  String get deleteWorkout => 'Dzēst treniņu';

  @override
  String get recapLast => 'Pagājusī nedēļa';

  @override
  String get recapThis => 'Šī nedēļa';

  @override
  String get recapWorkouts => 'Treniņi';

  @override
  String get recapKcal => 'Kcal dienā';

  @override
  String get recapOnTarget => 'Dienas mērķī';

  @override
  String get recapBest => 'Labākais piegājiens';

  @override
  String get recapRecord => 'Jauns rekords';

  @override
  String get firstFood => 'Pieraksti pirmo ēdienu';

  @override
  String get firstFoodText =>
      'Atrodi to sarakstā, pasaki balsī vai nofotografē.';

  @override
  String get firstWorkout => 'Sāc ar gatavu programmu';

  @override
  String get firstWorkoutText => 'Vingrinājumi un piegājieni jau ir salikti.';

  @override
  String get firstWorkoutAction => 'Atvērt iesācēju programmu';

  @override
  String get firstProgress => 'Šeit redzēsi savu progresu';

  @override
  String get firstProgressText =>
      'Sāc ar svaru. Pēc otrā ieraksta parādīsies līkne.';

  @override
  String get introTitle => 'Iepazīšanās ar lietotni';

  @override
  String get introSkip => 'Izlaist';

  @override
  String get introNext => 'Tālāk';

  @override
  String get introStart => 'Sākt';

  @override
  String get introFood => 'Pasaki, ko apēdi';

  @override
  String get introFoodText =>
      'Vai nofotografē, vai noskenē. Kalorijas saskaitīs lietotne.';

  @override
  String get introTraining => 'Katru reizi mazliet vairāk';

  @override
  String get introTrainingText => 'Lietotne iesaka svaru nākamajam treniņam.';

  @override
  String get introProgress => 'Redzi savu progresu';

  @override
  String get introProgressText =>
      'Svars, spēks un uzturs vienuviet, arī bez interneta.';
}
