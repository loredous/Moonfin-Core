import 'dart:async';

import 'package:flutter/material.dart';
import 'package:get_it/get_it.dart';
import 'package:moonfin_design/moonfin_design.dart';

import '../../preference/preference_constants.dart';
import '../../preference/user_preferences.dart';
import '../../util/clock_format.dart';
import '../../util/platform_detection.dart';

/// The clock pinned to the top right of the screen when Clock Position is set
/// to it. It reads Clock Display, Clock Position and the 24-hour setting
/// itself, and draws nothing when the clock belongs elsewhere or is off.
class TopRightClock extends StatefulWidget {
  const TopRightClock({super.key});

  /// Whether the menu clock is pinned to the top right instead of drawn by the
  /// sidebar. TV and desktop only: the phone layout has no room for it, and the
  /// top bar already keeps its clock at the right end.
  static bool isPinned(UserPreferences prefs) =>
      !PlatformDetection.useMobileUi &&
      prefs.get(UserPreferences.clockBehavior) != ClockBehavior.never &&
      prefs.get(UserPreferences.clockPosition) == ClockPosition.topRight;

  @override
  State<TopRightClock> createState() => _TopRightClockState();
}

class _TopRightClockState extends State<TopRightClock> {
  final _prefs = GetIt.instance<UserPreferences>();
  Timer? _timer;
  String _time = '';
  bool _pinned = false;

  @override
  void initState() {
    super.initState();
    _prefs.addListener(_onPrefsChanged);
    _onPrefsChanged();
  }

  @override
  void dispose() {
    _prefs.removeListener(_onPrefsChanged);
    _timer?.cancel();
    super.dispose();
  }

  void _onPrefsChanged() {
    final pinned = TopRightClock.isPinned(_prefs);
    if (pinned && _timer == null) {
      // Same cadence as the top bar's clock.
      _timer = Timer.periodic(const Duration(seconds: 30), (_) => _tick());
    } else if (!pinned) {
      _timer?.cancel();
      _timer = null;
    }
    _pinned = pinned;
    _tick(force: true);
  }

  void _tick({bool force = false}) {
    if (!mounted) return;
    final time = formatClockTime(
      DateTime.now(),
      use24Hour: _prefs.get(UserPreferences.use24HourClock),
    );
    if (force || time != _time) setState(() => _time = time);
  }

  @override
  Widget build(BuildContext context) {
    if (!_pinned) return const SizedBox.shrink();
    final glow = ThemeRegistry.active.textGlow;
    return IgnorePointer(
      child: Text(
        _time,
        textDirection: TextDirection.ltr,
        style: TextStyle(
          // Matches the top bar's clock.
          color: ThemeRegistry.active.id == ThemeRegistry.neonPulseId
              ? AppColorScheme.onSurface
              : Colors.white.withValues(alpha: 0.9),
          fontSize: 22,
          fontWeight: FontWeight.w500,
          // Unlike the top bar there's no bar behind it, so it keeps a shadow
          // to stay readable over bright artwork.
          shadows: glow.isEmpty
              ? const [Shadow(color: Colors.black54, blurRadius: 6)]
              : glow,
        ),
      ),
    );
  }
}
