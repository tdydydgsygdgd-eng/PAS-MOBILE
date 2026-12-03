/// Shared pricing calculation and currency formatting for single transactions
/// and multi-item cart checkouts.
class PriceBreakdown {
  static const double defaultDiscountRate = 0.10;
  static const double defaultPpnRate = 0.05;

  final double subtotal;
  final double diskon;
  final double ppn;
  final double totalBayar;

  const PriceBreakdown({
    required this.subtotal,
    required this.diskon,
    required this.ppn,
    required this.totalBayar,
  });

  static const PriceBreakdown zero = PriceBreakdown(
    subtotal: 0,
    diskon: 0,
    ppn: 0,
    totalBayar: 0,
  );

  /// Calculates discount (10%), PPN (5%), and final payable amount from [subtotal].
  factory PriceBreakdown.fromSubtotal(
    double subtotal, {
    double discountRate = defaultDiscountRate,
    double ppnRate = defaultPpnRate,
  }) {
    final normalizedSubtotal = subtotal < 0 ? 0.0 : subtotal;
    final diskon = normalizedSubtotal * discountRate;
    final ppn = normalizedSubtotal * ppnRate;
    final totalBayar = normalizedSubtotal - diskon + ppn;

    return PriceBreakdown(
      subtotal: normalizedSubtotal,
      diskon: diskon,
      ppn: ppn,
      totalBayar: totalBayar,
    );
  }

  /// Formats [nominal] into Indonesian Rupiah format, e.g. `Rp 25.000`.
  static String formatRupiah(double nominal) {
    final intVal = nominal.round();
    final isNegative = intVal < 0;
    final absStr = intVal.abs().toString();
    final formatted = absStr.replaceAllMapped(
      RegExp(r'(\d{1,3})(?=(\d{3})+(?!\d))'),
      (Match m) => '${m[1]}.',
    );
    return isNegative ? '-Rp $formatted' : 'Rp $formatted';
  }
}
