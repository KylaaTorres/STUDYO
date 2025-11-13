import 'package:flutter/material.dart';
import 'package:studbud/forgotpass.dart';
import 'package:studbud/profile.dart';
import 'login.dart';
import 'signup.dart';
import 'homepage.dart';
import 'categories.dart';

void main() {
  runApp(const Myapp());
}

class Myapp extends StatelessWidget {
  const Myapp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      initialRoute: LoginScreen.id,
      routes: {
        LoginScreen.id: (context) => LoginScreen(),
        ForgotPasswordScreen.id: (context) => ForgotPasswordScreen(),
        //CategoriesScreen.id: (context) => CategoriesScreen(),
      },
    );
  }
}
