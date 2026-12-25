import 'package:flutter/material.dart';
import '../models/api_service.dart';
import '../models/found_item.dart';

class FoundItemDetailSheet extends StatelessWidget {
  final FoundItem item;
  final VoidCallback onClaimPressed;

  const FoundItemDetailSheet({
    super.key,
    required this.item,
    required this.onClaimPressed,
  });

  @override
  Widget build(BuildContext context) {
    final imageUrl = ApiService.resolveUrl(item.animeImageUrl);

    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (imageUrl.isNotEmpty)
            ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: Image.network(
                imageUrl,
                height: 220,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => const SizedBox(
                  height: 140,
                  child: Center(
                    child: Icon(Icons.image_not_supported, size: 48),
                  ),
                ),
              ),
            ),
          const SizedBox(height: 14),
          Text(
            item.itemName,
            style: Theme.of(context)
                .textTheme
                .titleLarge
                ?.copyWith(fontWeight: FontWeight.bold),
          ),
          if (item.description.isNotEmpty) ...[
            const SizedBox(height: 8),
            Text(item.description),
          ],
          const SizedBox(height: 18),
          FilledButton(
            onPressed: onClaimPressed,
            child: const Text('Claim This Item'),
          ),
        ],
      ),
    );
  }
}
