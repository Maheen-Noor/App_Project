import 'package:flutter_test/flutter_test.dart';
import 'package:talaash_app/core/deep_link.dart';

void main() {
  group('Profile QR codes', () {
    test('accepts Talaash profile links in every supported form', () {
      for (final raw in [
        'https://talaash.microx.tech/in/ali-raza',
        'https://talaash.microx.tech/u/ali-raza',
        'talaash://in/ali-raza',
        'talaash://profile/ali-raza',
        '/in/ali-raza',
      ]) {
        final link = profileDeepLinkFromQr(raw);
        expect(link?.routeName, 'profile_link', reason: raw);
        expect(link?.argument, 'ali-raza', reason: raw);
      }
    });

    test('rejects non-profile Talaash links', () {
      expect(
        profileDeepLinkFromQr('https://talaash.microx.tech/opportunities'),
        isNull,
      );
      expect(profileDeepLinkFromQr('https://talaash.microx.tech/gigs'), isNull);
      expect(
        profileDeepLinkFromQr('https://talaash.microx.tech/r/ABC123'),
        isNull,
      );
    });

    test('rejects foreign and malformed QR content', () {
      expect(profileDeepLinkFromQr('https://example.com/in/ali'), isNull);
      expect(profileDeepLinkFromQr('WIFI:T:WPA;S:home;P:secret;;'), isNull);
      expect(profileDeepLinkFromQr(''), isNull);
      expect(profileDeepLinkFromQr(null), isNull);
    });
  });
}
