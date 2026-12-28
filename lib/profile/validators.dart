// Field rules from chapter 3.1 (input data 1.1.–1.12.). Each check returns
// the broken rule or null; the screens turn it into message KĻ-01.

enum FieldRule {
  required,
  email,
  password,
  passwordMatch,
  username,
  age,
  intRange,
  weight,
}

class RuleError {
  const RuleError(this.rule, {this.min, this.max});
  final FieldRule rule;
  final int? min;
  final int? max;

  @override
  bool operator ==(Object other) =>
      other is RuleError && other.rule == rule && other.min == min && other.max == max;

  @override
  int get hashCode => Object.hash(rule, min, max);
}

final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$');
final _password = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)\S{8,64}$');
// Same pattern as the check constraint on public.profiles.username.
final _username = RegExp(r'^[A-Za-z0-9ĀČĒĢĪĶĻŅŠŪŽāčēģīķļņšūž._]{3,20}$');
final _weight = RegExp(r'^\d{1,3}([.,]\d)?$');

RuleError? checkEmail(String v) {
  final s = v.trim();
  if (s.isEmpty) return const RuleError(FieldRule.required);
  if (s.length > 100 || !_email.hasMatch(s)) return const RuleError(FieldRule.email);
  return null;
}

RuleError? checkPassword(String v) {
  if (v.isEmpty) return const RuleError(FieldRule.required);
  if (!_password.hasMatch(v)) return const RuleError(FieldRule.password);
  return null;
}

RuleError? checkPasswordRepeat(String v, String password) {
  if (v.isEmpty) return const RuleError(FieldRule.required);
  if (v != password) return const RuleError(FieldRule.passwordMatch);
  return null;
}

RuleError? checkUsername(String v) {
  final s = v.trim();
  if (s.isEmpty) return const RuleError(FieldRule.required);
  if (!_username.hasMatch(s)) return const RuleError(FieldRule.username);
  return null;
}

/// The user must be 14 to 100 years old (same rule as the database trigger).
RuleError? checkBirthDate(DateTime? d, DateTime today) {
  if (d == null) return const RuleError(FieldRule.required);
  final t = DateTime(today.year, today.month, today.day);
  final oldest = DateTime(t.year - 100, t.month, t.day);
  final youngest = DateTime(t.year - 14, t.month, t.day);
  if (d.isBefore(oldest) || d.isAfter(youngest)) return const RuleError(FieldRule.age);
  return null;
}

RuleError? checkIntRange(String v, int min, int max) {
  final s = v.trim();
  if (s.isEmpty) return const RuleError(FieldRule.required);
  final n = int.tryParse(s);
  if (n == null || n < min || n > max) {
    return RuleError(FieldRule.intRange, min: min, max: max);
  }
  return null;
}

/// Body weight: 30,0–300,0 kg, at most one decimal (comma or dot).
double? parseWeight(String v) {
  final s = v.trim();
  if (!_weight.hasMatch(s)) return null;
  final n = double.parse(s.replaceAll(',', '.'));
  return n < 30 || n > 300 ? null : n;
}

RuleError? checkWeight(String v) {
  if (v.trim().isEmpty) return const RuleError(FieldRule.required);
  return parseWeight(v) == null ? const RuleError(FieldRule.weight) : null;
}
