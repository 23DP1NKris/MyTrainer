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
  String homeGreeting(String username) {
    return 'Hi, $username!';
  }

  @override
  String get homeTodayGoals => 'Your daily goals';

  @override
  String get dbDemo => 'Database demo';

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
}
