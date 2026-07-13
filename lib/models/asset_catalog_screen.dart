import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_fonts/google_fonts.dart';

/// ---------------------------------------------------------------------
/// Data models
/// ---------------------------------------------------------------------

enum Rarity { common, rare, epic, legendary }

Rarity rarityFromString(String value) {
  return Rarity.values.firstWhere(
    (r) => r.name == value,
    orElse: () => Rarity.common,
  );
}

Color rarityColor(Rarity rarity) {
  switch (rarity) {
    case Rarity.common:
      return const Color(0xFFB7D8C4); // muted green-ivory
    case Rarity.rare:
      return const Color(0xFF6A4C93); // Dusk Violet
    case Rarity.epic:
      return const Color(0xFFFF6B35); // Sunset Ember
    case Rarity.legendary:
      return const Color(0xFFFFC94D); // Savanna Gold
  }
}

String rarityLabel(Rarity rarity) {
  switch (rarity) {
    case Rarity.common:
      return 'Common';
    case Rarity.rare:
      return 'Rare';
    case Rarity.epic:
      return 'Epic';
    case Rarity.legendary:
      return 'Legendary';
  }
}

class GameAsset {
  final String assetId;
  final String category;
  final String displayName;
  final Rarity rarity;
  final String assetFileUri;
  final String? unlockSource;
  final Map<String, dynamic> metadata;
  final bool owned;

  GameAsset({
    required this.assetId,
    required this.category,
    required this.displayName,
    required this.rarity,
    required this.assetFileUri,
    required this.owned,
    this.unlockSource,
    this.metadata = const {},
  });

  factory GameAsset.fromRow(Map<String, dynamic> row, {required bool owned}) {
    return GameAsset(
      assetId: row['asset_id'] as String,
      category: row['category'] as String,
      displayName: row['display_name'] as String,
      rarity: rarityFromString(row['rarity'] as String),
      assetFileUri: row['asset_file_uri'] as String,
      unlockSource: row['unlock_source'] as String?,
      metadata: (row['metadata'] as Map<String, dynamic>?) ?? const {},
      owned: owned,
    );
  }
}

/// ---------------------------------------------------------------------
/// Data layer — fetch catalog + ownership, equip assets
/// ---------------------------------------------------------------------

class AssetCatalogRepository {
  final SupabaseClient _client;
  AssetCatalogRepository(this._client);

  /// Fetches the full catalog for a category, joined against what the
  /// current user owns. Locked items are still returned (with owned=false)
  /// so the catalog can show "not yet unlocked" state.
  Future<List<GameAsset>> fetchCatalog({required String category}) async {
    final userId = _client.auth.currentUser?.id;

    final catalogRows = await _client
        .from('assets')
        .select()
        .eq('category', category)
        .order('rarity');

    final ownedRows = userId == null
        ? <Map<String, dynamic>>[]
        : await _client
              .from('user_assets')
              .select('asset_id')
              .eq('user_id', userId);

    final ownedIds = ownedRows.map((r) => r['asset_id'] as String).toSet();

    return (catalogRows as List)
        .map(
          (row) => GameAsset.fromRow(
            row as Map<String, dynamic>,
            owned: ownedIds.contains(row['asset_id']),
          ),
        )
        .toList();
  }

  Future<void> equipAsset({
    required String category,
    required String assetId,
  }) async {
    final userId = _client.auth.currentUser?.id;
    if (userId == null) return;

    // category maps to the relevant column on equipped_assets
    // e.g. "reel_skin" -> reel_skin, "chapter_theme" -> chapter_theme_override
    final column = _equipColumnForCategory(category);

    await _client.from('equipped_assets').upsert({
      'user_id': userId,
      column: assetId,
    });
  }

  String _equipColumnForCategory(String category) {
    switch (category) {
      case 'chapter_theme':
        return 'chapter_theme_override';
      case 'avatar_frame':
        return 'avatar_frame';
      case 'reel_skin':
      default:
        return 'reel_skin';
    }
  }
}

/// ---------------------------------------------------------------------
/// UI — Catalog screen
/// ---------------------------------------------------------------------

class AssetCatalogScreen extends StatefulWidget {
  final AssetCatalogRepository repository;
  final String initialCategory;

  const AssetCatalogScreen({
    super.key,
    required this.repository,
    this.initialCategory = 'reel_skin',
  });

  @override
  State<AssetCatalogScreen> createState() => _AssetCatalogScreenState();
}

class _AssetCatalogScreenState extends State<AssetCatalogScreen> {
  static const _categories = [
    ('reel_skin', 'Reel skins'),
    ('symbol_set', 'Symbol sets'),
    ('chapter_theme', 'Chapter themes'),
    ('banner_frame', 'Banner frames'),
    ('avatar_frame', 'Avatar frames'),
  ];

  static const _rarityFilters = [
    ('all', 'All'),
    ('common', 'Common'),
    ('rare', 'Rare'),
    ('epic', 'Epic'),
    ('legendary', 'Legendary'),
  ];

  late String _selectedCategory;
  String _selectedRarity = 'all';
  Future<List<GameAsset>>? _future;

  @override
  void initState() {
    super.initState();
    _selectedCategory = widget.initialCategory;
    _load();
  }

  void _load() {
    setState(() {
      _future = widget.repository.fetchCatalog(category: _selectedCategory);
    });
  }

  List<GameAsset> _applyRarityFilter(List<GameAsset> assets) {
    if (_selectedRarity == 'all') return assets;
    return assets.where((a) => a.rarity.name == _selectedRarity).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFF0D1B13),
      appBar: AppBar(
        backgroundColor: const Color(0xFF1B4332),
        elevation: 0,
        title: Text(
          'The Atlas',
          style: GoogleFonts.baloo2(
            fontWeight: FontWeight.w700,
            color: const Color(0xFFFFF6E9),
          ),
        ),
      ),
      body: Column(
        children: [
          _buildCategoryTabs(),
          _buildRarityFilterRow(),
          Expanded(
            child: FutureBuilder<List<GameAsset>>(
              future: _future,
              builder: (context, snapshot) {
                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(
                    child: CircularProgressIndicator(color: Color(0xFFFFC94D)),
                  );
                }
                if (snapshot.hasError) {
                  return Center(
                    child: Text(
                      'Could not load the atlas. Pull to retry.',
                      style: GoogleFonts.nunitoSans(
                        color: const Color(0xFFB7D8C4),
                      ),
                    ),
                  );
                }

                final assets = _applyRarityFilter(snapshot.data ?? []);
                if (assets.isEmpty) {
                  return Center(
                    child: Text(
                      'Nothing here yet.',
                      style: GoogleFonts.nunitoSans(
                        color: const Color(0xFFB7D8C4),
                      ),
                    ),
                  );
                }

                return RefreshIndicator(
                  onRefresh: () async => _load(),
                  color: const Color(0xFFFFC94D),
                  backgroundColor: const Color(0xFF1B4332),
                  child: GridView.builder(
                    padding: const EdgeInsets.all(16),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 3,
                          crossAxisSpacing: 12,
                          mainAxisSpacing: 12,
                          childAspectRatio: 0.78,
                        ),
                    itemCount: assets.length,
                    itemBuilder: (context, index) {
                      final asset = assets[index];
                      return _AssetTile(
                        asset: asset,
                        onTap: () => _handleTap(asset),
                      );
                    },
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCategoryTabs() {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        children: _categories.map((c) {
          final selected = c.$1 == _selectedCategory;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: ChoiceChip(
              label: Text(
                c.$2,
                style: GoogleFonts.nunitoSans(
                  fontWeight: FontWeight.w800,
                  fontSize: 12,
                  color: selected
                      ? const Color(0xFF1B4332)
                      : const Color(0xFFFFF6E9),
                ),
              ),
              selected: selected,
              selectedColor: const Color(0xFFFFC94D),
              backgroundColor: Colors.white.withValues(alpha: 0.08),
              onSelected: (_) {
                setState(() {
                  _selectedCategory = c.$1;
                  _future =
                      widget.repository.fetchCatalog(category: _selectedCategory);
                });
              },
            ),
          );
        }).toList(),
      ),
    );
  }

  Widget _buildRarityFilterRow() {
    return SizedBox(
      height: 36,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: _rarityFilters.map((r) {
          final selected = r.$1 == _selectedRarity;
          return Padding(
            padding: const EdgeInsets.symmetric(horizontal: 4),
            child: FilterChip(
              label: Text(
                r.$2,
                style: GoogleFonts.nunitoSans(
                  fontSize: 11,
                  fontWeight: FontWeight.w600,
                ),
              ),
              selected: selected,
              onSelected: (_) => setState(() => _selectedRarity = r.$1),
              selectedColor: const Color(0xFF6A4C93),
              backgroundColor: Colors.white.withValues(alpha: 0.06),
              labelStyle: TextStyle(
                color: selected
                    ? const Color(0xFFFFF6E9)
                    : const Color(0xFFB7D8C4),
              ),
            ),
          );
        }).toList(),
      ),
    );
  }

  void _handleTap(GameAsset asset) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!asset.owned) {
        _showLockedSheet(asset);
        return;
      }
      _showEquipSheet(asset);
    });
  }

  void _showLockedSheet(GameAsset asset) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1B4332),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              asset.displayName,
              style: GoogleFonts.baloo2(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFFFF6E9),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              'Locked — ${asset.unlockSource ?? "unlock condition unknown"}',
              style: GoogleFonts.nunitoSans(color: const Color(0xFFB7D8C4)),
            ),
          ],
        ),
      ),
    );
  }

  void _showEquipSheet(GameAsset asset) {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1B4332),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (context) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              asset.displayName,
              style: GoogleFonts.baloo2(
                fontSize: 18,
                fontWeight: FontWeight.w700,
                color: const Color(0xFFFFF6E9),
              ),
            ),
            const SizedBox(height: 16),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFFFF6B35),
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                onPressed: () async {
                  await widget.repository.equipAsset(
                    category: asset.category,
                    assetId: asset.assetId,
                  );
                  if (context.mounted) Navigator.pop(context);
                },
                child: Text(
                  'Equip',
                  style: GoogleFonts.baloo2(
                    fontWeight: FontWeight.w700,
                    color: const Color(0xFFFFF6E9),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// ---------------------------------------------------------------------
/// UI — individual asset tile
/// ---------------------------------------------------------------------

class _AssetTile extends StatelessWidget {
  final GameAsset asset;
  final VoidCallback onTap;

  const _AssetTile({required this.asset, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final color = rarityColor(asset.rarity);

    return GestureDetector(
      onTap: onTap,
      child: Opacity(
        opacity: asset.owned ? 1.0 : 0.45,
        child: Container(
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.05),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: asset.owned
                  ? color.withValues(alpha: 0.7)
                  : Colors.white24,
              width: 2,
            ),
            boxShadow: asset.owned
                ? [
                    BoxShadow(
                      color: color.withValues(alpha: 0.35),
                      blurRadius: 12,
                      spreadRadius: 1,
                    ),
                  ]
                : null,
          ),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Expanded(
                child: Center(
                  child: asset.owned
                      ? Image.network(
                          asset.assetFileUri,
                          fit: BoxFit.contain,
                          errorBuilder: (context, error, stackTrace) => Icon(
                            Icons.image_outlined,
                            color: color,
                            size: 32,
                          ),
                        )
                      : const Icon(
                          Icons.lock_outline,
                          color: Colors.white38,
                          size: 28,
                        ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 6),
                child: Column(
                  children: [
                    Text(
                      asset.displayName,
                      textAlign: TextAlign.center,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: GoogleFonts.nunitoSans(
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        color: const Color(0xFFFFF6E9),
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      rarityLabel(asset.rarity),
                      style: GoogleFonts.nunitoSans(
                        fontSize: 9,
                        fontWeight: FontWeight.w600,
                        color: color,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
