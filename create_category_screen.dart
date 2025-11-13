import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'user_model.dart';

class CreateCategoryScreen extends StatefulWidget {
  final User user;
  final VoidCallback? onCategoryAdded; // Callback to refresh expenses after adding category

  const CreateCategoryScreen({
    super.key,
    required this.user,
    this.onCategoryAdded,
  });

  @override
  State<CreateCategoryScreen> createState() => _CreateCategoryScreenState();
}

class _CreateCategoryScreenState extends State<CreateCategoryScreen> {
  String? selectedPeriod = 'Monthly budget';
  final TextEditingController needsController = TextEditingController();
  final TextEditingController wantsController = TextEditingController();

  Future<void> _saveCategory() async {
    if (needsController.text.isEmpty && wantsController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please set at least one budget amount!')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();

    // Load existing categories for this user
    final savedCategories =
        prefs.getStringList('categories_${widget.user.username}') ?? [];

    final newCategory = {
      'period': selectedPeriod,
      'needs': double.tryParse(needsController.text) ?? 0,
      'wants': double.tryParse(wantsController.text) ?? 0,
    };

    savedCategories.add(jsonEncode(newCategory));
    await prefs.setStringList(
        'categories_${widget.user.username}', savedCategories);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Category created successfully!')),
    );

    // ✅ Call the callback to notify HomeTabContent to reload expenses
    widget.onCategoryAdded?.call();

    Navigator.pop(context); // Close the screen
  }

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
                      child: Text(
                        'Profile',
                        style: TextStyle(
                          color: navyBlue,
                          fontWeight: FontWeight.bold,
                          fontSize: 18,
                        ),
                      ),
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
                          border: Border.all(
                              color: navyBlue.withOpacity(0.3), width: 2),
                        ),
                        child: Center(
                          child: Icon(Icons.person,
                              size: 60, color: navyBlue.withOpacity(0.3)),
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
                        Text(
                          widget.user.username,
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                            color: navyBlue,
                            fontSize: 16,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          widget.user.email,
                          style: TextStyle(
                            color: navyBlue.withOpacity(0.6),
                            fontWeight: FontWeight.w600,
                            fontSize: 12,
                          ),
                        ),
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
                  const Text(
                    'BUDGET PERIOD',
                    style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey,
                        fontWeight: FontWeight.w600),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 12),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: DropdownButtonHideUnderline(
                      child: DropdownButton<String>(
                        value: selectedPeriod,
                        icon: const Icon(Icons.arrow_drop_down),
                        items: const [
                          DropdownMenuItem(
                              value: 'Monthly budget',
                              child: Text('Monthly budget')),
                          DropdownMenuItem(
                              value: 'Weekly budget',
                              child: Text('Weekly budget')),
                          DropdownMenuItem(
                              value: 'Daily budget', child: Text('Daily budget')),
                        ],
                        onChanged: (value) =>
                            setState(() => selectedPeriod = value),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  _buildAmountField(
                      label: 'NEEDS', controller: needsController),
                  const SizedBox(height: 10),
                  _buildAmountField(
                      label: 'WANTS', controller: wantsController),
                  const SizedBox(height: 40),
                  ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navyBlue,
                      minimumSize: const Size(double.infinity, 50),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    onPressed: _saveCategory,
                    child: const Text(
                      'Create category',
                      style:
                      TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountField({
    required String label,
    required TextEditingController controller,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label,
            style: const TextStyle(
                fontSize: 12, color: Colors.grey, fontWeight: FontWeight.w600)),
        const SizedBox(height: 5),
        TextField(
          controller: controller,
          keyboardType: TextInputType.number,
          decoration: InputDecoration(
            suffixIcon: GestureDetector(
              onTap: () => controller.clear(),
              child: const Padding(
                padding: EdgeInsets.only(right: 10),
                child: Text('Clear', style: TextStyle(color: Colors.grey)),
              ),
            ),
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide(color: Colors.grey.shade300),
            ),
          ),
        ),
      ],
    );
  }
}

class BottomCurveClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 50);
    path.quadraticBezierTo(
        size.width / 2, size.height + 40, size.width, size.height - 50);
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
