class Driver {
  final String phoneNumber;
  final String userType;
  final String? email;
  final String vehicleType;
  final String vehicleModel;
  final String vehicleNumber;
  final String vehicleBrand;
  final String vehicleColor;
  final String? image;
  final String? documents;
  final String? accountStatus;

  Driver({
    required this.phoneNumber,
    required this.userType,
    this.email,
    required this.vehicleType,
    required this.vehicleModel,
    required this.vehicleNumber,
    required this.vehicleBrand,
    required this.vehicleColor,
    this.image,
    this.documents,
    this.accountStatus,
  });

  Map<String, dynamic> toJson() {
    return {
      'phoneNumber': phoneNumber,
      'userType': userType, // DR
      if (email != null) 'email': email,
      'vehicleType': vehicleType,
      'vehicleModel': vehicleModel,
      'vehicleNumber': vehicleNumber,
      'vehicleBrand': vehicleBrand,
      'vehicleColor': vehicleColor,
      if (image != null) 'image': image,
      if (documents != null) 'documents': documents,
      if (accountStatus != null) 'accountStatus': accountStatus,
    };
  }

  factory Driver.fromJson(Map<String, dynamic> json) => Driver(
    phoneNumber: json['phoneNumber'],
    userType: json['userType'],
    email: json['email'],
    vehicleType: json['vehicleType'],
    vehicleModel: json['vehicleModel'],
    vehicleNumber: json['vehicleNumber'],
    vehicleBrand: json['vehicleBrand'],
    vehicleColor: json['vehicleColor'],
    image: json['image'],
    documents: json['documents'],
    accountStatus: json['accountStatus'],
  );
}