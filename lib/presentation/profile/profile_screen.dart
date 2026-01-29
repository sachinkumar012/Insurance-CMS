import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../dashboard/claims_provider.dart';
import '../../domain/models/claim_status.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final claimsAsyncValue = ref.watch(claimsListProvider);

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7FA),
      appBar: AppBar(
        title: const Text("Profile"),
        centerTitle: true,
        elevation: 0,
        backgroundColor: Colors.transparent,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
        child: Column(
          children: [
            // 1. Basic User Information
            const _ProfileHeader(),
            const SizedBox(height: 24),

            // 2. Quick Stats
            claimsAsyncValue.when(
              data: (claims) {
                final approved = claims
                    .where(
                      (c) =>
                          c.status == ClaimStatus.approved ||
                          c.status == ClaimStatus.settled,
                    )
                    .length;
                final rejected = claims
                    .where((c) => c.status == ClaimStatus.rejected)
                    .length;
                final pending = claims
                    .where(
                      (c) =>
                          c.status == ClaimStatus.submitted ||
                          c.status == ClaimStatus.partiallySettled,
                    )
                    .length;

                return _StatsSection(
                  total: claims.length,
                  approved: approved,
                  rejected: rejected,
                  pending: pending,
                );
              },
              loading: () => const CircularProgressIndicator(),
              error: (err, stack) => const SizedBox.shrink(),
            ),
            const SizedBox(height: 24),

            // 3. Role & Permissions
            const _SectionTitle(title: "Role & Permissions"),
            const _InfoCard(
              children: [
                _PermissionItem(label: "Create Claims", hasPermission: true),
                _PermissionItem(
                  label: "Edit Draft Claims",
                  hasPermission: true,
                ),
                _PermissionItem(
                  label: "Approve / Reject Claims",
                  hasPermission: false,
                ),
                _PermissionItem(label: "Add Settlements", hasPermission: true),
              ],
            ),
            const SizedBox(height: 24),

            // 4. Settings
            const _SectionTitle(title: "Settings"),
            _InfoCard(
              children: [
                _SettingItem(
                  icon: Icons.dark_mode_outlined,
                  label: "Dark Mode",
                  trailing: Switch(value: false, onChanged: (v) {}),
                ),
                _SettingItem(
                  icon: Icons.notifications_outlined,
                  label: "Notifications",
                  trailing: const Icon(Icons.chevron_right),
                ),
                _SettingItem(
                  icon: Icons.language_outlined,
                  label: "App Language",
                  trailing: const Text(
                    "English (US)",
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ),
                const _SettingItem(
                  icon: Icons.info_outline,
                  label: "App Version",
                  trailing: Text(
                    "1.0.4",
                    style: TextStyle(color: Colors.grey, fontSize: 13),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 24),

            // 5. Security
            const _SectionTitle(title: "Security"),
            const _InfoCard(
              children: [
                _SettingItem(
                  icon: Icons.lock_outline,
                  label: "Change Password",
                  trailing: Icon(Icons.chevron_right),
                ),
                _SettingItem(
                  icon: Icons.logout,
                  label: "Logout",
                  color: Colors.red,
                  trailing: SizedBox.shrink(),
                ),
              ],
            ),
            const SizedBox(height: 40),
          ],
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader();

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Stack(
          alignment: Alignment.bottomRight,
          children: [
            Container(
              width: 100,
              height: 100,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: Colors.white, width: 4),
                boxShadow: [
                  BoxShadow(
                    // ignore: deprecated_member_use
                    color: Colors.black.withOpacity(0.1),
                    blurRadius: 10,
                    offset: const Offset(0, 4),
                  ),
                ],
              ),
              child: const CircleAvatar(
                backgroundColor: Color(0xFFE0E0E0),
                child: Icon(Icons.person, size: 60, color: Colors.grey),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(6),
              decoration: const BoxDecoration(
                color: Color(0xFF006C75),
                shape: BoxShape.circle,
              ),
              child: const Icon(Icons.edit, size: 16, color: Colors.white),
            ),
          ],
        ),
        const SizedBox(height: 16),
        const Text(
          "Sachin Kumar",
          style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const Text(
          "Claim Executive • City Care Hospital",
          style: TextStyle(color: Colors.grey, fontWeight: FontWeight.w500),
        ),
        const SizedBox(height: 8),
        const Text(
          "sachin@citycarehospital.com",
          style: TextStyle(color: Colors.grey, fontSize: 13),
        ),
      ],
    );
  }
}

class _StatsSection extends StatelessWidget {
  final int total;
  final int approved;
  final int rejected;
  final int pending;

  const _StatsSection({
    required this.total,
    required this.approved,
    required this.rejected,
    required this.pending,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        _StatCard(label: "Total", value: "$total", color: Colors.blue),
        _StatCard(label: "Approved", value: "$approved", color: Colors.green),
        _StatCard(label: "Rejected", value: "$rejected", color: Colors.red),
        _StatCard(label: "Pending", value: "$pending", color: Colors.orange),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final String value;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 4),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          // ignore: deprecated_member_use
          border: Border.all(color: color.withOpacity(0.1), width: 1),
        ),
        child: Column(
          children: [
            Text(
              value,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              label,
              style: const TextStyle(
                fontSize: 10,
                color: Colors.grey,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String title;
  const _SectionTitle({required this.title});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 4, bottom: 8),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title.toUpperCase(),
          style: const TextStyle(
            fontSize: 11,
            fontWeight: FontWeight.bold,
            color: Colors.grey,
            letterSpacing: 1.2,
          ),
        ),
      ),
    );
  }
}

class _InfoCard extends StatelessWidget {
  final List<Widget> children;
  const _InfoCard({required this.children});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: Colors.grey.shade200, width: 0.5),
      ),
      child: Column(children: children),
    );
  }
}

class _PermissionItem extends StatelessWidget {
  final String label;
  final bool hasPermission;

  const _PermissionItem({required this.label, required this.hasPermission});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w500),
          ),
          Icon(
            hasPermission ? Icons.check_circle : Icons.cancel,
            size: 18,
            color: hasPermission ? Colors.green : Colors.grey.shade300,
          ),
        ],
      ),
    );
  }
}

class _SettingItem extends StatelessWidget {
  final IconData icon;
  final String label;
  final Widget trailing;
  final Color? color;

  const _SettingItem({
    required this.icon,
    required this.label,
    required this.trailing,
    this.color,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      leading: Icon(icon, color: color ?? Colors.black87, size: 20),
      title: Text(
        label,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: color ?? Colors.black87,
        ),
      ),
      trailing: trailing,
      dense: true,
      visualDensity: VisualDensity.compact,
    );
  }
}
