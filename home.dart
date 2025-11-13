import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'user_model.dart';
import 'reminders_screen.dart';
import 'categories.dart';  // Import CategoriesScreen

class HomeTabContent extends StatefulWidget {
  final User user;
  const HomeTabContent({super.key, required this.user});

  @override
  State<HomeTabContent> createState() => HomeTabContentState();
}

class HomeTabContentState extends State<HomeTabContent> {
  double totalBudget = 0;  // Start with 0, budget is unset initially
  double totalSpent = 0;
  List<Map<String, dynamic>> expenses = [];

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    final prefs = await SharedPreferences.getInstance();
    final savedExpenses = prefs.getStringList('expenses') ?? [];
    double spent = 0;
    final decodedList = savedExpenses.map((e) => jsonDecode(e)).toList();

    for (var exp in decodedList) {
      spent += double.tryParse(exp['amount'].toString()) ?? 0;
    }

    setState(() {
      totalSpent = spent;
      expenses = decodedList.cast<Map<String, dynamic>>();  // Update the expenses list
    });
  }

  Future<void> _loadBudget() async {
    final prefs = await SharedPreferences.getInstance();
    final savedBudget = prefs.getDouble('totalBudget_${widget.user.username}');
    if (savedBudget != null) {
      setState(() {
        totalBudget = savedBudget;  // If there's a budget saved, set it here
      });
    }
  }

  // Reload after category creation or budget update
  void reloadExpenses() {
    _loadExpenses();
    _loadBudget();
  }

  Widget _infoCard(String label, String value, {required Color color}) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(12),
      ),
      width: double.infinity,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: const TextStyle(color: Colors.white70)),
          const SizedBox(height: 4),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Colors.white),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const navyBlue = Color(0xFF1C2D6C);
    final leftToSpend = totalBudget - totalSpent;

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Good day,\n${widget.user.username}',
                style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600, color: navyBlue),
              ),
              IconButton(
                icon: const Icon(Icons.notifications_none, color: navyBlue, size: 26),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => const RemindersScreen()),
                  );
                },
              ),
            ],
          ),
          const SizedBox(height: 20),
          _infoCard('Total Spent', '₱${totalSpent.toStringAsFixed(2)}', color: const Color(0xFF0A1A4F)),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: _infoCard('Budget', '₱${totalBudget.toStringAsFixed(2)}', color: const Color(0xFF1C2D6C)),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _infoCard('Left to Spend', '₱${leftToSpend.toStringAsFixed(2)}', color: const Color(0xFF5C6BC0)),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Expanded(
            child: Container(
              padding: const EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Recent Expenses', style: TextStyle(fontWeight: FontWeight.bold, color: navyBlue)),
                  const SizedBox(height: 12),
                  Expanded(
                    child: expenses.isEmpty
                        ? const Center(
                      child: Text(
                        'No expenses yet',
                        style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
                      ),
                    )
                        : ListView.builder(
                      itemCount: expenses.length,
                      itemBuilder: (context, index) {
                        final exp = expenses[index];
                        return ListTile(
                          title: Text(exp['item'] ?? ''),
                          subtitle: Text('${exp['category'] ?? ''} • ${exp['date'].toString().split(" ")[0]}'),
                          trailing: Text('-₱${exp['amount']}', style: const TextStyle(color: Colors.red, fontWeight: FontWeight.bold)),
                        );
                      },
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
}
