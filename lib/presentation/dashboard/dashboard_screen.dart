import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../domain/models/claim_status.dart';
import '../../presentation/dashboard/claims_provider.dart';
import 'claim_card.dart';

class DashboardScreen extends ConsumerStatefulWidget {
  const DashboardScreen({super.key});

  @override
  ConsumerState<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends ConsumerState<DashboardScreen> {
  ClaimStatus? _selectedStatus;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    final claimsAsyncValue = ref.watch(claimsListProvider);

    return Scaffold(
      backgroundColor: const Color(
        0xFFF5F7FA,
      ), // Light grey-blue for contrast against white cards
      appBar: AppBar(
        title: const Text(
          "Insurance Claims",
          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        actions: [
          IconButton(
            icon: const Icon(Icons.notifications_outlined),
            onPressed: () {},
          ),
          const SizedBox(width: 8),
          GestureDetector(
            onTap: () => context.push('/profile'),
            child: const CircleAvatar(
              backgroundColor: Color(0xFFE0E0E0),
              child: Icon(Icons.person, color: Colors.grey),
            ),
          ),
          const SizedBox(width: 16),
        ],
      ),
      body: Column(
        children: [
          // Summary Stats
          claimsAsyncValue.maybeWhen(
            data: (claims) {
              final totalClaims = claims.length;
              final totalValue = claims.fold(
                0.0,
                (sum, c) => sum + c.totalBillAmount,
              );
              final totalPending = claims.fold(
                0.0,
                (sum, c) => sum + c.pendingAmount,
              );

              return SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.fromLTRB(
                  16,
                  8,
                  16,
                  0,
                ), // Reduced top padding 12->8
                child: Row(
                  children: [
                    _SummaryStatsCard(
                      title: "Total Claims",
                      value: "$totalClaims",
                      icon: Icons.description,
                      color: Colors.blue,
                      progress: 0.3, // Visual dummy or calculated
                      showProgress: true,
                    ),
                    const SizedBox(width: 12),
                    _SummaryStatsCard(
                      title: "Total Value",
                      value: "₹${totalValue.toStringAsFixed(0)}",
                      icon: Icons.attach_money,
                      color: Colors.green,
                      progress: totalValue > 0
                          ? (totalValue - totalPending) / totalValue
                          : 0.0,
                      showProgress: true,
                    ),
                    const SizedBox(width: 12),
                    _SummaryStatsCard(
                      title: "Pending",
                      value: "₹${totalPending.toStringAsFixed(0)}",
                      icon: Icons.pending,
                      color: Colors.orange,
                      progress: totalValue > 0
                          ? totalPending / totalValue
                          : 0.0,
                      showProgress: true,
                      percentage: totalValue > 0
                          ? "${((totalPending / totalValue) * 100).toInt()}%"
                          : "0%",
                    ),
                  ],
                ),
              );
            },
            orElse: () => const SizedBox.shrink(),
          ),

          // Filter Section
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 8,
            ), // Reduced vertical 12->8
            child: Row(
              children: [
                Padding(
                  padding: const EdgeInsets.only(right: 8.0),
                  child: FilterChip(
                    label: const Text('All'),
                    avatar: _selectedStatus == null
                        ? const Icon(Icons.check, size: 16, color: Colors.white)
                        : null,
                    selected: _selectedStatus == null,
                    showCheckmark: false,
                    labelStyle: TextStyle(
                      color: _selectedStatus == null
                          ? Colors.white
                          : Colors.black87,
                      fontWeight: _selectedStatus == null
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                    backgroundColor: Colors.grey.shade200,
                    selectedColor: Colors.black,
                    shape: const StadiumBorder(
                      side: BorderSide(width: 0, color: Colors.transparent),
                    ),
                    onSelected: (selected) {
                      setState(() => _selectedStatus = null);
                    },
                  ),
                ),
                ...ClaimStatus.values.map((status) {
                  final isSelected = _selectedStatus == status;
                  return Padding(
                    padding: const EdgeInsets.only(
                      right: 6.0,
                    ), // Reduced right padding 8.0->6.0
                    child: FilterChip(
                      label: Text(
                        status.label,
                        style: const TextStyle(fontSize: 12),
                      ), // Scaled label text
                      avatar: isSelected
                          ? const Icon(
                              Icons.check,
                              size: 14,
                              color: Colors.white,
                            ) // Reduced icon size 16->14
                          : Icon(
                              status.icon,
                              size: 14,
                              color: Colors.grey.shade600,
                            ), // Reduced icon size 16->14
                      selected: isSelected,
                      showCheckmark: false,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : Colors.black87,
                        fontWeight: isSelected
                            ? FontWeight.bold
                            : FontWeight.normal,
                      ),
                      backgroundColor: Colors.grey.shade200,
                      selectedColor: status.color,
                      shape: const StadiumBorder(
                        side: BorderSide(width: 0, color: Colors.transparent),
                      ),
                      onSelected: (selected) {
                        setState(() {
                          _selectedStatus = selected ? status : null;
                        });
                      },
                    ),
                  );
                }),
              ],
            ),
          ),

          // Search Bar
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16.0),
            child: SizedBox(
              height: 48, // Constrained height for a cleaner search bar
              child: SearchBar(
                hintText: 'Search by name or claim ID',
                hintStyle: WidgetStateProperty.all(
                  const TextStyle(fontSize: 13, color: Colors.grey),
                ),
                textStyle: WidgetStateProperty.all(
                  const TextStyle(fontSize: 13),
                ),
                elevation: WidgetStateProperty.all(1),
                backgroundColor: WidgetStateProperty.all(Colors.white),
                leading: const Icon(Icons.search, color: Colors.grey),
                padding: WidgetStateProperty.all(
                  const EdgeInsets.symmetric(horizontal: 16),
                ),
                trailing: [
                  if (_searchQuery.isNotEmpty)
                    IconButton(
                      icon: const Icon(Icons.clear, color: Colors.grey),
                      onPressed: () {
                        setState(() => _searchQuery = '');
                      },
                    ),
                ],
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
              ),
            ),
          ),
          const SizedBox(height: 12), // Reduced spacing 16->12
          // Content
          Expanded(
            child: claimsAsyncValue.when(
              data: (claims) {
                final filteredClaims = claims.where((claim) {
                  final matchesStatus =
                      _selectedStatus == null ||
                      claim.status == _selectedStatus;
                  final matchesSearch =
                      claim.patientName.toLowerCase().contains(
                        _searchQuery.toLowerCase(),
                      ) ||
                      claim.id.contains(_searchQuery);
                  return matchesStatus && matchesSearch;
                }).toList();

                if (filteredClaims.isEmpty) {
                  return const Center(
                    child: Text("No claims found matching your criteria."),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 4, // Reduced vertical 8->4
                  ),
                  itemCount: filteredClaims.length,
                  itemBuilder: (context, index) {
                    final claim = filteredClaims[index];
                    return ClaimCard(
                      claim: claim,
                      onTap: () {
                        context.push('/edit/${claim.id}', extra: claim);
                      },
                    );
                  },
                );
              },
              error: (err, stack) => Center(child: Text('Error: $err')),
              loading: () => const Center(child: CircularProgressIndicator()),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () {
          context.push('/create');
        },
        // ignore: deprecated_member_use
        backgroundColor: Theme.of(context).primaryColor.withOpacity(0.9),
        elevation: 4,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
        icon: const Icon(Icons.add, color: Colors.white),
        label: const Text(
          "New Claim",
          style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
        ),
      ),
    );
  }
}

class _SummaryStatsCard extends StatelessWidget {
  final String title;
  final String value;
  final IconData icon;
  final Color color;
  final double progress;
  final bool showProgress;
  final String? percentage;

  const _SummaryStatsCard({
    required this.title,
    required this.value,
    required this.icon,
    required this.color,
    this.progress = 0.0,
    this.showProgress = false,
    this.percentage,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      // ignore: deprecated_member_use
      color: color.withOpacity(0.12), // Slightly richer matching visual ref
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        // ignore: deprecated_member_use
        side: BorderSide(color: color.withOpacity(0.2), width: 0.5),
      ),
      child: Container(
        width: 140, // Further reduced from 150
        padding: const EdgeInsets.all(10), // Reduced from 12
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(
              children: [
                Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                  ),
                  child: Icon(
                    icon,
                    size: 12,
                    color: color,
                  ), // Reduced icon size 14->12
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    title,
                    style: TextStyle(
                      // ignore: deprecated_member_use
                      color: color.withAlpha(200),
                      fontWeight: FontWeight.w600,
                      fontSize: 11, // Reduced from 12
                    ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8), // Reduced from 12
            Text(
              value,
              style: const TextStyle(
                fontSize: 18, // Reduced from 20
                fontWeight: FontWeight.bold,
                color: Colors.black87,
              ),
            ),
            if (showProgress) ...[
              const SizedBox(height: 6), // Reduced from 8
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        minHeight: 6,
                        // ignore: deprecated_member_use
                        backgroundColor: color.withOpacity(0.2),
                        valueColor: AlwaysStoppedAnimation<Color>(color),
                      ),
                    ),
                  ),
                  if (percentage != null) ...[
                    const SizedBox(width: 8),
                    Text(
                      percentage!,
                      style: TextStyle(
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                        color: color,
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }
}
