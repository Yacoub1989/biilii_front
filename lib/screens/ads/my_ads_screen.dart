import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../providers/ad_provider.dart';
import '../../widgets/ad_card.dart';
import 'ad_detail_screen.dart';
import 'edit_ad_screen.dart';

class MyAdsScreen extends StatefulWidget {
  const MyAdsScreen({super.key});

  @override
  State<MyAdsScreen> createState() => _MyAdsScreenState();
}

class _MyAdsScreenState extends State<MyAdsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() => context.read<AdProvider>().loadMyAds());
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Mes annonces')),
      body: provider.loading
          ? const Center(child: CircularProgressIndicator())
          : provider.errorMessage != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Erreur: ${provider.errorMessage}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                )
          : ListView.builder(
              itemCount: provider.myAds.length,
              itemBuilder: (_, index) {
                final ad = provider.myAds[index];
                return Column(
                  children: [
                    AdCard(
                      ad: ad,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(builder: (_) => AdDetailScreen(adId: ad.id)),
                        );
                      },
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(builder: (_) => EditAdScreen(ad: ad)),
                                );
                              },
                              child: const Text('Modifier'),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ElevatedButton(
                              onPressed: () async {
                                await context.read<AdProvider>().removeAd(ad.id);
                              },
                              child: const Text('Supprimer'),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 12),
                  ],
                );
              },
            ),
    );
  }
}
