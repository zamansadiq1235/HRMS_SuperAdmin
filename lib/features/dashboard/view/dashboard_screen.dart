import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_widgets.dart';
import '../provider/dashboard_provider.dart';

class PlatformDashboardScreen extends ConsumerStatefulWidget {
  const PlatformDashboardScreen({super.key});

  @override
  ConsumerState<PlatformDashboardScreen> createState() => _PlatformDashboardScreenState();
}

class _PlatformDashboardScreenState extends ConsumerState<PlatformDashboardScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(platformDashboardProvider.notifier).fetchOverview();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(platformDashboardProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Platform Overview'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => ref.read(platformDashboardProvider.notifier).fetchOverview()),
        ],
      ),
      body: Builder(builder: (context) {
        if (state.isLoading && state.stats == null) return const LoadingView();
        if (state.errorMessage != null && state.stats == null) {
          return ErrorView(message: state.errorMessage!, onRetry: () => ref.read(platformDashboardProvider.notifier).fetchOverview());
        }
        final stats = state.stats!;
        return RefreshIndicator(
          onRefresh: () => ref.read(platformDashboardProvider.notifier).fetchOverview(),
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              LayoutBuilder(builder: (context, constraints) {
                final isWide = constraints.maxWidth > 700;
                return GridView.count(
                  crossAxisCount: isWide ? 4 : 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  crossAxisSpacing: 16,
                  mainAxisSpacing: 16,
                  childAspectRatio: 1.4,
                  children: [
                    _StatCard(icon: Icons.business_outlined, label: 'Total Companies', value: stats.totalCompanies, color: Colors.indigo),
                    _StatCard(icon: Icons.people_outline, label: 'Total Employees', value: stats.totalEmployees, color: Colors.teal),
                    _StatCard(icon: Icons.workspace_premium_outlined, label: 'Active Subscriptions', value: stats.activeSubscriptions, color: Colors.orange),
                    _StatCard(icon: Icons.support_agent_outlined, label: 'Open Support Tickets', value: stats.openSupportTickets, color: Colors.red),
                  ],
                );
              }),
              const SizedBox(height: 32),
              Text('Recently Added Companies', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
              const SizedBox(height: 12),
              if (state.recentCompanies.isEmpty)
                const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Text('No companies yet.'))
              else
                Card(
                  child: Column(
                    children: state.recentCompanies
                        .map((c) => ListTile(
                              leading: const CircleAvatar(child: Icon(Icons.business_outlined)),
                              title: Text(c.name),
                              trailing: StatusChip(label: c.status),
                            ))
                        .toList(),
                  ),
                ),
            ],
          ),
        );
      }),
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({required this.icon, required this.label, required this.value, required this.color});
  final IconData icon;
  final String label;
  final int value;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color),
            const Spacer(),
            Text('$value', style: Theme.of(context).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700)),
            Text(label, style: Theme.of(context).textTheme.bodySmall, maxLines: 1, overflow: TextOverflow.ellipsis),
          ],
        ),
      ),
    );
  }
}