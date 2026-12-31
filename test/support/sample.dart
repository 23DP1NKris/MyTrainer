// Sample data shared by the screen tests.
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:mytrainer/common/app_scope.dart';
import 'package:mytrainer/data/app_data.dart';
import 'package:mytrainer/data/local_store.dart';
import 'package:mytrainer/data/tables.dart';
import 'package:mytrainer/l10n/app_localizations.dart';
import 'package:mytrainer/nutrition/nutrition.dart';
import 'package:mytrainer/profile/profile.dart';
import 'package:mytrainer/profile/profile_controller.dart';
import 'package:mytrainer/profile/profile_repository.dart';
import 'package:mytrainer/theme/app_theme.dart';

final sampleNow = DateTime(2026, 12, 17, 15, 20);

Product product(String name, double kcal, double p, double c, double f,
        {String? maker, int? serving, String? id}) =>
    Product.fromRow({
      'id': id ?? name,
      'name': name,
      'manufacturer': maker,
      'category': 'other',
      'kcal_100g': kcal,
      'protein_100g': p,
      'carbs_100g': c,
      'fat_100g': f,
      'serving_g': serving,
      'status': 'approved',
    });

final oats = product('Auzu pārslas', 372, 13.5, 58.7, 7, maker: 'Herkuless', serving: 60);
final banana = product('Banāns', 89, 1.1, 20, 0.3, serving: 120);
final chicken = product('Vistas fileja ar rīsiem', 150, 12, 16.6, 3.4);
final kefir = product('Kefīrs 2,5 %', 51, 3, 4, 2.5, maker: 'Lauku piens', serving: 200);

Future<AppData> emptyData([DateTime? now]) async {
  var t = now ?? sampleNow;
  // Every read moves the clock a little, so entries keep their order.
  final data = AppData(
      userId: 'u1', store: MemoryStore(), clock: () => t = t.add(const Duration(milliseconds: 1)));
  await data.open();
  return data;
}

Future<AppData> sampleData() async {
  final d = await emptyData();
  final today = d.today;
  await d.put(T.goals, [
    {'id': 'g1', 'valid_from': '2026-11-01', 'kcal': 2200, 'protein_g': 150, 'carbs_g': 250, 'fat_g': 70, 'water_ml': 2500}
  ]);
  final r = Random(4);
  for (var i = 1; i < 45; i++) {
    if (i == 5) continue;
    final day = addDays(today, -i);
    await d.saveProductEntry(product: oats, amount: 1, portions: true, meal: Meal.breakfast, day: day);
    await d.saveProductEntry(
        product: chicken, amount: 850 + r.nextInt(500).toDouble(), portions: false, meal: Meal.lunch, day: day);
    await d.addWater(1500 + r.nextInt(5) * 100, day);
  }
  await d.saveProductEntry(product: oats, amount: 60, portions: false, meal: Meal.breakfast, day: today);
  await d.saveProductEntry(product: banana, amount: 1, portions: true, meal: Meal.breakfast, day: today);
  await d.saveProductEntry(product: chicken, amount: 350, portions: false, meal: Meal.lunch, day: today);
  await d.saveProductEntry(product: kefir, amount: 1, portions: true, meal: Meal.lunch, day: today);
  for (var i = 0; i < 5; i++) {
    await d.addWater(250, today);
  }
  return d;
}

final sampleProfile = ProfileData(
  email: 'anna@example.com',
  weightKg: 82.4,
  goals: const NutritionGoals(kcal: 2200, proteinG: 150, carbsG: 250, fatG: 70),
  profile: Profile(
    id: 'u1',
    username: 'anna.b',
    gender: Gender.female,
    birthDate: DateTime(2001, 2, 18),
    heightCm: 168,
    activityLevel: ActivityLevel.moderate,
    weightGoal: WeightGoal.lose,
    workoutsPerWeek: 4,
    leaderboardConsent: true,
  ),
);

Widget app(Widget home, AppData data,
        {String lang = 'lv', Brightness brightness = Brightness.light, ProfileData? profile, ProfileController? controller}) =>
    MaterialApp(
      debugShowCheckedModeBanner: false,
      locale: Locale(lang),
      theme: appTheme(brightness),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (_, child) => AppScope(
        data: data,
        profile: controller ?? (ProfileController(ProfileRepository())..data = profile ?? sampleProfile),
        child: child!,
      ),
      home: home,
    );

/// A small exercise catalogue with two programs.
Future<void> addCatalog(AppData d) async {
  Rec x(String id, String name, String muscle, [double? step = 2.5]) => {
        'id': id,
        'name': name,
        'muscle_group': muscle,
        'type': step == null ? 'bodyweight' : 'weighted',
        'weight_step': step,
      };
  await d.cache(T.exercises, [
    x('bench', 'Spiešana guļus', 'chest'),
    x('row', 'Stieņa vilkme slīpumā', 'back'),
    x('press', 'Hanteļu spiešana sēdus', 'shoulders', 2),
    x('squat', 'Pietupieni', 'legs', 5),
    x('pullup', 'Pievilkšanās', 'back', null),
  ]);
  await d.cache(T.programs, [
    {'id': 'p1', 'name': 'Augšējā ķermeņa daļa', 'description': 'Spēka treniņš krūtīm, mugurai, pleciem un rokām.', 'duration_min': 75, 'difficulty': 'intermediate'},
    {'id': 'p2', 'name': 'Viss ķermenis iesācējiem', 'description': 'Pamata vingrinājumi visām lielajām muskuļu grupām trīs reizes nedēļā.', 'duration_min': 50, 'difficulty': 'beginner'},
  ]);
  Rec pe(String p, int pos, String e, int sets, int a, int b) => {
        'program_id': p, 'position': pos, 'exercise_id': e, 'sets': sets, 'reps_min': a, 'reps_max': b,
      };
  await d.cache(T.programExercises, [
    pe('p1', 1, 'bench', 3, 8, 10),
    pe('p1', 2, 'press', 3, 8, 12),
    pe('p1', 3, 'pullup', 3, 6, 10),
    pe('p2', 1, 'squat', 3, 8, 12),
    pe('p2', 2, 'bench', 3, 8, 12),
  ]);
}
