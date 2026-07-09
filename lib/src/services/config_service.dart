import 'dart:convert';

import 'package:supabase_flutter/supabase_flutter.dart';

class ConfigService {
  static Future<String?> getString(String key) async {
    final client = Supabase.instance.client;
    final response = await client
        .from('remote_config')
        .select('value')
        .eq('id', key)
        .maybeSingle();

    final data = response;
    if (data == null || data['value'] == null) {
      return null;
    }

    final raw = data['value'];
    if (raw is String) {
      final decoded = jsonDecode(raw);
      return decoded?.toString();
    }
    return raw.toString();
  }

  static Future<int?> getInt(String key) async {
    final value = await getString(key);
    if (value == null) return null;
    return int.tryParse(value);
  }

  static Future<List<String>> getStringList(String key) async {
    final value = await getString(key);
    if (value == null) return const [];
    try {
      final decoded = jsonDecode(value);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
    } catch (_) {}
    return const [];
  }

  static Future<bool?> getBool(String key) async {
    final value = await getString(key);
    if (value == null) return null;
    return value.toLowerCase() == 'true';
  }

  static Future<Map<String, dynamic>?> getJson(String key) async {
    final client = Supabase.instance.client;
    final response = await client
        .from('remote_config')
        .select('value')
        .eq('id', key)
        .maybeSingle();

    final data = response;
    if (data == null || data['value'] == null) return null;
    final raw = data['value'];
    if (raw is Map<String, dynamic>) return raw;
    return null;
  }
}
