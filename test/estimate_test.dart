import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mytrainer/nutrition/estimate_page.dart';
import 'package:mytrainer/nutrition/nutrition.dart';
import 'package:mytrainer/nutrition/product_repository.dart';

import 'support/render.dart';
import 'support/sample.dart';

class _Products extends ProductRepository {
  @override
  Future<List<Product>> search(List<List<String>> words, ProductCategory? category) async => const [
        Product(
            id: 'mac',
            name: 'Big Mac',
            manufacturer: "McDonald's",
            category: ProductCategory.readyMeals,
            per100: Nutrients(250.5, 12.6, 20.7, 12.6),
            servingG: 222,
            row: {'weight_estimated': true}),
      ];
}

const _reply = {
  'name': 'Big Mac ar frī',
  'grams': 320,
  'kcal': 800,
  'protein_g': 30.0,
  'carbs_g': 80.0,
  'fat_g': 40.0,
  'confidence': 45,
  'product': "McDonald's Big Mac",
  'items': [
    {'name': 'Big Mac', 'grams': 220, 'kcal': 500, 'protein_g': 27.0, 'carbs_g': 42.0, 'fat_g': 25.0},
    {'name': 'Kartupeļi frī', 'grams': 100, 'kcal': 300, 'protein_g': 3.0, 'carbs_g': 38.0, 'fat_g': 15.0},
  ],
};

void main() {
  setUpAll(loadFonts);

  test('the confidence is a share of one', () {
    final e = FoodEstimate.fromReply(_reply);
    expect(e.confidence, 0.45);
    expect(e.items.map((i) => i.name), ['Big Mac', 'Kartupeļi frī']);
  });

  testWidgets('amount, eaten part and foods change the values', (tester) async {
    final d = await sampleData();
    await show(
        tester,
        'estimate_items',
        app(
            EstimatePage(
                estimate: FoodEstimate.fromReply(_reply),
                photo: null,
                day: d.today,
                meal: Meal.lunch,
                repository: _Products()),
            d),
        size: const Size(393, 1500));
    String value(String label) => tester
        .widget<EditableText>(find.descendant(
            of: find.ancestor(of: find.text(label), matching: find.byType(TextFormField)),
            matching: find.byType(EditableText)))
        .controller
        .text;
    expect(find.textContaining('45'), findsWidgets);
    expect(find.byIcon(Icons.warning_amber_rounded), findsOneWidget);
    expect(find.text("McDonald's"), findsOneWidget);

    await tester.tap(find.text('½'));
    await tester.pump();
    expect(value('Daudzums, g'), '160');
    expect(value('Tauki, g'), '20');

    await tester.tap(find.text('Kartupeļi frī'));
    await tester.pump();
    expect(value('Daudzums, g'), '110');
    expect(value('Tauki, g'), '12,5');

    await tester.enterText(
        find.ancestor(of: find.text('Daudzums, g'), matching: find.byType(TextFormField)), '220');
    await tester.pump();
    expect(value('Tauki, g'), '25');
  });
}
