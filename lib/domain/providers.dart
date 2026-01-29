import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../data/repository/mock_claims_repository.dart';
import 'repository/claims_repository.dart';

final claimsRepositoryProvider = Provider<ClaimsRepository>((ref) {
  // Return the mock implementation.
  // In a real app, this could switch based on environment or configuration.
  return MockClaimsRepository();
});
