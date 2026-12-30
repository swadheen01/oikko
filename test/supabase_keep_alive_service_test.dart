import 'package:flutter_test/flutter_test.dart';
import 'package:oikko/core/services/supabase_keep_alive_service.dart';

void main() {
  final now = DateTime.utc(2026, 12, 31, 12);

  test('is due when never pinged or a full day has passed', () {
    expect(SupabaseKeepAliveService.isDue(null, now), isTrue);
    expect(
      SupabaseKeepAliveService.isDue(now.subtract(const Duration(days: 1)), now),
      isTrue,
    );
  });

  test('is not due again within a day', () {
    expect(
      SupabaseKeepAliveService.isDue(now.subtract(const Duration(hours: 23)), now),
      isFalse,
    );
  });

  test('is due when the stored time is in the future', () {
    expect(
      SupabaseKeepAliveService.isDue(now.add(const Duration(days: 30)), now),
      isTrue,
    );
  });
}
