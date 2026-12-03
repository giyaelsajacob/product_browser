/// Domain models for the DummyJSON `/products` endpoints.
///
/// Parsing is defensive: optional fields may be missing for some products
/// (e.g. `brand` is absent for groceries), so every field has a safe default.
library;

double _toDouble(Object? value) => switch (value) {
      num n => n.toDouble(),
      String s => double.tryParse(s) ?? 0,
      _ => 0,
    };

int _toInt(Object? value) => switch (value) {
      num n => n.toInt(),
      String s => int.tryParse(s) ?? 0,
      _ => 0,
    };

String? _toNullableString(Object? value) {
  if (value == null) return null;
  final s = value.toString().trim();
  return s.isEmpty ? null : s;
}

List<String> _toStringList(Object? value) =>
    value is List ? value.map((e) => e.toString()).toList() : const [];

class Product {
  const Product({
    required this.id,
    required this.title,
    required this.description,
    required this.category,
    required this.price,
    required this.discountPercentage,
    required this.rating,
    required this.stock,
    required this.thumbnail,
    this.images = const [],
    this.tags = const [],
    this.brand,
    this.sku,
    this.weight,
    this.dimensions,
    this.warrantyInformation,
    this.shippingInformation,
    this.availabilityStatus,
    this.returnPolicy,
    this.minimumOrderQuantity,
    this.reviews = const [],
    this.meta,
  });

  final int id;
  final String title;
  final String description;
  final String category;
  final double price;
  final double discountPercentage;
  final double rating;
  final int stock;
  final String thumbnail;
  final List<String> images;
  final List<String> tags;
  final String? brand;
  final String? sku;
  final double? weight;
  final Dimensions? dimensions;
  final String? warrantyInformation;
  final String? shippingInformation;
  final String? availabilityStatus;
  final String? returnPolicy;
  final int? minimumOrderQuantity;
  final List<Review> reviews;
  final ProductMeta? meta;

  /// Price before the discount was applied, derived from the API's
  /// `price` (already discounted) and `discountPercentage`.
  double get originalPrice {
    if (discountPercentage <= 0 || discountPercentage >= 100) return price;
    return price / (1 - discountPercentage / 100);
  }

  bool get hasDiscount => discountPercentage > 0;

  /// Images for the gallery; falls back to the thumbnail when the API
  /// returns no gallery images.
  List<String> get galleryImages =>
      images.isNotEmpty ? images : [if (thumbnail.isNotEmpty) thumbnail];

  factory Product.fromJson(Map<String, dynamic> json) {
    final dims = json['dimensions'];
    final meta = json['meta'];
    final reviews = json['reviews'];
    return Product(
      id: _toInt(json['id']),
      title: json['title']?.toString() ?? '',
      description: json['description']?.toString() ?? '',
      category: json['category']?.toString() ?? '',
      price: _toDouble(json['price']),
      discountPercentage: _toDouble(json['discountPercentage']),
      rating: _toDouble(json['rating']),
      stock: _toInt(json['stock']),
      thumbnail: json['thumbnail']?.toString() ?? '',
      images: _toStringList(json['images']),
      tags: _toStringList(json['tags']),
      brand: _toNullableString(json['brand']),
      sku: _toNullableString(json['sku']),
      weight: json['weight'] == null ? null : _toDouble(json['weight']),
      dimensions:
          dims is Map<String, dynamic> ? Dimensions.fromJson(dims) : null,
      warrantyInformation: _toNullableString(json['warrantyInformation']),
      shippingInformation: _toNullableString(json['shippingInformation']),
      availabilityStatus: _toNullableString(json['availabilityStatus']),
      returnPolicy: _toNullableString(json['returnPolicy']),
      minimumOrderQuantity: json['minimumOrderQuantity'] == null
          ? null
          : _toInt(json['minimumOrderQuantity']),
      reviews: reviews is List
          ? reviews
              .whereType<Map<String, dynamic>>()
              .map(Review.fromJson)
              .toList()
          : const [],
      meta: meta is Map<String, dynamic> ? ProductMeta.fromJson(meta) : null,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'description': description,
        'category': category,
        'price': price,
        'discountPercentage': discountPercentage,
        'rating': rating,
        'stock': stock,
        'thumbnail': thumbnail,
        'images': images,
        'tags': tags,
        'brand': brand,
        'sku': sku,
        'weight': weight,
        'dimensions': dimensions?.toJson(),
        'warrantyInformation': warrantyInformation,
        'shippingInformation': shippingInformation,
        'availabilityStatus': availabilityStatus,
        'returnPolicy': returnPolicy,
        'minimumOrderQuantity': minimumOrderQuantity,
        'reviews': reviews.map((r) => r.toJson()).toList(),
        'meta': meta?.toJson(),
      };
}

class Dimensions {
  const Dimensions({
    required this.width,
    required this.height,
    required this.depth,
  });

  final double width;
  final double height;
  final double depth;

  factory Dimensions.fromJson(Map<String, dynamic> json) => Dimensions(
        width: _toDouble(json['width']),
        height: _toDouble(json['height']),
        depth: _toDouble(json['depth']),
      );

  Map<String, dynamic> toJson() =>
      {'width': width, 'height': height, 'depth': depth};
}

class Review {
  const Review({
    required this.rating,
    required this.comment,
    required this.reviewerName,
    this.date,
  });

  final double rating;
  final String comment;
  final String reviewerName;
  final DateTime? date;

  factory Review.fromJson(Map<String, dynamic> json) => Review(
        rating: _toDouble(json['rating']),
        comment: json['comment']?.toString() ?? '',
        reviewerName: json['reviewerName']?.toString() ?? 'Anonymous',
        date: DateTime.tryParse(json['date']?.toString() ?? ''),
      );

  // Reviewer emails from the API are intentionally not stored or displayed.
  Map<String, dynamic> toJson() => {
        'rating': rating,
        'comment': comment,
        'reviewerName': reviewerName,
        'date': date?.toIso8601String(),
      };
}

class ProductMeta {
  const ProductMeta({this.barcode, this.createdAt, this.updatedAt});

  final String? barcode;
  final DateTime? createdAt;
  final DateTime? updatedAt;

  factory ProductMeta.fromJson(Map<String, dynamic> json) => ProductMeta(
        barcode: _toNullableString(json['barcode']),
        createdAt: DateTime.tryParse(json['createdAt']?.toString() ?? ''),
        updatedAt: DateTime.tryParse(json['updatedAt']?.toString() ?? ''),
      );

  Map<String, dynamic> toJson() => {
        'barcode': barcode,
        'createdAt': createdAt?.toIso8601String(),
        'updatedAt': updatedAt?.toIso8601String(),
      };
}
