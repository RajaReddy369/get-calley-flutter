class UserModel {
  final String id;
  final String name;
  final String email;
  final String phone;
  final String whatsappNumber;
  final String? token;

  const UserModel({
    required this.id,
    required this.name,
    required this.email,
    this.phone = '',
    this.whatsappNumber = '',
    this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    final userObj = json['user'] is Map<String, dynamic>
        ? json['user'] as Map<String, dynamic>
        : json;

    return UserModel(
      id: (userObj['_id'] ?? userObj['id'] ?? '').toString(),
      name: (userObj['name'] ?? userObj['username'] ?? 'User').toString(),
      email: (userObj['email'] ?? '').toString(),
      phone: (userObj['phone'] ?? userObj['mobile'] ?? '').toString(),
      whatsappNumber:
          (userObj['whatsapp'] ?? userObj['whatsappNumber'] ?? '').toString(),
      token: (json['token'] ?? userObj['token'])?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'phone': phone,
      'whatsappNumber': whatsappNumber,
      if (token != null) 'token': token,
    };
  }

  String get initial {
    final trimmed = name.trim();
    if (trimmed.isEmpty) return 'C';
    return trimmed[0].toUpperCase();
  }
}
