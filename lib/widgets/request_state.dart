import 'package:flutter/material.dart';

class RequestState extends StatelessWidget {
  const RequestState({
    super.key,
    required this.message,
    this.icon = Icons.info_outline,
    this.onRetry,
    this.actionLabel = 'Coba Lagi',
    this.actionIcon = Icons.refresh,
  });
  final String message;
  final IconData icon;
  final VoidCallback? onRetry;
  final String actionLabel;
  final IconData actionIcon;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 48, color: Theme.of(context).colorScheme.primary),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center),
            if (onRetry != null) ...[
              const SizedBox(height: 16),
              FilledButton.icon(
                onPressed: onRetry,
                icon: Icon(actionIcon),
                label: Text(actionLabel),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
