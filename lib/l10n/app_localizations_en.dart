// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'MyTrainer';

  @override
  String get email => 'Email address';

  @override
  String get password => 'Password';

  @override
  String get passwordRepeat => 'Repeat password';

  @override
  String get username => 'Username';

  @override
  String get signIn => 'Sign in';

  @override
  String get signUp => 'Sign up';

  @override
  String get createAccount => 'Create account';

  @override
  String get noAccount => 'No account? Sign up';

  @override
  String get haveAccount => 'Already have an account? Sign in';

  @override
  String get forgotPassword => 'Forgot password?';

  @override
  String get resetPasswordTitle => 'Reset password';

  @override
  String get resetPasswordIntro =>
      'Enter your email address and we\'ll send you a link to reset your password.';

  @override
  String get sendResetLink => 'Send link';

  @override
  String get signUpCheckEmail =>
      'Account created. Confirm your email address with the link we sent, then sign in.';

  @override
  String get cancel => 'Cancel';

  @override
  String get save => 'Save';

  @override
  String get retry => 'Try again';

  @override
  String get close => 'Close';

  @override
  String get delete => 'Delete';

  @override
  String get yes => 'Yes';

  @override
  String get no => 'No';

  @override
  String get notSet => 'Not set';

  @override
  String get profile => 'Profile';

  @override
  String get editProfile => 'Edit profile';

  @override
  String get completeProfileTitle => 'Complete your profile';

  @override
  String get completeProfileIntro =>
      'We need a few details about you to calculate your nutrition goals. You can change them at any time.';

  @override
  String get personalData => 'Personal details';

  @override
  String get gender => 'Gender';

  @override
  String get genderMale => 'Male';

  @override
  String get genderFemale => 'Female';

  @override
  String get birthDate => 'Date of birth';

  @override
  String ageYears(int years) {
    return '$years years';
  }

  @override
  String get height => 'Height';

  @override
  String get weight => 'Body weight';

  @override
  String get activityLevel => 'Physical activity level';

  @override
  String get activityLow => 'Low';

  @override
  String get activityModerate => 'Moderate';

  @override
  String get activityHigh => 'High';

  @override
  String get activityVeryHigh => 'Very high';

  @override
  String get weightGoal => 'Weight goal';

  @override
  String get goalLose => 'Lose weight';

  @override
  String get goalMaintain => 'Maintain weight';

  @override
  String get goalGain => 'Gain weight';

  @override
  String get workoutsPerWeek => 'Planned workouts per week';

  @override
  String get leaderboardConsent => 'Take part in the leaderboard';

  @override
  String get leaderboardConsentHint =>
      'Other users will see your username and discipline index.';

  @override
  String get unitCm => 'cm';

  @override
  String get unitKg => 'kg';

  @override
  String get nutritionGoals => 'Nutrition goals';

  @override
  String get nutritionGoalsNone =>
      'Your goals will be calculated after you save your profile.';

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
  String get energy => 'Energy';

  @override
  String get protein => 'Protein';

  @override
  String get carbs => 'Carbohydrates';

  @override
  String get fat => 'Fat';

  @override
  String get water => 'Water';

  @override
  String get settings => 'Settings';

  @override
  String get language => 'Language';

  @override
  String get languageLatvian => 'Latviešu';

  @override
  String get languageEnglish => 'English';

  @override
  String get account => 'Account';

  @override
  String get changePassword => 'Change password';

  @override
  String get currentPassword => 'Current password';

  @override
  String get newPassword => 'New password';

  @override
  String get signOut => 'Sign out';

  @override
  String get deleteAccount => 'Delete account';

  @override
  String get deleteAccountConfirm =>
      'Do you really want to delete your account and all your data?';

  @override
  String get deleteAccountWarning => 'This cannot be undone.';

  @override
  String get roleModerator => 'Moderator';

  @override
  String get roleAdmin => 'Administrator';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get profileSavedGoalsUpdated =>
      'Profile saved. Nutrition goals recalculated.';

  @override
  String get passwordChanged => 'Password changed.';

  @override
  String errField(String field, String rule) {
    return 'The field “$field” is filled in incorrectly: $rule.';
  }

  @override
  String get ruleRequired => 'this field is required';

  @override
  String get ruleEmail =>
      'must look like name@domain.com, no spaces, up to 100 characters';

  @override
  String get rulePassword =>
      '8–64 characters without spaces, with at least one uppercase letter, one lowercase letter and one digit';

  @override
  String get rulePasswordMatch => 'the passwords must match';

  @override
  String get ruleUsername =>
      '3–20 characters; letters, digits, dot and underscore allowed';

  @override
  String get ruleAge => 'you must be between 14 and 100 years old';

  @override
  String ruleIntRange(int min, int max) {
    return 'a whole number from $min to $max';
  }

  @override
  String get ruleWeight =>
      'a number from 30.0 to 300.0 with at most one decimal place';

  @override
  String get ruleCurrentPassword => 'the password is not correct';

  @override
  String get errTaken =>
      'An account with this email address or username already exists.';

  @override
  String get errBadLogin => 'Incorrect email address or password.';

  @override
  String errBlocked(String reason) {
    return 'Your account has been blocked. Reason: $reason.';
  }

  @override
  String get errEmailNotConfirmed =>
      'Your email address isn\'t confirmed yet. Open the link we sent to your email.';

  @override
  String get errNoPermission => 'You don\'t have permission to do this.';

  @override
  String get errServer =>
      'The server isn\'t responding. Please try again later.';

  @override
  String get msgResetSent =>
      'If an account with this email address exists, a password reset link has been sent to it.';

  @override
  String get errLoadProfile => 'Couldn\'t load your profile.';

  @override
  String get navNutrition => 'Nutrition';

  @override
  String get navTraining => 'Training';

  @override
  String get navProgress => 'Progress';

  @override
  String get navScan => 'Photograph food or scan a barcode';

  @override
  String get offline => 'No connection. Data is saved on the phone.';

  @override
  String get today => 'Today';

  @override
  String get yesterday => 'Yesterday';

  @override
  String get previousDay => 'Previous day';

  @override
  String get nextDay => 'Next day';

  @override
  String get kcalLeft => 'kcal left';

  @override
  String get kcalOver => 'kcal over';

  @override
  String eatenOfGoal(String eaten, String goal) {
    return '$eaten of $goal kcal';
  }

  @override
  String get targetZone => 'Target zone';

  @override
  String get inTargetZone => 'In the target zone';

  @override
  String get searchProducts => 'Search products';

  @override
  String get scanBarcode => 'Scan barcode';

  @override
  String get mealBreakfast => 'Breakfast';

  @override
  String get mealLunch => 'Lunch';

  @override
  String get mealDinner => 'Dinner';

  @override
  String get mealSnack => 'Snacks';

  @override
  String get meal => 'Meal';

  @override
  String addTo(String meal) {
    return 'Add to $meal';
  }

  @override
  String get addProduct => 'Add product';

  @override
  String get addWaterQuick => '+250 ml';

  @override
  String get addWaterCustom => 'Other amount';

  @override
  String get waterEntries => 'Water entries';

  @override
  String get waterNone => 'No water logged on this day yet.';

  @override
  String get amountMl => 'Amount, ml';

  @override
  String get add => 'Add';

  @override
  String get entryDeleted => 'Entry deleted.';

  @override
  String get undo => 'Undo';

  @override
  String get edit => 'Edit';

  @override
  String get portionsShort => 'serv.';

  @override
  String get recentProducts => 'Recently used';

  @override
  String get recentNone =>
      'Products you add to your diary will show up here. Start with a search.';

  @override
  String get searchHint => 'Name or manufacturer';

  @override
  String get msgProductNotFound =>
      'Product not found. Would you like to add it?';

  @override
  String msgBarcodeNotFound(String code) {
    return 'No product with barcode $code was found. Add it to the database.';
  }

  @override
  String get msgNeedsInternet => 'This feature needs an internet connection.';

  @override
  String get offlineResults =>
      'No internet. Showing products used on this phone.';

  @override
  String get allCategories => 'All categories';

  @override
  String get catDairy => 'Dairy';

  @override
  String get catMeatFish => 'Meat and fish';

  @override
  String get catGrains => 'Grains and bread';

  @override
  String get catVegFruit => 'Vegetables and fruit';

  @override
  String get catDrinks => 'Drinks';

  @override
  String get catSweets => 'Sweets and snacks';

  @override
  String get catReady => 'Ready meals';

  @override
  String get catOther => 'Other';

  @override
  String get per100 => 'Per 100 g';

  @override
  String get amount => 'Amount';

  @override
  String get unitG => 'g';

  @override
  String unitPortion(int grams) {
    return 'Servings ($grams g)';
  }

  @override
  String get addToDiary => 'Add to diary';

  @override
  String get saveChanges => 'Save changes';

  @override
  String get ruleAmountG => '1 to 5000 grams, with at most one decimal';

  @override
  String get ruleAmountPortion =>
      '0.5 to 20 servings, with at most one decimal';

  @override
  String get pendingApproval => 'Awaiting approval';

  @override
  String get newProduct => 'New product';

  @override
  String get productName => 'Product name';

  @override
  String get manufacturer => 'Manufacturer';

  @override
  String get barcode => 'Barcode';

  @override
  String get category => 'Category';

  @override
  String get servingSize => 'Serving size, g';

  @override
  String get energyKcal => 'Energy, kcal';

  @override
  String get optionalField => 'optional';

  @override
  String get nutritionPer100 => 'Nutrition per 100 g';

  @override
  String get submitProduct => 'Submit for review';

  @override
  String get newProductIntro =>
      'You can use the product right away. Others will see it after a moderator has checked it.';

  @override
  String get errBarcode =>
      'The barcode is not valid. Check the digits you entered.';

  @override
  String get errMacroSum =>
      'Protein, carbohydrates and fat can\'t add up to more than 100 g.';

  @override
  String get msgProductSubmitted => 'Product sent to a moderator for review.';

  @override
  String ruleDecimal(String min, String max) {
    return 'a number from $min to $max with at most one decimal';
  }

  @override
  String ruleLength(int min, int max) {
    return '$min to $max characters';
  }

  @override
  String get ruleProductText =>
      'letters, digits, spaces and the symbols , . - % ( ) are allowed';

  @override
  String get scanFood => 'Food photo';

  @override
  String get scanTitleFood => 'Photograph the food from above';

  @override
  String get scanTitleBarcode => 'Point at the barcode';

  @override
  String get fromGallery => 'Choose from gallery';

  @override
  String get takePhoto => 'Take photo';

  @override
  String get enterBarcode => 'Enter barcode';

  @override
  String get flash => 'Flash';

  @override
  String get cameraDenied =>
      'No access to the camera. Allow it in the device settings.';

  @override
  String get openSettings => 'Open settings';

  @override
  String get recognising => 'Recognising the food…';

  @override
  String get recognitionTitle => 'Food recognition';

  @override
  String get recognisedFood => 'Recognised food';

  @override
  String aiConfidence(int percent) {
    return 'AI confidence: $percent%';
  }

  @override
  String get aiApproximate =>
      'The values are approximate. You can change them before saving.';

  @override
  String get aiLowConfidence =>
      'The estimate has low confidence. Please check and correct the values.';

  @override
  String get errNotRecognised =>
      'The food could not be recognised. Take the photo again or add a product manually.';

  @override
  String errAiLimit(String limit) {
    return 'Today\'s food recognition limit ($limit) has been reached. Try again tomorrow.';
  }

  @override
  String get errPhotoFormat =>
      'The photo format is not supported or the file is larger than 10 MB.';

  @override
  String get aiNotReady =>
      'Food recognition is not switched on yet on the server.';

  @override
  String get editGoals => 'Edit nutrition goals';

  @override
  String get waterGoal => 'Water goal, ml';

  @override
  String goalsFromMacros(String kcal) {
    return 'From macronutrients: $kcal kcal';
  }

  @override
  String msgGoalsMismatch(String kcal) {
    return 'The energy of the macronutrients ($kcal kcal) differs from the daily goal. Save anyway?';
  }

  @override
  String get msgSaved => 'Data saved.';

  @override
  String get useCalculated => 'Use calculated values';

  @override
  String get energyShort => 'Energy, kcal';

  @override
  String get weekdaysShort => 'Mo,Tu,We,Th,Fr,Sa,Su';

  @override
  String get trainingTitle => 'Training';

  @override
  String get workoutsThisWeek => 'This week';

  @override
  String workoutsOfPlan(int done, int plan) {
    return '$done of $plan workouts';
  }

  @override
  String get startFreeWorkout => 'Start free workout';

  @override
  String get freeWorkout => 'Free workout';

  @override
  String get continueWorkout => 'Continue workout';

  @override
  String get workoutInProgress => 'Workout in progress';

  @override
  String get programs => 'Programs';

  @override
  String get programsNone =>
      'Programs will show up once the phone has connected to the server.';

  @override
  String get programsNoneFilter => 'No programs at this level yet.';

  @override
  String get allLevels => 'All levels';

  @override
  String get diffBeginner => 'Beginner';

  @override
  String get diffIntermediate => 'Intermediate';

  @override
  String get diffAdvanced => 'Advanced';

  @override
  String minutesShort(int n) {
    return '$n min';
  }

  @override
  String exerciseCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n exercises',
      one: '$n exercise',
    );
    return '$_temp0';
  }

  @override
  String setCount(int n) {
    String _temp0 = intl.Intl.pluralLogic(
      n,
      locale: localeName,
      other: '$n sets',
      one: '$n set',
    );
    return '$_temp0';
  }

  @override
  String get startWorkout => 'Start workout';

  @override
  String get replaceWorkoutTitle => 'Another workout isn\'t finished';

  @override
  String get replaceWorkoutText =>
      'If you start a new one, the unfinished workout and all its sets will be deleted.';

  @override
  String get discardAndStart => 'Delete and start new';

  @override
  String get suggestion => 'Suggestion';

  @override
  String suggestionValue(String weight, int reps) {
    return '$weight kg × $reps';
  }

  @override
  String get noChange => 'no change';

  @override
  String get setNr => 'Set';

  @override
  String get weightKg => 'Weight, kg';

  @override
  String get reps => 'Reps';

  @override
  String get rpe => 'RPE';

  @override
  String get rpeTitle => 'How hard was the set?';

  @override
  String get rpeHint => '1 is very easy, 10 is maximum effort';

  @override
  String get rpeClear => 'Leave empty';

  @override
  String get done => 'Done';

  @override
  String get addSet => 'Add set';

  @override
  String get removeSet => 'Delete set';

  @override
  String get addExercise => 'Add exercise';

  @override
  String get removeExercise => 'Remove exercise';

  @override
  String get restTimer => 'Rest';

  @override
  String get restSkip => 'Skip';

  @override
  String get restDuration => 'Rest time';

  @override
  String get restOver => 'Rest is over';

  @override
  String get restOverText => 'Time for the next set.';

  @override
  String seconds(int n) {
    return '$n s';
  }

  @override
  String get finishWorkout => 'Finish workout';

  @override
  String get discardWorkout => 'Delete workout';

  @override
  String get discardWorkoutConfirm => 'Delete this workout and all its sets?';

  @override
  String get errEmptyWorkout =>
      'The workout has no completed sets, so it can\'t be saved.';

  @override
  String get workoutNotes => 'Workout notes';

  @override
  String get ruleSetWeight => '0 to 500 kg in steps of 0.25';

  @override
  String get exercisesTitle => 'Exercises';

  @override
  String get searchExercises => 'Search exercises';

  @override
  String get exerciseNotFound => 'There is no such exercise in the catalogue.';

  @override
  String get allMuscles => 'All groups';

  @override
  String get muscleChest => 'Chest';

  @override
  String get muscleBack => 'Back';

  @override
  String get muscleShoulders => 'Shoulders';

  @override
  String get muscleArms => 'Arms';

  @override
  String get muscleLegs => 'Legs';

  @override
  String get muscleCore => 'Core';

  @override
  String get muscleFullBody => 'Full body';

  @override
  String get bodyweight => 'Bodyweight';

  @override
  String get weighted => 'Weighted';

  @override
  String get workoutDone => 'Workout finished';

  @override
  String get duration => 'Duration';

  @override
  String get volume => 'Volume';

  @override
  String volumeKg(String kg) {
    return '$kg kg';
  }

  @override
  String get newRecords => 'New personal records';

  @override
  String recordValue(String after, String before) {
    return '1RM $after kg, previously $before kg';
  }

  @override
  String get nextTime => 'Next time';

  @override
  String get backToTraining => 'Back to training';

  @override
  String get history => 'Workout history';

  @override
  String get historyAll => 'Full history';

  @override
  String get historyNone => 'No finished workouts yet.';

  @override
  String get historyLocked =>
      'Sets can be changed for 7 days after the workout.';

  @override
  String get editSet => 'Edit set';

  @override
  String get noExercisesYet => 'Add the first exercise to begin.';

  @override
  String setsDoneOf(int done, int total) {
    return '$done / $total';
  }

  @override
  String get statistics => 'Statistics';

  @override
  String get leaderboard => 'Leaderboard';

  @override
  String get disciplineIndex => 'Discipline index';

  @override
  String get indexNutrition => 'Nutrition';

  @override
  String get indexTraining => 'Training';

  @override
  String get indexWater => 'Water';

  @override
  String get indexPeriod7 => 'Last 7 days';

  @override
  String get indexPeriod30 => 'Last 30 days';

  @override
  String get indexSoon =>
      'Your index will be calculated once you have logged data on at least 3 days.';

  @override
  String get indexExplained =>
      '40% nutrition, 40% training, 20% water. Calculated every night.';

  @override
  String get indexNoChange => 'no change';

  @override
  String percentValue(int n) {
    return '$n%';
  }

  @override
  String get period7 => '7 days';

  @override
  String get period30 => '30 days';

  @override
  String get period90 => '90 days';

  @override
  String get period12m => '12 months';

  @override
  String get notEnoughData => 'Not enough data to draw a chart';

  @override
  String get enterWeight => 'Log weight';

  @override
  String get weightHistory => 'Weight entries';

  @override
  String get weightNone => 'No weight logged yet.';

  @override
  String get weeklyVolume => 'Training volume by week';

  @override
  String weekOf(String date) {
    return 'Week of $date';
  }

  @override
  String get oneRepMax => 'Estimated one-rep max (1RM)';

  @override
  String get exercise => 'Exercise';

  @override
  String get averagePerDay => 'Daily average';

  @override
  String goalReachedDays(int n, int total) {
    return 'On target $n of $total days';
  }

  @override
  String get averageNone => 'No food logged in this period.';

  @override
  String get averageOverDays =>
      'The average covers only days with logged food.';

  @override
  String get you => 'You';

  @override
  String get leaderboardEmpty => 'Nobody is on the leaderboard yet.';

  @override
  String savedTable(String date) {
    return 'Saved table, $date';
  }

  @override
  String calculatedOn(String date) {
    return 'Calculated $date';
  }

  @override
  String get notListed => 'You see your index, but others don\'t.';

  @override
  String get reminders => 'Reminders';

  @override
  String get newReminder => 'New reminder';

  @override
  String get editReminder => 'Edit reminder';

  @override
  String get remindersNone =>
      'No reminders yet. They also work offline and stay quiet once you reach the goal.';

  @override
  String get remindersFull => 'You can have at most 10 reminders.';

  @override
  String get reminderType => 'Type';

  @override
  String get remWorkout => 'Workout';

  @override
  String get remNutrition => 'Food logging';

  @override
  String get remWater => 'Water';

  @override
  String get reminderTime => 'Time';

  @override
  String get reminderFirstTime => 'First reminder';

  @override
  String get weekdays => 'Days of the week';

  @override
  String get everyDay => 'Every day';

  @override
  String get interval => 'Repeat until 22:00 every';

  @override
  String hoursShort(int n) {
    return '$n h';
  }

  @override
  String everyHours(int n) {
    return 'every $n h';
  }

  @override
  String get ruleWeekday => 'choose at least one day';

  @override
  String get deleteReminder => 'Delete reminder';

  @override
  String get msgNotificationsOff =>
      'Notifications are off. Allow them in the device settings to get reminders.';

  @override
  String notifWater(String done, String goal) {
    return 'Time for some water! $done of $goal ml so far today.';
  }

  @override
  String notifWaterNoGoal(String done) {
    return 'Time for some water! $done ml so far today.';
  }

  @override
  String notifWorkout(int done, int plan) {
    return 'Time to train! $done of $plan workouts done this week.';
  }

  @override
  String notifNutrition(String done, String goal) {
    return 'Log what you ate! $done of $goal kcal so far today.';
  }

  @override
  String notifNutritionNoGoal(String done) {
    return 'Log what you ate! $done kcal so far today.';
  }

  @override
  String get tagline => 'Nutrition and training in one place';

  @override
  String get signInGoogle => 'Continue with Google';

  @override
  String get showPassword => 'Show password';

  @override
  String get hidePassword => 'Hide password';

  @override
  String get errTooManyAttempts =>
      'Too many failed attempts. Try again in 15 minutes.';

  @override
  String get newPasswordTitle => 'New password';

  @override
  String get privacyAccept => 'I have read and accept the privacy policy.';

  @override
  String get privacyRead => 'Read the privacy policy';

  @override
  String get privacyRequired =>
      'To create an account you must accept the privacy policy.';

  @override
  String get privacyTitle => 'Privacy policy';

  @override
  String get privacyWhatTitle => 'What we store';

  @override
  String get privacyWhat =>
      'Your email address, username, gender, birth date, height, body weight, activity level and goals, and the food, water and workout entries and workout programs you add yourself.';

  @override
  String get privacyWhyTitle => 'Why we need it';

  @override
  String get privacyWhy =>
      'To calculate your nutrition goals, weight suggestions for workouts, statistics and discipline index. We don\'t use the data for advertising and don\'t sell it.';

  @override
  String get privacyPhotosTitle => 'Food photos';

  @override
  String get privacyPhotos =>
      'A photo goes to the AI service Claude, made by Anthropic, only when you take or choose one. Before sending we remove its location and other metadata. We don\'t keep photos on our server; Anthropic normally deletes them within 30 days. If you add a note about the food, we send that too.';

  @override
  String get privacyOthersTitle => 'What others see';

  @override
  String get privacyOthers =>
      'On the leaderboard others see only your username and discipline index, and only if you agreed to it. You can withdraw at any time.';

  @override
  String get privacyWhereTitle => 'Where the data is';

  @override
  String get privacyWhere =>
      'The data is stored in the Supabase cloud database and on your phone. It is encrypted in transit. We also get product data from Open Food Facts and send it only the barcode.';

  @override
  String get privacyRightsTitle => 'Your rights';

  @override
  String get privacyRights =>
      'You can view and correct your data in the app. When you delete your account in the profile, all your data is removed from the server at once. You also have the right to complain to the Data State Inspectorate of Latvia.';

  @override
  String get goalsPageHint =>
      'Past days are judged by the goals that applied then.';

  @override
  String get notificationsTitle => 'Notifications';

  @override
  String get notificationsNone =>
      'No notifications. You\'ll see here whether your submitted products were approved.';

  @override
  String newCount(int n) {
    return '$n new';
  }

  @override
  String get roleUser => 'User';

  @override
  String get moderation => 'Moderation';

  @override
  String get moderationNone => 'No products are waiting for review.';

  @override
  String submittedBy(String name, String date) {
    return 'Submitted by $name on $date';
  }

  @override
  String get deletedUser => 'deleted user';

  @override
  String get warnBarcode => 'Barcode is already in the database';

  @override
  String get warnDuplicate => 'Possible duplicate';

  @override
  String get warnEnergy => 'Energy doesn\'t match the nutrients';

  @override
  String get noWarnings => 'No warnings';

  @override
  String get approve => 'Approve';

  @override
  String get reject => 'Reject';

  @override
  String get rejectionReason => 'Reason for rejection';

  @override
  String get productApproved => 'Product approved.';

  @override
  String get productRejected => 'Product rejected.';

  @override
  String get errBarcodeExists =>
      'A product with this barcode is already in the database.';

  @override
  String get approvedProducts => 'Approved products';

  @override
  String get pendingProducts => 'Waiting for review';

  @override
  String get deleteProduct => 'Delete product';

  @override
  String get deleteProductConfirm =>
      'Delete this product from the database? Entries in users\' diaries will stay.';

  @override
  String get administration => 'Administration';

  @override
  String get users => 'Users';

  @override
  String get searchUsers => 'Email or username';

  @override
  String get usersNone => 'No users match the search.';

  @override
  String get role => 'Role';

  @override
  String get status => 'Status';

  @override
  String get statusActive => 'Active';

  @override
  String get statusBlocked => 'Blocked';

  @override
  String registeredOn(String date) {
    return 'Registered $date';
  }

  @override
  String get block => 'Block account';

  @override
  String get unblock => 'Unblock account';

  @override
  String get blockReason => 'Reason for blocking';

  @override
  String get blockReasonHint => 'The blocked user will see this text.';

  @override
  String get deleteUser => 'Delete user';

  @override
  String deleteUserConfirm(String name) {
    return 'Delete user $name and all the account’s data? This can’t be undone.';
  }

  @override
  String get errOwnRole => 'You can\'t remove your own administrator role.';

  @override
  String get errExerciseUsed =>
      'The exercise is part of workout programs, so it can\'t be deleted.';

  @override
  String get errNameTaken => 'This name is already in use.';

  @override
  String get newProgram => 'New program';

  @override
  String get editProgram => 'Edit program';

  @override
  String get programName => 'Program name';

  @override
  String get programDescription => 'Description';

  @override
  String get programMinutes => 'Duration, min';

  @override
  String get difficulty => 'Difficulty';

  @override
  String get programExercises => 'Program exercises';

  @override
  String get ruleProgramExercises => 'a program needs 1 to 15 exercises';

  @override
  String get ruleRepsRange =>
      'the lowest number of reps can\'t exceed the highest';

  @override
  String get setsCount => 'Sets';

  @override
  String get repsFrom => 'Reps from';

  @override
  String get repsTo => 'Reps to';

  @override
  String get deleteProgram => 'Delete program';

  @override
  String get deleteProgramConfirm =>
      'Delete this program? Finished workouts will stay.';

  @override
  String get newExercise => 'New exercise';

  @override
  String get editExercise => 'Edit exercise';

  @override
  String get exerciseName => 'Exercise name';

  @override
  String get muscleGroup => 'Main muscle group';

  @override
  String get exerciseType => 'Type';

  @override
  String get weightStep => 'Weight increase step, kg';

  @override
  String get deleteExercise => 'Delete exercise';

  @override
  String get deleteExerciseConfirm => 'Delete this exercise?';

  @override
  String get aiLimit => 'Free plan: food photos a day';

  @override
  String get aiLimitHint =>
      'AI requests per user per day. 0 turns the feature off for the free plan.';

  @override
  String get moveUp => 'Move up';

  @override
  String get moveDown => 'Move down';

  @override
  String version(String v) {
    return 'MyTrainer $v';
  }

  @override
  String get errExerciseInWorkouts =>
      'The exercise is part of users\' finished workouts, so it can\'t be deleted.';

  @override
  String get privacyAgree => 'I agree';

  @override
  String get sourcesTitle => 'Licences and sources';

  @override
  String get sourcesProductsTitle => 'Product data';

  @override
  String get sourcesProducts =>
      'Some product names, nutrition values and weights come from the Rimi and Barbora online shops, and fast food data comes from the Latvian websites of McDonald\'s, Burger King, Hesburger and KFC. The app is not connected with these companies, and the data may be out of date, so check the packaging. Some product data comes from Open Food Facts (openfoodfacts.org). The database is available under the Open Database License (ODbL), its contents under the Database Contents License. Values of common foods without a brand come from FoodData Central, the U.S. Department of Agriculture\'s database, which is in the public domain (CC0).';

  @override
  String get sourcesDesignTitle => 'Font and icons';

  @override
  String get sourcesDesign =>
      'The Sofia Sans font, SIL Open Font License 1.1. Material Icons, Apache License 2.0.';

  @override
  String get sourcesCodeTitle => 'Software';

  @override
  String get sourcesCode =>
      'The app uses open-source libraries. Barcodes are read by Google ML Kit. Speech is recognised by the phone\'s speech service through the speech_to_text library (BSD 3-Clause License).';

  @override
  String get sourcesAll => 'All licence texts';

  @override
  String get fromOpenFoodFacts => 'Data: Open Food Facts, ODbL';

  @override
  String get privacyContactTitle => 'Contact';

  @override
  String privacyContact(String email) {
    return 'For questions about your data or this policy, write to $email.';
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
  String get restChannel => 'Rest timer';

  @override
  String notifApproved(String name) {
    return 'Your product \"$name\" was approved.';
  }

  @override
  String notifRejected(String name, String reason) {
    return 'Your product \"$name\" was rejected. Reason: $reason';
  }

  @override
  String get kcalPerPortion => 'kcal per portion';

  @override
  String unitPortionAbout(int grams) {
    return 'Portions (≈$grams g)';
  }

  @override
  String get weightEstimated =>
      'The maker doesn\'t state the portion\'s weight, so the grams are approximate. The values for one portion are the maker\'s own.';

  @override
  String get photoNote => 'Note about the food (optional)';

  @override
  String get photoNoteHint => 'E.g. half a portion, fried in butter';

  @override
  String get eatenPart => 'How much did you eat?';

  @override
  String get eatenAll => 'All of it';

  @override
  String get recognisedItems => 'What is in the photo';

  @override
  String get productFound => 'Found in the product list';

  @override
  String get productFoundHint =>
      'These values are more exact than an estimate from a photo.';

  @override
  String get notifOffer =>
      'Want reminders for meals, water and workouts? You can change the times whenever you like.';

  @override
  String get notifBlocked =>
      'Your reminders are set, but the phone doesn\'t show them because notifications aren\'t allowed.';

  @override
  String get notifTurnOn => 'Turn on';

  @override
  String get notifAllow => 'Allow notifications';

  @override
  String get notifNotNow => 'Not now';

  @override
  String get remindersSuggested => 'Add the suggested ones';

  @override
  String get notifTest => 'Send a test notification';

  @override
  String get notifTestText => 'Notifications are working.';

  @override
  String get notifAutostart =>
      'If reminders don\'t arrive while the app is closed, allow Autostart for MyTrainer in the device settings. Xiaomi, Redmi and POCO phones often need this.';

  @override
  String get voiceFood => 'Say what you ate';

  @override
  String get voiceFoodExample =>
      'For example: 200 grams of boiled rice and two boiled eggs';

  @override
  String get voiceSet => 'By voice';

  @override
  String get voiceSetExample => 'For example: 80 kilos, 8 reps';

  @override
  String get voiceSetUnclear => 'The weight and repetitions weren\'t clear.';

  @override
  String get voiceMarkDone => 'Mark as done';

  @override
  String get voiceListening => 'Listening…';

  @override
  String get voiceType => 'Tap the microphone or type';

  @override
  String get voiceSpeak => 'Speak';

  @override
  String get voiceStop => 'Stop listening';

  @override
  String get voiceContinue => 'Continue';

  @override
  String get voiceNote =>
      'Your phone\'s speech service turns speech into text. We don\'t receive recordings.';

  @override
  String get voiceNoPermission =>
      'No access to the microphone. Allow it in the device settings, or type instead.';

  @override
  String get voiceNoLanguage =>
      'This phone\'s speech service doesn\'t support the app\'s language. You can type instead.';

  @override
  String get voiceNothing => 'Nothing was heard. Try again or type.';

  @override
  String get voiceUnavailable =>
      'Speech recognition isn\'t available on this phone. You can type instead.';

  @override
  String get voiceCheck => 'Check before saving';

  @override
  String get voiceHeard => 'Heard:';

  @override
  String get voiceFromList => 'Product list';

  @override
  String get voiceEstimate => 'AI estimate';

  @override
  String get voiceChoose => 'Choose a product';

  @override
  String get voiceNoFood =>
      'No food was found in the text. Try saying it another way.';

  @override
  String get privacyVoiceTitle => 'Voice';

  @override
  String get privacyVoice =>
      'When you tap the microphone, your phone\'s speech service, usually Google\'s, turns your speech into text under its own privacy policy. We don\'t receive or keep voice recordings. The app understands simple sentences about food and workouts by itself. If it can\'t, we send the text of the sentence to the AI service Claude, made by Anthropic, which normally deletes it within 30 days. The same goes for a workout you describe in writing.';

  @override
  String get logWorkout => 'Log a finished workout';

  @override
  String get logText => 'Describe the workout';

  @override
  String get logTextExample =>
      'For example: bench press 3x8 80 kg, squats 5x5 100';

  @override
  String get logTextUnclear =>
      'Couldn\'t make out the text. Say or type the exercise and the reps again.';

  @override
  String get logRead => 'Read the text';

  @override
  String get logChoose => 'Which exercise was this?';

  @override
  String get logUnknown => 'First choose exercises for the remaining lines.';

  @override
  String get logDuration => 'Duration, min';

  @override
  String get logSave => 'Save workout';

  @override
  String get adLabel => 'Advertisement';

  @override
  String get adSample => 'Sample advertising space';

  @override
  String get adRemove => 'Remove ads';

  @override
  String get premiumPerMonth => 'a month';

  @override
  String get premiumTeaser => 'Training analysis, more food photos and no ads';

  @override
  String premiumUntil(String date) {
    return 'Premium until $date';
  }

  @override
  String get planFree => 'Free';

  @override
  String get planPhotos => 'Food photos a day with AI';

  @override
  String get planSearch => 'Search, barcodes and diary';

  @override
  String get planTraining => 'Workouts, ready-made and own programs, voice';

  @override
  String get premiumDemo =>
      'Demonstration: no payment, no card. Turns on for one month and doesn\'t renew.';

  @override
  String get premiumStart => 'Try Premium (demo)';

  @override
  String get premiumStarted => 'Premium is on.';

  @override
  String get premiumEnded => 'Premium is off.';

  @override
  String get privacyPremiumTitle => 'Premium and ads';

  @override
  String get privacyPremium =>
      'The free version shows samples of advertising space. The app has no advertising networks and sends them no data. Premium is a demonstration for now: we don\'t ask for payment details and store only when the plan started and ends.';

  @override
  String get planAds => 'Ads';

  @override
  String get subManage => 'Manage subscription';

  @override
  String get subPlan => 'Your plan';

  @override
  String get subSince => 'Started';

  @override
  String get subUntil => 'Valid until';

  @override
  String get subRenewal => 'Renewal';

  @override
  String get subRenewalOff => 'Doesn\'t renew';

  @override
  String get subPayment => 'Payment';

  @override
  String get subPaymentDemo => 'Demonstration, no charge';

  @override
  String get subPhotosToday => 'Food photos today';

  @override
  String get subCompare => 'Compare plans';

  @override
  String get subSeePremium => 'See Premium';

  @override
  String get subCancel => 'Cancel subscription';

  @override
  String get subCancelConfirm =>
      'Cancel Premium? As this is a demonstration, the plan ends at once.';

  @override
  String get ownPrograms => 'My programs';

  @override
  String get ownProgramsNone =>
      'Build your own workout: choose exercises, sets and repetitions.';

  @override
  String get ownProgramAdd => 'Create a program';

  @override
  String get ownProgramsFull => 'You can keep up to 30 programs of your own.';

  @override
  String get readyPrograms => 'Ready-made programs';

  @override
  String get discard => 'Discard';

  @override
  String get discardChanges => 'Close without saving the changes?';

  @override
  String get removeSetShort => 'Remove';

  @override
  String get showRpe => 'Show RPE (effort)';

  @override
  String get anaTitle => 'Training analysis';

  @override
  String get anaTeaser =>
      'See which muscle groups lag behind and which lifts are getting stronger.';

  @override
  String get anaSample => 'Example';

  @override
  String get anaMuscles => 'Sets a week';

  @override
  String get anaMusclesHint =>
      'Average of the last 4 weeks. The mark shows the 4 weeks before.';

  @override
  String anaLeast(String muscle) {
    return 'Least trained: $muscle';
  }

  @override
  String get anaGains => 'Strength change in 90 days';

  @override
  String get anaGainsHint =>
      'Estimated one-rep max (1RM) on the first and the latest training day.';

  @override
  String get anaRecords => 'Best sets';

  @override
  String get anaNone =>
      'The analysis appears after your first logged workouts.';

  @override
  String premiumPerDay(String price) {
    return 'About $price a day';
  }

  @override
  String get planAdsYes => 'Yes';

  @override
  String get planAdsNo => 'None';

  @override
  String get planIncluded => 'Included';

  @override
  String get planNotIncluded => 'Not included';

  @override
  String get voiceAsking => 'Checking with AI…';

  @override
  String get ovTitle => 'Progressive overload';

  @override
  String get ovTeaser =>
      'Weight, sets and reps for your next four workouts, based on your results.';

  @override
  String get ovHint =>
      'This is the plan if you complete every set. It\'s worked out again after each workout.';

  @override
  String get ovUp => 'Time for more weight.';

  @override
  String get ovGrow => 'Keep going: more reps first, then more weight.';

  @override
  String get ovStalled => 'No strength gain for three workouts. Add one set.';

  @override
  String get ovStalledKeep =>
      'No strength gain for three workouts. Keep the weight until you get every rep.';

  @override
  String get ovLighter =>
      'You missed reps twice. Lower the weight and build up again.';

  @override
  String get ovNone =>
      'The plan appears after your first workout with weights.';

  @override
  String ovStep(int n) {
    return 'Workout $n';
  }

  @override
  String quickAdd(String name) {
    return 'Add again: $name';
  }

  @override
  String quickAdded(String name) {
    return 'Added: $name';
  }

  @override
  String oftenAt(String meal) {
    return '$meal: most used';
  }

  @override
  String get sameAsYesterday => 'Same as yesterday';

  @override
  String get sameAsDayBefore => 'Same as the day before';

  @override
  String get setDeleted => 'Set deleted.';

  @override
  String get exerciseDeleted => 'Exercise removed.';

  @override
  String get workoutDeleted => 'Workout deleted.';

  @override
  String get deleteWorkout => 'Delete workout';

  @override
  String get recapLast => 'Last week';

  @override
  String get recapThis => 'This week';

  @override
  String get recapWorkouts => 'Workouts';

  @override
  String get recapKcal => 'Kcal a day';

  @override
  String get recapOnTarget => 'Days on target';

  @override
  String get recapBest => 'Best set';

  @override
  String get recapRecord => 'New record';

  @override
  String get firstFood => 'Log your first food';

  @override
  String get firstFoodText => 'Find it in the list, say it or take a photo.';

  @override
  String get firstWorkout => 'Start with a ready program';

  @override
  String get firstWorkoutText => 'The exercises and sets are already planned.';

  @override
  String get firstWorkoutAction => 'Open the beginner program';

  @override
  String get firstProgress => 'Your progress will show here';

  @override
  String get firstProgressText =>
      'Start with your weight. The line appears after the second entry.';

  @override
  String get introTitle => 'App introduction';

  @override
  String get introSkip => 'Skip';

  @override
  String get introNext => 'Next';

  @override
  String get introStart => 'Start';

  @override
  String get introFood => 'Say what you ate';

  @override
  String get introFoodText =>
      'Or take a photo, or scan it. The app counts the calories.';

  @override
  String get introTraining => 'A little more every time';

  @override
  String get introTrainingText =>
      'The app suggests the weight for your next workout.';

  @override
  String get introProgress => 'See your progress';

  @override
  String get introProgressText =>
      'Weight, strength and food in one place, even offline.';
}
