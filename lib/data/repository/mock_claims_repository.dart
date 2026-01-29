import 'package:uuid/uuid.dart';
import '../../domain/models/claim.dart';
import '../../domain/models/claim_status.dart';
import '../../domain/models/financials.dart';
import '../../domain/repository/claims_repository.dart';

class MockClaimsRepository implements ClaimsRepository {
  final List<Claim> _claims = [];

  MockClaimsRepository() {
    _populateMockData();
  }

  void _populateMockData() {
    // Add some dummy claims
    _claims.add(
      Claim(
        id: const Uuid().v4(),
        patientName: 'John Doe',
        patientId: 'P-1001',
        insuranceProvider: 'HDFC Ergo',
        policyNumber: 'POL-123456789',
        admissionDate: DateTime.now().subtract(const Duration(days: 5)),
        status: ClaimStatus.submitted,
        bills: [
          Bill.create(
            description: 'Consultation Fee',
            date: DateTime.now().subtract(const Duration(days: 5)),
            amount: 500,
          ),
          Bill.create(
            description: 'Pharmacy',
            date: DateTime.now().subtract(const Duration(days: 4)),
            amount: 1200,
          ),
        ],
        payments: [
          Payment.create(
            type: PaymentType.advance,
            date: DateTime.now().subtract(const Duration(days: 5)),
            amount: 200,
          ),
        ],
      ),
    );

    _claims.add(
      Claim(
        id: const Uuid().v4(),
        patientName: 'Jane Smith',
        patientId: 'P-1002',
        insuranceProvider: 'Star Health',
        policyNumber: 'POL-987654321',
        admissionDate: DateTime.now().subtract(const Duration(days: 2)),
        status: ClaimStatus.draft,
        bills: [],
        payments: [],
      ),
    );
    _claims.add(
      Claim(
        id: const Uuid().v4(),
        patientName: 'Robert Brown',
        patientId: 'P-1005',
        insuranceProvider: 'Acko General',
        policyNumber: 'ACK-555000123',
        admissionDate: DateTime.now().subtract(const Duration(days: 10)),
        status: ClaimStatus.approved,
        bills: [
          Bill.create(
            description: 'Surgery',
            date: DateTime.now().subtract(const Duration(days: 9)),
            amount: 15000,
          ),
          Bill.create(
            description: 'Room Charges',
            date: DateTime.now().subtract(const Duration(days: 8)),
            amount: 5000,
          ),
        ],
        payments: [], // Approved but not yet settled
      ),
    );
  }

  @override
  Future<List<Claim>> getClaims() async {
    await Future.delayed(const Duration(milliseconds: 300)); // Simulate delay
    return List.unmodifiable(_claims);
  }

  @override
  Future<Claim?> getClaimById(String id) async {
    await Future.delayed(const Duration(milliseconds: 100));
    try {
      return _claims.firstWhere((claim) => claim.id == id);
    } catch (e) {
      return null;
    }
  }

  @override
  Future<void> saveClaim(Claim claim) async {
    await Future.delayed(const Duration(milliseconds: 300));
    final index = _claims.indexWhere((c) => c.id == claim.id);
    if (index >= 0) {
      _claims[index] = claim;
    } else {
      _claims.add(claim);
    }
  }

  @override
  Future<void> deleteClaim(String id) async {
    await Future.delayed(const Duration(milliseconds: 300));
    _claims.removeWhere((c) => c.id == id);
  }
}
