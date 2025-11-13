import 'package:flutter/material.dart';
import 'login.dart';
import 'user_model.dart';
import 'create_category_screen.dart'; // ✅ Only change: navigate to create category

class ProfileScreen extends StatelessWidget {
  final User user;
  const ProfileScreen({super.key, required this.user});

  @override
  Widget build(BuildContext context) {
    final navyBlue = const Color(0xFF192A56);
    final lightBlue = const Color(0xFFCBD3E6);

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          ClipPath(
            clipper: BottomCurveClipper(),
            child: Container(
              color: lightBlue,
              height: 300,
              width: double.infinity,
              child: Stack(
                children: [
                  Positioned(
                    left: 16,
                    top: 50,
                    child: GestureDetector(
                      onTap: () => Navigator.pop(context),
                      child: Icon(Icons.arrow_back, color: navyBlue),
                    ),
                  ),
                  Positioned(
                    top: 48,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Text('Profile', style: TextStyle(color: navyBlue, fontWeight: FontWeight.bold, fontSize: 18)),
                    ),
                  ),
                  Positioned(
                    top: 100,
                    left: 0,
                    right: 0,
                    child: Center(
                      child: Container(
                        width: 110,
                        height: 110,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white,
                          border: Border.all(color: navyBlue.withOpacity(0.3), width: 2),
                        ),
                        child: Center(
                          child: Icon(Icons.person, size: 60, color: navyBlue.withOpacity(0.3)),
                        ),
                      ),
                    ),
                  ),
                  Positioned(
                    top: 220,
                    left: 0,
                    right: 0,
                    child: Column(
                      children: [
                        Text(user.username, style: TextStyle(fontWeight: FontWeight.w700, color: navyBlue, fontSize: 16)),
                        const SizedBox(height: 2),
                        Text(user.email, style: TextStyle(color: navyBlue.withOpacity(0.6), fontWeight: FontWeight.w600, fontSize: 12)),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 30),
              child: ListView(
                children: [
                  const SizedBox(height: 10),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.person, color: navyBlue),
                    title: Text('Edit Profile', style: TextStyle(color: navyBlue, fontWeight: FontWeight.w500)),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16, color: navyBlue),
                    onTap: () {},
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.grid_view, color: navyBlue),
                    title: Text('Create Category', style: TextStyle(color: navyBlue, fontWeight: FontWeight.w500)),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16, color: navyBlue),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => CreateCategoryScreen(user: user)),
                      );
                    },
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: Icon(Icons.settings, color: navyBlue),
                    title: Text('Settings', style: TextStyle(color: navyBlue, fontWeight: FontWeight.w500)),
                    trailing: Icon(Icons.arrow_forward_ios, size: 16, color: navyBlue),
                    onTap: () {},
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.logout, color: Colors.red),
                    title: const Text('Log Out', style: TextStyle(color: Colors.red, fontWeight: FontWeight.w500)),
                    onTap: () {
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => const LoginScreen()));
                    },
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class BottomCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 50);
    path.quadraticBezierTo(size.width / 2, size.height + 40, size.width, size.height - 50);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
