// Server calls for products and food recognition. The keys of outside
// services stay on the server (NFP-08), in the Edge Functions.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/local_store.dart';
import 'nutrition.dart';

/// IZ-03.
class FoodEstimate {
  const FoodEstimate(this.name, this.grams, this.nutrients, this.confidence,
      {this.items = const [], this.product = ''});

  factory FoodEstimate.fromReply(Rec r) {
    final whole = FoodItem.fromReply(r);
    return FoodEstimate(
      whole.name,
      whole.grams,
      whole.nutrients,
      // The server gives 0 to 100.
      (r['confidence'] as num) / 100,
      items: [for (final i in r['items'] as List? ?? const []) FoodItem.fromReply(Map<String, dynamic>.from(i as Map))],
      product: r['product'] as String? ?? '',
    );
  }

  final String name;
  final double grams;
  final Nutrients nutrients;

  /// 0 to 1.
  final double confidence;

  /// The foods the total is made of.
  final List<FoodItem> items;

  /// Brand and name when a package or a chain's product was recognised.
  final String product;
}

class FoodItem {
  const FoodItem(this.name, this.grams, this.nutrients);

  factory FoodItem.fromReply(Rec r) {
    double n(String k) => (r[k] as num).toDouble();
    return FoodItem(r['name'] as String, n('grams'),
        Nutrients(n('kcal'), n('protein_g'), n('carbs_g'), n('fat_g')));
  }

  final String name;
  final double grams;
  final Nutrients nutrients;
}

/// A food of a spoken sentence, as the AI understood it.
class SpokenEstimate {
  const SpokenEstimate(this.item, {this.product, this.brand = ''});
  final FoodItem item;

  /// The common food of the product list that it is, with exact values.
  final Product? product;

  /// Brand and name when one was said.
  final String brand;
}

enum ScanProblem { notRecognised, limit, notReady, server }

class ScanException implements Exception {
  const ScanException(this.problem, {this.limit});
  final ScanProblem problem;
  final int? limit;
}

class ProductRepository {
  ProductRepository([SupabaseClient? client]) : _client = client;
  final SupabaseClient? _client;
  SupabaseClient get _db => _client ?? Supabase.instance.client;

  /// FP-17: at most 30 approved products, matching names first.
  Future<List<Product>> search(List<List<String>> words, ProductCategory? category) async {
    final rows = await _db.rpc('find_products', params: {
      'p_words': [for (final w in words) w.join('|')],
      'p_category': category?.db,
    }).timeout(const Duration(seconds: 15));
    return [for (final r in rows as List) Product.fromRow(r as Rec)];
  }

  /// FP-19: the app's database first, then Open Food Facts. A result without
  /// all nutrition values comes back as [partial] for the new product form.
  Future<({Product? product, Rec? partial})> byBarcode(String code) async {
    final own = await _db
        .from('products')
        .select()
        .eq('barcode', code)
        .inFilter('status', ['approved', 'pending'])
        .order('status')
        .limit(1)
        .maybeSingle()
        .timeout(const Duration(seconds: 15));
    if (own != null) return (product: Product.fromRow(own), partial: null);
    final reply = await call('lookup-barcode', {'barcode': code});
    final product = reply['product'] as Rec?;
    return (
      product: product == null ? null : Product.fromRow(product),
      partial: reply['partial'] as Rec?,
    );
  }

  /// FP-28: visible only to the sender until a moderator approves it.
  Future<Product> submit(Rec product) async {
    final row = await _db
        .from('products')
        .insert(product)
        .select()
        .single()
        .timeout(const Duration(seconds: 15));
    return Product.fromRow(row);
  }

  /// FP-23. [jpeg] is already reduced and has no metadata.
  Future<FoodEstimate> recognise(Uint8List jpeg, String language, [String note = '']) async {
    final r = await call('recognize-food', {
      'image': base64Encode(jpeg),
      'language': language,
      'note': note,
    });
    return FoodEstimate.fromReply(r);
  }

  /// The foods of a sentence that the product search can't settle by itself.
  Future<List<SpokenEstimate>> recogniseText(String text, String language) async {
    final r = await call('recognize-food', {'text': text, 'language': language});
    return [
      for (final i in r['items'] as List)
        SpokenEstimate(
          FoodItem.fromReply(Map<String, dynamic>.from(i as Map)),
          product: i['product'] == null
              ? null
              : Product.fromRow(Map<String, dynamic>.from(i['product'] as Map)),
          brand: i['brand'] as String? ?? '',
        )
    ];
  }

  /// Calls one of the server's functions and explains its refusals.
  Future<Rec> call(String function, Rec body) async {
    try {
      final r = await _db.functions
          .invoke(function, body: body)
          .timeout(const Duration(seconds: 20)); // NFP-02
      return Map<String, dynamic>.from(r.data as Map);
    } on FunctionException catch (e) {
      final details = e.details is Map ? e.details as Map : const {};
      throw switch ((e.status, details['error'])) {
        (404, null) => const ScanException(ScanProblem.notReady),
        (404, 'NOT_FOUND') => const ScanException(ScanProblem.notReady),
        (_, 'limit') =>
          ScanException(ScanProblem.limit, limit: (details['limit'] as num?)?.toInt()),
        (_, 'not_recognised') => const ScanException(ScanProblem.notRecognised),
        (_, 'not_configured') => const ScanException(ScanProblem.notReady),
        _ => const ScanException(ScanProblem.server),
      };
    }
  }
}
