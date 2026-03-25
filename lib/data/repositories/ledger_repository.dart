import 'package:bytebudget/core/constants/transaction_type.dart';
import 'package:bytebudget/data/local/db_helper.dart';
import 'package:bytebudget/data/models/transaction_model.dart';
import 'package:flutter/material.dart';

class LedgerRepository extends ChangeNotifier {
  LedgerRepository({DBHelper? dbHelper}) : _dbHelper = dbHelper ?? DBHelper();

  final DBHelper _dbHelper;

  String _requireToWalletId(TransactionModel item) {
    final toWalletId = item.toWalletId;
    if (toWalletId == null || toWalletId.isEmpty) {
      throw ArgumentError(
        'Transfer transaction requires a non-empty toWalletId.',
      );
    }
    return toWalletId;
  }

  //expense
  Future<void> addExpense(TransactionModel expense) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      final item = expense.copyWith(type: TransactionType.expense);

      await txn.insert(DBHelper.transactionsTable, item.toMap());

      await txn.rawUpdate(
        '''
        UPDATE ${DBHelper.walletAccountsTable}
        SET balance = balance - ?
        where id = ?
        ''',
        [item.amount, item.walletId],
      );
    });
  }

  Future<void> deleteExpense(String id) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      final rows = await txn.query(
        DBHelper.transactionsTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (rows.isEmpty) return;

      final oldItem = TransactionModel.fromMap(rows.first);

      await txn.delete(
        DBHelper.transactionsTable,
        where: 'id = ?',
        whereArgs: [id],
      );

      await txn.rawUpdate(
        '''
        UPDATE ${DBHelper.walletAccountsTable}
        SET balance = balance + ?
        where id = ?
        ''',
        [oldItem.amount, oldItem.walletId],
      );
    });
  }

  Future<void> updateExpense(String id, TransactionModel expense) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      final rows = await txn.query(
        DBHelper.transactionsTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (rows.isEmpty) return;

      final oldItem = TransactionModel.fromMap(rows.first);
      final newItem = expense.copyWith(id: id, type: TransactionType.expense);

      // rollback old expense effect
      await txn.rawUpdate(
        '''
        UPDATE ${DBHelper.walletAccountsTable}
        SET balance = balance + ?
        where id = ?
        ''',
        [oldItem.amount, oldItem.walletId],
      );

      // apply new expense effect
      await txn.rawUpdate(
        '''
        UPDATE ${DBHelper.walletAccountsTable}
        SET balance = balance - ?
        where id = ?
        ''',
        [newItem.amount, newItem.walletId],
      );

      //commit
      await txn.update(
        DBHelper.transactionsTable,
        newItem.toMap(),
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<List<TransactionModel>> fetchExpenses() async {
    final rawItems = await _dbHelper.getTransactions(
      type: TransactionType.expense.value,
    );
    final items = rawItems.map(TransactionModel.fromMap).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  Future<TransactionModel?> getExpenseById(String id) async {
    final items = await fetchExpenses();
    for (final item in items) {
      if (item.id == id) {
        return item;
      }
    }
    return null;
  }

  //income
  Future<void> addIncome(TransactionModel income) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      final item = income.copyWith(type: TransactionType.income);

      await txn.insert(DBHelper.transactionsTable, item.toMap());

      await txn.rawUpdate(
        '''
        UPDATE ${DBHelper.walletAccountsTable}
        SET balance = balance + ?
        where id = ?
        ''',
        [item.amount, item.walletId],
      );
    });
  }

  Future<void> deleteIncome(String id) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      final rows = await txn.query(
        DBHelper.transactionsTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (rows.isEmpty) return;

      final oldItem = TransactionModel.fromMap(rows.first);

      await txn.delete(
        DBHelper.transactionsTable,
        where: 'id = ?',
        whereArgs: [id],
      );

      await txn.rawUpdate(
        '''
        UPDATE ${DBHelper.walletAccountsTable}
        SET balance = balance - ?
        where id = ?
        ''',
        [oldItem.amount, oldItem.walletId],
      );
    });
  }

  Future<void> updateIncome(String id, TransactionModel income) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      final rows = await txn.query(
        DBHelper.transactionsTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (rows.isEmpty) return;

      final oldItem = TransactionModel.fromMap(rows.first);
      final newItem = income.copyWith(id: id, type: TransactionType.income);

      // rollback old income effect
      await txn.rawUpdate(
        '''
        UPDATE ${DBHelper.walletAccountsTable}
        SET balance = balance - ?
        where id = ?
        ''',
        [oldItem.amount, oldItem.walletId],
      );

      // apply new income effect
      await txn.rawUpdate(
        '''
        UPDATE ${DBHelper.walletAccountsTable}
        SET balance = balance + ?
        where id = ?
        ''',
        [newItem.amount, newItem.walletId],
      );

      //commit
      await txn.update(
        DBHelper.transactionsTable,
        newItem.toMap(),
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<List<TransactionModel>> fetchIncome() async {
    final rawItems = await _dbHelper.getTransactions(
      type: TransactionType.income.value,
    );
    final items = rawItems.map(TransactionModel.fromMap).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return items;
  }

  //transfer
  Future<void> addTransfer(TransactionModel transfer) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      final item = transfer.copyWith(type: TransactionType.transfer);
      final toWalletId = _requireToWalletId(item);

      await txn.insert(DBHelper.transactionsTable, item.toMap());

      //rollback
      await txn.rawUpdate(
        '''
      UPDATE ${DBHelper.walletAccountsTable}
      SET balance = balance - ?
      WHERE id = ?
      ''',
        [item.amount, item.walletId],
      );

      //apply
      await txn.rawUpdate(
        '''
      UPDATE ${DBHelper.walletAccountsTable}
      SET balance = balance + ?
      WHERE id = ?
      ''',
        [item.amount, toWalletId],
      );
    });
  }

  Future<void> deleteTransfer(String id) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      final rows = await txn.query(
        DBHelper.transactionsTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (rows.isEmpty) return;

      final oldItem = TransactionModel.fromMap(rows.first);
      final oldToWalletId = _requireToWalletId(oldItem);

      await txn.delete(
        DBHelper.transactionsTable,
        where: 'id = ?',
        whereArgs: [id],
      );

      await txn.rawUpdate(
        '''
      UPDATE ${DBHelper.walletAccountsTable}
      SET balance = balance + ?
      WHERE id = ?
      ''',
        [oldItem.amount, oldItem.walletId],
      );

      await txn.rawUpdate(
        '''
      UPDATE ${DBHelper.walletAccountsTable}
      SET balance = balance - ?
      WHERE id = ?
      ''',
        [oldItem.amount, oldToWalletId],
      );
    });
  }

  Future<void> updateTransfer(String id, TransactionModel transfer) async {
    final db = await _dbHelper.database;

    await db.transaction((txn) async {
      final rows = await txn.query(
        DBHelper.transactionsTable,
        where: 'id = ?',
        whereArgs: [id],
        limit: 1,
      );

      if (rows.isEmpty) return;

      final oldItem = TransactionModel.fromMap(rows.first);
      final newItem = transfer.copyWith(id: id, type: TransactionType.transfer);
      final oldToWalletId = _requireToWalletId(oldItem);
      final newToWalletId = _requireToWalletId(newItem);

      // rollback
      await txn.rawUpdate(
        '''
      UPDATE ${DBHelper.walletAccountsTable}
      SET balance = balance + ?
      WHERE id = ?
      ''',
        [oldItem.amount, oldItem.walletId],
      );

      await txn.rawUpdate(
        '''
      UPDATE ${DBHelper.walletAccountsTable}
      SET balance = balance - ?
      WHERE id = ?
      ''',
        [oldItem.amount, oldToWalletId],
      );

      // apply
      await txn.rawUpdate(
        '''
      UPDATE ${DBHelper.walletAccountsTable}
      SET balance = balance - ?
      WHERE id = ?
      ''',
        [newItem.amount, newItem.walletId],
      );

      await txn.rawUpdate(
        '''
      UPDATE ${DBHelper.walletAccountsTable}
      SET balance = balance + ?
      WHERE id = ?
      ''',
        [newItem.amount, newToWalletId],
      );

      await txn.update(
        DBHelper.transactionsTable,
        newItem.toMap(),
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }

  Future<List<TransactionModel>> fetchtransfer() async {
    final rawItems = await _dbHelper.getTransactions(
      type: TransactionType.transfer.value,
    );
    final items = rawItems.map(TransactionModel.fromMap).toList()
      ..sort((a, b) => b.date.compareTo(a.date));
    return items;
  }
}
