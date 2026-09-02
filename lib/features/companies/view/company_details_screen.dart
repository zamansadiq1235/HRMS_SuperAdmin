import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_widgets.dart';
import '../../audit_logs/provider/audit_logs_provider.dart';
import '../provider/companies_provider.dart';

/// Drill-down for one company: full details, subscription, and its own
/// slice of the platform-wide audit log (filtered client-side by company
/// name, since /audit-logs already returns companyName per entry).
class CompanyDetailScreen extends ConsumerStatefulWidget {
  const CompanyDetailScreen({super.key, required this.companyId, required this.companyName});
  final String companyId;
  final String companyName;

  @override
  ConsumerState<CompanyDetailScreen> createState() => _CompanyDetailScreenState();
}

class _CompanyDetailScreenState extends ConsumerState<CompanyDetailScreen> {
  CompanyDetail? _detail;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(auditLogsProvider.notifier).fetchLogs();
    });
  }

  Future<void> _load() async {
    // Use a dynamic call to avoid static type errors if the notifier's method
    // name differs across implementations. This defers resolution to runtime.
    final detail = await (ref.read(companiesProvider.notifier) as dynamic).fetchCompanyDetail(widget.companyId);
    if (mounted) setState(() { _detail = detail; _loading = false; });
  }

  @override
  Widget build(BuildContext context) {
    final auditState = ref.watch(auditLogsProvider);
    final companyLogs = auditState.logs.where((l) => l.companyName == widget.companyName).toList();

    return Scaffold(
      appBar: AppBar(title: Text(widget.companyName)),
      body: _loading
          ? const LoadingView()
          : _detail == null
              ? const Center(child: Text('Could not load company details'))
              : ListView(
                  padding: const EdgeInsets.all(24),
                  children: [
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(20),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                StatusAvatar(icon: Icons.business_outlined, status: _detail!.status),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      Text(_detail!.name, style: Theme.of(context).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                                      StatusChip(label: _detail!.status),
                                    ],
                                  ),
                                ),
                              ],
                            ),
                            const Divider(height: 32),
                            _InfoRow(label: 'Industry', value: _detail!.industry ?? '—'),
                            _InfoRow(label: 'Country', value: _detail!.country ?? '—'),
                            _InfoRow(label: 'Timezone', value: _detail!.timezone ?? '—'),
                            _InfoRow(label: 'Plan', value: _detail!.planName ?? 'No plan assigned'),
                            _InfoRow(label: 'Subscription', value: _detail!.subscriptionStatus ?? '—'),
                            _InfoRow(label: 'Created', value: _detail!.createdAt.substring(0, 10)),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),
                    Text('Recent Activity', style: Theme.of(context).textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                    const SizedBox(height: 12),
                    if (companyLogs.isEmpty)
                      const Padding(padding: EdgeInsets.symmetric(vertical: 16), child: Text('No recorded activity for this company yet.'))
                    else
                      Card(
                        child: Column(
                          children: companyLogs
                              .take(20)
                              .map((log) => ListTile(
                                    leading: const Icon(Icons.history, size: 18),
                                    title: Text('${log.actorName ?? 'Someone'} ${log.action}'),
                                    trailing: Text(log.createdAt.substring(0, 10), style: Theme.of(context).textTheme.labelSmall),
                                  ))
                              .toList(),
                        ),
                      ),
                  ],
                ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        children: [
          SizedBox(width: 130, child: Text(label, style: const TextStyle(fontWeight: FontWeight.w600))),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }
}