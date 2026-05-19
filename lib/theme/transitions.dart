import 'package:flutter/material.dart';

/// Uygulama genelinde tutarlı sayfa geçiş animasyonları.
class AppRoute {
  AppRoute._();

  /// Sağdan sola kayma + hafif solma — ana navigasyon için.
  static Route<T> slide<T>(Widget page) => _SlideRoute(page: page);

  /// Büyüme + solma — detay sayfaları için.
  static Route<T> fadeScale<T>(Widget page) => _FadeScaleRoute(page: page);

  /// Sadece solma — tam sayfa geçişler için (login → home).
  static Route<T> fade<T>(Widget page) => _FadeRoute(page: page);
}

// ── Slide ────────────────────────────────────────────────────────────────────

class _SlideRoute<T> extends PageRouteBuilder<T> {
  _SlideRoute({required Widget page})
      : super(
          pageBuilder: (_, __, ___) => page,
          transitionDuration: const Duration(milliseconds: 420),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (_, animation, secondaryAnimation, child) {
            final forward = Tween<Offset>(
              begin: const Offset(1.0, 0),
              end: Offset.zero,
            ).animate(CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutQuint,
              reverseCurve: Curves.easeInQuint,
            ));

            final backward = Tween<Offset>(
              begin: Offset.zero,
              end: const Offset(-0.15, 0),
            ).animate(CurvedAnimation(
              parent: secondaryAnimation,
              curve: Curves.easeOutQuint,
            ));

            final opacity = Tween<double>(begin: 0, end: 1).animate(
              CurvedAnimation(
                parent: animation,
                curve: const Interval(0, 0.4, curve: Curves.easeIn),
              ),
            );

            return SlideTransition(
              position: backward,
              child: SlideTransition(
                position: forward,
                child: FadeTransition(opacity: opacity, child: child),
              ),
            );
          },
        );
}

// ── FadeScale ────────────────────────────────────────────────────────────────

class _FadeScaleRoute<T> extends PageRouteBuilder<T> {
  _FadeScaleRoute({required Widget page})
      : super(
          pageBuilder: (_, __, ___) => page,
          transitionDuration: const Duration(milliseconds: 380),
          reverseTransitionDuration: const Duration(milliseconds: 280),
          transitionsBuilder: (_, animation, __, child) {
            final curved = CurvedAnimation(
              parent: animation,
              curve: Curves.easeOutCubic,
              reverseCurve: Curves.easeInCubic,
            );
            return FadeTransition(
              opacity: curved,
              child: ScaleTransition(
                scale: Tween<double>(begin: 0.93, end: 1).animate(curved),
                child: child,
              ),
            );
          },
        );
}

// ── Fade ─────────────────────────────────────────────────────────────────────

class _FadeRoute<T> extends PageRouteBuilder<T> {
  _FadeRoute({required Widget page})
      : super(
          pageBuilder: (_, __, ___) => page,
          transitionDuration: const Duration(milliseconds: 450),
          reverseTransitionDuration: const Duration(milliseconds: 300),
          transitionsBuilder: (_, animation, __, child) => FadeTransition(
            opacity: CurvedAnimation(
              parent: animation,
              curve: Curves.easeInOut,
            ),
            child: child,
          ),
        );
}
