import 'package:flutter/material.dart';

class GameImage extends StatelessWidget {
  const GameImage({super.key, required this.url, required this.label});
  final String url;
  final String label;

  @override
  Widget build(BuildContext context) {
    Widget fallback() => ColoredBox(
      color: Theme.of(context).colorScheme.surfaceContainerHighest,
      child: const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.broken_image_outlined, size: 36),
            SizedBox(height: 8),
            Text('Gambar tidak tersedia'),
          ],
        ),
      ),
    );
    if (url.isEmpty) return fallback();
    return Image.network(
      url,
      // FreeToGame tidak selalu mengirim header CORS untuk gambar.
      // Di web, tampilkan URL asli melalui elemen HTML <img>.
      // Android/iOS tetap memakai pemuatan gambar native Flutter.
      webHtmlElementStrategy: WebHtmlElementStrategy.prefer,
      width: double.infinity,
      fit: BoxFit.cover,
      semanticLabel: label,
      errorBuilder: (context, error, stackTrace) => fallback(),
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;
        return ColoredBox(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          child: const Center(child: CircularProgressIndicator(strokeWidth: 2)),
        );
      },
    );
  }
}
