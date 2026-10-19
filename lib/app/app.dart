import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../core/theme/app_theme.dart';
import 'router.dart';

class JelajahApp extends ConsumerWidget {
  const JelajahApp({super.key, this.recordingMode = false});

  final bool recordingMode;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final router = ref.watch(appRouterProvider);

    return MaterialApp.router(
      title: 'Jelajah Nusantara',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      routerConfig: router,
      builder: recordingMode ? _buildRecordingViewport : null,
    );
  }

  Widget _buildRecordingViewport(BuildContext context, Widget? child) {
    final mediaQuery = MediaQuery.of(
      context,
    ).copyWith(size: const Size(393, 852));
    return SizedBox.expand(
      child: ColoredBox(
        color: const Color(0xFF11121B),
        child: FittedBox(
          fit: BoxFit.contain,
          child: SizedBox(
            width: 393,
            height: 852,
            child: ClipRect(
              child: MediaQuery(
                data: mediaQuery,
                child: child ?? const SizedBox.shrink(),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
