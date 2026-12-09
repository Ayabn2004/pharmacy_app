class AuthUser {
  final int id;
  final String name;
  final String email;
  final String role;
  final String token;

  // Informations du profil
  final String? profileImage;
  final String? address;
  final double? latitude;
  final double? longitude;

  AuthUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    required this.token,
    this.profileImage,
    this.address,
    this.latitude,
    this.longitude,
  });

  // Récupérer les informations depuis JSON
  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      id: int.parse(json['id'].toString()),
      name: json['name'] ?? '',
      email: json['email'] ?? '',
      role: json['role'] ?? '',
      token: json['token'] ?? '',

      profileImage: json['profile_image'],
      address: json['address'],

      latitude: json['latitude'] != null
          ? double.tryParse(json['latitude'].toString())
          : null,

      longitude: json['longitude'] != null
          ? double.tryParse(json['longitude'].toString())
          : null,
    );
  }

  // Convertir le modèle en JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role': role,
      'token': token,
      'profile_image': profileImage,
      'address': address,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}

