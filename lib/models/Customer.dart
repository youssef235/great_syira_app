class Customer {
  final String name;
  final String phoneNumber;
  final String email;
  final String password;
  final String preferredLanguage;
  final String userType;
  final String? image;
  final String? documents;
  final String? location;
  final List<String>? favoritePlaces;

  Customer({
    required this.name,
    required this.phoneNumber,
    required this.email,
    required this.password,
    required this.preferredLanguage,
    required this.userType,
    this.image,
    this.documents,
    this.location,
    this.favoritePlaces,
  });

  Map<String, dynamic> toJson() => {
    'name': name,
    'phoneNumber': phoneNumber,
    'email': email,
    'password': password,
    'preferredLanguage': preferredLanguage,
    'userType': userType,
    if (image != null) 'image': image,
    if (documents != null) 'documents': documents,
    if (location != null) 'location': location,
    if (favoritePlaces != null) 'favoritePlaces': favoritePlaces,
  };

  factory Customer.fromJson(Map<String, dynamic> json) => Customer(
    name: json['name'],
    phoneNumber: json['phoneNumber'],
    email: json['email'],
    password: json['password'],
    preferredLanguage: json['preferredLanguage'],
    userType: json['userType'],
    image: json['image'],
    documents: json['documents'],
    location: json['location'],
    favoritePlaces: json['favoritePlaces'] != null
        ? List<String>.from(json['favoritePlaces'])
        : null,
  );
}