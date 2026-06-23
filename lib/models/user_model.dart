class UserModel {
  final String userId;
  final String name;
  final String phone;
  final String email;
  final String role; // Farmer, Owner, Admin
  final String location;

  UserModel({
    required this.userId,
    required this.name,
    required this.phone,
    required this.email,
    required this.role,
    required this.location,
  });

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      userId: map['userId'] ?? '',
      name: map['name'] ?? '',
      phone: map['phone'] ?? '',
      email: map['email'] ?? '',
      role: map['role'] ?? 'Farmer',
      location: map['location'] ?? '',
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'userId': userId,
      'name': name,
      'phone': phone,
      'email': email,
      'role': role,
      'location': location,
    };
  }
}
