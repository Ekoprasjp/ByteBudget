import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class DBHelper {
  static DBHelper? _dbHelper;
  static Database? _database;
  static const String _dbName = 'bytebudget.db';
  static const int _dbVersion = 8;
  static const String transactionsTable = 'transactions';
  static const String walletAccountsTable = 'wallet_accounts';
  static const String defaultWalletId = 'wallet_cash_default';

  DBHelper._createObject();

  factory DBHelper() {
    _dbHelper ??= DBHelper._createObject();
    return _dbHelper!;
  }

  Future<Database> initDb() async {
    final dbPath = await getDatabasesPath();
    final path = p.join(dbPath, _dbName);
    return openDatabase(
      path,
      version: _dbVersion,
      onConfigure: (db) async => await db.execute('PRAGMA foreign_keys = ON'),
      onCreate: _createDb,
      onUpgrade: _onUpgrade,
    );
  }

  Future<void> _createDb(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $transactionsTable (
        id TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        date TEXT NOT NULL,
        amount REAL NOT NULL,
        logo TEXT,
        category TEXT,
        type TEXT NOT NULL,
        note TEXT,
        wallet_id TEXT NOT NULL DEFAULT '$defaultWalletId',
        to_wallet_id TEXT,
        FOREIGN KEY (wallet_id) REFERENCES $walletAccountsTable(id) ON DELETE RESTRICT ON UPDATE CASCADE,
        FOREIGN KEY (to_wallet_id) REFERENCES $walletAccountsTable(id) ON DELETE SET NULL ON UPDATE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE $walletAccountsTable (
        id TEXT PRIMARY KEY,
        balance REAL NOT NULL DEFAULT 0,
        logo TEXT,
        card_number_masked TEXT,
        holder_name TEXT,
        expiry TEXT,
        created_at TEXT NOT NULL
      )
    ''');

    await _ensureDefaultWallet(db);
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $transactionsTable (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          date TEXT NOT NULL,
          amount REAL NOT NULL,
          logo TEXT,
          category TEXT,
          type TEXT NOT NULL,
          note TEXT,
          wallet_id TEXT,
          to_wallet_id TEXT
        )
      ''');

      await db.execute('''
        CREATE TABLE IF NOT EXISTS $walletAccountsTable (
          id TEXT PRIMARY KEY,
          balance REAL NOT NULL DEFAULT 0,
          logo TEXT,
          card_number_masked TEXT,
          holder_name TEXT,
          expiry TEXT,
          created_at TEXT NOT NULL
        )
      ''');
      await _ensureDefaultWallet(db);

      // Migrate legacy split tables into the unified transactions table.
      await _migrateLegacyTable(db, legacyTable: 'expenses', type: 'expense');
      await _migrateLegacyTable(db, legacyTable: 'incomes', type: 'income');
      await _migrateLegacyTable(db, legacyTable: 'debts', type: 'transfer');
    }

    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $walletAccountsTable (
          id TEXT PRIMARY KEY,
          balance REAL NOT NULL DEFAULT 0,
          logo TEXT,
          card_number_masked TEXT,
          holder_name TEXT,
          expiry TEXT,
          created_at TEXT NOT NULL
        )
      ''');
      await _ensureDefaultWallet(db);

      final hasWalletId = await _hasColumn(db, transactionsTable, 'wallet_id');
      if (!hasWalletId) {
        await db.execute(
          'ALTER TABLE $transactionsTable ADD COLUMN wallet_id TEXT',
        );
      }

      await db.execute(
        '''
        UPDATE $transactionsTable
        SET wallet_id = ?
        WHERE wallet_id IS NULL OR wallet_id = ''
        ''',
        [defaultWalletId],
      );
    }

    if (oldVersion < 5) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS $walletAccountsTable (
          id TEXT PRIMARY KEY,
          balance REAL NOT NULL DEFAULT 0,
          logo TEXT,
          card_number_masked TEXT,
          holder_name TEXT,
          expiry TEXT,
          created_at TEXT NOT NULL
        )
      ''');
      await _ensureDefaultWallet(db);
    }

    if (oldVersion < 6) {
      final hasNewColumn = await _hasColumn(
        db,
        transactionsTable,
        'to_wallet_id',
      );
      if (!hasNewColumn) {
        await db.execute(
          'ALTER TABLE $transactionsTable ADD COLUMN to_wallet_id TEXT',
        );
      }

      final hasLegacyTypoColumn = await _hasColumn(
        db,
        transactionsTable,
        'toWalledId',
      );
      if (hasLegacyTypoColumn) {
        await db.execute('''
          UPDATE $transactionsTable
          SET to_wallet_id = toWalledId
          WHERE to_wallet_id IS NULL OR to_wallet_id = ''
        ''');
      }
    }

    if (oldVersion < 7) {
      await db.execute('''
        CREATE TABLE IF NOT EXISTS ${walletAccountsTable}_new (
          id TEXT PRIMARY KEY,
          balance REAL NOT NULL DEFAULT 0,
          logo TEXT,
          card_number_masked TEXT,
          holder_name TEXT,
          expiry TEXT,
          created_at TEXT NOT NULL
        )
      ''');

      await db.execute('''
        INSERT OR REPLACE INTO ${walletAccountsTable}_new
        (id, balance, logo, card_number_masked, holder_name, expiry, created_at)
        SELECT
          id,
          COALESCE(balance, 0),
          logo,
          card_number_masked,
          holder_name,
          expiry,
          COALESCE(created_at, CURRENT_TIMESTAMP)
        FROM $walletAccountsTable
      ''');

      await db.execute('DROP TABLE $walletAccountsTable');
      await db.execute(
        'ALTER TABLE ${walletAccountsTable}_new RENAME TO $walletAccountsTable',
      );
      await _ensureDefaultWallet(db);
    }

    if (oldVersion < 8) {
      await _ensureDefaultWallet(db);
      await db.execute('''
        CREATE TABLE IF NOT EXISTS transactions_new (
          id TEXT PRIMARY KEY,
          title TEXT NOT NULL,
          date TEXT NOT NULL,
          amount REAL NOT NULL,
          logo TEXT,
          category TEXT,
          type TEXT NOT NULL,
          note TEXT,
          wallet_id TEXT NOT NULL DEFAULT '$defaultWalletId',
          to_wallet_id TEXT,
          FOREIGN KEY (wallet_id) REFERENCES wallet_accounts(id) ON DELETE RESTRICT ON UPDATE CASCADE,
          FOREIGN KEY (to_wallet_id) REFERENCES wallet_accounts(id) ON DELETE SET NULL ON UPDATE CASCADE
        )
        ''');

      await db.execute('''
    INSERT INTO transactions_new
    (id, title, date, amount, logo, category, type, note, wallet_id, to_wallet_id)
    SELECT
      id, title, date, amount, logo, category, type, note,
      COALESCE(NULLIF(wallet_id, ''), '$defaultWalletId'),
      NULLIF(to_wallet_id, '')
    FROM $transactionsTable
  ''');

      await db.execute('DROP TABLE $transactionsTable');
      await db.execute(
        'ALTER TABLE transactions_new RENAME TO $transactionsTable',
      );
    }
  }

  Future<void> _migrateLegacyTable(
    Database db, {
    required String legacyTable,
    required String type,
  }) async {
    final exists = await db.rawQuery(
      "SELECT name FROM sqlite_master WHERE type='table' AND name=?",
      [legacyTable],
    );
    if (exists.isEmpty) return;

    await db.execute(
      '''
      INSERT OR IGNORE INTO $transactionsTable
      (id, title, date, amount, logo, category, type, note, wallet_id, to_wallet_id)
      SELECT id, title, date, amount, logo, category, ?, note, ?, NULL FROM $legacyTable
    ''',
      [type, defaultWalletId],
    );
  }

  Future<bool> _hasColumn(Database db, String table, String column) async {
    final columns = await db.rawQuery('PRAGMA table_info($table)');
    for (final row in columns) {
      if (row['name'] == column) return true;
    }
    return false;
  }

  Future<void> _ensureDefaultWallet(Database db) async {
    await db.insert(walletAccountsTable, {
      'id': defaultWalletId,
      'balance': 0.0,
      'logo': 'cash',
      'holder_name': 'Cash Wallet',
      'created_at': DateTime.now().toIso8601String(),
    }, conflictAlgorithm: ConflictAlgorithm.ignore);
  }

  Future<Database> get database async {
    _database ??= await initDb();
    return _database!;
  }

  Future<int> insertTransaction(Map<String, dynamic> tx) async {
    final db = await database;
    return db.insert(transactionsTable, tx);
  }

  Future<int> updateTransaction(Map<String, dynamic> tx) async {
    final db = await database;
    return db.update(
      transactionsTable,
      tx,
      where: 'id = ?',
      whereArgs: [tx['id']],
    );
  }

  Future<int> deleteTransaction(String id) async {
    final db = await database;
    return db.delete(transactionsTable, where: 'id = ?', whereArgs: [id]);
  }

  Future<List<Map<String, dynamic>>> getTransactions({String? type}) async {
    final db = await database;
    if (type == null) {
      return db.query(transactionsTable, orderBy: 'date DESC');
    }
    return db.query(
      transactionsTable,
      where: 'type = ?',
      whereArgs: [type],
      orderBy: 'date DESC',
    );
  }

  Future<List<Map<String, dynamic>>> getWallet() async {
    final db = await database;
    return db.query(walletAccountsTable, orderBy: 'created_at DESC');
  }

  Future<int> insertWallet(Map<String, dynamic> wallet) async {
    final db = await database;
    return db.insert(walletAccountsTable, wallet);
  }

  Future<void> close() async {
    if (_database == null) return;
    await _database!.close();
    _database = null;
  }
}
