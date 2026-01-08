class AppUser {
  final String uid;
  final String email;
  final String name;
  final String phone;
  final String role;

  AppUser({
    required this.uid,
    required this.email,
    required this.name,
    required this.phone,
    required this.role,
  });

  Map<String, dynamic> toMap() {
    return {
      'email': email,
      'name': name,
      'phone': phone,
      'role': role,
      'createdAt': DateTime.now(),
    };
  }

  factory AppUser.fromMap(String uid, Map<String, dynamic> map) {
    return AppUser(
      uid: uid,
      email: map['email'],
      name: map['name'],
      phone: map['phone'],
      role: map['role'],
    );
  }
}
