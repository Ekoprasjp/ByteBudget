import 'package:bytebudget/core/constants/wallet_type.dart';
import 'package:bytebudget/data/models/wallet_account.dart';
import 'package:bytebudget/presentation/controllers/wallet_controller.dart';
import 'package:bytebudget/presentation/widgets/card_wallet.dart';
import 'package:flutter_card_swiper/flutter_card_swiper.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'package:provider/provider.dart';


class WalletSwiper extends StatefulWidget {
  final ValueChanged<WalletAccount> onWalletSelected;

  const WalletSwiper({super.key, required this.onWalletSelected});

  @override
  State<WalletSwiper> createState() => _WalletSwiperState();
}

class _WalletSwiperState extends State<WalletSwiper> {
  final List<CardWallet> _fallbackCards = [
    CardWallet(
      name: 'My Card',
      type: WalletType.card,
      logo: const Icon(FontAwesomeIcons.ccVisa, color: Colors.white),
      cardNumberMasked: '8736 3434 2873 1234',
      holderName: 'User Name',
      expiry: '12/24',
      styleSeed: 'wallet_visa_1',
    ),
  ];
  @override
  Widget build(BuildContext context) {
    final walletController = context.watch<WalletController>();
    final wallets = walletController.wallets;
    final cards = wallets.isEmpty
        ? _fallbackCards
        : wallets.map(_toCardWallet).toList();
    final swiperKey = ValueKey(
      wallets.isEmpty ? 'fallback' : wallets.map((w) => w.id).join('|'),
    );

    return SizedBox(
      height: 220,
      child: CardSwiper(
        key: swiperKey,
        threshold: 20,
        allowedSwipeDirection: const AllowedSwipeDirection.only(
          left: true,
          right: true,
        ),
        cardsCount: cards.length,
        numberOfCardsDisplayed: cards.length < 2 ? 1 : 2,
        backCardOffset: const Offset(0, 20),
        padding: const EdgeInsets.symmetric(horizontal: 4),
        cardBuilder: (context, index, percentThresholdX, percentThresholdY) {
          if (cards.isEmpty) {
            return const SizedBox.shrink();
          }
          final safeIndex = index >= cards.length ? cards.length - 1 : index;
          final card = cards[safeIndex];
          if (wallets.isEmpty) return card;
          return Stack(
            children: [
              card,
              Positioned(
                top: 8,
                right: 8,
                child: _editAndDeletePopUp(wallets[safeIndex]),
              ),
            ],
          );
        },
        onSwipe: (previousIndex, currentIndex, direction) {
          if (currentIndex == null || wallets.isEmpty) return true;
          if (currentIndex < 0 || currentIndex >= wallets.length) return true;
          final selected = wallets[currentIndex];
          widget.onWalletSelected(selected);
          return true;
        },
      ),
    );
  }

  CardWallet _toCardWallet(WalletAccount wallet) {
    return CardWallet(
      name: _walletDisplayName(wallet),
      type: WalletType.card,
      logo: _walletIcon(wallet),
      cardNumberMasked: wallet.cardNumberMasked ?? '**** **** **** ****',
      holderName: wallet.holderName ?? _walletDisplayName(wallet),
      expiry: wallet.expiry ?? '--/--',
      styleSeed: wallet.id,
    );
  }

  Icon _walletIcon(WalletAccount wallet) {
    if (wallet.logo != null) {
      switch (wallet.logo!.toLowerCase()) {
        case 'visa':
          return const Icon(FontAwesomeIcons.ccVisa, color: Colors.white);
        case 'mastercard':
          return const Icon(FontAwesomeIcons.ccMastercard, color: Colors.white);
        case 'cash':
          return const Icon(FontAwesomeIcons.moneyBillWave, color: Colors.white);
      }
    }
    return const Icon(FontAwesomeIcons.wallet, color: Colors.white);
  }

  String _walletDisplayName(WalletAccount wallet) {
    final holder = wallet.holderName?.trim() ?? '';
    if (holder.isNotEmpty) return holder;
    final masked = wallet.cardNumberMasked?.trim() ?? '';
    if (masked.isNotEmpty) return masked;
    return 'Wallet ${wallet.id}';
  }
    

  Widget _editAndDeletePopUp(WalletAccount wallet) {
    return PopupMenuButton<_WalletMenuAction>(
      tooltip: 'Wallet actions',
      color: const Color(0xFF22263F),
      elevation: 8,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      icon: const Icon(Icons.more_horiz, color: Colors.white70, size: 20),
      onSelected: (action) async {
        switch (action) {
          case _WalletMenuAction.edit:
            await _showEditWalletDialog(wallet);
            break;
          case _WalletMenuAction.delete:
            await _confirmDeleteWallet(wallet);
            break;
        }
      },
      itemBuilder: (_) => const [
        PopupMenuItem<_WalletMenuAction>(
          value: _WalletMenuAction.edit,
          child: _WalletMenuItemRow(
            icon: Icons.edit_outlined,
            label: 'Edit Wallet',
          ),
        ),
        PopupMenuItem<_WalletMenuAction>(
          value: _WalletMenuAction.delete,
          child: _WalletMenuItemRow(
            icon: Icons.delete_outline,
            label: 'Delete Wallet',
          ),
        ),
      ],
    );
  }

  Future<void> _showEditWalletDialog(WalletAccount wallet) async {
    final holderController = TextEditingController(text: wallet.holderName ?? '');
    final cardController = TextEditingController(
      text: wallet.cardNumberMasked ?? '',
    );
    final expiryController = TextEditingController(text: wallet.expiry ?? '');
    final balanceController = TextEditingController(
      text: wallet.balance.toStringAsFixed(0),
    );

    final save = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF22263F),
          title: const Text('Edit Wallet', style: TextStyle(color: Colors.white)),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                _editField(
                  controller: holderController,
                  hint: 'Holder name',
                ),
                const SizedBox(height: 10),
                _editField(
                  controller: cardController,
                  hint: 'Card number (masked)',
                ),
                const SizedBox(height: 10),
                _editField(
                  controller: expiryController,
                  hint: 'Expiry',
                ),
                const SizedBox(height: 10),
                _editField(
                  controller: balanceController,
                  hint: 'Balance',
                  keyboardType: TextInputType.number,
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Save', style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );

    if (save != true || !mounted) return;

    final newBalance = double.tryParse(balanceController.text.trim());
    if (newBalance == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Balance harus berupa angka.')),
      );
      return;
    }

    await context.read<WalletController>().editWallet(
      wallet.copyWith(
        holderName: holderController.text.trim(),
        cardNumberMasked: cardController.text.trim(),
        expiry: expiryController.text.trim(),
        balance: newBalance,
      ),
    );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Wallet berhasil diupdate.')),
    );
  }

  Future<void> _confirmDeleteWallet(WalletAccount wallet) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          backgroundColor: const Color(0xFF22263F),
          title: const Text('Delete Wallet', style: TextStyle(color: Colors.white)),
          content: const Text(
            'Yakin ingin menghapus wallet ini?',
            style: TextStyle(color: Colors.white70),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('Batal', style: TextStyle(color: Colors.white70)),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Hapus', style: TextStyle(color: Colors.redAccent)),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) return;

    final walletController = context.read<WalletController>();
    await walletController.removeWallet(wallet.id);
    final selected = walletController.selectedWallet;
    if (selected != null) {
      widget.onWalletSelected(selected);
    }

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Wallet berhasil dihapus.')),
    );
  }

  Widget _editField({
    required TextEditingController controller,
    required String hint,
    TextInputType? keyboardType,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      style: const TextStyle(color: Colors.white),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(color: Colors.white38),
        filled: true,
        fillColor: const Color(0xFF2B3150),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }
}

enum _WalletMenuAction { edit, delete }

class _WalletMenuItemRow extends StatelessWidget {
  final IconData icon;
  final String label;

  const _WalletMenuItemRow({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, color: Colors.white70, size: 20),
        const SizedBox(width: 12),
        Text(label, style: const TextStyle(color: Colors.white, fontSize: 16)),
      ],
    );
  }
}
