import 'dart:math' as math;

import 'package:clothify/core/config/app_mode.dart';
import 'package:clothify/core/router/app_router.dart';
import 'package:clothify/core/theme/app_theme.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/**
 * Root Material 3 application configured with GoRouter and Riverpod.
 */
class ClothifyApp extends ConsumerWidget {
  const ClothifyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);
    final appMode = ref.watch(appModeProvider);

    return MaterialApp.router(
      title: appMode == AppMode.adminWeb ? 'Clothify Admin' : 'Clothify',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: ThemeMode.system,
      routerConfig: router,
      builder: (context, child) {
        if (!kIsWeb || appMode != AppMode.customerMobile || child == null) {
          return child ?? const SizedBox.shrink();
        }
        return _MobileSimulatorFrame(child: child);
      },
    );
  }
}

class _MobileSimulatorFrame extends StatelessWidget {
  const _MobileSimulatorFrame({required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth <= 500) {
          return child;
        }
        const outerW = 410.0;
        final outerH = math.min(
          864.0,
          math.max(600.0, constraints.maxHeight - 32),
        );
        const bezelWidth = 10.0;
        final innerSize = Size(
          outerW - bezelWidth * 2,
          outerH - bezelWidth * 2,
        );
        final baseMedia = MediaQuery.of(context);

        return ColoredBox(
          color: const Color(0xFF0E0E11),
          child: Center(
            child: Container(
              width: outerW,
              height: outerH,
              decoration: BoxDecoration(
                color: const Color(0xFF18181D),
                borderRadius: BorderRadius.circular(42),
                border: Border.all(
                  color: const Color(0xFF2D2D34),
                  width: bezelWidth,
                ),
                boxShadow: const [
                  BoxShadow(
                    color: Color(0x99000000),
                    blurRadius: 48,
                    offset: Offset(0, 20),
                  ),
                ],
              ),
              child: ClipRRect(
                borderRadius: BorderRadius.circular(32),
                child: Stack(
                  children: [
                    MediaQuery(
                      data: baseMedia.copyWith(
                        size: innerSize,
                        padding: const EdgeInsets.only(top: 24, bottom: 12),
                      ),
                      child: child,
                    ),
                    Positioned(
                      top: 8,
                      left: 0,
                      right: 0,
                      child: IgnorePointer(
                        child: Center(
                          child: Container(
                            width: 84,
                            height: 14,
                            decoration: BoxDecoration(
                              color: const Color(0xFF09090B),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                    ),
                    Positioned(
                      bottom: 5,
                      left: 0,
                      right: 0,
                      child: IgnorePointer(
                        child: Center(
                          child: Container(
                            width: 110,
                            height: 4,
                            decoration: BoxDecoration(
                              color: const Color(0x66A1A1AA),
                              borderRadius: BorderRadius.circular(999),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
