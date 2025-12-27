class User {
  int? id;
  String email;
  String password;
  String? phoneNumber;

  User({this.id, required this.email, required this.password, this.phoneNumber});

  factory User.fromJson(Map<String, dynamic> json) => User(
        id: json['id'],
        email: json['email'],
        password: json['password'],
        phoneNumber: json['phone_number'],
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'email': email,
        'password': password,
        'phone_number': phoneNumber,
      };
}
