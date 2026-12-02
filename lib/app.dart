import 'dart:math';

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
/// 넘어갈 때는 로고 가운데에서 빛이 동그랗게 번지며 남색 화면이 걷히고,
/// 그 아래에서 타이틀 타일이 차례로 톡톡 놓이며, 메뉴 음악이 천천히 커진다.
class StartGate extends ConsumerStatefulWidget {
  const StartGate({super.key});

  /// 빛이 번져 화면을 다 여는 데 걸리는 시간.
  static const Duration revealTime = Duration(milliseconds: 2000);

  @override
  ConsumerState<StartGate> createState() => _StartGateState();
}

class _StartGateState extends ConsumerState<StartGate> with SingleTickerProviderStateMixin {
  late final AnimationController _reveal = AnimationController(vsync: this, duration: StartGate.revealTime)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) setState(() => _overlayGone = true);
    });
  bool _revealing = false;
  bool _overlayGone = false;

  /// 타이틀을 로고 뒤에서 미리 그려 두었는지, 그리고 그 등장 연출을 얼마나 늦출지.
  bool _titleBuilt = false;
  Duration _introDelay = Duration.zero;

  void _prepareTitle() {
    if (_titleBuilt) return;
    const lead = LogoAssembly.exitFrom - LogoAssembly.prepareFrom;
    setState(() {
      _titleBuilt = true;
      _introDelay = Duration(milliseconds: (lead * 1000).round());
    });
  }

  void _startReveal() {
    if (_revealing) return;
    setState(() {
      // 로고를 눌러 건너뛰었으면 타이틀을 지금 바로 그리고 등장시킨다.
      if (!_titleBuilt) _introDelay = Duration.zero;
      _titleBuilt = true;
      _revealing = true;
    });
    _reveal.forward();
  }

  @override
  void dispose() {
    _reveal.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final sfx = ref.read(settingsProvider).sfxVolume;
    return Stack(
      fit: StackFit.expand,
      children: [
        if (_titleBuilt) TitleScreen(musicFade: const Duration(milliseconds: 2500), introDelay: _introDelay),
        if (!_overlayGone)
          AnimatedBuilder(
            animation: _reveal,
            child: CompanyLogoSplash(
              // 효과음 크기를 따른다 (0이면 소리 없음).
              sound: sfx > 0,
              volume: (0.7 * sfx).clamp(0.0, 1.0),
              onPrepare: _prepareTitle,
              onExitStart: _startReveal,
              onDone: _startReveal,
            ),
            builder: (context, splash) {
              final k = Curves.easeOutSine.transform(_reveal.value);
              return LayoutBuilder(builder: (context, c) {
                final size = c.biggest;
                final far = size.center(Offset.zero).distance + _GlowRingPainter.ringWidth;
                final r = far * k;
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    ClipPath(clipper: _HoleClipper(r), child: splash),
                    if (_revealing) IgnorePointer(child: CustomPaint(painter: _GlowRingPainter(r, 1 - k))),
                  ],
                );
              });
            },
          ),
      ],
    );
  }
}

/// 가운데에 반지름 [r] 구멍이 뚫린 모양으로 자른다 (구멍 너머로 타이틀이 보인다).
class _HoleClipper extends CustomClipper<Path> {
  _HoleClipper(this.r);

  final double r;

  @override
  Path getClip(Size size) {
    final full = Path()..addRect(Offset.zero & size);
    if (r <= 0) return full;
    return Path.combine(
      PathOperation.difference,
      full,
      Path()..addOval(Rect.fromCircle(center: size.center(Offset.zero), radius: r)),
    );
  }

  @override
  bool shouldReclip(_HoleClipper old) => old.r != r;
}

/// 구멍 가장자리를 따라 번지는 부드러운 빛 띠.
class _GlowRingPainter extends CustomPainter {
  _GlowRingPainter(this.r, this.strength);

  static const double ringWidth = 150;
  final double r;
  final double strength;

  @override
  void paint(Canvas canvas, Size size) {
    if (strength <= 0) return;
    final c = size.center(Offset.zero);
    final outer = r + ringWidth;
    final inner = max(0.0, r - ringWidth * 0.6);
    final a = strength.clamp(0.0, 1.0);
    final glow = const Color(0xFFFFF4FA);
    final pink = const Color(0xFFFFC8DD);
    canvas.drawCircle(
      c,
      outer,
      Paint()
        ..shader = RadialGradient(
          colors: [
            glow.withValues(alpha: 0),
            glow.withValues(alpha: 0),
            glow.withValues(alpha: 0.6 * a),
            pink.withValues(alpha: 0.3 * a),
            pink.withValues(alpha: 0),
          ],
          stops: [0, inner / outer, r / outer, (r + ringWidth * 0.35) / outer, 1],
        ).createShader(Rect.fromCircle(center: c, radius: outer)),
    );
  }

  @override
  bool shouldRepaint(_GlowRingPainter old) => old.r != r || old.strength != strength;
}
