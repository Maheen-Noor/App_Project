import 'dart:async';

import 'package:flutter/material.dart';

import '../../../core/router.dart';
import '../../../data/store.dart';
import '../../../shared/widgets/pieces.dart';
import '../../../shared/widgets/states.dart';

/// Resolves a profile deep link / QR payload identifier (username
/// or uid) to the real member profile. Waits briefly for the live
/// member directory to arrive, then opens the exact profile — it
/// never substitutes a different person.
class ProfileDeepLinkPage extends StatefulWidget {
  const ProfileDeepLinkPage({super.key});

  @override
  State<ProfileDeepLinkPage> createState() => _ProfileDeepLinkPageState();
}

class _ProfileDeepLinkPageState extends State<ProfileDeepLinkPage> {
  Timer? _timer;
  bool _resolved = false;
  bool _timedOut = false;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  bool _tryResolve(TalaashStore store, String identifier) {
    if (_resolved) return true;
    final id = identifier.trim().toLowerCase();
    if (id.isEmpty) return false;

    if (store.uid == identifier ||
        (store.username.isNotEmpty && store.username.toLowerCase() == id)) {
      _resolved = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) Nav.replace(context, 'my_profile');
      });
      return true;
    }

    for (final member in store.members) {
      if (member.uid == identifier ||
          (member.username.isNotEmpty && member.username.toLowerCase() == id)) {
        _resolved = true;
        store.activeMemberId = member.id;
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            Nav.replace(
              context,
              member.role == 'client' ? 'company_page' : 'talent_profile',
            );
          }
        });
        return true;
      }
    }
    return false;
  }

  @override
  Widget build(BuildContext context) {
    final identifier = '${ModalRoute.of(context)?.settings.arguments ?? ''}';
    final store = TalaashScope.of(context);
    if (!_tryResolve(store, identifier) && !_timedOut) {
      _timer ??= Timer(const Duration(seconds: 8), () {
        if (mounted) setState(() => _timedOut = true);
      });
    }

    return TPage(
      title: _timedOut ? 'Profile not found' : 'Opening profile',
      subtitle: _timedOut
          ? 'This profile link may no longer be available.'
          : 'Finding this Talaash profile for you.',
      tag: 'TALAASH / PROFILE LINK',
      children: [
        if (_timedOut)
          EmptyState(
            icon: Icons.person_search_outlined,
            title: 'Profile not found',
            message:
                'Check the link or QR code and try again, or browse people on Talaash.',
            ctaLabel: 'Discover people',
            onCta: () => Nav.replace(context, 'people_discovery'),
          )
        else
          const Center(
            child: Padding(
              padding: EdgeInsets.symmetric(vertical: 36),
              child: CircularProgressIndicator(),
            ),
          ),
      ],
    );
  }
}
