import 'package:flutter/material.dart';
import '../models/ad_model.dart';

class AdCard extends StatelessWidget {
  final AdModel ad;
  final VoidCallback onTap;

  const AdCard({
    super.key,
    required this.ad,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(vertical: 8, horizontal: 12),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (ad.coverImageUrl != null)
              ClipRRect(
                borderRadius: const BorderRadius.vertical(top: Radius.circular(12)),
                child: Image.network(
                  ad.coverImageUrl!,
                  height: 180,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    height: 180,
                    color: Colors.grey.shade200,
                    child: const Icon(Icons.image_not_supported, size: 48),
                  ),
                ),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(ad.title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(
                    '${ad.price ?? ''} ${ad.currency}',
                    style: const TextStyle(fontSize: 15, color: Colors.green, fontWeight: FontWeight.w700),
                  ),
                  const SizedBox(height: 4),
                  Text('${ad.cityName} • ${ad.district}'),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}