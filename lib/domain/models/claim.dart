import 'package:uuid/uuid.dart';
import 'claim_status.dart';
import 'financials.dart';

class Claim {
  final String id;
  final String patientName;
  final String patientId;
  final String insuranceProvider;
  final String policyNumber;
  final DateTime admissionDate;
  final ClaimStatus status;
  final List<Bill> bills;
  final List<Payment> payments;

  Claim({
    required this.id,
    required this.patientName,
    required this.patientId,
    required this.insuranceProvider,
    required this.policyNumber,
    required this.admissionDate,
    required this.status,
    this.bills = const [],
    this.payments = const [],
  });

  factory Claim.create({
    required String patientName,
    required String patientId,
    required String insuranceProvider,
    required String policyNumber,
    required DateTime admissionDate,
  }) {
    return Claim(
      id: const Uuid().v4(),
      patientName: patientName,
      patientId: patientId,
      insuranceProvider: insuranceProvider,
      policyNumber: policyNumber,
      admissionDate: admissionDate,
      status: ClaimStatus.draft,
    );
  }

  // Calculated Fields
  double get totalBillAmount => bills.fold(0, (sum, bill) => sum + bill.amount);

  double get totalAdvances => payments
      .where((p) => p.type == PaymentType.advance)
      .fold(0, (sum, p) => sum + p.amount);

  double get totalSettled => payments
      .where((p) => p.type == PaymentType.settlement)
      .fold(0, (sum, p) => sum + p.amount);

  double get pendingAmount {
    // Logic: Pending = Total Bills - (Advances + Settlements)
    // Ensure it doesn't go below zero if strict rule, but mathematically it's simple subtraction.
    double pending = totalBillAmount - (totalAdvances + totalSettled);
    return pending < 0 ? 0 : pending;
  }

  // Immutable CopyWith
  Claim copyWith({
    String? patientName,
    String? patientId,
    String? insuranceProvider,
    String? policyNumber,
    DateTime? admissionDate,
    ClaimStatus? status,
    List<Bill>? bills,
    List<Payment>? payments,
  }) {
    return Claim(
      id: id,
      patientName: patientName ?? this.patientName,
      patientId: patientId ?? this.patientId,
      insuranceProvider: insuranceProvider ?? this.insuranceProvider,
      policyNumber: policyNumber ?? this.policyNumber,
      admissionDate: admissionDate ?? this.admissionDate,
      status: status ?? this.status,
      bills: bills ?? this.bills,
      payments: payments ?? this.payments,
    );
  }
}
