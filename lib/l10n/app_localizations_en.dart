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
}
