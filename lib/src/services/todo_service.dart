import 'package:supabase_flutter/supabase_flutter.dart';

class TodoService {
  static const _table = 'todos';

  static Future<List<Map<String, dynamic>>> fetchTodos() async {
    final response = await Supabase.instance.client
        .from(_table)
        .select()
        .order('created_at', ascending: false);

    return List<Map<String, dynamic>>.from(response);
  }

  static Future<void> addTodo(String name) async {
    await Supabase.instance.client.from(_table).insert({
      'name': name,
    });
  }
}
