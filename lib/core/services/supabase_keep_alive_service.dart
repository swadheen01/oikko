import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// Keeps the free-tier Supabase project from being paused for inactivity
/// (it pauses after about 7 days without traffic, which would take profile
/// photos and push notifications down).
///
/// Backs up the scheduled GitHub workflow (.github/workflows/keep-alive.yml),
/// which GitHub disables after 60 days without repo activity. Touches the
/// same `keep_alive` row, set up by supabase/keep_alive.sql.
class SupabaseKeepAliveService {
  SupabaseKeepAliveService._();

  static const _lastPingKey = 'supabase_keep_alive_last_ping';
  static const _interval = Duration(days: 1);

  /// Sends at most one successful ping per device per day. Never throws:
  /// being offline must not affect app startup, and a failed ping is not
  /// recorded, so the next launch tries again.
  static Future<void> pingIfDue() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final now = DateTime.now().toUtc();
      final last = DateTime.tryParse(prefs.getString(_lastPingKey) ?? '');
      if (!isDue(last, now)) return;

      await Supabase.instance.client
          .from('keep_alive')
          .update({'updated_at': now.toIso8601String()})
          .eq('id', 1)
          .timeout(const Duration(seconds: 15));
      await prefs.setString(_lastPingKey, now.toIso8601String());
    } catch (e) {
      debugPrint('Supabase keep-alive ping failed: $e');
    }
  }

  /// A [last] in the future means the device clock was moved back; treat it
  /// as due rather than going silent until that date arrives.
  @visibleForTesting
  static bool isDue(DateTime? last, DateTime now) =>
      last == null || last.isAfter(now) || now.difference(last) >= _interval;
}
