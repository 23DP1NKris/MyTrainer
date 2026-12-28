// node --experimental-strip-types --test supabase/tests/shared.test.ts
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { outputText, readEstimate } from '../functions/_shared/estimate.ts';
import { toRow, validBarcode } from '../functions/_shared/open_food_facts.ts';

const meal = {
  is_food: true, name: 'Vistas salāti', grams: 350.4, kcal: 420.6,
  protein_g: 35.04, carbs_g: 12, fat_g: 24.96, confidence: 78,
};

test('estimate is read from the model output', () => {
  const text = outputText({
    steps: [{ type: 'thought' },
      { type: 'model_output', content: [{ type: 'text', text: JSON.stringify(meal) }] }],
  });
  assert.deepEqual(readEstimate(text), {
    name: 'Vistas salāti', grams: 350, kcal: 421, protein_g: 35, carbs_g: 12, fat_g: 25, confidence: 78,
  });
});

test('impossible answers are refused (KĻ-13)', () => {
  for (const wrong of [{ is_food: false }, { kcal: 5001 }, { fat_g: -1 }, { grams: null },
    { grams: 0 }, { name: '' }, { protein_g: '12' }]) {
    assert.equal(readEstimate(JSON.stringify({ ...meal, ...wrong })), null, JSON.stringify(wrong));
  }
  assert.equal(readEstimate('Sorry'), null);
  assert.equal(readEstimate(outputText({})), null);
});

test('barcode check digit', () => {
  for (const ok of ['3017620422003', '96385074', '036000291452']) assert.ok(validBarcode(ok), ok);
  for (const bad of ['3017620422004', '123', '30176204220030', 3017620422003, null]) {
    assert.ok(!validBarcode(bad), String(bad));
  }
});

const nutella = {
  product_name: 'Nutella', brands: 'Ferrero, Nutella', serving_quantity: '15',
  categories_tags: ['en:breakfasts', 'en:spreads', 'en:sweet-spreads', 'en:chocolate-spreads'],
  nutriments: { 'energy-kcal_100g': 539, energy_100g: 2252, proteins_100g: 6.3, carbohydrates_100g: 57.5, fat_100g: 30.9 },
};

test('Open Food Facts product becomes a row (FP-35)', () => {
  assert.deepEqual(toRow('3017620422003', nutella), {
    complete: true,
    row: {
      name: 'Nutella', manufacturer: 'Ferrero', barcode: '3017620422003', category: 'sweets_snacks',
      kcal_100g: 539, protein_100g: 6.3, carbs_100g: 57.5, fat_100g: 30.9, serving_g: 15,
    },
  });
});

test('missing or impossible values are left for the user', () => {
  const { fat_100g: _, ...noFat } = nutella.nutriments;
  const r = toRow('3017620422003', { ...nutella, nutriments: noFat });
  assert.equal(r.complete, false);
  assert.equal(r.row.fat_100g, null);
  assert.equal(r.row.kcal_100g, 539);
  assert.equal(toRow('3017620422003', { ...nutella, nutriments: { ...nutella.nutriments, fat_100g: 60 } }).complete, false);
  assert.equal(toRow('3017620422003', {}).complete, false);
  assert.equal(toRow('3017620422003', { ...nutella, nutriments: { ...noFat, 'energy-kcal_100g': undefined, fat_100g: 30.9 } }).row.kcal_100g, 538.2);
});
