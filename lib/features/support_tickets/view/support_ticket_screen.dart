// ignore_for_file: unnecessary_underscores

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_widgets.dart';
import '../provider/support_ticket_provider.dart';

class SupportTicketsScreen extends ConsumerStatefulWidget {
  const SupportTicketsScreen({super.key});

  @override
  ConsumerState<SupportTicketsScreen> createState() => _SupportTicketsScreenState();
}

class _SupportTicketsScreenState extends ConsumerState<SupportTicketsScreen> {
  String _filter = 'open'; // open | all

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(supportTicketsProvider.notifier).fetchTickets();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(supportTicketsProvider);
    final visible = _filter == 'open'
        ? state.tickets.where((t) => t.status == 'open' || t.status == 'in_progress').toList()
        : state.tickets;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Support Tickets'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => ref.read(supportTicketsProvider.notifier).fetchTickets()),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: SegmentedButton<String>(
              segments: const [
                ButtonSegment(value: 'open', label: Text('Open')),
                ButtonSegment(value: 'all', label: Text('All')),
              ],
              selected: {_filter},
              onSelectionChanged: (s) => setState(() => _filter = s.first),
            ),
          ),
          Expanded(
            child: Builder(builder: (context) {
              if (state.isLoading && state.tickets.isEmpty) return const LoadingView();
              if (state.errorMessage != null && state.tickets.isEmpty) {
                return ErrorView(message: state.errorMessage!, onRetry: () => ref.read(supportTicketsProvider.notifier).fetchTickets());
              }
              if (visible.isEmpty) {
                return EmptyView(
                  message: _filter == 'open' ? 'No open tickets.' : 'No support tickets yet.',
                  icon: Icons.support_agent_outlined,
                );
              }
              return ListView.separated(
                padding: const EdgeInsets.all(16),
                itemCount: visible.length,
                separatorBuilder: (_, __) => const Divider(height: 1),
                itemBuilder: (context, index) {
                  final t = visible[index];
                  return ListTile(
                    leading: StatusAvatar(icon: Icons.support_agent_outlined, status: t.status),
                    title: Text(t.subject),
                    subtitle: Text('${t.companyName} — ${t.raisedByName}${t.description != null ? '\n${t.description}' : ''}'),
                    isThreeLine: t.description != null,
                    trailing: DropdownButton<String>(
                      value: t.status,
                      underline: const SizedBox(),
                      items: const [
                        DropdownMenuItem(value: 'open', child: Text('Open')),
                        DropdownMenuItem(value: 'in_progress', child: Text('In progress')),
                        DropdownMenuItem(value: 'resolved', child: Text('Resolved')),
                        DropdownMenuItem(value: 'closed', child: Text('Closed')),
                      ],
                      onChanged: (v) {
                        if (v != null) ref.read(supportTicketsProvider.notifier).updateStatus(t.id, v);
                      },
                    ),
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