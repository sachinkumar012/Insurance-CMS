import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../domain/models/claim.dart';
import '../../domain/models/claim_status.dart';
import '../../domain/models/financials.dart';

class ClaimFormNotifier extends StateNotifier<Claim> {
  ClaimFormNotifier(super.state);

  void updateBasicInfo({
    String? patientName,
    String? patientId,
    String? insuranceProvider,
    String? policyNumber,
    DateTime? admissionDate,
  }) {
    state = state.copyWith(
      patientName: patientName,
      patientId: patientId,
      insuranceProvider: insuranceProvider,
      policyNumber: policyNumber,
      admissionDate: admissionDate,
    );
  }

  void addBill(Bill bill) {
    if (!_canEditBills()) return;
    state = state.copyWith(bills: [...state.bills, bill]);
  }

  void removeBill(String billId) {
    if (!_canEditBills()) return;
    state = state.copyWith(
      bills: state.bills.where((b) => b.id != billId).toList(),
    );
  }

  void updateBill(Bill updatedBill) {
    if (!_canEditBills()) return;
    state = state.copyWith(
      bills: state.bills
          .map((b) => b.id == updatedBill.id ? updatedBill : b)
          .toList(),
    );
  }

  void addPayment(Payment payment) {
    state = state.copyWith(payments: [...state.payments, payment]);
    _checkSettlementStatus();
  }

  void _checkSettlementStatus() {
    if (state.status == ClaimStatus.approved ||
        state.status == ClaimStatus.partiallySettled) {
      if (state.pendingAmount <= 0) {
        state = state.copyWith(status: ClaimStatus.settled);
      } else if (state.totalSettled > 0) {
        state = state.copyWith(status: ClaimStatus.partiallySettled);
      }
    }
  }

  bool get isValidToSubmit =>
      state.bills.isNotEmpty && state.patientName.isNotEmpty;

  void submitClaim() {
    if (state.status == ClaimStatus.draft && isValidToSubmit) {
      state = state.copyWith(status: ClaimStatus.submitted);
    }
  }

  void approveClaim() {
    if (state.status == ClaimStatus.submitted) {
      state = state.copyWith(status: ClaimStatus.approved);
    }
  }

  void rejectClaim() {
    if (state.status == ClaimStatus.submitted) {
      state = state.copyWith(status: ClaimStatus.rejected);
    }
  }

  bool _canEditBills() {
    return state.status == ClaimStatus.draft;
  }
}

final claimFormProvider = StateNotifierProvider.autoDispose
    .family<ClaimFormNotifier, Claim, Claim?>((ref, initialClaim) {
      if (initialClaim != null) {
        return ClaimFormNotifier(initialClaim);
      } else {
        return ClaimFormNotifier(
          Claim.create(
            patientName: '',
            patientId: '',
            insuranceProvider: '',
            policyNumber: '',
            admissionDate: DateTime.now(),
          ),
        );
      }
    });
