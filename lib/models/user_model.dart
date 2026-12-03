class UserModel {
  final int id;
  final String name;
  final String email;
  final int roleId;
  final String? token;
  final String? birthYear;
  final String? birthMonth;

  UserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.roleId,
    this.token,
    this.birthYear,
    this.birthMonth,
  });

  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] is int 
          ? json['id']
          : int.tryParse(json['id']?.toString() ?? '0') ?? 0,
      name: json['name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      roleId: json['role_id'] is int
          ? json['role_id']
          : int.tryParse(json['role_id']?.toString() ?? '2') ?? 2,
      token: json['token']?.toString(),
      birthYear: json['birth_year']?.toString(),
      birthMonth: json['birth_month']?.toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'email': email,
      'role_id': roleId,
      if (token != null) 'token': token,
      if (birthYear != null) 'birth_year': birthYear,
      if (birthMonth != null) 'birth_month': birthMonth,
    };
  }

  bool get isAdmin => roleId == 1;
}

