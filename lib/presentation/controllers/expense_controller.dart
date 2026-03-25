import 'package:bytebudget/data/repositories/ledger_repository.dart';
import 'package:flutter/material.dart';
import 'package:bytebudget/data/models/transaction_model.dart';

class ExpenseController extends ChangeNotifier {
  ExpenseController({required LedgerRepository repository})
      : _repository = repository;

  final LedgerRepository _repository;
  final List<TransactionModel> _expenses = [];
  bool _isLoading = false;

  List<TransactionModel> get expenses => List.unmodifiable(_expenses);
  bool get isLoading => _isLoading;

  void setExpenses(List<TransactionModel> expenses) {
    _expenses
      ..clear()
      ..addAll(expenses);
    notifyListeners();
  }

  List<TransactionModel> get recentItems {
    final copy = List<TransactionModel>.from(_expenses)
      ..sort((a, b) => b.date.compareTo(a.date));
    return copy.take(4).toList();
  }

  Future<void> loadExpenses() async {
    _isLoading = true;
    notifyListeners();
    final items = await _repository.fetchExpenses();
    _expenses
      ..clear()
      ..addAll(items);
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addExpense(TransactionModel expense) async {
    await _repository.addExpense(expense);
    _expenses.insert(0, expense);
    notifyListeners();
  }

  Future<void> deleteExpense(String id) async {
    await _repository.deleteExpense(id);
    _expenses.removeWhere((item) => item.id == id);
    notifyListeners();
  }

  Future<void> updateExpense(String id, TransactionModel expense) async {
    await _repository.updateExpense(id, expense);
    final index = _expenses.indexWhere((item) => item.id == id);
    if (index == -1) return;
    _expenses[index] = expense;
    notifyListeners();
  }
}
