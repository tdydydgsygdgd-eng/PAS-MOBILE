import 'package:flutter/material.dart';
import 'package:flutter_application_2/model/price_breakdown.dart';

/// Displays itemized pricing breakdown (Subtotal, Diskon 10%, PPN 5%, Total).
class PaymentBreakdownCard extends StatelessWidget {
  final PriceBreakdown breakdown;
  final String title;
  final String subtotalLabel;
  final String totalLabel;
  final Color? totalColor;

  const PaymentBreakdownCard({
    super.key,
    required this.breakdown,
    this.title = 'Rincian Pembayaran',
    this.subtotalLabel = 'Subtotal',
    this.totalLabel = 'Total Bayar',
    this.totalColor,
  });

  @override
  Widget build(BuildContext context) {
    final effectiveTotalColor = totalColor ?? Colors.blue.shade700;

    return Card(
      elevation: 1,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
            const Divider(height: 20),
            _SummaryRow(
              label: subtotalLabel,
              value: PriceBreakdown.formatRupiah(breakdown.subtotal),
            ),
            const SizedBox(height: 8),
            _SummaryRow(
              label: 'Diskon (10%)',
              value: '- ${PriceBreakdown.formatRupiah(breakdown.diskon)}',
              valueColor: Colors.green.shade700,
            ),
            const SizedBox(height: 8),
            _SummaryRow(
              label: 'PPN (5%)',
              value: PriceBreakdown.formatRupiah(breakdown.ppn),
            ),
            const Divider(height: 20),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  totalLabel,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                Text(
                  PriceBreakdown.formatRupiah(breakdown.totalBayar),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                    color: effectiveTotalColor,
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  final String label;
  final String value;
  final Color? valueColor;

  const _SummaryRow({
    required this.label,
    required this.value,
    this.valueColor,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Expanded(
          child: Text(
            label,
            style: TextStyle(color: Colors.grey.shade800),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontWeight: FontWeight.w500,
            color: valueColor,
          ),
        ),
      ],
    );
  }
}
