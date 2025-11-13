import 'package:flutter/material.dart';

class ExpenseNotifier {
  static final ValueNotifier<List<Map<String, dynamic>>> expensesNotifier =
  ValueNotifier([]);
}
