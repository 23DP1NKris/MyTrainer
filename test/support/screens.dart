// Every screen of the app with sample data, for the tests that go through all.
import 'package:flutter/material.dart';
import 'package:mytrainer/admin/admin_page.dart';
import 'package:mytrainer/admin/catalog_forms.dart';
import 'package:mytrainer/auth/intro_page.dart';
import 'package:mytrainer/auth/login_page.dart';
import 'package:mytrainer/auth/new_password_page.dart';
import 'package:mytrainer/auth/register_page.dart';
import 'package:mytrainer/data/app_data.dart';
import 'package:mytrainer/shell/app_shell.dart';
import 'package:mytrainer/data/local_store.dart';
import 'package:mytrainer/moderation/moderation_page.dart';
import 'package:mytrainer/moderation/moderation_repository.dart';
import 'package:mytrainer/nutrition/basic_foods.dart';
import 'package:mytrainer/nutrition/entry_page.dart';
import 'package:mytrainer/nutrition/estimate_page.dart';
import 'package:mytrainer/nutrition/food_words.dart';
import 'package:mytrainer/nutrition/nutrition.dart';
import 'package:mytrainer/nutrition/product_form_page.dart';
import 'package:mytrainer/nutrition/product_repository.dart';
import 'package:mytrainer/nutrition/product_search_page.dart';
import 'package:mytrainer/nutrition/scan_page.dart';
import 'package:mytrainer/nutrition/voice_food_page.dart';
import 'package:mytrainer/premium/premium_page.dart';
import 'package:mytrainer/premium/subscription_page.dart';
import 'package:mytrainer/progress/analysis_page.dart';
import 'package:mytrainer/progress/overload_page.dart';
import 'package:mytrainer/profile/change_password_page.dart';
import 'package:mytrainer/profile/goals_page.dart';
import 'package:mytrainer/profile/notifications_page.dart';
import 'package:mytrainer/profile/privacy_page.dart';
import 'package:mytrainer/profile/profile_controller.dart';
import 'package:mytrainer/profile/profile_form_page.dart';
import 'package:mytrainer/profile/profile_page.dart';
import 'package:mytrainer/profile/profile_repository.dart';
import 'package:mytrainer/profile/sources_page.dart';
import 'package:mytrainer/progress/leaderboard.dart';
import 'package:mytrainer/progress/progress_page.dart';
import 'package:mytrainer/reminders/reminders_page.dart';
import 'package:mytrainer/training/exercise_picker.dart';
import 'package:mytrainer/training/history_page.dart';
import 'package:mytrainer/training/log_workout_page.dart';
import 'package:mytrainer/training/own_program_page.dart';
import 'package:mytrainer/training/program_page.dart';
import 'package:mytrainer/training/programs_page.dart';
import 'package:mytrainer/training/training.dart';
import 'package:mytrainer/training/training_page.dart';
import 'package:mytrainer/training/workout_page.dart';

import '../account_screens_test.dart' show FakeAdmin, FakeModeration, pendingProduct;
import 'sample.dart';

class FakeBoard extends LeaderboardRepository {
  @override
  Future<void> refresh(AppData data, int days) async {}
}

class FakeSearch extends ProductRepository {
  @override
  Future<List<Product>> search(List<List<String>> words, ProductCategory? category) async => [oats, kefir];
}

/// Knows a few foods; everything else needs the AI, which isn't there.
class FakeFoods extends ProductRepository {
  FakeFoods([this.answer]);
  final List<SpokenEstimate>? answer;
  final asked = <String>[];

  static Product _p(String name, String category, double kcal, {int? serving, String? maker}) =>
      Product.fromRow({
        ...product(name, kcal, 5, 10, 2, serving: serving, maker: maker).row,
        'category': category,
      });
  static final products = [
    _p('Baltmaize', 'grains_bread', 267, serving: 29),
    _p('Maizītes', 'grains_bread', 310, serving: 28),
    _p('Rupjmaize', 'grains_bread', 258, serving: 32),
    _p('Piens, 2%', 'dairy', 50),
    _p('Baltie rīsi, vārīti', 'grains_bread', 130),
    _p('Brūnie rīsi, vārīti', 'grains_bread', 123),
    _p('Olas, vārītas', 'other', 155, serving: 50),
    _p('Olas', 'other', 143, serving: 50),
    _p('Āboli', 'vegetables_fruit', 52, serving: 180),
    _p('Pilnpiens', 'dairy', 61),
    _p('Baltmaize Zeltene 350g', 'grains_bread', 250, maker: 'Zeltene'),
    _p('Big Mac', 'ready_meals', 250, serving: 222, maker: "McDonald's"),
  ];

  @override
  Future<List<Product>> search(List<List<String>> words, ProductCategory? category) async => [
        for (final p in products)
          if (matchesWords(
              '${p.name} ${p.manufacturer ?? ''} ${(basicFoods[p.name] ?? const []).join(' ')}',
              words))
            p
      ];

  @override
  Future<List<SpokenEstimate>> recogniseText(String text, String language) async {
    asked.add(text);
    if (answer == null) throw const ScanException(ScanProblem.notReady);
    return answer!;
  }
}

class FakeMessages extends NotificationsRepository {
  @override
  Future<List<Rec>> load() async => [
        {
          'id': 'n',
          'text': 'Jūsu pievienotais produkts "Kefīrs 2,5 %" ir apstiprināts.',
          'is_read': true,
          'created_at': '2026-12-16T10:00:00Z',
        }
      ];
}

Future<AppData> screenData() async {
  final d = await sampleData();
  await addCatalog(d);
  final w = await d.startWorkout(d.program('p1'));
  for (final s in w.exercises.expand((e) => e.sets)) {
    s
      ..weight ??= 20
      ..reps = 10
      ..rpe = 8
      ..done = true;
  }
  await d.finishWorkout(w);
  await d.startWorkout(d.program('p1'));
  return d;
}

final _profile = ProfileController(ProfileRepository())..data = sampleProfile;
final screens = <String, Widget Function(AppData)>{
  'nutrition': (_) => const AppShell(),
  'entry': (d) => EntryPage(product: oats, day: d.today, meal: Meal.breakfast),
  'product_form': (d) => ProductFormPage(day: d.today, meal: Meal.lunch),
  'training': (_) => const Scaffold(body: TrainingPage()),
  'program': (_) => const ProgramPage(programId: 'p1'),
  'programs': (_) => const ProgramsPage(),
  'log_workout': (_) => const LogWorkoutPage(),
  'analysis': (_) => const AnalysisPage(),
  'overload': (_) => const OverloadPage(),
  'premium': (_) => const PremiumPage(),
  'subscription': (_) => const SubscriptionPage(),
  'own_program': (_) => const OwnProgramPage(),
  'workout': (_) => const WorkoutPage(),
  'picker': (_) => const ExercisePicker(),
  'history': (_) => const HistoryPage(),
  'history_detail': (d) => WorkoutDetailPage(id: d.workoutHistory().first['id'] as String),
  'profile': (_) => Scaffold(body: ProfilePage(controller: _profile)),
  'profile_form': (_) => ProfileFormPage(controller: _profile),
  'goals': (_) => const GoalsPage(),
  'reminders': (_) => const RemindersPage(),
  'reminder_form': (_) => const ReminderFormPage(),
  'privacy': (_) => const PrivacyPage(),
  'sources': (_) => const SourcesPage(),
  'estimate': (d) => EstimatePage(
      estimate: const FoodEstimate('Banāns', 120, Nutrients(107, 1, 24, 0), 0.8),
      photo: null,
      day: d.today,
      meal: Meal.lunch),
  'search': (d) => ProductSearchPage(day: d.today, meal: Meal.lunch, repository: FakeSearch()),
  'voice_food': (d) => VoiceFoodPage(
      text: '100 g', day: d.today, meal: Meal.lunch, repository: FakeFoods([
        SpokenEstimate(const FoodItem('100', 100, Nutrients(267, 9, 49, 3)),
            product: FakeFoods.products.first),
        const SpokenEstimate(FoodItem('300', 300, Nutrients(150, 6, 20, 5))),
      ])),
  'camera': (d) => ScanPage(day: d.today, meal: Meal.lunch),
  'notifications': (_) => NotificationsPage(repository: FakeMessages()),
  'progress': (_) => Scaffold(body: ProgressPage(repository: FakeBoard())),
  'leaderboard': (_) => Scaffold(body: ProgressPage(repository: FakeBoard(), table: true)),
  'moderation': (_) => ModerationPage(repository: FakeModeration()),
  'review': (_) => ReviewPage(
      item: PendingProduct(pendingProduct(51), submitter: 'marta', barcodeExists: true),
      repository: FakeModeration(),
      approved: false),
  'admin': (_) => AdminPage(repository: FakeAdmin()),
  'admin_program': (d) => ProgramFormPage(repository: FakeAdmin(), program: d.program('p1')),
  'admin_exercise': (d) =>
      ExerciseFormPage(repository: FakeAdmin(), exercise: d.exercise('bench')),
  'change_password': (_) => ChangePasswordPage(repository: ProfileRepository()),
  'new_password': (_) => NewPasswordPage(repository: ProfileRepository()),
  'intro': (_) => IntroPage(onDone: () {}),
  'login': (_) => LoginPage(repository: ProfileRepository()),
  'register': (_) => RegisterPage(repository: ProfileRepository()),
};
