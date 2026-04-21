import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../providers/ad_provider.dart';
import '../../providers/auth_provider.dart';
import '../../widgets/ad_card.dart';
import '../ads/ad_detail_screen.dart';
import '../ads/create_ad_screen.dart';
import '../ads/my_ads_screen.dart';
import '../auth/login_screen.dart';
import '../ads/search_screen.dart';

import '../../core/auth/auth_guard.dart';
import '../../core/storage/token_storage.dart';
import '../../services/auth_api.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _selectedIndex = 0;

  final AuthApi authApi = AuthApi(
    baseUrl: 'http://biiliiBackend.eba-phvqmhxm.eu-north-1.elasticbeanstalk.com',
  );

  static const List<_HomeCategory> _categories = [
    _HomeCategory(
      icon: Icons.home_work_outlined,
      label: 'Immobilier',
      color: Color(0xFFEAF1FF),
      iconColor: Color(0xFF2B67F6),
    ),
    _HomeCategory(
      icon: Icons.directions_car_outlined,
      label: 'Vehicules',
      color: Color(0xFFFDEFE5),
      iconColor: Color(0xFFFF6A00),
    ),
    _HomeCategory(
      icon: Icons.weekend_outlined,
      label: 'Maison',
      color: Color(0xFFE9F8EE),
      iconColor: Color(0xFF14A44D),
    ),
    _HomeCategory(
      icon: Icons.phone_android_outlined,
      label: 'Electronique',
      color: Color(0xFFFFF1E8),
      iconColor: Color(0xFFFF7A1A),
    ),
    _HomeCategory(
      icon: Icons.more_horiz,
      label: 'Autres',
      color: Color(0xFFF1F3F8),
      iconColor: Color(0xFF4A5568),
    ),
  ];

  @override
  void initState() {
    super.initState();

 // Future.microtask(() async {
 //   await TokenStorage().clearToken();
 //   print('TOKEN CLEARED AU DEMARRAGE');
//  });


    Future.microtask(() => context.read<AdProvider>().loadPublicAds());
  }

  Future<void> _openSearch() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const SearchScreen()),
    );
  }

  Future<void> _handleBottomNav(int index) async {
    setState(() => _selectedIndex = index);

    switch (index) {
      case 0:
        await context.read<AdProvider>().loadPublicAds();
        break;
      case 1:
        await Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const MyAdsScreen()),
        );
        break;
      case 2:
        await AuthGuard.requireLogin(
          context: context,
          destination: const CreateAdScreen(),
          authApi: authApi,
        );
        break;
      case 3:
        await _openSearch();
        break;
      case 4:
        await context.read<AuthProvider>().logout();
        if (!mounted) return;
        await Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(builder: (_) => const LoginScreen()),
          (_) => false,
        );
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final adProvider = context.watch<AdProvider>();

    return Scaffold(
      backgroundColor: const Color(0xFFF7F8FC),
      body: SafeArea(
        child: adProvider.loading && adProvider.ads.isEmpty
            ? const Center(child: CircularProgressIndicator())
            : RefreshIndicator(
                color: const Color(0xFFFF6A00),
                onRefresh: () => context.read<AdProvider>().loadPublicAds(),
                child: CustomScrollView(
                  physics: const BouncingScrollPhysics(
                    parent: AlwaysScrollableScrollPhysics(),
                  ),
                  slivers: [
                    SliverToBoxAdapter(
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            _HomeHeader(
                              onNotificationsTap: () {},
                              onMenuTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const MyAdsScreen(),
                                  ),
                                );
                              },
                            ),
                            const SizedBox(height: 18),
                            _SearchBar(onTap: _openSearch),
                            const SizedBox(height: 20),
                            SizedBox(
                              height: 92,
                              child: ListView.separated(
                                scrollDirection: Axis.horizontal,
                                itemBuilder: (_, index) {
                                  final category = _categories[index];
                                  return _CategoryChip(category: category);
                                },
                                separatorBuilder: (_, __) =>
                                    const SizedBox(width: 18),
                                itemCount: _categories.length,
                              ),
                            ),
                            const SizedBox(height: 18),
                            const _PromoBanner(),
                            const SizedBox(height: 24),
                            Row(
                              children: [
                                const Text(
                                  'Annonces recentes',
                                  style: TextStyle(
                                    fontSize: 28,
                                    fontWeight: FontWeight.w800,
                                    color: Color(0xFF1F2937),
                                  ),
                                ),
                                const Spacer(),
                                TextButton(
                                  onPressed: _openSearch,
                                  style: TextButton.styleFrom(
                                    foregroundColor: const Color(0xFFFF6A00),
                                  ),
                                  child: const Text('Voir tout'),
                                ),
                              ],
                            ),
                            const SizedBox(height: 12),
                            const _LocationPill(),
                            const SizedBox(height: 18),
                          ],
                        ),
                      ),
                    ),
                    adProvider.ads.isEmpty
                        ? const SliverFillRemaining(
                            hasScrollBody: false,
                            child: _EmptyState(),
                          )
                        : SliverPadding(
                            padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
                            sliver: SliverGrid(
                              gridDelegate:
                                  const SliverGridDelegateWithFixedCrossAxisCount(
                                crossAxisCount: 2,
                                mainAxisSpacing: 16,
                                crossAxisSpacing: 14,
                                childAspectRatio: 0.64,
                              ),
                              delegate: SliverChildBuilderDelegate(
                                (_, index) {
                                  final ad = adProvider.ads[index];
                                  return AdCard(
                                    ad: ad,
                                    onTap: () {
                                      Navigator.push(
                                        context,
                                        MaterialPageRoute(
                                          builder: (_) =>
                                              AdDetailScreen(adId: ad.id),
                                        ),
                                      );
                                    },
                                  );
                                },
                                childCount: adProvider.ads.length,
                              ),
                            ),
                          ),
                  ],
                ),
              ),
      ),
      bottomNavigationBar: NavigationBar(
        height: 74,
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        indicatorColor: const Color(0xFFFFEFE4),
        selectedIndex: _selectedIndex,
        onDestinationSelected: _handleBottomNav,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.search_outlined),
            selectedIcon: Icon(Icons.search),
            label: 'Rechercher',
          ),
          NavigationDestination(
            icon: Icon(Icons.favorite_border),
            selectedIcon: Icon(Icons.favorite),
            label: 'Favoris',
          ),
          NavigationDestination(
            icon: Icon(Icons.add_box_outlined),
            selectedIcon: Icon(Icons.add_box),
            label: 'Publier',
          ),
          NavigationDestination(
            icon: Icon(Icons.chat_bubble_outline),
            selectedIcon: Icon(Icons.chat_bubble),
            label: 'Messages',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Compte',
          ),
        ],
      ),
    );
  }
}

class _HomeHeader extends StatelessWidget {
  final VoidCallback onMenuTap;
  final VoidCallback onNotificationsTap;

  const _HomeHeader({
    required this.onMenuTap,
    required this.onNotificationsTap,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        InkWell(
          onTap: onMenuTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 18,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(Icons.menu_rounded, color: Color(0xFF1F2937)),
          ),
        ),
        const Expanded(
          child: Center(
            child: Text(
              'bi3li',
              style: TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w900,
                letterSpacing: -1.1,
                color: Color(0xFFFF6A00),
              ),
            ),
          ),
        ),
        InkWell(
          onTap: onNotificationsTap,
          borderRadius: BorderRadius.circular(18),
          child: Ink(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(18),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x14000000),
                  blurRadius: 18,
                  offset: Offset(0, 10),
                ),
              ],
            ),
            child: const Icon(
              Icons.notifications_none_rounded,
              color: Color(0xFF1F2937),
            ),
          ),
        ),
      ],
    );
  }
}

class _SearchBar extends StatelessWidget {
  final VoidCallback onTap;

  const _SearchBar({
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Ink(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(20),
          boxShadow: const [
            BoxShadow(
              color: Color(0x12000000),
              blurRadius: 18,
              offset: Offset(0, 12),
            ),
          ],
        ),
        child: Row(
          children: [
            const Icon(Icons.search_rounded, color: Color(0xFF6B7280)),
            const SizedBox(width: 12),
            const Expanded(
              child: Text(
                'Rechercher sur bi3li',
                style: TextStyle(
                  fontSize: 16,
                  color: Color(0xFF6B7280),
                  fontWeight: FontWeight.w500,
                ),
              ),
            ),
            const Icon(Icons.camera_alt_outlined, color: Color(0xFF6B7280)),
          ],
        ),
      ),
    );
  }
}

class _CategoryChip extends StatelessWidget {
  final _HomeCategory category;

  const _CategoryChip({required this.category});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: 78,
      child: Column(
        children: [
          Container(
            width: 58,
            height: 58,
            decoration: BoxDecoration(
              color: category.color,
              shape: BoxShape.circle,
            ),
            child: Icon(category.icon, color: category.iconColor, size: 28),
          ),
          const SizedBox(height: 8),
          Text(
            category.label,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(
              fontSize: 13,
              height: 1.15,
              fontWeight: FontWeight.w700,
              color: Color(0xFF374151),
            ),
          ),
        ],
      ),
    );
  }
}

class _PromoBanner extends StatelessWidget {
  const _PromoBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(22),
        gradient: const LinearGradient(
          colors: [Color(0xFFFF8A00), Color(0xFFFF4D00), Color(0xFFFF3347)],
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x33FF6A00),
            blurRadius: 24,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.18),
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: const Text(
                    'Decouvrez nos bons plans',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                const Text(
                  'Offres exclusives, ventes privees et promo du jour.',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                    height: 1.25,
                  ),
                ),
                const SizedBox(height: 14),
                FilledButton(
                  onPressed: () {},
                  style: FilledButton.styleFrom(
                    backgroundColor: Colors.white,
                    foregroundColor: const Color(0xFFFF5B00),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(999),
                    ),
                  ),
                  child: const Text('En savoir plus'),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Container(
            width: 86,
            height: 86,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(24),
            ),
            child: const Icon(
              Icons.local_offer_outlined,
              size: 42,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }
}

class _LocationPill extends StatelessWidget {
  const _LocationPill();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: const Color(0xFFEAF1FF),
        borderRadius: BorderRadius.circular(14),
      ),
      child: const Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.location_on_outlined, size: 18, color: Color(0xFF2B67F6)),
          SizedBox(width: 6),
          Text(
            'Toute la Mauritanie',
            style: TextStyle(
              color: Color(0xFF30415C),
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: const [
            Icon(
              Icons.inventory_2_outlined,
              size: 52,
              color: Color(0xFF9CA3AF),
            ),
            SizedBox(height: 14),
            Text(
              'Aucune annonce disponible pour le moment.',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w700,
                color: Color(0xFF374151),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _HomeCategory {
  final IconData icon;
  final String label;
  final Color color;
  final Color iconColor;

  const _HomeCategory({
    required this.icon,
    required this.label,
    required this.color,
    required this.iconColor,
  });
}
