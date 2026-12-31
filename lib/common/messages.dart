// Turns rule violations and server errors into the user-facing messages of
// table 3.20 (KĻ-01 … KĻ-16) in the current language.
import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../l10n/app_localizations.dart';
import '../profile/profile.dart';
import '../profile/validators.dart';
import '../theme/app_theme.dart';

extension L10nContext on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
}

/// KĻ-01 for [field], or null when [error] is null.
String? fieldError(AppLocalizations l, String field, RuleError? error) {
  if (error == null) return null;
  final rule = switch (error.rule) {
    FieldRule.required => l.ruleRequired,
    FieldRule.email => l.ruleEmail,
    FieldRule.password => l.rulePassword,
    FieldRule.passwordMatch => l.rulePasswordMatch,
    FieldRule.username => l.ruleUsername,
    FieldRule.age => l.ruleAge,
    FieldRule.intRange => l.ruleIntRange(error.min!, error.max!),
    FieldRule.weight => l.ruleWeight,
  };
  return l.errField(field, rule);
}

/// A general message for an unexpected failure of a server call.
String serverError(AppLocalizations l, Object e) {
  if (e is AuthException) {
    switch (e.code) {
      case 'invalid_credentials':
        return l.errBadLogin;
      case 'user_already_exists':
      case 'email_exists':
        return l.errTaken;
      case 'too_many_attempts':
        return l.errTooManyAttempts;
      case 'email_not_confirmed':
        return l.errEmailNotConfirmed;
    }
    if (e is AuthRetryableFetchException) return l.errServer;
    return e.message;
  }
  if (e is PostgrestException) {
    if (e.code == '42501') return l.errNoPermission;
    if (e.code == '23505') return l.errTaken;
    return e.message;
  }
  if (e is SocketException || e is TimeoutException || e is HttpException) {
    return l.errServer;
  }
  return e.toString();
}

void showSnack(BuildContext context, String text) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(text)));
}

/// Says what was done and offers the way back for a few seconds.
void showUndo(BuildContext context, String text, VoidCallback onUndo,
    {ScaffoldMessengerState? messenger}) {
  (messenger ?? ScaffoldMessenger.of(context))
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      content: Text(text),
      duration: const Duration(seconds: 6),
      persist: false,
      action: SnackBarAction(
          label: context.l10n.undo, textColor: context.colors.onRubber, onPressed: onUndo),
    ));
}

String genderLabel(AppLocalizations l, Gender g) =>
    g == Gender.male ? l.genderMale : l.genderFemale;

String activityLabel(AppLocalizations l, ActivityLevel a) => switch (a) {
      ActivityLevel.low => l.activityLow,
      ActivityLevel.moderate => l.activityModerate,
      ActivityLevel.high => l.activityHigh,
      ActivityLevel.veryHigh => l.activityVeryHigh,
    };

String goalLabel(AppLocalizations l, WeightGoal g) => switch (g) {
      WeightGoal.lose => l.goalLose,
      WeightGoal.maintain => l.goalMaintain,
      WeightGoal.gain => l.goalGain,
    };

/// DD.MM.GGGG (chapter 3.1).
String formatDate(DateTime d) => DateFormat('dd.MM.yyyy').format(d);

/// One decimal with the language's separator ("82,4" / "82.4").
String formatWeight(BuildContext context, double kg) =>
    NumberFormat('0.0', Localizations.localeOf(context).toString()).format(kg);
