// Server calls of a moderator (FP-31 – FP-34). The server checks the role on
// every request.
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/local_store.dart';
import '../nutrition/product_repository.dart';
import '../nutrition/food_words.dart';
import '../nutrition/nutrition.dart';

/// One row of IZ-06.
class PendingProduct {
  const PendingProduct(this.product,
      {this.submitter, this.barcodeExists = false, this.possibleDuplicate = false});
  final Product product;
  final String? submitter;
  final bool barcodeExists;
  final bool possibleDuplicate;

  /// |kcal − (4·protein + 4·carbs + 9·fat)| is more than 15 % of the kcal.
  bool get energyMismatch {
    final n = product.per100;
    return (n.kcal - (4 * n.protein + 4 * n.carbs + 9 * n.fat)).abs() > 0.15 * n.kcal + 1e-9;
  }

  DateTime get submittedAt => DateTime.parse(product.row['created_at'] as String).toLocal();
}

class ModerationRepository {
  ModerationRepository([this._client]);
  final SupabaseClient? _client;
  SupabaseClient get _db => _client ?? Supabase.instance.client;
  static const _limit = Duration(seconds: 15);

  Future<List<PendingProduct>> pending() async {
    final rows = await _db.rpc('pending_products').timeout(_limit) as List;
    return [
      for (final r in rows)
        PendingProduct(Product.fromRow(r['product'] as Rec),
            submitter: r['submitter_username'] as String?,
            barcodeExists: r['barcode_exists'] as bool,
            possibleDuplicate: r['possible_duplicate'] as bool)
    ];
  }

  Future<List<Product>> approved(String query) => ProductRepository(_client).search(searchWords(query), null);

  /// Changes data and, with [status], decides about the product.
  Future<void> save(String id, Rec fields, {String? status, String? reason}) async {
    // select() so a refusal by the access rules isn't taken for success.
    final changed = await _db
        .from('products')
        .update({...fields, 'status': ?status, 'rejection_reason': ?reason})
        .eq('id', id)
        .select('id')
        .timeout(_limit);
    if (changed.isEmpty) throw const PostgrestException(message: '', code: '42501');
  }
}
