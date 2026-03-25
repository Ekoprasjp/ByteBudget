import 'package:bytebudget/core/constants/transaction_type.dart';

class TransactionModel {
  final String id;
  final String title;
  final DateTime date;
  final double amount;
  final String? logo;
  final String? category;
  final TransactionType type;
  final String walletId;
  final String? toWalletId;
  final String? note;

  const TransactionModel({
    required this.id,
    required this.title,
    required this.date,
    required this.amount,
    this.logo,
    this.category,
    required this.type,
    required this.walletId,
    this.note,
    this.toWalletId,
  });

  TransactionModel copyWith({
    String? id,
    String? title,
    DateTime? date,
    double? amount,
    String? logo,
    String? category,
    TransactionType? type,
    String? walletId,
    String? note,
    String? toWalletId,
  }) {
    return TransactionModel(
      id: id ?? this.id,
      title: title ?? this.title,
      date: date ?? this.date,
      amount: amount ?? this.amount,
      logo: logo ?? this.logo,
      category: category ?? this.category,
      type: type ?? this.type,
      walletId: walletId ?? this.walletId,
      note: note ?? this.note,
      toWalletId: toWalletId ?? this.toWalletId,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'title': title,
      'date': date.toIso8601String(),
      'amount': amount,
      'logo': logo,
      'category': category,
      'type': type.value,
      'wallet_id': walletId,
      'note': note,
      'to_wallet_id': toWalletId,
    };
  }

  factory TransactionModel.fromMap(Map<String, dynamic> map) {
    return TransactionModel(
      id: map['id'] as String,
      title: map['title'] as String,
      date: DateTime.parse(map['date'] as String),
      amount: (map['amount'] as num).toDouble(),
      logo: map['logo'] as String,
      category: map['category'] as String,
      type: transactionTypeFromString(map['type'] as String),
      walletId: (map['wallet_id'] ?? map['walletId'] ?? '').toString(),
      note: map['note'] as String?,
      toWalletId: (map['to_wallet_id'] ?? map['toWalletId'] ?? map['toWalledId'])
          as String?,
    );
  }
}
