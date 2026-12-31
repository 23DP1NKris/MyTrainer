import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/nutrition/nutrition.dart';
import 'package:mytrainer/nutrition/product_repository.dart';
import 'package:mytrainer/nutrition/voice_food.dart';
import 'package:mytrainer/nutrition/voice_food_page.dart';
import 'package:mytrainer/training/training.dart';
import 'package:mytrainer/training/log_workout_page.dart';
import 'package:mytrainer/training/workout_ai.dart';
import 'package:mytrainer/training/workout_page.dart';
import 'package:mytrainer/voice/voice.dart';

import 'support/render.dart';
import 'support/sample.dart';
import 'support/screens.dart';

/// Says what the test tells it to.
class FakeVoice extends Voice {
  void Function(String text, bool done)? say;
  void Function(VoiceProblem)? fail;
  String? language;

  @override
  Future<void> start(String language,
      {required void Function(String text, bool done) onText,
      required void Function(VoiceProblem) onProblem}) async {
    this.language = language;
    say = onText;
    fail = onProblem;
  }

  @override
  Future<void> finish() async {}
  @override
  Future<void> cancel() async {}
}

/// Answers with [reply], or fails like without the internet.
class FakeWorkoutAi extends WorkoutAi {
  FakeWorkoutAi([this.reply]);
  final Map<String, dynamic>? reply;
  final asked = <String>[];

  @override
  Future<List<HeardExercise>> read(String text, String language) async {
    asked.add('$language $text');
    await Future<void>.delayed(const Duration(milliseconds: 300));
    if (reply == null) throw const ScanException(ScanProblem.server);
    return heardExercises(reply!);
  }
}

Map<String, dynamic> _heard(String? id, String name, List<(int, num?, num?)> sets) => {
      'id': id,
      'name': name,
      'sets': [
        for (final (n, w, r) in sets) {'count': n, 'weight_kg': w, 'reps': r, 'rpe': null}
      ],
    };

void main() {
  setUpAll(loadFonts);
  late FakeVoice fake;
  setUp(() => voice = fake = FakeVoice());

  Future<List<String>> found(String text, FakeFoods foods) async => [
        for (final i in (await VoiceFoods(foods).understand(text, 'en')).items)
          '${i.product?.name} ${i.grams} ${i.nutrients?.kcal}'
      ];

  test('simple sentences never reach the AI', () async {
    final foods = FakeFoods(const []);
    for (final (text, want) in [
      ('100g of white bread', ['Baltmaize 100.0 267.0']),
      ('100 grami baltmaizes', ['Baltmaize 100.0 267.0']),
      ('100 грамм белого хлеба', ['Baltmaize 100.0 267.0']),
      ('two slices of white bread and 2 boiled eggs',
        ['Baltmaize 58.0 155.0', 'Olas, vārītas 100.0 155.0']),
      ('an apple', ['Āboli 180.0 94.0']),
      ('200 g white rice boiled', ['Baltie rīsi, vārīti 200.0 260.0']),
      ('200 ml whole milk', ['Pilnpiens 200.0 122.0']),
      ('one Big Mac', ['Big Mac 222.0 555.0']),
      ('Big Mac', ['Big Mac 222.0 555.0']),
      // The usual form needn't be said.
      ('200 g of rice', ['Baltie rīsi, vārīti 200.0 260.0']),
      ('200 грамм варёного риса', ['Baltie rīsi, vārīti 200.0 260.0']),
      ('200 g vārītu rīsu', ['Baltie rīsi, vārīti 200.0 260.0']),
      ('100 g rupjmaizes', ['Rupjmaize 100.0 258.0']),
      ('200 ml piena', ['Piens, 2% 200.0 100.0']),
    ]) {
      expect(await found(text, foods), want, reason: text);
    }
    expect(foods.asked, isEmpty);
  });

  test('unclear sentences go to the AI', () async {
    for (final text in ['200 g of dry rice', '100 g maizes', '100 g piena 3,5%', 'a bowl of soup', 'bread', '100 g of dragon', '2 whole milk']) {
      final foods = FakeFoods([
        SpokenEstimate(const FoodItem('Rīsi', 200, Nutrients(300, 4, 60, 1)),
            product: FakeFoods.products[4]),
        const SpokenEstimate(FoodItem('Zupa', 300, Nutrients(150, 6, 20, 5))),
        const SpokenEstimate(FoodItem('Burgers', 222, Nutrients(500, 27, 42, 25)), brand: 'Big Mac'),
      ]);
      // The list's values win over the AI's own.
      expect(await found(text, foods),
          ['Baltie rīsi, vārīti 200.0 260.0', 'null 300.0 150.0', 'Big Mac 222.0 555.0'],
          reason: text);
      expect(foods.asked, [text]);
    }
  });

  test('without the AI the clear foods stay', () async {
    final meal = await VoiceFoods(FakeFoods()).understand('2 boiled eggs and some soup', 'en');
    expect(meal.problem, isA<ScanException>());
    expect(meal.items.map((i) => i.product?.name), ['Olas, vārītas', null]);
  });

  testWidgets('a spoken meal is checked and saved', (tester) async {
    final d = await sampleData();
    final before = d.foodOn(d.today).length;
    await show(
        tester,
        'voice_food_page',
        app(
            VoiceFoodPage(
                text: 'brokastīs 2 vārītas olas un 100 g zupas',
                day: d.today,
                meal: Meal.lunch,
                repository: FakeFoods([
                  SpokenEstimate(const FoodItem('Vārītas olas', 100, Nutrients(150, 12, 1, 10)),
                      product: FakeFoods.products[6]),
                  const SpokenEstimate(FoodItem('Dārzeņu zupa', 100, Nutrients(40, 1, 6, 1))),
                ])),
            d));
    await tester.pumpAndSettle();
    expect(find.text('Olas, vārītas'), findsOneWidget);
    expect(find.text('MI novērtējums'), findsOneWidget);
    await tester.enterText(find.widgetWithText(TextField, '100').last, '200');
    await tester.pump();
    expect(find.text('80 kcal'), findsOneWidget);
    await tester.ensureVisible(find.text('Pievienot dienasgrāmatai'));
    await tester.tap(find.text('Pievienot dienasgrāmatai'));
    await tester.pumpAndSettle();
    final added = d.foodOn(d.today).toList().sublist(before);
    expect([for (final r in added) (r['name'], r['source'], r['meal'], r['kcal'])], [
      ('Olas, vārītas', 'product', 'breakfast', 155.0),
      ('Dārzeņu zupa', 'ai', 'breakfast', 80.0),
    ]);
  });

  testWidgets('a food nobody knows has to be chosen first', (tester) async {
    final d = await sampleData();
    await show(
        tester,
        'voice_food_choose',
        app(VoiceFoodPage(text: '200 g brūnie vārīti', day: d.today, repository: FakeFoods()), d));
    await tester.pumpAndSettle();
    FilledButton save() => tester.widget(find.widgetWithText(FilledButton, 'Pievienot dienasgrāmatai'));
    expect(save().onPressed, isNull);
    expect(find.text('brūnie vārīti'), findsOneWidget);
    await tester.tap(find.text('Izvēlies produktu'));
    await tester.pumpAndSettle();
    await capture(tester, 'voice_food_products');
    await tester.tap(find.text('Brūnie rīsi, vārīti'));
    await tester.pumpAndSettle();
    expect(find.text('246 kcal'), findsOneWidget);
    expect(save().onPressed, isNotNull);
  });

  testWidgets('sets are filled in by voice', (tester) async {
    final d = await sampleData();
    await addCatalog(d);
    await d.startWorkout(d.program('p1'));
    await show(tester, 'voice_workout', app(const WorkoutPage(), d));
    await tester.tap(find.text('Ar balsi'));
    await tester.pumpAndSettle();
    expect(fake.language, 'lv');
    fake.say!('80 kilogrami', false);
    await tester.pump();
    await capture(tester, 'voice_listening');
    fake.say!('80 kilogrami 8 reizes', true);
    await tester.pumpAndSettle();
    expect(find.text('80 kg × 8'), findsOneWidget);
    await capture(tester, 'voice_set_check');
    // Nothing changes before it is confirmed.
    expect(d.active!.exercises.first.doneCount, 0);
    await tester.tap(find.widgetWithText(FilledButton, 'Izpildīts'));
    await tester.pump(const Duration(seconds: 1)); // the rest timer keeps running
    final first = d.active!.exercises.first.sets.first;
    expect((first.weight, first.reps, first.done), (80.0, 8, true));
  });

  Future<void> writeWorkout(WidgetTester tester, String text) async {
    final d = await sampleData();
    await addCatalog(d);
    await show(tester, 'log_ai', app(const LogWorkoutPage(), d), size: const Size(392, 1100));
    await tester.enterText(find.byType(TextField).first, text);
    await tester.pump();
    await tester.tap(find.text('Nolasīt tekstu'));
    await tester.pump(const Duration(milliseconds: 100));
  }

  testWidgets('a workout the app cannot read goes to the AI', (tester) async {
    final ai = workoutAi = FakeWorkoutAi({
      'exercises': [
        _heard('bench', 'Bench press', [(3, 80, 8), (1, 85, 6)]),
        _heard('pullup', 'Pull-up', [(1, null, 10)]),
        _heard(null, 'Zerčera pietupieni', [(2, 60, 5)]),
      ]
    });
    await writeWorkout(tester, 'benčs trīsreiz pa astoņi ar astoņdesmit un vēl šis tas');
    expect(find.text('Precizēju ar MI…'), findsOneWidget);
    await tester.pumpAndSettle();
    await capture(tester, 'log_ai_read');
    expect(ai.asked, hasLength(1));
    expect(find.text('1. Spiešana guļus'), findsOneWidget);
    expect(find.text('2. Pievilkšanās'), findsOneWidget);
    expect(find.text('85'), findsOneWidget);
    expect(find.text('“Zerčera pietupieni”'), findsOneWidget);
    expect(find.text('Kurš vingrinājums tas bija?'), findsOneWidget);
  });

  testWidgets('a clear workout stays on the phone', (tester) async {
    final ai = workoutAi = FakeWorkoutAi();
    await writeWorkout(tester, 'spiešana guļus 3x8 80 kg');
    await tester.pumpAndSettle();
    expect(ai.asked, isEmpty);
    expect(find.text('1. Spiešana guļus'), findsOneWidget);
  });

  testWidgets('without the AI the text stays for another try', (tester) async {
    workoutAi = FakeWorkoutAi();
    await writeWorkout(tester, 'nekas saprotams');
    await tester.pumpAndSettle();
    expect(find.textContaining('Neizdevās saprast tekstu'), findsOneWidget);
    expect(find.text('nekas saprotams'), findsOneWidget);
  });

  testWidgets('an unclear set goes to the AI', (tester) async {
    final d = await sampleData();
    await addCatalog(d);
    await d.startWorkout(d.program('p1'));
    final ai = workoutAi = FakeWorkoutAi({
      'exercises': [_heard('bench', 'Bench', [(2, 82.5, 6)])]
    });
    await show(tester, 'voice_ai', app(const WorkoutPage(), d));
    await tester.tap(find.text('Ar balsi'));
    await tester.pumpAndSettle();
    fake.say!('divas sērijas kā iepriekš, tikai smagāk', true);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));
    await capture(tester, 'voice_asking');
    await tester.pumpAndSettle();
    expect(ai.asked.single, startsWith('lv Spiešana guļus: '));
    expect(find.text('2 × 82,5 kg × 6'), findsOneWidget);
  });

  testWidgets('without speech the text can be typed', (tester) async {
    final d = await sampleData();
    await show(
        tester,
        'voice_button',
        app(
            Builder(
                builder: (context) => Scaffold(
                    body: TextButton(
                        onPressed: () => logFoodByVoice(context, day: d.today),
                        child: const Text('go')))),
            d));
    await tester.tap(find.text('go'));
    await tester.pumpAndSettle();
    fake.fail!(VoiceProblem.language);
    await tester.pumpAndSettle();
    expect(find.textContaining('neatbalsta lietotnes valodu'), findsOneWidget);
    await capture(tester, 'voice_problem');
    await tester.enterText(find.byType(TextField), '2 olas');
    await tester.pump();
    await tester.tap(find.text('Turpināt'));
    await tester.pump(const Duration(seconds: 1));
    await tester.pump(const Duration(seconds: 1));
    expect(find.byType(VoiceFoodPage), findsOneWidget);
  });
}
