import 'package:supabase_flutter/supabase_flutter.dart';

/// Centralized configuration and initialization for the Supabase backend client.
abstract final class SupabaseConfig {
  /// The Supabase project URL for Arunivo.
  static const String url = 'https://qvuvfujzicarqefgfhnu.supabase.co';

  /// The Supabase publishable key for client-side API requests.
  static const String publishableKey =
      'sb_publishable_alt0c7DrNoH048atbhvv9g_9gH2PeMY';

  /// Initializes Supabase with project credentials.
  static Future<void> initialize() async {
    await Supabase.initialize(
      url: url,
      publishableKey: publishableKey,
    );
  }

  /// Convenience accessor for the initialized [SupabaseClient].
  static SupabaseClient get client => Supabase.instance.client;
}
