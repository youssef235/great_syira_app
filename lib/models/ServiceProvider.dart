class ServiceProvider {
  final String name;
  final String phoneNumber;
  final String email;
  final String password;
  final String preferredLanguage;
  final String userType;
  final String storeOrServiceName;
  final String serviceType;
  final String? image;
  final String? documents;
  final String? location;
  final List<String>? illustrativePictures;
  final List<String>? licenseDocuments;
  final String? additionalContactNumber;
  final String? accountStatus;

  ServiceProvider({
    required this.name,
    required this.phoneNumber,
    required this.email,
    required this.password,
    required this.preferredLanguage,
    required this.userType,
    required this.storeOrServiceName,
    required this.serviceType,
    this.image,
    this.documents,
    this.location,
    this.illustrativePictures,
    this.licenseDocuments,
    this.additionalContactNumber,
    this.accountStatus,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'phoneNumber': phoneNumber,
    'email': email,
    'password': password,
    'preferredLanguage': preferredLanguage,
    'userType': userType,
    'storeOrServiceName': storeOrServiceName,
    'serviceType': serviceType,
    if (image != null) 'image': image,
    if (documents != null) 'documents': documents,
    if (location != null) 'location': location,
    if (illustrativePictures != null) 'illustrativePictures': illustrativePictures,
    if (licenseDocuments != null) 'licenseDocuments': licenseDocuments,
    if (additionalContactNumber != null) 'additionalContactNumber': additionalContactNumber,
    if (accountStatus != null) 'accountStatus': accountStatus,
  };

  factory ServiceProvider.fromJson(Map<String, dynamic> json) => ServiceProvider(
    name: json['name'],
    phoneNumber: json['phoneNumber'],
    email: json['email'],
    password: json['password'],
    preferredLanguage: json['preferredLanguage'],
    userType: json['userType'],
    storeOrServiceName: json['storeOrServiceName'],
    serviceType: json['serviceType'],
    image: json['image'],
    documents: json['documents'],
    location: json['location'],
    illustrativePictures: json['illustrativePictures'] != null
        ? List<String>.from(json['illustrativePictures'])
        : null,
    licenseDocuments: json['licenseDocuments'] != null
        ? List<String>.from(json['licenseDocuments'])
        : null,
    additionalContactNumber: json['additionalContactNumber'],
    accountStatus: json['accountStatus'],
  );
}