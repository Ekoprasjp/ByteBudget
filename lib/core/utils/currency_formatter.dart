String formatRupiah(double value) {
  final isNegative = value < 0;
  final digits = value.abs().round().toString();
  final formatted = digits.replaceAllMapped(
    RegExp(r'\B(?=(\d{3})+(?!\d))'),
    (_) => '.',
  );
  return '${isNegative ? '- ' : ''}Rp $formatted';
}
