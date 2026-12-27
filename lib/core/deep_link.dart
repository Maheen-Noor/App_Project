import 'package:shared_preferences/shared_preferences.dart';

/// A parsed Talaash deep link.
///
/// Supported forms:
/// - https://talaash.microx.tech/in/`username-or-uid`
/// - https://talaash.microx.tech/u/`username-or-uid`
/// - talaash://in/`username-or-uid`
/// - talaash://profile/`username-or-uid`
/// - /in/`username-or-uid` (Flutter initial route / QR payload)
/// - https://talaash.microx.tech/opportunities
/// - https://talaash.microx.tech/gigs
/// - https://talaash.microx.tech/r/`referral-code`
class TalaashDeepLink {
  const TalaashDeepLink({required this.routeName, this.argument});

  final String routeName;
  final Object? argument;

  bool get isProfile => routeName == 'profile_link';

  String get storageValue =>
      argument == null ? routeName : '$routeName|${argument!}';

  static TalaashDeepLink? fromStorage(String? value) {
    if (value == null || value.isEmpty) return null;
    final split = value.indexOf('|');
    if (split < 0) return TalaashDeepLink(routeName: value);
    return TalaashDeepLink(
      routeName: value.substring(0, split),
      argument: value.substring(split + 1),
    );
  }
}

TalaashDeepLink? parseTalaashDeepLink(Object? raw) {
  if (raw == null) return null;
  final text = '$raw'.trim();
  if (text.isEmpty) return null;
  final uri = Uri.tryParse(text);
  if (uri == null) return null;

  final isWeb = uri.scheme == 'https' || uri.scheme == 'http';
  if (isWeb && uri.host.toLowerCase() != 'talaash.microx.tech') return null;
  if (uri.scheme.isNotEmpty &&
      !isWeb &&
      uri.scheme.toLowerCase() != 'talaash') {
    return null;
  }

  var segments = uri.pathSegments
      .map(Uri.decodeComponent)
      .where((s) => s.trim().isNotEmpty)
      .toList();

  // talaash://in/ali-raza puts "in" in host, not path.
  if (uri.scheme.toLowerCase() == 'talaash' && uri.host.isNotEmpty) {
    segments = [uri.host, ...segments];
  }
  if (segments.isEmpty) return null;

  final first = segments.first.toLowerCase();
  if ((first == 'in' || first == 'u' || first == 'profile') &&
      segments.length >= 2) {
    final identifier = segments[1].trim();
    if (identifier.isEmpty) return null;
    return TalaashDeepLink(routeName: 'profile_link', argument: identifier);
  }
  if (first == 'opportunities') {
    return const TalaashDeepLink(routeName: 'opportunities');
  }
  if (first == 'gigs' || first == 'marketplace') {
    return const TalaashDeepLink(routeName: 'marketplace');
  }
  if (first == 'r' && segments.length >= 2) {
    return TalaashDeepLink(routeName: 'referral', argument: segments[1]);
  }
  return null;
}

/// Returns the profile link carried by a QR code, or null when the
/// scanned content is not a Talaash profile link. QR codes for other
/// Talaash pages (opportunities, gigs, referral) are rejected here so
/// the scanner only ever opens profiles.
TalaashDeepLink? profileDeepLinkFromQr(Object? raw) {
  final link = parseTalaashDeepLink(raw);
  return (link != null && link.isProfile) ? link : null;
}

/// Keeps a deep link that arrived before sign-in, so the user lands
/// on the linked profile after authentication instead of losing it.
class PendingDeepLink {
  PendingDeepLink._();

  static const _key = 'pending_talaash_deep_link';
  static TalaashDeepLink? _memory;

  static Future<void> save(TalaashDeepLink link) async {
    _memory = link;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, link.storageValue);
    } catch (_) {
      // In-memory copy still covers this app session.
    }
  }

  static Future<TalaashDeepLink?> peek() async {
    if (_memory != null) return _memory;
    try {
      final prefs = await SharedPreferences.getInstance();
      _memory = TalaashDeepLink.fromStorage(prefs.getString(_key));
    } catch (_) {
      return null;
    }
    return _memory;
  }

  static Future<TalaashDeepLink?> consume() async {
    final link = await peek();
    _memory = null;
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {}
    return link;
  }
}
