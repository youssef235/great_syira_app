class ProviderModel {
  final int id;
  final String name;
  final String? phone;
  final String? email;
  final String? imageUrl;
  final double latitude;
  final double longitude;
  final String serviceType;
  final double distance;
  final int serviceId;
  final String serviceName;

  ProviderModel({
    required this.id,
    required this.name,
    this.phone,
    this.email,
    this.imageUrl,
    required this.latitude,
    required this.longitude,
    required this.serviceType,
    required this.distance,
    required this.serviceId,
    required this.serviceName,
  });

  factory ProviderModel.fromJson(Map<String, dynamic> json) {
    print('Parsing Provider JSON: $json');

    // Extract user data
    final user = json['user'] as Map<String, dynamic>? ?? {};
    final location = user['location']?.toString().split(',') ?? ['0.0', '0.0'];
    final imageUrl = user['image']?.toString();
    // Extract service name from services array
    final services = json['services'] as List<dynamic>? ?? [];
    final serviceName = services.isNotEmpty ? services[0]['name']?.toString() ?? 'غير محدد' : 'غير محدد';

    return ProviderModel(
      id: user['id'] ?? 0,
      name: user['name']?.toString() ?? 'Unknown Provider',
      phone: user['phone']?.toString(),
      email: user['email']?.toString(),
      imageUrl: imageUrl,
      latitude: double.tryParse(location[0]) ?? 0.0,
      longitude: double.tryParse(location[1]) ?? 0.0,
      serviceId: services.isNotEmpty ? services[0]['id'] ?? 0 : 0,
      serviceName: serviceName,
      serviceType: json['user_type']?.toString() ?? 'Unknown',
      distance: (json['distance'] ?? 0.0).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'imageUrl': imageUrl,
      'latitude': latitude,
      'longitude': longitude,
      'service_type': serviceType,
      'distance': distance,
      'serviceId': serviceId,
      'serviceName': serviceName,
    };
  }
}