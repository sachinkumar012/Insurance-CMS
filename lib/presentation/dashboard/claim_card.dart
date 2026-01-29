import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../domain/models/claim.dart';
import '../../domain/models/claim_status.dart';

class ClaimCard extends StatelessWidget {
  final Claim claim;
  final VoidCallback onTap;

  const ClaimCard({super.key, required this.claim, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);

    return Card(
      margin: const EdgeInsets.only(bottom: 16),
      elevation: 0,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: Colors.grey.shade200, width: 0.5),
      ),
      color: Colors.white,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 12.0,
            vertical: 12.0,
          ), // Reduced from 16
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header: Name + Status
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          claim.patientName,
                          style: const TextStyle(
                            fontSize: 14, // Reduced from 16
                            fontWeight: FontWeight.bold,
                            color: Colors.black87,
                          ),
                        ),
                        const SizedBox(height: 2), // Reduced from 4
                        Text(
                          'ID: ${claim.id.substring(0, 8)}...',
                          style: TextStyle(
                            fontSize: 11, // Reduced from 12
                            color: Colors.grey.shade500,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                  _StatusChip(status: claim.status),
                ],
              ),
              const SizedBox(height: 8), // Reduced from 12
              Divider(height: 1, color: Colors.grey.shade100),
              const SizedBox(height: 12), // Reduced from 16
              // Financials Row
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  _FinancialItem(
                    label: "Total Bill",
                    amount: currencyFormat.format(claim.totalBillAmount),
                    color: Colors.black87,
                  ),
                  _FinancialItem(
                    label: "Settled",
                    amount: currencyFormat.format(claim.totalSettled),
                    color: Colors.green,
                  ),
                  _FinancialItem(
                    label: "Pending",
                    amount: currencyFormat.format(claim.pendingAmount),
                    color: Colors.orange,
                  ),
                ],
              ),

              const SizedBox(height: 12), // Reduced from 16
              // Multi-segment Progress Bar
              if (claim.totalBillAmount > 0)
                _MultiColorProgressBar(
                  total: claim.totalBillAmount,
                  settled: claim.totalSettled,
                  pending: claim.pendingAmount,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  final ClaimStatus status;

  const _StatusChip({required this.status});

  @override
  Widget build(BuildContext context) {
    // ignore: deprecated_member_use
    final color = status.color;
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 4,
      ), // Reduced from 12, 6
      decoration: BoxDecoration(
        // ignore: deprecated_member_use
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        // No border for the reference look
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 5, // Reduced from 6
            height: 5,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6), // Reduced from 8
          Text(
            status.label,
            style: TextStyle(
              color: color,
              fontSize: 11, // Reduced from 12
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _FinancialItem extends StatelessWidget {
  final String label;
  final String amount;
  final Color color;

  const _FinancialItem({
    required this.label,
    required this.amount,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          label,
          style: TextStyle(
            fontSize: 11, // Reduced from 12
            fontWeight: FontWeight.w500,
            color: Colors.grey.shade500,
          ),
        ),
        const SizedBox(height: 2), // Reduced from 4
        Text(
          amount,
          style: TextStyle(
            fontSize: 16, // Reduced from 18
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }
}

class _MultiColorProgressBar extends StatelessWidget {
  final double total;
  final double settled;
  final double pending;

  const _MultiColorProgressBar({
    required this.total,
    required this.settled,
    required this.pending,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final double fullWidth = constraints.maxWidth;
        // Calculate proportional widths
        final double settledRatio = total > 0
            ? (settled / total).clamp(0.0, 1.0)
            : 0.0;
        final double pendingRatio = total > 0
            ? (pending / total).clamp(0.0, 1.0)
            : 0.0;

        // Ensure total filled doesn't exceed 1.0
        final double totalFilledRatio = (settledRatio + pendingRatio).clamp(
          0.0,
          1.0,
        );

        return SizedBox(
          height: 12, // User requested "width" (thickness) match
          child: Stack(
            alignment: Alignment.centerLeft,
            children: [
              // 1. Background Track
              Container(
                width: fullWidth,
                height: 8,
                decoration: BoxDecoration(
                  color: Colors.grey.shade200,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),

              // 2. Gradient Filled Segment
              if (totalFilledRatio > 0)
                Container(
                  width: fullWidth * totalFilledRatio,
                  height: 8,
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        Color(0xFF5FBA63), // Reference Green
                        Color(0xFFFFA043), // Reference Orange
                      ],
                      begin: Alignment.centerLeft,
                      end: Alignment.centerRight,
                    ),
                    borderRadius: BorderRadius.horizontal(
                      left: Radius.circular(4),
                    ),
                  ),
                ),

              // 3. Knob Indicator
              if (totalFilledRatio > 0)
                Positioned(
                  left: (fullWidth * totalFilledRatio) - 6,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      color: const Color(
                        0xFFFFA043,
                      ), // Match END color of gradient
                      shape: BoxShape.circle,
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          // ignore: deprecated_member_use
                          color: Colors.black.withOpacity(0.1),
                          blurRadius: 2,
                          offset: const Offset(0, 1),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}
