import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'home.dart';
import 'user_model.dart';

class WalletScreen extends StatefulWidget {
  final User user;
  final GlobalKey<HomeTabContentState> homeTabKey;

  const WalletScreen({super.key, required this.user, required this.homeTabKey});

  @override
  State<WalletScreen> createState() => _WalletScreenState();
}

class _WalletScreenState extends State<WalletScreen> {
  double totalBudget = 1000;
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
      expenses = decodedList.cast<Map<String, dynamic>>();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Listen to HomeTabContent reload
    widget.homeTabKey.currentState?.reloadExpenses();
    _loadExpenses();
  }

  @override
  Widget build(BuildContext context) {
    final double leftToSpend = totalBudget - totalSpent;

    return Scaffold(
      backgroundColor: const Color(0xFFE9EEFA),
      appBar: AppBar(
        backgroundColor: const Color(0xFFE9EEFA),
        elevation: 0,
        leading: const Icon(Icons.arrow_back, color: Color(0xFF2F3E9E)),
        centerTitle: true,
        title: const Text(
          'Wallet',
          style: TextStyle(
            fontWeight: FontWeight.w600,
            fontSize: 18,
            color: Color(0xFF1C2D6C),
          ),
        ),
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
            decoration: const BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(30),
                bottomRight: Radius.circular(30),
              ),
            ),
            child: Column(
              children: [
                const Text(
                  'Monthly Budget',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF1C2D6C),
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  '₱${totalBudget.toInt()}',
                  style: const TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.w800,
                    color: Color(0xFF2F3E9E),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Column(
                      children: [
                        const Text(
                          'Total Spent',
                          style: TextStyle(
                            color: Color(0xFF1C2D6C),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '₱${totalSpent.toInt()}',
                          style: const TextStyle(
                            color: Color(0xFF1C2D6C),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                    Column(
                      children: [
                        const Text(
                          'Left to spend',
                          style: TextStyle(
                            color: Color(0xFF1C2D6C),
                            fontSize: 12,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          '₱${leftToSpend.toInt()}',
                          style: const TextStyle(
                            color: Color(0xFF1C2D6C),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ClipRRect(
                  borderRadius: BorderRadius.circular(4),
                  child: LinearProgressIndicator(
                    value: totalSpent / totalBudget,
                    backgroundColor: const Color(0xFFE2E6ED),
                    color: const Color(0xFF2F3E9E),
                    minHeight: 3,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 15),
          const Text(
            'Expenses',
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: Color(0xFF1C2D6C),
              fontSize: 16,
            ),
          ),
          const Divider(
            thickness: 1,
            indent: 150,
            endIndent: 150,
            color: Color(0xFF1C2D6C),
          ),
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              itemCount: expenses.length,
              itemBuilder: (context, index) {
                final item = expenses[index];
                return ListTile(
                  contentPadding: const EdgeInsets.symmetric(vertical: 4),
                  leading: Container(
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFD5D5),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    padding: const EdgeInsets.all(10),
                    child: const Text(
                      'N',
                      style: TextStyle(
                        color: Color(0xFFE50914),
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ),
                  title: Text(
                    item['title'] ?? item['item'] ?? '',
                    style: const TextStyle(
                      fontWeight: FontWeight.w600,
                      fontSize: 15,
                      color: Color(0xFF1A237E),
                    ),
                  ),
                  subtitle: Text(
                    item['date'] != null
                        ? item['date'].toString().split(" ")[0]
                        : '',
                    style: const TextStyle(
                      color: Color(0xFF7A869A),
                      fontSize: 12,
                    ),
                  ),
                  trailing: Text(
                    '-₱${item['amount']}',
                    style: const TextStyle(
                      color: Color(0xFFE50914),
                      fontWeight: FontWeight.bold,
                      fontSize: 15,
                      shadows: [
                        Shadow(
                          offset: Offset(0.5, 0.5),
                          blurRadius: 0.5,
                          color: Colors.redAccent,
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
