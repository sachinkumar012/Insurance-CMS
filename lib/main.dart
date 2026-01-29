import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'core/app_theme.dart';
import 'presentation/dashboard/dashboard_screen.dart';
import 'presentation/claim_entry/claim_entry_screen.dart';
import 'presentation/profile/profile_screen.dart';
import 'domain/models/claim.dart';

void main() {
  runApp(const ProviderScope(child: InsuranceApp()));
}

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/',
    routes: [
      GoRoute(path: '/', builder: (context, state) => const DashboardScreen()),
      GoRoute(
        path: '/create',
        builder: (context, state) => const ClaimEntryScreen(),
      ),
      GoRoute(
        path: '/edit/:id',
        builder: (context, state) {
          final claim = state.extra as Claim?;
          final id = state.pathParameters['id'];
          return ClaimEntryScreen(claim: claim, claimId: id);
        },
      ),
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
    ],
  );
});

class InsuranceApp extends ConsumerWidget {
  const InsuranceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(routerProvider);

    return MaterialApp.router(
      title: 'Insurance Claim Management',
      theme: AppTheme.lightTheme,
      routerConfig: router,
      debugShowCheckedModeBanner: false,
    );
  }
}
