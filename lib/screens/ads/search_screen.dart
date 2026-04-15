import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import '../../providers/ad_provider.dart';
import '../../widgets/ad_card.dart';
import 'ad_detail_screen.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final TextEditingController _searchController = TextEditingController();
  final stt.SpeechToText _speech = stt.SpeechToText();

  bool _speechAvailable = false;
  bool _isListening = false;

  @override
  void initState() {
    super.initState();
    _initSpeech();
    Future.microtask(() => context.read<AdProvider>().loadPublicAds());
  }

  Future<void> _initSpeech() async {
    final available = await _speech.initialize();

    if (!mounted) return;
    setState(() {
      _speechAvailable = available;
    });
  }

  Future<void> _runSmartSearch() async {
    final query = _searchController.text.trim();
    if (query.isEmpty) {
      await context.read<AdProvider>().loadPublicAds();
      return;
    }

    await context.read<AdProvider>().smartSearch(query);
  }

  Future<void> _toggleListening() async {
    if (!_speechAvailable) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Reconnaissance vocale indisponible')),
      );
      return;
    }

    if (_isListening) {
      await _speech.stop();
      if (!mounted) return;
      setState(() {
        _isListening = false;
      });
      return;
    }

    setState(() {
      _isListening = true;
    });

    await _speech.listen(
      localeId: 'fr_FR',
      onResult: (result) async {
        setState(() {
          _searchController.text = result.recognizedWords;
        });

        if (result.finalResult) {
          await _runSmartSearch();
          if (!mounted) return;
          setState(() {
            _isListening = false;
          });
        }
      },
    );
  }

  Widget _buildParsedChips() {
    final parsed = context.watch<AdProvider>().parsedSearch;

    if (parsed == null) return const SizedBox.shrink();

    final chips = <Widget>[];

    if (parsed.categoryName != null) {
      chips.add(Chip(label: Text(parsed.categoryName!)));
    }
    if (parsed.cityName != null) {
      chips.add(Chip(label: Text(parsed.cityName!)));
    }
    if (parsed.district != null && parsed.district!.isNotEmpty) {
      chips.add(Chip(label: Text(parsed.district!)));
    }
    if (parsed.brand != null && parsed.brand!.isNotEmpty) {
      chips.add(Chip(label: Text(parsed.brand!)));
    }
    if (parsed.model != null && parsed.model!.isNotEmpty) {
      chips.add(Chip(label: Text(parsed.model!)));
    }
    if (parsed.minPrice != null) {
      chips.add(Chip(label: Text('Min ${parsed.minPrice} MRU')));
    }
    if (parsed.maxPrice != null) {
      chips.add(Chip(label: Text('Max ${parsed.maxPrice} MRU')));
    }

    if (chips.isEmpty && parsed.keywords.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SizedBox(height: 8),
        const Text(
          'Filtres détectés',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            ...chips,
            ...parsed.keywords.map((k) => Chip(label: Text(k))),
          ],
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AdProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Recherche intelligente')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  decoration: InputDecoration(
                    hintText: 'Que cherchez-vous ?',
                    prefixIcon: const Icon(Icons.search),
                    suffixIcon: IconButton(
                      onPressed: _toggleListening,
                      icon: Icon(
                        _isListening ? Icons.mic : Icons.mic_none,
                        color: _isListening ? Colors.red : null,
                      ),
                    ),
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                    ),
                  ),
                  onSubmitted: (_) => _runSmartSearch(),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: provider.loading ? null : _runSmartSearch,
                    icon: const Icon(Icons.search),
                    label: const Text('Rechercher'),
                  ),
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  children: [
                    ActionChip(
                      label: const Text('Toyota à Nouakchott'),
                      onPressed: () async {
                        _searchController.text = 'Toyota à Nouakchott';
                        await _runSmartSearch();
                      },
                    ),
                    ActionChip(
                      label: const Text('Maison à louer tevragh zeina'),
                      onPressed: () async {
                        _searchController.text = 'maison à louer tevragh zeina';
                        await _runSmartSearch();
                      },
                    ),
                    ActionChip(
                      label: const Text('iPhone bon état'),
                      onPressed: () async {
                        _searchController.text = 'iPhone bon état';
                        await _runSmartSearch();
                      },
                    ),
                  ],
                ),
                _buildParsedChips(),
              ],
            ),
          ),
          Expanded(
            child: provider.loading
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
                : provider.ads.isEmpty
                    ? const Center(child: Text('Aucun résultat'))
                    : ListView.builder(
                        itemCount: provider.ads.length,
                        itemBuilder: (_, index) {
                          final ad = provider.ads[index];
                          return AdCard(
                            ad: ad,
                            onTap: () {
                              Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => AdDetailScreen(adId: ad.id),
                                ),
                              );
                            },
                          );
                        },
                      ),
          ),
        ],
      ),
    );
  }
}
