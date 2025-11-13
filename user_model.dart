class User {
  final String username;
  final String email;
  final String phone;
  final String password;

  User({
    required this.username,
    required this.email,
    required this.phone,
    required this.password,
  });

  // Convert User object to Map for SharedPreferences
  Map<String, dynamic> toJson() => {
    'username': username,
    'email': email,
    'phone': phone,
    'password': password,
  };

  // Convert Map back to User
  factory User.fromJson(Map<String, dynamic> json) => User(
    username: json['username'],
    email: json['email'],
    phone: json['phone'],
    password: json['password'],
  );
}
