import 'package:flutter/material.dart';
import 'dart:async';

class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  bool dailyExpenses = false;
  bool weather = true;
  bool notes = true;

  Timer? _dailyTimer;

  @override
  void initState() {
    super.initState();
    _scheduleDailyReminder();
  }

  void _scheduleDailyReminder() {
    _dailyTimer?.cancel();

    final now = DateTime.now();
    final next9AM = DateTime(now.year, now.month, now.day, 9, 0);
    Duration initialDelay = next9AM.isAfter(now)
        ? next9AM.difference(now)
        : next9AM.add(const Duration(days: 1)).difference(now);

    _dailyTimer = Timer(initialDelay, () {
      _showReminderPopup();
      _dailyTimer = Timer.periodic(const Duration(days: 1), (_) {
        _showReminderPopup();
      });
    });
  }

  void _showReminderPopup() {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Reminder: Don’t forget to log your expenses today!'),
        behavior: SnackBarBehavior.floating,
        margin: EdgeInsets.only(top: 20, left: 16, right: 16),
        duration: Duration(seconds: 3),
      ),
    );
  }

  @override
  void dispose() {
    _dailyTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    const navyBlue = Color(0xFF0A1A4F);

    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: navyBlue),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 12),
            const Text(
              'Reminders',
              style: TextStyle(
                color: navyBlue,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Users with notifications enabled are over 2x more likely\n'
                  'to stick to their budgets.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.black54, fontSize: 14),
            ),
            const SizedBox(height: 28),

            // Toggles (original UI preserved)
            _buildToggle(
              title: 'Daily Expenses',
              subtitle: 'Get a reminder to add your expenses',
              value: dailyExpenses,
              onChanged: (val) => setState(() => dailyExpenses = val),
            ),
            _buildToggle(
              title: 'Weather',
              subtitle: 'Check today’s weather before heading out.',
              value: weather,
              onChanged: (val) => setState(() => weather = val),
            ),
            _buildToggle(
              title: 'Notes',
              subtitle:
              'Write reminders, budget goals or anything you need to remember today.',
              value: notes,
              onChanged: (val) => setState(() => notes = val),
            ),

            const Spacer(),
            SizedBox(
              width: double.infinity,
              height: 52,
              child: ElevatedButton(
                onPressed: () => Navigator.pop(context),
                style: ElevatedButton.styleFrom(
                  backgroundColor: navyBlue,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                child: const Text(
                  'Continue',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                ),
              ),
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _buildToggle({
    required String title,
    required String subtitle,
    required bool value,
    required Function(bool) onChanged,
  }) {
    const navyBlue = Color(0xFF0A1A4F);

    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: const TextStyle(
                        color: navyBlue,
                        fontWeight: FontWeight.w600,
                        fontSize: 16)),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(color: Colors.black54, fontSize: 13),
                ),
              ],
            ),
          ),
          Switch(
            value: value,
            onChanged: onChanged,
            activeColor: navyBlue,
          ),
        ],
      ),
    );
  }
}
