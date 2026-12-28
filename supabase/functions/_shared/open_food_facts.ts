// From an Open Food Facts product to a row of "products" (FP-35).

export const fields =
  'product_name,product_name_lv,product_name_en,brands,categories_tags,serving_quantity,nutriments';

/** 8, 12 or 13 digits with a correct check digit (3.3.). */
export function validBarcode(code: unknown): code is string {
  if (typeof code !== 'string' || !/^(\d{8}|\d{12}|\d{13})$/.test(code)) return false;
  const digits = [...code].map(Number);
  const check = digits.pop()!;
  const sum = digits.reverse().reduce((s, d, i) => s + d * (i % 2 === 0 ? 3 : 1), 0);
  return (10 - (sum % 10)) % 10 === check;
}

// The first match wins, so the narrower groups come first.
const categories: [RegExp, string][] = [
  [/beverages|drinks|waters|juices|coffees|teas/, 'drinks'],
  [/meals|pizzas|soups|sandwiches/, 'ready_meals'],
  [/snacks|sweets|chocolate|confection|biscuits|desserts|ice-creams|sweet-spreads/, 'sweets_snacks'],
  [/dair|milks|cheeses|yogurts|butters/, 'dairy'],
  [/meats|fishes|seafood|sausages|poultry|eggs/, 'meat_fish'],
  [/cereals|breads|pastas|rices|flours|grains/, 'grains_bread'],
  [/fruits|vegetables|legumes|nuts|berries|potatoes/, 'vegetables_fruit'],
];

function category(tags: unknown): string {
  // "plant-based-foods-and-beverages" is on almost everything.
  const all = (Array.isArray(tags) ? tags : [])
    .filter((t) => typeof t === 'string' && !t.includes('foods-and-beverages')).join(' ');
  return categories.find(([r]) => r.test(all))?.[1] ?? 'other';
}

const text = (v: unknown, max: number) => {
  const s = typeof v === 'string' ? v.trim().slice(0, max).trim() : '';
  return s.length >= 2 ? s : null;
};

const number = (v: unknown, max: number) => {
  const n = typeof v === 'string' && v.trim() !== '' ? Number(v) : v;
  return typeof n === 'number' && Number.isFinite(n) && n >= 0 && n <= max
    ? Math.round(n * 10) / 10 : null;
};

/** A complete row can be saved; otherwise the user fills in the rest. */
export function toRow(barcode: string, p: any) {
  const n = p?.nutriments ?? {};
  const kj = number(n['energy_100g'], 3800);
  const serving = number(p?.serving_quantity, 2000);
  const row = {
    name: text(p?.product_name_lv, 100) ?? text(p?.product_name, 100) ?? text(p?.product_name_en, 100),
    manufacturer: text(typeof p?.brands === 'string' ? p.brands.split(',')[0] : null, 60),
    barcode,
    category: category(p?.categories_tags),
    kcal_100g: number(n['energy-kcal_100g'], 900) ?? (kj === null ? null : number(kj / 4.184, 900)),
    protein_100g: number(n['proteins_100g'], 100),
    carbs_100g: number(n['carbohydrates_100g'], 100),
    fat_100g: number(n['fat_100g'], 100),
    serving_g: serving !== null && serving >= 1 ? Math.round(serving) : null,
  };
  const macros = [row.protein_100g, row.carbs_100g, row.fat_100g];
  const complete = row.name !== null && row.kcal_100g !== null && macros.every((m) => m !== null) &&
    macros.reduce((s: number, m) => s + m!, 0) <= 100;
  return { row, complete };
}
