class UserModel {
  final int id;
  final String? name;
  final String? phone;
  final String email;
  final String? token;

  UserModel({
    required this.id,
    this.name,
    this.phone,
    required this.email,
    this.token,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'],
      name: json['name'],
      phone: json['phone'],
      email: json['email'],
      token: json['token'],
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'phone': phone,
      'email': email,
      'token': token,
    };
  }
}
