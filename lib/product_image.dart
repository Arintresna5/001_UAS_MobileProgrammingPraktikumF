
import 'package:flutter/material.dart';
import 'main.dart';

class ProductImage extends StatelessWidget {
  final String path;

  const ProductImage({
    super.key,
    required this.path,
  });

  @override
  Widget build(BuildContext context) {
    if (path.startsWith('assets/')) {
      return Image.asset(
        path,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }

    if (path.startsWith('http')) {
      return Image.network(
        path,
        fit: BoxFit.contain,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;

          return const Center(
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: glowPink,
            ),
          );
        },
        errorBuilder: (_, __, ___) => _placeholder(),
      );
    }

    return _placeholder();
  }

  Widget _placeholder() {
    return Container(
      color: glowSoftPink,
      alignment: Alignment.center,
      child: const Icon(
        Icons.spa_outlined,
        size: 48,
        color: glowPink,
      ),
    );
  }
}
