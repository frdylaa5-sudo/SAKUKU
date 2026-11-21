class CurrencyFormatter {
  static String format(int amount) {
    // Simple Indonesian Rupiah formatting, no localization library used.
    return 'Rp ${amount.toString().replaceAllMapped(RegExp(r'\B(?=(\d{3})+(?!\d))'), (match) => '.')}';
  }
}
