import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'audio/audio_engine.dart';
import 'core/storage.dart';
import 'core/theme.dart';
import 'ui/screens/title_screen.dart';
import 'ui/widgets/layout.dart';
import 'ui/widgets/logo_splash.dart';

class SymmetryRushApp extends ConsumerWidget {
  const SymmetryRushApp({super.key, this.showLogo = false});

  /// 앱을 켤 때 로고 화면을 먼저 보여 줄지 (실제 앱만 켬, 테스트는 바로 타이틀).
  final bool showLogo;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return MaterialApp(
      title: 'Symmetry Rush',
      debugShowCheckedModeBanner: false,
      theme: buildTheme(),
      // 웹은 첫 터치 이후에만 소리를 낼 수 있어서, 어떤 터치든 오디오를 깨운다.
      builder: (context, child) => OrientationPolicy(
        child: Listener(
          behavior: HitTestBehavior.translucent,
          onPointerDown: (_) => ref.read(audioProvider).unlock(),
          child: child,
        ),
      ),
      home: showLogo ? const StartGate() : const TitleScreen(),
    );
  }
}

/// 앱을 켜면 로고(조각 맞춤 + 윙크)를 한 번 보여 주고 타이틀로 넘어간다.
class StartGate extends ConsumerStatefulWidget {
  const StartGate({super.key});

  @override
  ConsumerState<StartGate> createState() => _StartGateState();
}

class _StartGateState extends ConsumerState<StartGate> {
  bool _logoDone = false;

  @override
  Widget build(BuildContext context) {
    final sfx = ref.read(settingsProvider).sfxVolume;
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _logoDone
          ? const TitleScreen()
          : CompanyLogoSplash(
              // 효과음 크기를 따른다 (0이면 소리 없음).
              sound: sfx > 0,
              volume: (0.7 * sfx).clamp(0.0, 1.0),
              onDone: () => setState(() => _logoDone = true),
            ),
    );
  }
}
