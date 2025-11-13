import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';

class CategoriesScreen extends StatefulWidget {
  final String? username;
  final VoidCallback? onExpenseAdded;

  const CategoriesScreen({super.key, this.username, this.onExpenseAdded});

  @override
  State<CategoriesScreen> createState() => _CategoriesScreenState();
}

class _CategoriesScreenState extends State<CategoriesScreen> {
  double leftToSpend = 1000.0;
  double totalSpent = 0.0;
  List<Map<String, dynamic>> expenses = [];

  void _openAddExpenseSheet(String categoryLabel) {
    final TextEditingController amountController = TextEditingController();
    String? selectedCategory =
    categoryLabel.contains('School') ||
        categoryLabel.contains('Food') ||
        categoryLabel.contains('Utilities')
        ? 'Needs'
        : 'Wants';
    String selectedItem = categoryLabel;
    DateTime selectedDate = DateTime.now();

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: const Color(0xFFF5F6FA),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
              bottom: MediaQuery.of(context).viewInsets.bottom),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              return Padding(
                padding:
                const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const SizedBox(height: 8),
                    Container(
                      width: 60,
                      height: 5,
                      decoration: BoxDecoration(
                        color: Colors.grey[400],
                        borderRadius: BorderRadius.circular(10),
                      ),
                    ),
                    const SizedBox(height: 18),
                    const Text(
                      'Add Expense',
                      style: TextStyle(
                        color: Color(0xFF0A1A4F),
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 18),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(26),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 12,
                            offset: const Offset(0, 6),
                          ),
                        ],
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          _buildLabel('CATEGORY'),
                          _buildDropdown(
                            value: selectedCategory,
                            items: ['Needs', 'Wants', 'Savings'],
                            onChanged: (v) =>
                                setModalState(() => selectedCategory = v),
                          ),
                          const SizedBox(height: 18),
                          _buildLabel('ITEM'),
                          _buildDropdown(
                            value: selectedItem,
                            items: [
                              'School Supplies',
                              'Food',
                              'Transportation',
                              'Utilities',
                              'Dining Out',
                              'Shopping',
                              'Entertainment',
                              'Movies',
                              'Vacation',
                            ],
                            onChanged: (v) =>
                                setModalState(() => selectedItem = v!),
                          ),
                          const SizedBox(height: 18),
                          _buildLabel('AMOUNT'),
                          TextField(
                            controller: amountController,
                            keyboardType: TextInputType.number,
                            decoration: InputDecoration(
                              prefixText: '₱',
                              contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 14),
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                              ),
                            ),
                          ),
                          const SizedBox(height: 18),
                          _buildLabel('DATE'),
                          InkWell(
                            onTap: () async {
                              final picked = await showDatePicker(
                                context: context,
                                initialDate: selectedDate,
                                firstDate: DateTime(2020),
                                lastDate: DateTime(2030),
                              );
                              if (picked != null) {
                                setModalState(() => selectedDate = picked);
                              }
                            },
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                  horizontal: 14, vertical: 14),
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                    color: Colors.grey.shade400, width: 1),
                              ),
                              child: Row(
                                mainAxisAlignment:
                                MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    DateFormat('E, d MMM yyyy')
                                        .format(selectedDate),
                                  ),
                                  const Icon(Icons.calendar_today_outlined,
                                      color: Color(0xFF0A1A4F), size: 18),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(height: 25),
                          SizedBox(
                            width: double.infinity,
                            height: 50,
                            child: ElevatedButton(
                              onPressed: () async {
                                final amount =
                                double.tryParse(amountController.text);
                                if (amount == null || amount <= 0) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text(
                                          'Please enter a valid amount!'),
                                      backgroundColor: Colors.red,
                                    ),
                                  );
                                  return;
                                }

                                final prefs =
                                await SharedPreferences.getInstance();
                                final savedExpenses =
                                    prefs.getStringList('expenses') ?? [];
                                final newExpense = {
                                  'category': selectedCategory,
                                  'item': selectedItem,
                                  'amount': amount,
                                  'date': selectedDate.toString(),
                                };
                                savedExpenses.add(jsonEncode(newExpense));
                                await prefs.setStringList(
                                    'expenses', savedExpenses);

                                setState(() {
                                  leftToSpend -= amount;
                                  totalSpent += amount;
                                });

                                Navigator.pop(context);

                                // Trigger callback to Home/Wallet
                                widget.onExpenseAdded?.call();

                                ScaffoldMessenger.of(context).showSnackBar(
                                  SnackBar(
                                    content: Text(
                                        '₱$amount added to $selectedItem'),
                                    backgroundColor: Colors.green,
                                  ),
                                );
                              },
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF0A1A4F),
                                foregroundColor: Colors.white,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                elevation: 0,
                              ),
                              child: const Text(
                                'Add Expense',
                                style: TextStyle(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildLabel(String label) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      label,
      style: const TextStyle(
        fontSize: 12,
        color: Colors.grey,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.5,
      ),
    ),
  );

  Widget _buildDropdown({
    required String? value,
    required List<String> items,
    required void Function(String?) onChanged,
  }) {
    return DropdownButtonFormField<String>(
      value: value,
      items: items
          .map((e) => DropdownMenuItem(
        value: e,
        child: Text(
          e,
          style: const TextStyle(
            color: Color(0xFF0A1A4F),
            fontSize: 15,
          ),
        ),
      ))
          .toList(),
      onChanged: onChanged,
      decoration: InputDecoration(
        contentPadding:
        const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: Colors.grey.shade400, width: 1),
        ),
      ),
    );
  }

  Widget _categoryButton(IconData icon, String label) {
    return Column(
      children: [
        TextButton(
          style: TextButton.styleFrom(
            backgroundColor: Colors.indigo.shade100,
            shape: const CircleBorder(),
            padding: const EdgeInsets.all(20),
            foregroundColor: Colors.indigo.shade900,
          ),
          onPressed: () => _openAddExpenseSheet(label),
          child: Icon(icon, size: 28),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            fontSize: 12,
            color: Color(0xFF0A1A4F),
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FF),
      appBar: AppBar(
        backgroundColor: const Color(0xFFF5F7FF),
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: Color(0xFF0A1A4F)),
          onPressed: () => Navigator.pop(context, true),
        ),
        centerTitle: true,
        title: const Text(
          'Categories',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: Color(0xFF0A1A4F),
          ),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text('Needs',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Color(0xFF0A1A4F))),
            const SizedBox(height: 8),
            const Divider(thickness: 1.0),
            const SizedBox(height: 12),
            Wrap(
              spacing: 20,
              runSpacing: 20,
              children: [
                _categoryButton(Icons.school, 'School Supplies'),
                _categoryButton(Icons.restaurant, 'Food'),
                _categoryButton(Icons.directions_bus, 'Transportation'),
                _categoryButton(Icons.lightbulb, 'Utilities'),
              ],
            ),
            const SizedBox(height: 30),
            const Text('Wants',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: Color(0xFF0A1A4F))),
            const SizedBox(height: 8),
            const Divider(thickness: 1.0),
            const SizedBox(height: 12),
            Wrap(
              spacing: 20,
              runSpacing: 20,
              children: [
                _categoryButton(Icons.local_dining, 'Dining Out'),
                _categoryButton(Icons.shopping_cart, 'Shopping'),
                _categoryButton(Icons.movie_filter, 'Entertainment'),
                _categoryButton(Icons.ondemand_video, 'Movies'),
                _categoryButton(Icons.flight, 'Vacation'),
              ],
            ),
            const Spacer(),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context, true),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0A1A4F),
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Continue',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
        ),
      ),
    );
  }
}
