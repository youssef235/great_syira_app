class ProfileModel {
  final int? id;
  final String name;
  final String phone;
  final String? email;
  final String? location;
  final String? image;
  final bool inRide;
  final String? userType;
  final bool onLine;

  ProfileModel({
    this.id,
    required this.name,
    required this.phone,
    this.email,
    this.location,
    this.image,
    required this.inRide,
    this.userType,
    required this.onLine,
  });

  factory ProfileModel.fromJson(Map<String, dynamic> json) {
    // التحقق مما إذا كانت البيانات داخل مفتاح user أو في الجذر
    final userData = json.containsKey('user') ? json['user'] as Map<String, dynamic> : json;

    return ProfileModel(
      id: userData['id'] as int? ?? json['id'] as int?,
      name: userData['name']?.toString() ?? json['name']?.toString() ?? '',
      phone: userData['phone']?.toString() ?? '', // ملاحظة: phone غير موجود في استجابة PATCH
      email: userData['email']?.toString() ?? json['email']?.toString(),
      location: userData['location']?.toString() ?? json['location']?.toString(),
      image: userData['image']?.toString() ?? json['image']?.toString(),
      inRide: json['in_ride'] is bool ? json['in_ride'] : false,
      userType: json['user_type']?.toString() ?? 'client',
      onLine: json['onLine'] is bool ? json['onLine'] : false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'location': location,
      'image': image,
      'in_ride': inRide,
      'user_type': userType,
      'onLine': onLine,
    };
  }
}