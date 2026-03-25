import 'package:bytebudget/core/utils/currency_formatter.dart';
import 'package:bytebudget/presentation/widgets/category_pop.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../core/constants/transaction_type.dart';
import '../../data/models/transaction_model.dart';
import '../../data/models/wallet_account.dart';
import '../controllers/expense_controller.dart';
import '../controllers/wallet_controller.dart';
import '../widgets/app_page_header.dart';
import '../widgets/background.dart';
import 'package:bytebudget/data/repositories/ledger_repository.dart';

class AddExpenses extends StatefulWidget {
  const AddExpenses({super.key});

  @override
  State<AddExpenses> createState() => _AddExpensesState();
}

class _AddExpensesState extends State<AddExpenses> {
  final _formKey = GlobalKey<FormState>();
  final _dateController = TextEditingController();
  final _paymentMethodController = TextEditingController();
  final _fromWalletController = TextEditingController();
  final _toWalletController = TextEditingController();
  final _titleController = TextEditingController();
  final _amountController = TextEditingController();
  final _categoryController = TextEditingController();
  final _logoController = TextEditingController();
  final _noteController = TextEditingController();

  TransactionModel? _editingExpense;
  bool get _isEditMode => _editingExpense != null;
  bool _didInitEditState = false;
  TransactionType _selectedType = TransactionType.expense;
  DateTime _selectedDate = DateTime.now();
  bool _isSaving = false;

  String? _fromWalletId;
  String? _toWalletId;

  LedgerRepository _resolveLedgerRepository() {
    try {
      return context.read<LedgerRepository>();
    } on ProviderNotFoundException {
      return LedgerRepository();
    }
  }

  Future<void> _refreshExpenseListIfAvailable() async {
    try {
      await context.read<ExpenseController>().loadExpenses();
    } on ProviderNotFoundException {
      // Optional dependency on some navigation flows.
    }
  }

  @override
  void initState() {
    super.initState();
    _dateController.text = _formatDateTimeLabel(_selectedDate);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_didInitEditState) return;
    _didInitEditState = true;

    _editingExpense =
        ModalRoute.of(context)?.settings.arguments as TransactionModel?;
    final editing = _editingExpense;
    if (editing == null) return;

    _titleController.text = editing.title;
    _amountController.text = editing.amount.toStringAsFixed(0);
    _categoryController.text = editing.category ?? '';
    _logoController.text = editing.logo ?? '';
    _noteController.text = editing.note ?? '';
    _selectedDate = editing.date;
    _selectedType = editing.type;
    _fromWalletId = editing.walletId;
    _toWalletId = editing.toWalletId;
    _dateController.text = _formatDateTimeLabel(_selectedDate);

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      final walletController = context.read<WalletController>();
      if (walletController.wallets.isEmpty) {
        await walletController.loadWallets();
        if (!mounted) return;
      }
      walletController.selectWallet(editing.walletId);
      _paymentMethodController.text =
          _walletLabel(walletController.selectedWallet) ??
          'Choose payment method';
      _fromWalletController.text =
          _walletNameById(walletController.wallets, _fromWalletId) ??
          'Choose source wallet';
      _toWalletController.text =
          _walletNameById(walletController.wallets, _toWalletId) ??
          'Choose destination wallet';
    });
  }

  @override
  void dispose() {
    _dateController.dispose();
    _paymentMethodController.dispose();
    _fromWalletController.dispose();
    _toWalletController.dispose();
    _titleController.dispose();
    _amountController.dispose();
    _categoryController.dispose();
    _logoController.dispose();
    _noteController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final walletController = context.watch<WalletController>();
    final selectedWalletName =
        _walletLabel(walletController.selectedWallet) ?? 'Choose payment method';
    final fromWalletName =
        _walletNameById(walletController.wallets, _fromWalletId) ??
        'Choose source wallet';
    final toWalletName =
        _walletNameById(walletController.wallets, _toWalletId) ??
        'Choose destination wallet';
    _paymentMethodController.text = selectedWalletName;
    _fromWalletController.text = fromWalletName;
    _toWalletController.text = toWalletName;

    return Scaffold(
      backgroundColor: const Color(0xFF0E0A22),
      body: Stack(
        children: [
          const HomeBackground(showSubtractImage: false),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 10, 16, 0),
              child: Column(
                children: [
                  AppPageHeader(
                    title: _isEditMode ? 'Edit Transaction' : 'Add Transaction',
                    showAvatar: false,
                  ),
                  const SizedBox(height: 14),
                  Expanded(
                    child: SingleChildScrollView(
                      child: Form(
                        key: _formKey,
                        child: Column(
                          children: [
                            Container(
                              width: double.infinity,
                              height: 50,
                              decoration: BoxDecoration(
                                border: Border.all(
                                  color: Colors.white.withAlpha(51),
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: _TxTypeState(
                                selectedType: _selectedType,
                                onChanged: (value) {
                                  setState(() {
                                    _selectedType = value;
                                  });
                                },
                              ),
                            ),
                            const SizedBox(height: 14),
                            _selectedType == TransactionType.transfer
                                ? _buildTransferFields(
                                    fromWalletName: fromWalletName,
                                    toWalletName: toWalletName,
                                  )
                                : _buildExpenseIncomeFields(
                                    selectedWalletName: selectedWalletName,
                                  ),
                            const SizedBox(height: 24),
                            ElevatedButton(
                              onPressed: _isSaving ? null : _submitByType,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: const Color(0xFF4B2A77),
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 40,
                                  vertical: 14,
                                ),
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(30),
                                ),
                              ),
                              child: Text(
                                _isSaving
                                    ? 'Saving...'
                                    : _isEditMode
                                    ? 'Update Transaction'
                                    : 'Save Transaction',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            const SizedBox(height: 100),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildExpenseIncomeFields({required String selectedWalletName}) {
    return Column(
      children: [
        _FormCard(
          title: 'Transaction',
          hintText: _formatDateTimeLabel(_selectedDate),
          onTap: _pickDate,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select a date and time.';
            }
            return null;
          },
          valueController: _dateController,
        ),
        const SizedBox(height: 14),
        _FormCard(
          title: 'Title',
          hintText: 'Enter title',
          valueController: _titleController,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter a title.';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        _FormCard(
          title: 'Category',
          hintText: _categoryController.text.isEmpty
              ? 'Choose category'
              : _categoryController.text,
          valueController: _categoryController,
          onTap: _pickCategory,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select a category.';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        _FormCard(
          title: 'Amount',
          hintText: 'Enter amount',
          valueController: _amountController,
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter an amount.';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        _FormCard(
          title: 'Payment method',
          hintText: selectedWalletName,
          valueController: _paymentMethodController,
          onTap: _pickWallet,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select a payment method.';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        _NoteCard(controller: _noteController),
      ],
    );
  }

  Widget _buildTransferFields({
    required String fromWalletName,
    required String toWalletName,
  }) {
    return Column(
      children: [
        _FormCard(
          title: 'Transaction',
          hintText: _formatDateTimeLabel(_selectedDate),
          onTap: _pickDate,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please select a date and time.';
            }
            return null;
          },
          valueController: _dateController,
        ),
        const SizedBox(height: 14),
        _FormCard(
          title: 'From',
          hintText: fromWalletName,
          valueController: _fromWalletController,
          onTap: () => _pickTransferWallet(isFrom: true),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please choose source wallet.';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        _FormCard(
          title: 'To',
          hintText: toWalletName,
          valueController: _toWalletController,
          onTap: () => _pickTransferWallet(isFrom: false),
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please choose destination wallet.';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        _FormCard(
          title: 'Amount',
          hintText: 'Enter amount',
          valueController: _amountController,
          keyboardType: TextInputType.number,
          validator: (value) {
            if (value == null || value.isEmpty) {
              return 'Please enter an amount.';
            }
            return null;
          },
        ),
        const SizedBox(height: 14),
        _NoteCard(controller: _noteController),
      ],
    );
  }

  Future<void> _pickCategory() async {
    final pickedKey = await showDialog<String>(
      context: context,
      builder: (_) => CategoryPop(
        initialSelectedKey: _logoController.text.isEmpty
            ? null
            : _logoController.text,
      ),
    );
    if (pickedKey == null || !mounted) return;
    setState(() {
      _logoController.text = pickedKey;
      _categoryController.text = _categoryLabelFromKey(pickedKey);
    });
  }

  Future<void> _submitByType() async {
    if (_selectedType == TransactionType.transfer) {
      await _submitTransfer();
      return;
    }
    await _submitExpenseOrIncome();
  }

  Future<void> _submitExpenseOrIncome() async {
    if (!_formKey.currentState!.validate()) return;
    final ledgerRepository = _resolveLedgerRepository();
    final walletController = context.read<WalletController>();
    final selectedWallet = walletController.selectedWallet;
    if (selectedWallet == null) {
      _showSnack('Please choose payment method first.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      final amount = double.tryParse(_amountController.text.trim());
      if (amount == null || amount <= 0) {
        _showSnack('Amount must be a valid number > 0.');
        return;
      }

      final item = TransactionModel(
        id:
            _editingExpense?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        date: _selectedDate,
        amount: amount,
        logo: _logoController.text.trim().isEmpty
            ? 'wallet'
            : _logoController.text.trim(),
        category: _categoryController.text.trim().isEmpty
            ? 'General'
            : _categoryController.text.trim(),
        type: _selectedType,
        walletId: selectedWallet.id,
        note: _noteController.text.trim(),
      );

      if (_selectedType == TransactionType.income) {
        if (_isEditMode) {
          await ledgerRepository.updateIncome(item.id, item);
        } else {
          await ledgerRepository.addIncome(item);
        }
      } else {
        if (_isEditMode) {
          await ledgerRepository.updateExpense(item.id, item);
        } else {
          await ledgerRepository.addExpense(item);
        }
      }
      await _refreshExpenseListIfAvailable();
      await walletController.loadWallets();

      if (!mounted) return;
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      _showSnack('Failed to save transaction. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _submitTransfer() async {
    if (!_formKey.currentState!.validate()) return;
    final ledgerRepository = _resolveLedgerRepository();
    final walletController = context.read<WalletController>();
    final fromWallet = walletController.wallets.where((w) => w.id == _fromWalletId);
    final toWallet = walletController.wallets.where((w) => w.id == _toWalletId);

    if (fromWallet.isEmpty || toWallet.isEmpty) {
      _showSnack('Please choose source and destination wallet.');
      return;
    }

    final from = fromWallet.first;
    final to = toWallet.first;
    final amount = double.tryParse(_amountController.text.trim());
    if (amount == null || amount <= 0) {
      _showSnack('Amount must be a valid number > 0.');
      return;
    }
    if (from.id == to.id) {
      _showSnack('Source and destination wallet cannot be the same.');
      return;
    }
    if (from.balance < amount) {
      _showSnack('Insufficient source wallet balance.');
      return;
    }

    setState(() => _isSaving = true);
    try {
      final tx = TransactionModel(
        id:
            _editingExpense?.id ??
            DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim().isEmpty
            ? 'Transfer'
            : _titleController.text.trim(),
        date: _selectedDate,
        amount: amount,
        logo: 'transfer',
        category: 'Transfer',
        type: TransactionType.transfer,
        walletId: from.id,
        toWalletId: to.id,
        note: _noteController.text.trim(),
      );

      if (_isEditMode) {
        await ledgerRepository.updateTransfer(tx.id, tx);
      } else {
        await ledgerRepository.addTransfer(tx);
      }
      await _refreshExpenseListIfAvailable();
      await walletController.loadWallets();

      if (!mounted) return;
      Navigator.pop(context);
    } catch (_) {
      if (!mounted) return;
      _showSnack('Failed to save transfer. Please try again.');
    } finally {
      if (mounted) {
        setState(() => _isSaving = false);
      }
    }
  }

  Future<void> _pickWallet() async {
    final walletController = context.read<WalletController>();
    if (walletController.wallets.isEmpty) {
      await walletController.loadWallets();
      if (!mounted) return;
    }
    if (walletController.wallets.isEmpty) {
      _showSnack('No wallet found. Create wallet first.');
      return;
    }

    final picked = await showModalBottomSheet<WalletAccount>(
      context: context,
      backgroundColor: const Color(0xFF16123A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: walletController.wallets.map((wallet) {
              final isSelected =
                  walletController.selectedWallet?.id == wallet.id;
              return ListTile(
                onTap: () => Navigator.pop(context, wallet),
                title: Text(
                  _walletLabel(wallet) ?? wallet.id,
                  style: TextStyle(
                    color: isSelected ? const Color(0xFFB06BFF) : Colors.white,
                    fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
                  ),
                ),
                subtitle: Text(
                  wallet.logo ?? 'wallet',
                  style: const TextStyle(color: Colors.white60),
                ),
                trailing: Text(
                  formatRupiah(wallet.balance),
                  style: const TextStyle(color: Colors.white70),
                ),
              );
            }).toList(),
          ),
        );
      },
    );

    if (picked == null) return;
    walletController.selectWallet(picked.id);
    _paymentMethodController.text = _walletLabel(picked) ?? picked.id;
  }

  Future<void> _pickTransferWallet({required bool isFrom}) async {
    final walletController = context.read<WalletController>();
    if (walletController.wallets.isEmpty) {
      await walletController.loadWallets();
      if (!mounted) return;
    }
    if (walletController.wallets.isEmpty) {
      _showSnack('No wallet found. Create wallet first.');
      return;
    }

    final picked = await showModalBottomSheet<WalletAccount>(
      context: context,
      backgroundColor: const Color(0xFF16123A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) {
        return SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: walletController.wallets.map((wallet) {
              return ListTile(
                onTap: () => Navigator.pop(context, wallet),
                title: Text(
                  _walletLabel(wallet) ?? wallet.id,
                  style: const TextStyle(color: Colors.white),
                ),
                subtitle: Text(
                  wallet.logo ?? 'wallet',
                  style: const TextStyle(color: Colors.white60),
                ),
              );
            }).toList(),
          ),
        );
      },
    );

    if (picked == null) return;
    setState(() {
      if (isFrom) {
        _fromWalletId = picked.id;
        _fromWalletController.text = _walletLabel(picked) ?? picked.id;
      } else {
        _toWalletId = picked.id;
        _toWalletController.text = _walletLabel(picked) ?? picked.id;
      }
    });
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );
    if (picked == null || !mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(_selectedDate),
    );
    if (time == null || !mounted) return;

    setState(() {
      _selectedDate = DateTime(
        picked.year,
        picked.month,
        picked.day,
        time.hour,
        time.minute,
      );
      _dateController.text = _formatDateTimeLabel(_selectedDate);
    });
  }

  String? _walletNameById(List<WalletAccount> wallets, String? walletId) {
    if (walletId == null || walletId.isEmpty) return null;
    for (final wallet in wallets) {
      if (wallet.id == walletId) return _walletLabel(wallet) ?? wallet.id;
    }
    return null;
  }

  String? _walletLabel(WalletAccount? wallet) {
    if (wallet == null) return null;
    final holder = wallet.holderName?.trim() ?? '';
    if (holder.isNotEmpty) return holder;
    final masked = wallet.cardNumberMasked?.trim() ?? '';
    if (masked.isNotEmpty) return masked;
    return wallet.id;
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  String _formatDateTimeLabel(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    final dd = dt.day.toString().padLeft(2, '0');
    final mo = dt.month.toString().padLeft(2, '0');
    return '$hh:$mm | $dd/$mo/${dt.year}';
  }
}

class _FormCard extends StatelessWidget {
  final String title;
  final TextEditingController? valueController;
  final String hintText;
  final TextInputType? keyboardType;
  final VoidCallback? onTap;
  final FormFieldValidator<String>? validator;

  const _FormCard({
    required this.title,
    this.valueController,
    required this.hintText,
    this.keyboardType,
    this.onTap,
    this.validator,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      height: 100,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x334B78FF)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2F3D7E), Color(0xFF4B2A77)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title.toUpperCase(),
            style: const TextStyle(
              color: Color(0xFFD9E3FF),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          GestureDetector(
            onTap: onTap,
            behavior: HitTestBehavior.opaque,
            child: AbsorbPointer(
              absorbing: onTap != null,
              child: TextFormField(
                controller: valueController,
                keyboardType: keyboardType,
                validator: validator,
                readOnly: onTap != null,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
                decoration: InputDecoration(
                  border: InputBorder.none,
                  contentPadding: EdgeInsets.zero,
                  hintText: hintText,
                  hintStyle: const TextStyle(
                    color: Colors.white,
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                  isDense: true,
                  fillColor: Colors.transparent,
                  filled: true,
                ),
              ),
            ),
          ),
          const SizedBox(height: 8),
          const Divider(height: 1, color: Color.fromARGB(255, 170, 42, 255)),
        ],
      ),
    );
  }
}

class _NoteCard extends StatelessWidget {
  final TextEditingController controller;

  const _NoteCard({required this.controller});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 12, 14, 10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: const Color(0x334B78FF)),
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF2F3D7E), Color(0xFF4B2A77)],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'NOTE',
            style: TextStyle(
              color: Color(0xFFD9E3FF),
              fontSize: 11,
              fontWeight: FontWeight.w600,
              letterSpacing: 0.8,
            ),
          ),
          const SizedBox(height: 10),
          TextFormField(
            controller: controller,
            maxLines: 4,
            style: const TextStyle(color: Colors.white),
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color.fromARGB(255, 170, 42, 255),
                ),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color.fromARGB(255, 170, 42, 255),
                ),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: Color.fromARGB(255, 170, 42, 255),
                ),
              ),
              filled: false,
            ),
          ),
        ],
      ),
    );
  }
}

String _categoryLabelFromKey(String key) {
  switch (key) {
    case 'shopping':
      return 'Shopping';
    case 'food':
      return 'Food';
    case 'transport':
      return 'Transport';
    case 'movie':
      return 'Entertainment';
    case 'health':
      return 'Health';
    case 'travel':
      return 'Travel';
    case 'education':
      return 'Education';
    case 'service':
      return 'Services';
    case 'wallet':
    default:
      return 'General';
  }
}

class _TxTypeState extends StatelessWidget {
  final TransactionType selectedType;
  final ValueChanged<TransactionType> onChanged;

  const _TxTypeState({required this.selectedType, required this.onChanged});

  static const List<TransactionType> _types = [
    TransactionType.expense,
    TransactionType.income,
    TransactionType.transfer,
  ];
  static const double _itemWidth = 90;
  static const double _itemGap = 4;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final contentWidth =
            (_types.length * _itemWidth) + ((_types.length - 1) * _itemGap);
        final canFitAll = contentWidth <= constraints.maxWidth;

        final row = Row(
          mainAxisAlignment: canFitAll
              ? MainAxisAlignment.spaceAround
              : MainAxisAlignment.start,
          children: List.generate(_types.length, (index) {
            final isSelected = _types[index] == selectedType;
            return Padding(
              padding: EdgeInsets.only(right: canFitAll ? 0 : _itemGap),
              child: GestureDetector(
                onTap: () => onChanged(_types[index]),
                child: Container(
                  width: _itemWidth,
                  height: 35,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? const Color(0xFFAF52DE)
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(8),
                    boxShadow: isSelected
                        ? const [
                            BoxShadow(
                              color: Color.fromARGB(50, 0, 0, 0),
                              blurRadius: 2,
                              offset: Offset(0, 5),
                            ),
                          ]
                        : const [],
                  ),
                  child: Center(
                    child: Text(
                      _types[index].name.toUpperCase(),
                      style: TextStyle(
                        color: Colors.white.withValues(
                          alpha: isSelected ? 1 : 0.75,
                        ),
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                ),
              ),
            );
          }),
        );

        if (canFitAll) return row;
        return SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          physics: const BouncingScrollPhysics(),
          child: row,
        );
      },
    );
  }
}
