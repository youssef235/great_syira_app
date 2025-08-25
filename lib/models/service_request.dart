class ServiceRequestModel {
  final int id;
  final String clientName;
  final String location;

  ServiceRequestModel({
    required this.id,
    required this.clientName,
    required this.location,
  });

  factory ServiceRequestModel.fromJson(Map<String, dynamic> json) {
    return ServiceRequestModel(
      id: json['id'] ?? 0,
      clientName: json['client_name'] ?? 'غير معروف',
      location: json['location'] ?? 'غير محدد',
    );
  }
}
