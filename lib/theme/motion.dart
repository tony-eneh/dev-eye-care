import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

/// Shared motion tokens and helpers. Every animation in the app reads its
/// timing from here so the feel stays consistent, and every helper honours
/// the platform "reduce motion" setting (`MediaQuery.disableAnimationsOf`):
/// durations collapse to zero and nothing starts hidden.
///
/// Motion is limited to state changes (phase swaps, labels, dialogs, press
/// feedback). It never delays the timer, its ticks or phase notifications.
abstract final class AppMotion {
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration base = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);

  /// The single ease-out curve used for every enter / state change.
  static const Curve curve = Curves.easeOutCubic;

  /// Vertical distance (logical px) for fade + slide entrances.
  static const double slideOffset = 10;

  /// Scale applied while a button or card is held down.
  static const double pressScale = 0.98;

  /// Stagger step and cap, so long lists never crawl.
  static const Duration staggerStep = Duration(milliseconds: 50);
  static const int staggerMaxSteps = 6;

  /// Whether the user asked the platform to reduce motion.
  static bool reduced(BuildContext context) =>
      MediaQuery.maybeDisableAnimationsOf(context) ?? false;

  /// [duration], or zero when reduced motion is on.
  static Duration of(BuildContext context, Duration duration) =>
      reduced(context) ? Duration.zero : duration;

  /// Delay for the item at [index] in a staggered list, capped.
  static Duration staggerDelay(int index) =>
      staggerStep * math.min(math.max(index, 0), staggerMaxSteps);

  /// Fade + small upward slide, for AnimatedSwitcher and route transitions.
  static Widget fadeSlide(
    Animation<double> animation,
    Widget child, {
    bool slide = true,
  }) {
    final curved = CurvedAnimation(parent: animation, curve: curve);
    return FadeTransition(
      opacity: curved,
      child: slide
          ? AnimatedBuilder(
              animation: curved,
              builder: (context, child) => Transform.translate(
                offset: Offset(0, (1 - curved.value) * slideOffset),
                child: child,
              ),
              child: child,
            )
          : child,
    );
  }
}

/// One-shot entrance (fade + [AppMotion.slideOffset] slide) via
/// flutter_animate. Pass [index] for a capped stagger. Reduced motion returns
/// the widget untouched, so it is never hidden.
extension MotionEntrance on Widget {
  Widget motionEntrance(BuildContext context, {int index = 0}) {
    if (AppMotion.reduced(context)) {
      return this;
    }
    return animate(delay: AppMotion.staggerDelay(index))
        .fadeIn(duration: AppMotion.base, curve: AppMotion.curve)
        .moveY(
          begin: AppMotion.slideOffset,
          end: 0,
          duration: AppMotion.base,
          curve: AppMotion.curve,
        );
  }
}

/// AnimatedSwitcher wired to the shared tokens: cross-fade (optionally with a
/// small slide) whenever [child]'s key changes.
class MotionSwitcher extends StatelessWidget {
  const MotionSwitcher({
    super.key,
    required this.child,
    this.duration = AppMotion.base,
    this.slide = true,
    this.alignment = Alignment.centerLeft,
  });

  final Widget child;
  final Duration duration;
  final bool slide;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: AppMotion.of(context, duration),
      switchInCurve: Curves.linear,
      switchOutCurve: Curves.linear,
      transitionBuilder: (child, animation) =>
          AppMotion.fadeSlide(animation, child, slide: slide),
      layoutBuilder: (current, previous) =>
          Stack(alignment: alignment, children: [...previous, ?current]),
      child: child,
    );
  }
}

/// AnimatedSize on the shared tokens. With reduced motion the child is
/// returned as-is (AnimatedSize asserts on a zero duration).
class MotionSize extends StatelessWidget {
  const MotionSize({
    super.key,
    required this.child,
    this.duration = AppMotion.base,
    this.alignment = Alignment.topCenter,
  });

  final Widget child;
  final Duration duration;
  final AlignmentGeometry alignment;

  @override
  Widget build(BuildContext context) {
    if (AppMotion.reduced(context)) {
      return child;
    }
    return AnimatedSize(
      duration: duration,
      curve: AppMotion.curve,
      alignment: alignment,
      child: child,
    );
  }
}

/// Press feedback: scales [child] to [AppMotion.pressScale] while a pointer
/// is down. Purely visual; taps pass straight through.
class PressScale extends StatefulWidget {
  const PressScale({super.key, required this.child});

  final Widget child;

  @override
  State<PressScale> createState() => _PressScaleState();
}

class _PressScaleState extends State<PressScale> {
  bool _pressed = false;

  void _set(bool value) {
    if (_pressed != value) {
      setState(() => _pressed = value);
    }
  }

  @override
  Widget build(BuildContext context) {
    final reduced = AppMotion.reduced(context);
    return Listener(
      onPointerDown: (_) => _set(true),
      onPointerUp: (_) => _set(false),
      onPointerCancel: (_) => _set(false),
      child: AnimatedScale(
        scale: _pressed && !reduced ? AppMotion.pressScale : 1,
        duration: reduced ? Duration.zero : AppMotion.fast,
        curve: AppMotion.curve,
        child: widget.child,
      ),
    );
  }
}

/// Route transition used on every platform: fade + small slide on enter.
/// Reduced motion shows the new page at once.
class AppPageTransitionsBuilder extends PageTransitionsBuilder {
  const AppPageTransitionsBuilder();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    if (AppMotion.reduced(context)) {
      return child;
    }
    return AppMotion.fadeSlide(animation, child);
  }
}

const PageTransitionsTheme appPageTransitionsTheme = PageTransitionsTheme(
  builders: <TargetPlatform, PageTransitionsBuilder>{
    TargetPlatform.android: AppPageTransitionsBuilder(),
    TargetPlatform.iOS: AppPageTransitionsBuilder(),
    TargetPlatform.linux: AppPageTransitionsBuilder(),
    TargetPlatform.macOS: AppPageTransitionsBuilder(),
    TargetPlatform.windows: AppPageTransitionsBuilder(),
    TargetPlatform.fuchsia: AppPageTransitionsBuilder(),
  },
);

/// showDialog replacement with the shared fade + scale (0.98 -> 1) entrance.
Future<T?> showAppDialog<T>({
  required BuildContext context,
  required WidgetBuilder builder,
  bool barrierDismissible = true,
}) {
  final themes = InheritedTheme.capture(
    from: context,
    to: Navigator.of(context).context,
  );
  return showGeneralDialog<T>(
    context: context,
    barrierDismissible: barrierDismissible,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    barrierColor: Colors.black54,
    transitionDuration: AppMotion.of(context, AppMotion.base),
    pageBuilder: (dialogContext, _, _) =>
        themes.wrap(Builder(builder: builder)),
    transitionBuilder: (context, animation, _, child) {
      final curved = CurvedAnimation(parent: animation, curve: AppMotion.curve);
      return FadeTransition(
        opacity: curved,
        child: ScaleTransition(
          scale: Tween<double>(
            begin: AppMotion.pressScale,
            end: 1,
          ).animate(curved),
          child: child,
        ),
      );
    },
  );
}
