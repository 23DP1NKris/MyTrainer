import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/admin/admin_page.dart';
import 'package:mytrainer/admin/admin_repository.dart';
import 'package:mytrainer/admin/catalog_forms.dart';
import 'package:mytrainer/admin/user_page.dart';
import 'package:mytrainer/auth/login_page.dart';
import 'package:mytrainer/auth/register_page.dart';
import 'package:mytrainer/data/local_store.dart';
import 'package:mytrainer/moderation/moderation_page.dart';
import 'package:mytrainer/moderation/moderation_repository.dart';
import 'package:mytrainer/nutrition/nutrition.dart';
import 'package:mytrainer/profile/goals_page.dart';
import 'package:mytrainer/profile/profile.dart';
import 'package:mytrainer/profile/profile_controller.dart';
import 'package:mytrainer/profile/profile_page.dart';
import 'package:mytrainer/profile/profile_repository.dart';
import 'package:mytrainer/profile/sources_page.dart';
import 'package:mytrainer/training/training.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import 'support/render.dart';
import 'support/sample.dart';

Product pendingProduct(double kcal) => Product.fromRow({
      'id': 'p1',
      'name': 'Kefīrs 2,5 %',
      'manufacturer': 'Lauku piens',
      'barcode': '4750000123457',
      'category': 'dairy',
      'kcal_100g': kcal,
      'protein_100g': 3.0,
      'carbs_100g': 4.0,
      'fat_100g': 2.5,
      'status': 'pending',
      'created_at': '2026-09-29T10:00:00Z',
    });

class FakeModeration extends ModerationRepository {
  final saved = <(String?, String?)>[];
  PostgrestException? error;

  @override
  Future<List<PendingProduct>> pending() async => [
        PendingProduct(pendingProduct(51), submitter: 'janis_sporto'),
        PendingProduct(pendingProduct(90), submitter: 'marta', barcodeExists: true),
      ];

  @override
  Future<void> save(String id, Rec fields, {String? status, String? reason}) async {
    if (error != null) throw error!;
    saved.add((status, reason));
  }
}

class FakeAdmin extends AdminRepository {
  final updates = <Rec>[];
  Rec? program;
  List<Rec>? lines;

  @override
  String? get myId => 'u1';

  @override
  Future<List<UserSummary>> users(String search) async => [
        for (final (id, name, role, status) in [
          ('u1', 'anna.b', 'admin', 'active'),
          ('u2', 'janis_sporto', 'moderator', 'active'),
          ('u3', 'viltus_dati', 'user', 'blocked'),
        ])
          UserSummary({
            'id': id,
            'username': name,
            'email': '$name@example.com',
            'role': role,
            'status': status,
            'created_at': '2026-10-02T10:00:00Z'
          })
      ];

  @override
  Future<Profile> profile(String id) async =>
      Profile(id: id, username: 'x', role: id == 'u1' ? UserRole.admin : UserRole.user);

  @override
  Future<void> updateProfile(String id, Rec fields) async => updates.add(fields);

  @override
  Future<void> saveProgram(Rec p, List<Rec> exercises) async {
    program = p;
    lines = exercises;
  }
}

void main() {
  setUpAll(loadFonts);

  testWidgets('sign-in screen', (tester) async {
    final d = await emptyData();
    await show(tester, 'login_lv', app(LoginPage(repository: ProfileRepository()), d));
    await show(tester, 'login_en_360_130_dark',
        app(LoginPage(repository: ProfileRepository()), d, lang: 'en', brightness: Brightness.dark),
        size: const Size(360, 760), textScale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('no account without accepting the privacy policy (NFP-11)', (tester) async {
    final d = await emptyData();
    await show(tester, 'register_lv', app(RegisterPage(repository: ProfileRepository()), d),
        size: const Size(392, 1000));
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.text('Lai izveidotu kontu, jāpiekrīt privātuma politikai.'), findsOneWidget);
    await tester.tap(find.text('Lasīt privātuma politiku'));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('Tavas tiesības'), 200,
        scrollable: find.byType(Scrollable).last);
    expect(find.text('Tavas tiesības'), findsOneWidget);
    await tester.scrollUntilVisible(find.textContaining('privacy@mytrainerapp.club'), 200,
        scrollable: find.byType(Scrollable).last);
    expect(find.textContaining('privacy@mytrainerapp.club'), findsOneWidget);
  });

  testWidgets('profile', (tester) async {
    final d = await emptyData();
    final c = ProfileController(ProfileRepository())..data = sampleProfile;
    await show(tester, 'profile_lv', app(Scaffold(body: ProfilePage(controller: c)), d),
        size: const Size(392, 1500));
    await show(tester, 'profile_360_130', app(Scaffold(body: ProfilePage(controller: c)), d),
        size: const Size(360, 1900), textScale: 1.3);
    expect(tester.takeException(), isNull);
  });

  testWidgets('sources credit Open Food Facts and the font', (tester) async {
    final d = await emptyData();
    await show(tester, 'sources_lv', app(const SourcesPage(), d));
    expect(find.textContaining('openfoodfacts.org'), findsOneWidget);
    expect(find.textContaining('SIL Open Font License'), findsOneWidget);
  });

  testWidgets('goals: PZ-02 when the nutrients do not add up, then saved (FP-16)', (tester) async {
    final d = await sampleData();
    await show(tester, 'goals_lv', app(const GoalsPage(), d));
    await tester.enterText(find.byType(TextFormField).first, '3000');
    await tester.tap(find.byType(FilledButton));
    await tester.pumpAndSettle();
    expect(find.textContaining('atšķiras no dienas mērķa'), findsOneWidget);
    await tester.tap(find.descendant(
        of: find.byType(AlertDialog), matching: find.byType(FilledButton)));
    await tester.pumpAndSettle();
    expect(d.goalsOn(d.today)!.kcal, 3000);
    // Yesterday is still judged by the earlier goal.
    expect(d.goalsOn(addDays(d.today, -1))!.kcal, 2200);
  });

  testWidgets('moderation list, rejection needs a reason (IZ-06, FP-32)', (tester) async {
    final d = await emptyData();
    final repo = FakeModeration();
    await show(tester, 'moderation_lv', app(ModerationPage(repository: repo), d));
    expect(find.text('Brīdinājumu nav'), findsOneWidget);
    expect(find.text('Svītrkods jau ir datubāzē'), findsOneWidget);
    expect(find.text('Enerģētiskā vērtība neatbilst uzturvielām'), findsOneWidget);
    await tester.tap(find.text('Kefīrs 2,5 %').first);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Noraidīt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Noraidīt'));
    await tester.pumpAndSettle();
    final send = find.descendant(of: find.byType(AlertDialog), matching: find.byType(FilledButton));
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(repo.saved, isEmpty);
    await tester.enterText(
        find.descendant(of: find.byType(AlertDialog), matching: find.byType(TextField)),
        'Nepareizi dati.');
    await tester.tap(send);
    await tester.pumpAndSettle();
    expect(repo.saved.single, ('rejected', 'Nepareizi dati.'));
  });

  testWidgets('approving a taken barcode shows KĻ-08', (tester) async {
    final d = await emptyData();
    final repo = FakeModeration()..error = const PostgrestException(message: '', code: '23505');
    await show(
        tester,
        'review_lv',
        app(
            ReviewPage(
                item: PendingProduct(pendingProduct(51)), repository: repo, approved: false),
            d));
    await tester.ensureVisible(find.text('Apstiprināt'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apstiprināt'));
    await tester.pumpAndSettle();
    expect(find.text('Produkts ar šo svītrkodu jau ir datubāzē.'), findsOneWidget);
  });

  testWidgets('administration: own role is protected (KĻ-10)', (tester) async {
    final d = await emptyData();
    final repo = FakeAdmin();
    await show(tester, 'admin_users', app(AdminPage(repository: repo), d));
    expect(find.text('Bloķēts'), findsOneWidget);
    final users = await repo.users('');
    await show(tester, 'admin_user', app(UserPage(key: const ValueKey(1), user: users[0], repository: repo), d));
    await tester.tap(find.text('Lietotājs'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.text('Nevar noņemt administratora lomu pašam sev.'), findsOneWidget);
    expect(repo.updates, isEmpty);
    expect(find.text('Dzēst lietotāju'), findsNothing);
    await show(tester, 'admin_user2', app(UserPage(key: const ValueKey(2), user: users[1], repository: repo), d));
    await tester.tap(find.text('Moderators'));
    await tester.pumpAndSettle();
    expect(repo.updates.single, {'role': 'moderator'});
  });

  testWidgets('program form keeps the order and the ranges (6.5.)', (tester) async {
    final d = await emptyData();
    await addCatalog(d);
    final repo = FakeAdmin();
    await show(tester, 'admin_program',
        app(ProgramFormPage(repository: repo, program: d.program('p1')), d),
        size: const Size(360, 1700), textScale: 1.3);
    expect(tester.takeException(), isNull);
    await tester.tap(find.byIcon(Icons.arrow_upward).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Saglabāt'));
    await tester.pumpAndSettle();
    expect(repo.lines!.map((l) => l['exercise_id']), ['press', 'bench', 'pullup']);
    expect(repo.program!['duration_min'], 75);
  });

  testWidgets('an exercise used in a program is not deleted (KĻ-11)', (tester) async {
    final d = await emptyData();
    await addCatalog(d);
    await show(tester, 'admin_exercise',
        app(ExerciseFormPage(repository: FakeAdmin(), exercise: d.exercise('bench')), d));
    await tester.tap(find.text('Dzēst vingrinājumu'));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.textContaining('iekļauts treniņu programmās'), findsOneWidget);
  });
}
