import 'dart:ui';
import 'package:bytebudget/data/models/wallet_account.dart';
import 'package:bytebudget/presentation/controllers/profile_controller.dart';
import 'package:bytebudget/presentation/controllers/wallet_controller.dart';
import 'package:bytebudget/presentation/widgets/app_page_header.dart';
import 'package:bytebudget/presentation/widgets/background.dart';
import 'package:bytebudget/presentation/widgets/wallet_swiper.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class Profile extends StatefulWidget {
  const Profile({super.key});

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  bool _lockParentScroll = false;

  @override
  Widget build(BuildContext context) {
    final walletController = context.watch<WalletController>();
    final WalletAccount? selectedWallet =
        walletController.selectedWallet ??
        (walletController.wallets.isNotEmpty
            ? walletController.wallets.first
            : null);
    final totalBalance = selectedWallet?.balance ?? 0;

    return Scaffold(
      body: Stack(
        children: [
          HomeBackground(showSubtractImage: false),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: SingleChildScrollView(
                physics: _lockParentScroll
                    ? const NeverScrollableScrollPhysics()
                    : const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.only(bottom: 120),
                child: Column(
                  children: [
                    const AppPageHeader(title: 'Profile', showSettings: true,),
                    const SizedBox(height: 24),
                    Listener(
                      onPointerDown: (_) {
                        if (_lockParentScroll) return;
                        setState(() => _lockParentScroll = true);
                      },
                      onPointerUp: (_) {
                        if (!_lockParentScroll) return;
                        setState(() => _lockParentScroll = false);
                      },
                      onPointerCancel: (_) {
                        if (!_lockParentScroll) return;
                        setState(() => _lockParentScroll = false);
                      },
                      child: SizedBox(
                        width: double.infinity,
                        child: WalletSwiper(
                          onWalletSelected: (wallet) {
                            context.read<WalletController>().selectWallet(
                              wallet.id,
                            );
                          },
                        ),
                      ),
                    ),
                    const SizedBox(height: 30),
                    Text(
                      'Rp ${totalBalance.toStringAsFixed(0)}',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w600,
                        color: Colors.white70,
                      ),
                    ),
                    Text(
                      'Available Balance',
                      style: TextStyle(fontSize: 14, color: Colors.white54),
                    ),
                    const SizedBox(height: 24),
                    const AddCard(),
                    const SizedBox(height: 100),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

}

class AddCard extends StatefulWidget {
  const AddCard({super.key});

  @override
  State<AddCard> createState() => _AddCardState();
}

class _AddCardState extends State<AddCard> {
  final TextEditingController _cardNumberController = TextEditingController();
  final TextEditingController _holderNameController = TextEditingController();
  final TextEditingController _expiryController = TextEditingController();
  final TextEditingController _initBalanceController = TextEditingController();
  bool _isSaving = false;

  @override
  void dispose() {
    _cardNumberController.dispose();
    _holderNameController.dispose();
    _expiryController.dispose();
    _initBalanceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.grey[800],
        borderRadius: BorderRadius.circular(22),
        border: Border.all(color: Colors.white.withAlpha(51)),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380, minHeight: 300),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0x447C8DFF)),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xAA3D2E73), Color(0xAA3A4F9B)],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 22,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: Column(
              children: [
                const SizedBox(height: 10),
                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: const [
                    Icon(Icons.add, color: Color.fromARGB(255, 227, 181, 60)),
                    SizedBox(width: 8),
                    Text(
                      'Add New Card',
                      style: TextStyle(
                        color: Color.fromARGB(255, 227, 181, 60),
                        fontSize: 12,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                Row(
                  children: [
                    const SizedBox(width: 32),
                    Text(
                      'Add your credit / debit card',
                      style: TextStyle(color: Colors.white, fontSize: 12),
                    ),
                  ],
                ),
                const SizedBox(height: 30),
                TextFormField(
                  controller: _cardNumberController,
                  keyboardType: TextInputType.number,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Card Number (optional)',
                    hintStyle: TextStyle(color: Colors.white54, fontSize: 14),
                    filled: true,
                    fillColor: const Color.fromARGB(100, 25, 23, 60),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  validator: (value) {
                    if (value != null && value.isNotEmpty && value.length > 16){
                      return '16 digits only';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _holderNameController,
                  keyboardType: TextInputType.text,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  decoration: InputDecoration(
                    hintText: 'Card Holder Name (optional)',
                    hintStyle: TextStyle(color: Colors.white54, fontSize: 14),
                    filled: true,
                    fillColor: const Color.fromARGB(100, 25, 23, 60),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _expiryController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Expiry Date',
                          hintStyle: TextStyle(
                            color: Colors.white54,
                            fontSize: 14,
                          ),
                          filled: true,
                          fillColor: const Color.fromARGB(100, 25, 23, 60),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 16),
                    Expanded(
                      child: TextFormField(
                        controller: _initBalanceController,
                        keyboardType: TextInputType.number,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                        ),
                        decoration: InputDecoration(
                          hintText: 'Initial Balance',
                          hintStyle: TextStyle(
                            color: Colors.white54,
                            fontSize: 14,
                          ),
                          filled: true,
                          fillColor: const Color.fromARGB(100, 25, 23, 60),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(12),
                            borderSide: BorderSide.none,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 34),
                Center(
                  child: SizedBox(
                    width: 120,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: const LinearGradient(
                          colors: [
                            Color.fromARGB(255, 227, 130, 60),
                            Color.fromARGB(255, 227, 60, 60),
                          ],
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.transparent,
                          shadowColor: Colors.transparent,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(14),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                        onPressed: _isSaving ? null : _submit,
                        child: Text(
                          _isSaving ? 'Saving...' : 'Save',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _submit() async {
    final walletController = context.read<WalletController>();
    final profileController = context.read<ProfileController>();
    final cardNumber = _cardNumberController.text.trim();
    final holderName = _holderNameController.text.trim();
    final expiry = _expiryController.text.trim();
    final balance = double.tryParse(_initBalanceController.text.trim()) ?? 0;

    setState(() => _isSaving = true);
    try {
      final newWallet = WalletAccount(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        balance: balance,
        logo: 'visa',
        cardNumberMasked: cardNumber.isEmpty
            ? walletController.generateNumberCard()
            : cardNumber,
        holderName: holderName.isEmpty
            ? profileController.displayName
            : holderName,
        expiry: expiry.isEmpty ? '--/--' : expiry,
      );

      await walletController.createWallet(newWallet);

      if (!mounted) return;
      final messenger = ScaffoldMessenger.of(context);
      _cardNumberController.clear();
      _holderNameController.clear();
      _expiryController.clear();
      _initBalanceController.clear();
      messenger.showMaterialBanner(
        MaterialBanner(
          content: const Text('Wallet berhasil ditambahkan.'),
          actions: [
            TextButton(
              onPressed: messenger.hideCurrentMaterialBanner,
              child: const Text('Tutup'),
            ),
          ],
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }
}


