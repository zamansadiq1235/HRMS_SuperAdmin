// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';
import '../theme/app_theme.dart';

export 'app_text_form_field.dart';

/// Colored pill used for status fields (employee account status, task
/// status, asset status, expense status, etc.) — one implementation instead
/// of each screen building its own Container+BoxDecoration.
class StatusChip extends StatelessWidget {
  const StatusChip({super.key, required this.label});
  final String label;

  @override
  Widget build(BuildContext context) {
    final color = StatusColors.forStatus(label);
    return Chip(
      label: Text(label.replaceAll('_', ' ')),
      backgroundColor: color.withOpacity(0.12),
      labelStyle: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 12),
      visualDensity: VisualDensity.compact,
      materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
    );
  }
}

/// Centered spinner for first-load states.
class LoadingView extends StatelessWidget {
  const LoadingView({super.key});

  @override
  Widget build(BuildContext context) => const Center(child: CircularProgressIndicator());
}

/// Error state with a retry button — every list screen hits the same shape
/// (icon + message + retry), so this replaces N copies of that layout.
class ErrorView extends StatelessWidget {
  const ErrorView({super.key, required this.message, required this.onRetry});
  final String message;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.error_outline, size: 40, color: Theme.of(context).colorScheme.error),
          const SizedBox(height: 8),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 24),
            child: Text(message, textAlign: TextAlign.center),
          ),
          const SizedBox(height: 16),
          OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
        ],
      ),
    );
  }
}

/// Empty-list placeholder with an icon + message, used when a fetch
/// succeeds but returns zero rows (as opposed to ErrorView, which is for
/// actual failures).
class EmptyView extends StatelessWidget {
  const EmptyView({super.key, required this.message, this.icon = Icons.inbox_outlined});
  final String message;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 40, color: Theme.of(context).colorScheme.outline),
          const SizedBox(height: 8),
          Text(message, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
        ],
      ),
    );
  }
}

/// Standard list-tile leading avatar with an icon, tinted by status color —
/// used across Assets, Tasks, Employees so the "colored circle + icon"
/// pattern is defined once.
class StatusAvatar extends StatelessWidget {
  const StatusAvatar({super.key, required this.icon, required this.status});
  final IconData icon;
  final String status;

  @override
  Widget build(BuildContext context) {
    final color = StatusColors.forStatus(status);
    return CircleAvatar(
      backgroundColor: color.withOpacity(0.15),
      child: Icon(icon, color: color, size: 20),
    );
  }
}

/// Wraps a form field validation/error message consistently under dialogs.
class DialogErrorText extends StatelessWidget {
  const DialogErrorText({super.key, required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(top: 12),
      child: Text(message, style: TextStyle(color: Theme.of(context).colorScheme.error)),
    );
  }
}
