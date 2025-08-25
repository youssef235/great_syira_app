class CarModel {
  final int id;
  final String brand;
  final String model;
  final String color;
  final double pricePerHour;
  final String? image;
  final String providerName;
  final List<Map<String, String>>? availableSlots;
  final int? providerId;
  final Map<String, dynamic>? providerDetails;
  final List<dynamic>? actualFreeTimes;
  final bool available;
  final String? createdAt;

  CarModel({
    required this.id,
    required this.brand,
    required this.model,
    required this.color,
    required this.pricePerHour,
    this.image,
    required this.providerName,
    this.availableSlots,
    this.providerId,
    this.providerDetails,
    this.actualFreeTimes,
    required this.available,
    this.createdAt,
  });

  factory CarModel.fromJson(Map<String, dynamic> json) {
    return CarModel(
      id: json['id'] ?? 0,
      brand: json['brand'] ?? '',
      model: json['model'] ?? '',
      color: json['color'] ?? '',
      pricePerHour: (json['price_per_hour'] as num?)?.toDouble() ?? 0.0,
      image: json['image'],
      providerName: json['provider_name'] ?? '',
      availableSlots: json['available_slots'] != null
          ? (json['available_slots'] as List)
          .map((slot) => Map<String, String>.from(slot))
          .toList()
          : null,
      providerId: json['provider'] is int ? json['provider'] : null,
      providerDetails: json['provider'] is Map
          ? json['provider'] as Map<String, dynamic>
          : null,
      actualFreeTimes: json['actual_free_times'],
      available: json['available'] ?? false,
      createdAt: json['created_at'],
    );
  }

  Map<String, dynamic> toJson() {
    final map = {
      'brand': brand,
      'model': model,
      'color': color,
      'price_per_hour': pricePerHour,
      'provider_name': providerName,
    };

    if (id != 0) map['id'] = id;
    if (image != null && image!.isNotEmpty) map['image'] = image!;
    if (availableSlots != null) map['available_slots'] = availableSlots!;

    return map;
  }

  // دالة لإنشاء CarModel جديد بقيم افتراضية
  factory CarModel.empty() {
    return CarModel(
      id: 0,
      brand: '',
      model: '',
      color: '',
      pricePerHour: 0.0,
      providerName: '',
      available: false,
    );
  }

  @override
  String toString() {
    return 'CarModel(id: $id, brand: $brand, model: $model)';
  }
}