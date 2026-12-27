import 'package:flutter_test/flutter_test.dart';
import 'package:talaash_app/core/deep_link.dart';

void main() {
  group('Talaash deep links', () {
    test('parses public profile URLs', () {
      for (final raw in [
        'https://talaash.microx.tech/in/ali-raza',
        'https://talaash.microx.tech/u/ali-raza',
        'talaash://in/ali-raza',
        'talaash://profile/ali-raza',
        '/in/ali-raza',
      ]) {
        final link = parseTalaashDeepLink(raw);
        expect(link?.routeName, 'profile_link', reason: raw);
        expect(link?.argument, 'ali-raza', reason: raw);
      }
    });

    test('parses opportunities, gigs and referral links', () {
      expect(
        parseTalaashDeepLink(
          'https://talaash.microx.tech/opportunities',
        )?.routeName,
        'opportunities',
      );
      expect(
        parseTalaashDeepLink('https://talaash.microx.tech/gigs')?.routeName,
        'marketplace',
      );
      final referral = parseTalaashDeepLink(
        'https://talaash.microx.tech/r/ABC123',
      );
      expect(referral?.routeName, 'referral');
      expect(referral?.argument, 'ABC123');
    });

    test('rejects other hosts and unknown paths', () {
      expect(parseTalaashDeepLink('https://example.com/in/ali'), isNull);
      expect(
        parseTalaashDeepLink('https://talaash.microx.tech/unknown'),
        isNull,
      );
      expect(parseTalaashDeepLink('not a link'), isNull);
    });

    test('pending link survives storage round-trip', () {
      const link = TalaashDeepLink(
        routeName: 'profile_link',
        argument: 'ali-raza',
      );
      final restored = TalaashDeepLink.fromStorage(link.storageValue);
      expect(restored?.routeName, 'profile_link');
      expect(restored?.argument, 'ali-raza');
    });
  });
}
