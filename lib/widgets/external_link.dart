import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

class ExternalLink extends StatelessWidget {
  const ExternalLink({super.key, required this.url, required this.label});
  final String url;
  final String label;

  Future<void> _open(BuildContext context) async {
    final uri = Uri.tryParse(url);
    var opened = false;
    try {
      if (uri != null && uri.scheme == 'https' && uri.host.isNotEmpty) {
        opened = await launchUrl(uri, mode: LaunchMode.externalApplication);
      }
    } catch (_) {
      // Kegagalan aplikasi browser ditampilkan sebagai pesan, bukan crash.
    }
    if (!opened && context.mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Tautan tidak dapat dibuka.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) => TextButton.icon(
    onPressed: () => _open(context),
    icon: const Icon(Icons.open_in_new, size: 18),
    label: Text(label),
  );
}
