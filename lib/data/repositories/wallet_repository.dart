import 'package:bytebudget/data/local/db_helper.dart';
import 'package:bytebudget/data/models/wallet_account.dart';

class WalletRepository{
  WalletRepository(DBHelper? dbHelper) : _dbHelper = dbHelper ?? DBHelper();
  final DBHelper _dbHelper;

  Future<List<WalletAccount>> getWallets() async {
    final rows = await _dbHelper.getWallet();
    return rows.map(WalletAccount.fromMap).toList();
  }

  Future<void> addWallet(WalletAccount account) async {
    final payload = account.toMap()
      ..['created_at'] = DateTime.now().toIso8601String();
    await _dbHelper.insertWallet(payload);
  }

  Future<void> updateWallet(WalletAccount account) async {
    final db = await _dbHelper.database;
    final payload = account.toMap();
    await db.update(
      DBHelper.walletAccountsTable,
      payload,
      where: 'id = ?',
      whereArgs: [account.id],
    );
  }

  Future<void> deleteWallet(String id) async {
    final db = await _dbHelper.database;
    await db.delete(
      DBHelper.walletAccountsTable,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<WalletAccount> getDefaultWallet() async {
    final db = await _dbHelper.database;
    final result = await db.query(
      DBHelper.walletAccountsTable,
      where: 'id = ?',
      whereArgs: [DBHelper.defaultWalletId],
      limit: 1,
    );
    if (result.isNotEmpty) return WalletAccount.fromMap(result.first);

    final fallback = WalletAccount(
      id: DBHelper.defaultWalletId,
      balance: 0.0,
      logo: 'wallet',
      holderName: 'Cash Wallet',
    );
    await addWallet(fallback);
    return fallback;
  }
}
