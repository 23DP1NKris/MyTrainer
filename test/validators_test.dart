import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/profile/validators.dart';

void main() {
  test('email', () {
    expect(checkEmail(''), const RuleError(FieldRule.required));
    expect(checkEmail('anna.berzina@gmail.com'), isNull);
    expect(checkEmail('anna berzina@gmail.com'), const RuleError(FieldRule.email));
    expect(checkEmail('anna@gmail'), const RuleError(FieldRule.email));
  });

  test('password needs 8–64 chars, upper, lower and digit, no spaces', () {
    expect(checkPassword('Trenins2026'), isNull);
    expect(checkPassword('trenins2026'), const RuleError(FieldRule.password));
    expect(checkPassword('Trenins'), const RuleError(FieldRule.password));
    expect(checkPassword('Trenins 2026'), const RuleError(FieldRule.password));
    expect(checkPasswordRepeat('Trenins2026', 'Trenins2025'),
        const RuleError(FieldRule.passwordMatch));
  });

  test('username allows Latvian letters, dot and underscore', () {
    expect(checkUsername('janis_sporto'), isNull);
    expect(checkUsername('Jānis.Ķ'), isNull);
    expect(checkUsername('ab'), const RuleError(FieldRule.username));
    expect(checkUsername('jānis sporto'), const RuleError(FieldRule.username));
  });

  test('birth date: 14 to 100 years old', () {
    final today = DateTime(2026, 12, 10);
    expect(checkBirthDate(null, today), const RuleError(FieldRule.required));
    expect(checkBirthDate(DateTime(2001, 2, 18), today), isNull);
    expect(checkBirthDate(DateTime(2012, 12, 10), today), isNull);
    expect(checkBirthDate(DateTime(2012, 12, 11), today), const RuleError(FieldRule.age));
    expect(checkBirthDate(DateTime(1926, 12, 9), today), const RuleError(FieldRule.age));
  });

  test('height range', () {
    expect(checkIntRange('178', 100, 250), isNull);
    expect(checkIntRange('99', 100, 250), const RuleError(FieldRule.intRange, min: 100, max: 250));
    expect(checkIntRange('17x', 100, 250), const RuleError(FieldRule.intRange, min: 100, max: 250));
  });

  test('weight accepts comma or dot with one decimal', () {
    expect(parseWeight('82,4'), 82.4);
    expect(parseWeight('82.4'), 82.4);
    expect(parseWeight('82'), 82);
    expect(parseWeight('82,45'), isNull);
    expect(parseWeight('29,9'), isNull);
    expect(parseWeight('300,1'), isNull);
    expect(checkWeight(''), const RuleError(FieldRule.required));
  });
}
