import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../domain/models/claim.dart';
import '../../domain/providers.dart';

// Provides the list of claims
final claimsListProvider =
    AsyncNotifierProvider<ClaimsListNotifier, List<Claim>>(() {
      return ClaimsListNotifier();
    });

class ClaimsListNotifier extends AsyncNotifier<List<Claim>> {
  @override
  Future<List<Claim>> build() async {
    return _fetchClaims();
  }

  Future<List<Claim>> _fetchClaims() {
    final repository = ref.read(claimsRepositoryProvider);
    return repository.getClaims();
  }

  Future<void> refresh() async {
    state = const AsyncValue.loading();
    state = await AsyncValue.guard(() => _fetchClaims());
  }

  Future<void> addClaim(Claim claim) async {
    final repository = ref.read(claimsRepositoryProvider);
    await repository.saveClaim(claim);
    // Optimistic update or refresh
    ref.invalidateSelf();
  }

  Future<void> updateClaim(Claim claim) async {
    final repository = ref.read(claimsRepositoryProvider);
    await repository.saveClaim(claim);
    ref.invalidateSelf();
  }

  Future<void> deleteClaim(String id) async {
    final repository = ref.read(claimsRepositoryProvider);
    await repository.deleteClaim(id);
    ref.invalidateSelf();
  }
}
