import 'package:supabase_flutter/supabase_flutter.dart';

/// Supabase wrapper for Auth + Notes CRUD.
///
/// Photo / Storage features were removed to keep the project simple and
/// fully compatible with Flutter Web.
class SupabaseService {
  SupabaseService._();

  static final SupabaseClient client = Supabase.instance.client;
  static const String exhibitsTable = 'exhibits';

  // ---------- Auth ----------
  static User? get currentUser => client.auth.currentUser;

  static Future<AuthResponse> signUp({
    required String email,
    required String password,
    required String fullName,
  }) async {
    return client.auth.signUp(
      email: email,
      password: password,
      data: {'full_name': fullName},
    );
  }

  static Future<AuthResponse> signIn({
    required String email,
    required String password,
  }) async {
    return client.auth.signInWithPassword(email: email, password: password);
  }

  static Future<void> signOut() async {
    await client.auth.signOut();
  }

  static Future<void> resetPassword(String email) async {
    await client.auth.resetPasswordForEmail(email);
  }

  // ---------- CRUD (Exhibits / Notes) ----------
  static Stream<List<Map<String, dynamic>>> streamMyExhibits() {
    final user = currentUser;
    if (user == null) return const Stream.empty();

    return client
        .from(exhibitsTable)
        .stream(primaryKey: ['id'])
        .eq('user_id', user.id)
        .order('created_at', ascending: false);
  }

  static Future<void> createExhibit({
    required String title,
    required String whatHappened,
    required String whatChanged,
    required String lesson,
    required String tag,
  }) async {
    final user = currentUser;
    if (user == null) throw AuthException('Not authenticated');

    await client.from(exhibitsTable).insert({
      'user_id': user.id,
      'title': title,
      'what_happened': whatHappened,
      'what_changed': whatChanged,
      'lesson': lesson,
      'tag': tag,
      // Keep column for backward compatibility; always null in this version
      'photo_url': null,
    });
  }

  static Future<void> updateExhibit({
    required String id,
    required String title,
    required String whatHappened,
    required String whatChanged,
    required String lesson,
    required String tag,
  }) async {
    final user = currentUser;
    if (user == null) throw AuthException('Not authenticated');

    await client
        .from(exhibitsTable)
        .update({
          'title': title,
          'what_happened': whatHappened,
          'what_changed': whatChanged,
          'lesson': lesson,
          'tag': tag,
          'photo_url': null,
          'updated_at': DateTime.now().toIso8601String(),
        })
        .eq('id', id)
        .eq('user_id', user.id);
  }

  static Future<void> deleteExhibit({
    required String id,
  }) async {
    final user = currentUser;
    if (user == null) throw AuthException('Not authenticated');

    await client.from(exhibitsTable).delete().eq('id', id).eq('user_id', user.id);
  }
}
