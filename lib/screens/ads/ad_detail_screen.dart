import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/ad_provider.dart';

class AdDetailScreen extends StatefulWidget {
  final int adId;

  const AdDetailScreen({super.key, required this.adId});

  @override
  State<AdDetailScreen> createState() => _AdDetailScreenState();
}

class _AdDetailScreenState extends State<AdDetailScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<AdProvider>().loadAdDetail(widget.adId));
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdProvider>();
    final ad = provider.selectedAd;

    return Scaffold(
      appBar: AppBar(title: const Text('Détail annonce')),
      body: provider.loading || ad == null
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (ad.coverImageUrl != null)
                    Image.network(
                      ad.coverImageUrl!,
                      width: double.infinity,
                      height: 250,
                      fit: BoxFit.cover,
                    ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(ad.title, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 8),
                        Text(
                          '${ad.price ?? ''} ${ad.currency}',
                          style: const TextStyle(fontSize: 18, color: Colors.green, fontWeight: FontWeight.bold),
                        ),
                        const SizedBox(height: 8),
                        Text('${ad.cityName} • ${ad.district}'),
                        const SizedBox(height: 16),
                        Text(ad.description),
                        const SizedBox(height: 20),
                        Text('Téléphone : ${ad.phoneContact}'),
                        const SizedBox(height: 8),
                        Text('WhatsApp : ${ad.whatsappContact}'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}