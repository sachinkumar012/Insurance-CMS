import '../models/claim.dart';

abstract class ClaimsRepository {
  Future<List<Claim>> getClaims();
  Future<Claim?> getClaimById(String id);
  Future<void> saveClaim(Claim claim);
  Future<void> deleteClaim(String id);
}
