import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:spinora/models/asset_catalog_screen.dart';

class MarketplaceScreen extends StatelessWidget {
  const MarketplaceScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return AssetCatalogScreen(
      repository: AssetCatalogRepository(Supabase.instance.client),
      initialCategory: 'reel_skin',
    );
  }
}
