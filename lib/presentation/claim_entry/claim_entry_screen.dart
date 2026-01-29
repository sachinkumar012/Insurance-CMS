import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../domain/models/claim.dart';
import '../../domain/models/claim_status.dart';
import '../../domain/models/financials.dart';
import 'claim_form_provider.dart';
import '../dashboard/claims_provider.dart';

class ClaimEntryScreen extends ConsumerStatefulWidget {
  final Claim? claim;
  final String? claimId;

  const ClaimEntryScreen({super.key, this.claim, this.claimId});

  @override
  ConsumerState<ClaimEntryScreen> createState() => _ClaimEntryScreenState();
}

class _ClaimEntryScreenState extends ConsumerState<ClaimEntryScreen> {
  // Controllers
  final _patientNameCtrl = TextEditingController();
  final _patientIdCtrl = TextEditingController();
  final _insurerCtrl = TextEditingController();
  final _policyCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final initialClaim = widget.claim;
    if (initialClaim != null) {
      _patientNameCtrl.text = initialClaim.patientName;
      _patientIdCtrl.text = initialClaim.patientId;
      _insurerCtrl.text = initialClaim.insuranceProvider;
      _policyCtrl.text = initialClaim.policyNumber;
    }
  }

  @override
  void dispose() {
    _patientNameCtrl.dispose();
    _patientIdCtrl.dispose();
    _insurerCtrl.dispose();
    _policyCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Watch the form state
    final claim = ref.watch(claimFormProvider(widget.claim));
    final notifier = ref.read(claimFormProvider(widget.claim).notifier);
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    final isDraft = claim.status == ClaimStatus.draft;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.claim == null ? 'New Claim' : 'Edit Claim'),
        actions: [
          // Save Draft Action (Only if Draft)
          if (isDraft)
            TextButton.icon(
              onPressed: () {
                _saveClaim(context, notifier, claim, false); // Just save
              },
              icon: const Icon(Icons.save_outlined),
              label: const Text("Save Draft"),
            ),
          const SizedBox(width: 8),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 1. Patient Info Section
            _buildSectionHeader("Patient & Policy Info"),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    TextFormField(
                      controller: _patientNameCtrl,
                      decoration: const InputDecoration(
                        labelText: "Patient Name",
                      ),
                      enabled: isDraft,
                      onChanged: (val) =>
                          notifier.updateBasicInfo(patientName: val),
                    ),
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: _patientIdCtrl,
                      decoration: const InputDecoration(
                        labelText: "Patient ID",
                      ),
                      enabled: isDraft,
                      onChanged: (val) =>
                          notifier.updateBasicInfo(patientId: val),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: TextFormField(
                            controller: _insurerCtrl,
                            decoration: const InputDecoration(
                              labelText: "Insurance Provider",
                            ),
                            enabled: isDraft,
                            onChanged: (val) => notifier.updateBasicInfo(
                              insuranceProvider: val,
                            ),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: TextFormField(
                            controller: _policyCtrl,
                            decoration: const InputDecoration(
                              labelText: "Policy Number",
                            ),
                            enabled: isDraft,
                            onChanged: (val) =>
                                notifier.updateBasicInfo(policyNumber: val),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            // 2. Bills Section
            _buildSectionHeader(
              "Hospital Bills",
              trailing: isDraft
                  ? IconButton(
                      icon: const Icon(Icons.add_circle_outline),
                      onPressed: () => _showBillDialog(context, notifier),
                    )
                  : null,
            ),
            if (claim.bills.isEmpty)
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  "No bills added yet.",
                  style: TextStyle(color: Colors.grey),
                ),
              ),
            ...claim.bills.map(
              (bill) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: Text(bill.description),
                  subtitle: Text(DateFormat('MMM dd').format(bill.date)),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        currencyFormat.format(bill.amount),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      if (isDraft)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            IconButton(
                              icon: const Icon(
                                Icons.edit,
                                color: Colors.blue,
                                size: 20,
                              ),
                              onPressed: () => _showBillDialog(
                                context,
                                notifier,
                                existingBill: bill,
                              ),
                            ),
                            IconButton(
                              icon: const Icon(
                                Icons.delete,
                                color: Colors.red,
                                size: 20,
                              ),
                              onPressed: () => notifier.removeBill(bill.id),
                            ),
                          ],
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 8),
            Align(
              alignment: Alignment.centerRight,
              child: Text(
                "Total Bill: ${currencyFormat.format(claim.totalBillAmount)}",
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                  color: Colors.blueGrey,
                ),
              ),
            ),

            const SizedBox(height: 24),

            // 3. Financials (Advances & Settlements)
            // Allowed if Approved OR Partially Settled, AND Pending > 0 (or just allowed generally)
            // Logic: "Partially Settled claims allow more settlements"
            if (claim.status == ClaimStatus.approved ||
                claim.status == ClaimStatus.partiallySettled) ...[
              _buildSectionHeader(
                "Settlements & Advances",
                trailing: IconButton(
                  icon: const Icon(Icons.add_card),
                  onPressed: () => _showAddPaymentDialog(context, notifier),
                ),
              ),
              if (claim.payments.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(16),
                  child: Text("No payments recorded."),
                ),
              ...claim.payments.map(
                (p) => Card(
                  color: p.type == PaymentType.settlement
                      ? Colors.green.shade50
                      : Colors.orange.shade50,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    leading: Icon(
                      p.type == PaymentType.settlement
                          ? Icons.check_circle
                          : Icons.monetization_on,
                    ),
                    title: Text(
                      p.type == PaymentType.settlement
                          ? "Settlement"
                          : "Advance",
                    ),
                    subtitle: Text(p.notes ?? ""),
                    trailing: Text(
                      currencyFormat.format(p.amount),
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 8),
              Align(
                alignment: Alignment.centerRight,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    Text(
                      "Total Settled: ${currencyFormat.format(claim.totalSettled + claim.totalAdvances)}",
                      style: const TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      "Pending Amount: ${currencyFormat.format(claim.pendingAmount)}",
                      style: TextStyle(
                        color: claim.pendingAmount > 0
                            ? Colors.orange
                            : Colors.grey,
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                  ],
                ),
              ),
            ],

            const SizedBox(height: 40),

            // 4. Workflow Actions
            if (claim.status == ClaimStatus.draft)
              SizedBox(
                width: double.infinity,
                child: FilledButton.icon(
                  onPressed: notifier.isValidToSubmit
                      ? () {
                          notifier.submitClaim();
                          _saveClaim(
                            context,
                            notifier,
                            ref.read(claimFormProvider(widget.claim)),
                            true,
                          );
                        }
                      : null,
                  icon: const Icon(Icons.send),
                  label: const Text("Submit Claim"),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.all(16),
                  ),
                ),
              ),

            if (claim.status == ClaimStatus.submitted)
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () {
                        notifier.rejectClaim();
                        _saveClaim(
                          context,
                          notifier,
                          ref.read(claimFormProvider(widget.claim)),
                          true,
                        );
                      },
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red,
                      ),
                      child: const Text("Reject"),
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: FilledButton(
                      onPressed: () {
                        notifier.approveClaim();
                        _saveClaim(
                          context,
                          notifier,
                          ref.read(claimFormProvider(widget.claim)),
                          true,
                        );
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.green,
                      ),
                      child: const Text("Approve"),
                    ),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildSectionHeader(String title, {Widget? trailing}) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          title,
          style: Theme.of(
            context,
          ).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  void _saveClaim(
    BuildContext context,
    ClaimFormNotifier notifier,
    Claim currentClaim,
    bool exitAfter,
  ) {
    if (currentClaim.patientName.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Patient Name is required")));
      return;
    }

    // Update global list
    if (widget.claim == null) {
      ref.read(claimsListProvider.notifier).addClaim(currentClaim);
    } else {
      ref.read(claimsListProvider.notifier).updateClaim(currentClaim);
    }

    if (exitAfter) {
      context.pop();
    } else {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Draft Saved")));
    }
  }

  void _showBillDialog(
    BuildContext context,
    ClaimFormNotifier notifier, {
    Bill? existingBill,
  }) {
    final descCtrl = TextEditingController(
      text: existingBill?.description ?? '',
    );
    final amountCtrl = TextEditingController(
      text: existingBill?.amount.toString() ?? '',
    );

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(existingBill == null ? "Add Bill" : "Edit Bill"),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: "Description"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: amountCtrl,
              decoration: const InputDecoration(labelText: "Amount"),
              keyboardType: TextInputType.number,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text("Cancel"),
          ),
          FilledButton(
            onPressed: () {
              if (descCtrl.text.isNotEmpty && amountCtrl.text.isNotEmpty) {
                final amount = double.tryParse(amountCtrl.text) ?? 0;
                if (existingBill == null) {
                  notifier.addBill(
                    Bill.create(
                      description: descCtrl.text,
                      date: DateTime.now(),
                      amount: amount,
                    ),
                  );
                } else {
                  notifier.updateBill(
                    existingBill.copyWith(
                      description: descCtrl.text,
                      amount: amount,
                    ),
                  );
                }
                Navigator.pop(ctx);
              }
            },
            child: Text(existingBill == null ? "Add" : "Save"),
          ),
        ],
      ),
    );
  }

  void _showAddPaymentDialog(BuildContext context, ClaimFormNotifier notifier) {
    final amountCtrl = TextEditingController();
    PaymentType type = PaymentType.settlement;
    String notes = '';

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: const Text("Add Payment"),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                DropdownButtonFormField<PaymentType>(
                  initialValue: type,
                  items: const [
                    DropdownMenuItem(
                      value: PaymentType.settlement,
                      child: Text("Settlement"),
                    ),
                    DropdownMenuItem(
                      value: PaymentType.advance,
                      child: Text("Advance"),
                    ),
                  ],
                  onChanged: (val) => setDialogState(() => type = val!),
                  decoration: const InputDecoration(labelText: "Type"),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: amountCtrl,
                  decoration: const InputDecoration(labelText: "Amount"),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  onChanged: (v) => notes = v,
                  decoration: const InputDecoration(
                    labelText: "Notes (Optional)",
                  ),
                ),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: const Text("Cancel"),
              ),
              FilledButton(
                onPressed: () {
                  if (amountCtrl.text.isNotEmpty) {
                    notifier.addPayment(
                      Payment.create(
                        type: type,
                        date: DateTime.now(),
                        amount: double.tryParse(amountCtrl.text) ?? 0,
                        notes: notes,
                      ),
                    );
                    Navigator.pop(ctx);
                  }
                },
                child: const Text("Add"),
              ),
            ],
          );
        },
      ),
    );
  }
}
