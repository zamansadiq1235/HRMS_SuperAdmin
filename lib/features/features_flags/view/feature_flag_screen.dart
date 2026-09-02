// ignore_for_file: unnecessary_underscores

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/widgets/app_widgets.dart';
import '../provider/feature_flags_provider.dart';

class FeatureFlagsScreen extends ConsumerStatefulWidget {
  const FeatureFlagsScreen({super.key});

  @override
  ConsumerState<FeatureFlagsScreen> createState() => _FeatureFlagsScreenState();
}

class _FeatureFlagsScreenState extends ConsumerState<FeatureFlagsScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(featureFlagsProvider.notifier).fetchFlags();
    });
  }

  Future<void> _showCreateDialog() async {
    final keyController = TextEditingController();
    final descController = TextEditingController();
    String? errorText;

    final result = await showDialog<bool>(
      context: context,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) => AlertDialog(
          title: const Text('New Feature Flag'),
          content: SizedBox(
            width: 380,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: keyController,
                  decoration: const InputDecoration(labelText: 'Key', hintText: 'e.g. new_reporting_dashboard'),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: descController,
                  decoration: const InputDecoration(labelText: 'Description (optional)'),
                  maxLines: 2,
                ),
                if (errorText != null) DialogErrorText(message: errorText!),
              ],
            ),
          ),
          actions: [
            TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
            FilledButton(
              onPressed: () async {
                if (keyController.text.trim().isEmpty) {
                  setDialogState(() => errorText = 'Key is required');
                  return;
                }
                final error = await ref.read(featureFlagsProvider.notifier).createFlag(
                      keyController.text.trim(),
                      descController.text.trim(),
                    );
                if (error != null) {
                  setDialogState(() => errorText = error);
                  return;
                }
                if (context.mounted) Navigator.of(context).pop(true);
              },
              child: const Text('Create'),
            ),
          ],
        ),
      ),
    );

    if (result == true && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Feature flag created')));
    }
  }

  Future<void> _confirmDelete(FeatureFlag flag) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete feature flag?'),
        content: Text('This removes "${flag.key}" entirely. Any code checking this flag will need a fallback.'),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      await ref.read(featureFlagsProvider.notifier).deleteFlag(flag.id);
    }
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(featureFlagsProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Feature Flags'),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: () => ref.read(featureFlagsProvider.notifier).fetchFlags()),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showCreateDialog,
        icon: const Icon(Icons.flag_outlined),
        label: const Text('New Flag'),
      ),
      body: Builder(builder: (context) {
        if (state.isLoading && state.flags.isEmpty) return const LoadingView();
        if (state.errorMessage != null && state.flags.isEmpty) {
          return ErrorView(message: state.errorMessage!, onRetry: () => ref.read(featureFlagsProvider.notifier).fetchFlags());
        }
        if (state.flags.isEmpty) {
          return const EmptyView(message: 'No feature flags yet.', icon: Icons.flag_outlined);
        }
        return ListView.separated(
          padding: const EdgeInsets.all(16),
          itemCount: state.flags.length,
          separatorBuilder: (_, __) => const Divider(height: 1),
          itemBuilder: (context, index) {
            final f = state.flags[index];
            return ListTile(
              leading: Icon(Icons.flag_outlined, color: f.isEnabled ? Colors.green : Theme.of(context).colorScheme.outline),
              title: Text(f.key, style: const TextStyle(fontFamily: 'monospace', fontWeight: FontWeight.w600)),
              subtitle: f.description != null ? Text(f.description!) : null,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Switch(
                    value: f.isEnabled,
                    onChanged: (v) => ref.read(featureFlagsProvider.notifier).toggleFlag(f.id, v),
                  ),
                  IconButton(icon: const Icon(Icons.delete_outline), onPressed: () => _confirmDelete(f)),
                ],
              ),
            );
          },
        );
      }),
    );
  }
}