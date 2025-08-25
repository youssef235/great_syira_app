class ProductModel {
  final int id;
  final String name;
  final String description;
  final double displayPrice;
  final int stock;
  final List<String>? images;
  final String providerName;
  final Map<String, dynamic>? provider; // Add provider field

  ProductModel({
    required this.id,
    required this.name,
    required this.description,
    required this.displayPrice,
    required this.stock,
    this.images,
    required this.providerName,
    this.provider, // Initialize provider
  });

  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',
      displayPrice: (json['display_price'] as num?)?.toDouble() ?? 0.0,
      stock: json['stock'] ?? 0,
      images: json['images'] != null
          ? (json['images'] as List).map((img) => img['image'] as String? ?? '').toList()
          : null,
      providerName: json['provider_name'] ?? '',
      provider: json['provider'] != null ? json['provider'] as Map<String, dynamic> : null,
    );
  }

  Map<String, dynamic> toJson() {
    final map = {
      'name': name,
      'description': description,
      'display_price': displayPrice,
      'stock': stock,
      'provider_name': providerName,
    };
    if (id != 0) {
      map['id'] = id;
    }
    if (images != null && images!.isNotEmpty) {
      map['images'] = images!.map((img) => {'image': img}).toList();
    }
    if (provider != null) {
      map['provider'] = provider!;
    }
    return map;
  }
}