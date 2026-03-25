class WalletAccount {
  final String id;
  final double balance;
  final String? logo;
  final String? cardNumberMasked;
  final String? holderName;
  final String? expiry;

  const WalletAccount({
    required this.id,
    required this.balance,
    this.logo,
    this.cardNumberMasked,
    this.holderName,
    this.expiry,
  });

  WalletAccount copyWith({
    String? id,
    double? balance,
    String? logo,
    String? cardNumberMasked,
    String? holderName,
    String? expiry,
  }) {
    return WalletAccount(
      id: id ?? this.id,
      balance: balance ?? this.balance,
      logo: logo ?? this.logo,
      cardNumberMasked: cardNumberMasked ?? this.cardNumberMasked,
      holderName: holderName ?? this.holderName,
      expiry: expiry ?? this.expiry,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'balance': balance,
      'logo': logo,
      'card_number_masked': cardNumberMasked,
      'holder_name': holderName,
      'expiry': expiry,
    };
  }

  factory WalletAccount.fromMap(Map<String, dynamic> map) {
    return WalletAccount(
      id: map['id'] as String,
      balance: (map['balance'] as num).toDouble(),
      logo: map['logo'] as String?,
      cardNumberMasked:
          (map['card_number_masked'] ?? map['cardNumberMasked']) as String?,
      holderName: (map['holder_name'] ?? map['holderName']) as String?,
      expiry: map['expiry'] as String?,
    );
  }
}
