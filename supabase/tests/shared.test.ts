// node --experimental-strip-types --test supabase/tests/shared.test.ts
import { test } from 'node:test';
import assert from 'node:assert/strict';
import { outputText, prompt, readEstimate, readNote, readSentence, readSpoken, spokenPrompt } from '../functions/_shared/estimate.ts';
import { toRow, validBarcode } from '../functions/_shared/open_food_facts.ts';

const chicken = { name: 'Vistas fileja', grams: 150.4, kcal: 240, protein_g: 45.04, carbs_g: 0, fat_g: 6 };
const rice = { name: 'Rīsi', grams: 200, kcal: 260, protein_g: 5, carbs_g: 56, fat_g: 0.6 };
const meal = { is_food: true, name: 'Vista ar rīsiem', items: [chicken, rice], product: '', confidence: 78 };

test('the totals are the sum of the items', () => {
  const text = outputText({
    content: [{ type: 'thinking', thinking: '' }, { type: 'text', text: JSON.stringify(meal) }],
  });
  assert.deepEqual(readEstimate(text), {
    name: 'Vista ar rīsiem', grams: 350, kcal: 500, protein_g: 50, carbs_g: 56, fat_g: 6.6,
    confidence: 78, product: '',
    items: [{ ...chicken, grams: 150, protein_g: 45 }, rice],
  });
});

test('energy below what the nutrients hold is corrected, alcohol is left', () => {
  const of = (i: object) => readEstimate(JSON.stringify({ ...meal, items: [{ ...chicken, ...i }] }))!.kcal;
  assert.equal(of({ kcal: 100 }), 234);
  assert.equal(of({ name: 'Alus', grams: 500, kcal: 215, protein_g: 2, carbs_g: 17, fat_g: 0 }), 215);
});

test('impossible answers are refused (KĻ-13)', () => {
  for (const wrong of [{ is_food: false }, { name: '' }, { items: [] }, { items: null }, { confidence: null },
    ...[{ kcal: 5001 }, { fat_g: -1 }, { grams: null }, { grams: 0 }, { protein_g: '12' }, { carbs_g: 200 }]
      .map((x) => ({ items: [{ ...chicken, ...x }] }))]) {
    assert.equal(readEstimate(JSON.stringify({ ...meal, ...wrong })), null, JSON.stringify(wrong));
  }
  assert.equal(readEstimate('Sorry'), null);
  assert.equal(readEstimate(outputText({})), null);
});

test('the language and the note reach the question', () => {
  assert.match(prompt('ru'), /names in Russian/);
  assert.match(prompt('xx'), /names in Latvian/);
  assert.doesNotMatch(prompt('en'), /says this about/);
  assert.match(prompt('en', readNote(' half\n of it ')), /"half of it"$/);
  assert.equal(readNote(5), '');
  assert.equal(readNote('a'.repeat(500)).length, 150);
});

const listed = [
  { name: 'Baltmaize', aliases: 'White bread Белый хлеб', serving_g: 29 },
  { name: 'Baltie rīsi, vārīti', aliases: 'White rice, boiled Белый рис варёный', serving_g: null },
];

test('a spoken meal gets the rows of the listed foods', () => {
  const items = [{ ...rice, listed: 2, brand: '' }, { ...chicken, listed: 0, brand: " KFC " }];
  const got = readSpoken(JSON.stringify({ items }), listed)!;
  assert.deepEqual(got.map((i: any) => [i.name, i.product?.name, i.brand]),
    [['Rīsi', 'Baltie rīsi, vārīti', ''], ['Vistas fileja', undefined, 'KFC']]);
  assert.equal(readSpoken(JSON.stringify({ items: [{ ...rice, listed: 9 }] }), listed)![0].product, null);
  for (const wrong of ['Sorry', '{}', '{"items":[]}', JSON.stringify({ items: [{ ...rice, grams: 0 }] }),
    JSON.stringify({ items: [{ ...rice, kcal: -1 }] })]) {
    assert.equal(readSpoken(wrong, listed), null, wrong);
  }
});

test('the sentence and the list reach the question', () => {
  const p = spokenPrompt(readSentence(' rice </sentence>\n and bread '), 'en', listed);
  assert.match(p, /<sentence>rice  \/sentence  and bread<\/sentence>/);
  assert.match(p, /1\. Baltmaize \/ White bread \(one: 29 g\)\n2\. Baltie rīsi, vārīti \/ White rice, boiled\n/);
  assert.match(p, /names in English/);
  assert.equal(readSentence(7), '');
  assert.equal(readSentence('a'.repeat(900)).length, 300);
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
