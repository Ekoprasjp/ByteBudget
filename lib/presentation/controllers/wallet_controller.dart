import 'dart:math';

import 'package:bytebudget/data/models/wallet_account.dart';
import 'package:bytebudget/data/repositories/wallet_repository.dart';
import 'package:flutter/material.dart';

class WalletController extends ChangeNotifier {
  WalletController({WalletRepository? repository})
    : _repository = repository ?? WalletRepository(null);

  final WalletRepository _repository;
  List<WalletAccount> wallets = [];
  WalletAccount? selectedWallet;
  bool isLoading = false;

  double get totalBalance =>
      wallets.fold<double>(0, (sum, wallet) => sum + wallet.balance);

  Future<void> loadWallets() async {
    isLoading = true;
    notifyListeners();

    wallets = await _repository.getWallets();

    if (selectedWallet != null) {
      final selected = wallets
          .where((w) => w.id == selectedWallet!.id)
          .toList();
      if (selected.isNotEmpty) {
        selectedWallet = selected.first;
      } else if (wallets.isNotEmpty) {
        selectedWallet = wallets.first;
      } else {
        selectedWallet = null;
      }
    } else if (wallets.isNotEmpty) {
      selectedWallet = wallets.first;
    } else {
      selectedWallet = null;
    }

    isLoading = false;
    notifyListeners();
  }

  void selectWallet(String id) {
    final selected = wallets.where((w) => w.id == id).toList();
    if (selected.isEmpty) return;
    selectedWallet = selected.first;
    notifyListeners();
  }

  Future<void> createWallet(WalletAccount account) async {
    await _repository.addWallet(account);
    await loadWallets();
  }

  Future<void> editWallet(WalletAccount account) async {
    await _repository.updateWallet(account);
    await loadWallets();
  }

  Future<void> removeWallet(String id) async {
    await _repository.deleteWallet(id);
    if (selectedWallet?.id == id) {
      selectedWallet = null;
    }
    await loadWallets();
  }

  String generateNumberCard() {
    final random = Random();
    final digits = List.generate(16, (index) => random.nextInt(10)).join();
    return digits.replaceAllMapped(RegExp(r'.{4}'), (m) => '${m.group(0)} ').trim();
  }
}
