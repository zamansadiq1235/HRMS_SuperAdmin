// ignore_for_file: unnecessary_underscores

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_widgets.dart';
import '../provider/audit_logs_provider.dart';

class AuditLogsScreen extends ConsumerStatefulWidget {
  const AuditLogsScreen({super.key});

  @override
  ConsumerState<AuditLogsScreen> createState() => _AuditLogsScreenState();
}

class _AuditLogsScreenState extends ConsumerState<AuditLogsScreen> {
  final _searchController = TextEditingController();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(auditLogsProvider.notifier).fetchLogs();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  String _timeAgo(String iso) {
    final date = DateTime.tryParse(iso);
    if (date == null) return iso;
    final diff = DateTime.now().difference(date);
    if (diff.inMinutes < 1) return 'just now';
    if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
    if (diff.inHours < 24) return '${diff.inHours}h ago';
    return '${diff.inDays}d ago';
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(auditLogsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Audit Logs'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => ref.read(auditLogsProvider.notifier).fetchLogs()),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: TextField(
              controller: _searchController,
              decoration: InputDecoration(
                hintText: 'Filter by action (e.g. "created employee")',
                prefixIcon: const Icon(Icons.search),
                suffixIcon: IconButton(
                  icon: const Icon(Icons.clear),
                  onPressed: () {
                    _searchController.clear();
                    ref.read(auditLogsProvider.notifier).fetchLogs();
                  },
                ),
              ),
              onSubmitted: (v) => ref.read(auditLogsProvider.notifier).fetchLogs(actionFilter: v),
            ),
          ),
          Expanded(
            child: Builder(builder: (context) {
              if (state.isLoading && state.logs.isEmpty) return const LoadingView();
              if (state.errorMessage != null && state.logs.isEmpty) {
                return ErrorView(message: state.errorMessage!, onRetry: () => ref.read(auditLogsProvider.notifier).fetchLogs());
              }
              if (state.logs.isEmpty) {
                return const EmptyView(message: 'No activity recorded yet.', icon: Icons.receipt_long_outlined);
              }
              return ListView.separated(
                itemCount: state.logs.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final log = state.logs[index];
                  return ListTile(
                    leading: const CircleAvatar(child: Icon(Icons.history, size: 18)),
                    title: Text('${log.actorName ?? 'Someone'} ${log.action}'),
                    subtitle: Text([
                      if (log.companyName != null) log.companyName!,
                      if (log.entity != null) log.entity!,
                    ].join(' · ')),
                    trailing: Text(_timeAgo(log.createdAt), style: Theme.of(context).textTheme.labelSmall),
                  );
                },
              );
            }),
          ),
        ],
      ),
    );
  }
}