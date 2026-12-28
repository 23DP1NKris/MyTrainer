// FP-19, FP-35: a product that isn't in the app's database is looked up in
// Open Food Facts and saved as approved.
import { activeUser, admin, fail, reply, serve } from '../_shared/server.ts';
import { fields, toRow, validBarcode } from '../_shared/open_food_facts.ts';

serve(async (req, body) => {
  const db = admin();
  if (!(await activeUser(req, db))) return fail('unauthorized', 401);
  const barcode = body.barcode;
  if (!validBarcode(barcode)) return fail('bad_barcode', 400);

  const approved = () => db.from('products').select()
    .eq('barcode', barcode).eq('status', 'approved').maybeSingle();
  const { data: own, error } = await approved();
  if (error) throw error;
  if (own) return reply({ product: own });

  let found: any;
  try {
    const answer = await fetch(
      `https://world.openfoodfacts.org/api/v2/product/${barcode}.json?fields=${fields}`,
      { headers: { 'User-Agent': 'MyTrainer/1.0' }, signal: AbortSignal.timeout(12_000) },
    );
    if (answer.status === 404) return reply({});
    if (!answer.ok) return fail('service', 502);
    found = await answer.json();
  } catch (e) {
    console.error('Open Food Facts', e);
    return fail('service', 504);
  }
  if (!found.product) return reply({});
  const { row, complete } = toRow(barcode, found.product);
  if (!complete) return reply({ partial: row });

  // A moderator has removed this product: it must not come back by itself.
  const { count, error: removedError } = await db.from('products')
    .select('id', { count: 'exact', head: true })
    .eq('barcode', barcode).eq('source', 'open_food_facts').eq('status', 'deleted');
  if (removedError) throw removedError;
  if (count) return reply({ partial: row });

  const { data: saved, error: saveError } = await db.from('products')
    .insert({ ...row, status: 'approved', source: 'open_food_facts', submitted_by: null })
    .select().single();
  if (saveError?.code === '23505') return reply({ product: (await approved()).data });
  if (saveError) throw saveError;
  return reply({ product: saved });
});
