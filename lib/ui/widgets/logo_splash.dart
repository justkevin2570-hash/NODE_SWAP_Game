import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:flutter/scheduler.dart';

import '../../core/l10n.dart';

// 만든 곳 로고 화면(조각 맞춤 + 윙크). 국보도감 앱(treasure-guide)의
// lib/features/intro/company_logo.dart 와 같은 그림·시간표를 그대로 옮겼다.

/// 로고 화면 바탕(먹빛 남색). 안드로이드 시작 화면 바탕색과 같다.
const Color kLogoSky = Color(0xFF20242F);

/// 찡긋 소리.
const String kWinkSound = 'audio/sfx/wink.m4a';

/// 시험 중인가(시험에서는 소리를 내지 않고 기다리지도 않는다).
bool get _inTest =>
    WidgetsBinding.instance.runtimeType.toString().contains('Test');

/// 화면이 매끄럽게 [count]번 연달아(각 [frameMs] 안) 그려질 때까지 기다린다(최대 [maxMs]).
/// 앱을 켠 직후엔 화면이 바빠 첫 장면이 건너뛰어지기 쉬워서, 연출 전에 부른다.
Future<void> waitForSteadyFrames({
  int count = 3,
  int frameMs = 40,
  int maxMs = 900,
}) async {
  if (_inTest) return;
  final sw = Stopwatch()..start();
  var last = Duration.zero;
  var smooth = 0;
  while (smooth < count && sw.elapsedMilliseconds < maxMs) {
    final c = Completer<void>();
    SchedulerBinding.instance.scheduleFrameCallback((_) => c.complete());
    SchedulerBinding.instance.scheduleFrame();
    await c.future;
    final now = sw.elapsed;
    smooth = now - last < Duration(milliseconds: frameMs) ? smooth + 1 : 0;
    last = now;
  }
}

/// 만든 곳 로고(웃는 얼굴 ^^ + ㄴ). 받은 64px 로고의 윤곽을 따라 64×64 좌표의 채운 도형 세 개
/// (입, 오른쪽 눈, 왼쪽 눈)로 다시 그렸다. 원본과 겹침(IoU) 99%(경계 흐림까지 따지면 95.3%) — 앱에서 그린 결과로 잼.
/// 어느 크기로 그려도 깨지지 않는다. 좌표를 다시 만들려면 원본 PNG 를 윤곽 추적한다
/// (16배 키움 → 살짝 흐림 → 절반 문턱 → 윤곽 → 다듬기 → 윤곽을 매끄럽게 유지하면서 원본과 겹침이 커지게 조정).
class CompanyLogoPainter extends CustomPainter {
  const CompanyLogoPainter({required this.color});

  final Color color;

  static const List<List<Offset>> shapes = <List<Offset>>[
    <Offset>[
      Offset(16.85, 32.79),
      Offset(16.51, 33.30),
      Offset(16.24, 33.85),
      Offset(16.06, 34.43),
      Offset(15.96, 35.03),
      Offset(15.90, 35.63),
      Offset(15.89, 36.24),
      Offset(15.89, 36.84),
      Offset(15.89, 37.45),
      Offset(15.89, 38.05),
      Offset(15.89, 38.65),
      Offset(15.89, 39.26),
      Offset(15.89, 39.86),
      Offset(15.89, 40.46),
      Offset(15.89, 41.06),
      Offset(15.89, 41.67),
      Offset(15.89, 42.27),
      Offset(15.89, 42.87),
      Offset(15.90, 43.48),
      Offset(15.90, 44.08),
      Offset(15.91, 44.68),
      Offset(15.94, 45.29),
      Offset(15.98, 45.89),
      Offset(16.03, 46.49),
      Offset(16.10, 47.09),
      Offset(16.19, 47.68),
      Offset(16.33, 48.27),
      Offset(16.49, 48.85),
      Offset(16.66, 49.43),
      Offset(16.84, 50.00),
      Offset(17.05, 50.57),
      Offset(17.29, 51.12),
      Offset(17.55, 51.66),
      Offset(17.83, 52.19),
      Offset(18.15, 52.71),
      Offset(18.48, 53.21),
      Offset(18.83, 53.70),
      Offset(19.20, 54.18),
      Offset(19.59, 54.64),
      Offset(20.01, 55.08),
      Offset(20.44, 55.50),
      Offset(20.89, 55.90),
      Offset(21.36, 56.28),
      Offset(21.85, 56.63),
      Offset(22.36, 56.96),
      Offset(22.88, 57.26),
      Offset(23.42, 57.53),
      Offset(23.97, 57.78),
      Offset(24.54, 57.98),
      Offset(25.11, 58.16),
      Offset(25.69, 58.32),
      Offset(26.27, 58.46),
      Offset(26.86, 58.56),
      Offset(27.46, 58.63),
      Offset(28.06, 58.67),
      Offset(28.65, 58.69),
      Offset(29.26, 58.69),
      Offset(29.86, 58.69),
      Offset(30.46, 58.70),
      Offset(31.06, 58.70),
      Offset(31.67, 58.71),
      Offset(32.27, 58.71),
      Offset(32.87, 58.72),
      Offset(33.48, 58.72),
      Offset(34.08, 58.72),
      Offset(34.68, 58.71),
      Offset(35.28, 58.70),
      Offset(35.89, 58.70),
      Offset(36.49, 58.69),
      Offset(37.09, 58.67),
      Offset(37.70, 58.67),
      Offset(38.30, 58.66),
      Offset(38.90, 58.66),
      Offset(39.51, 58.66),
      Offset(40.11, 58.66),
      Offset(40.71, 58.68),
      Offset(41.31, 58.69),
      Offset(41.92, 58.72),
      Offset(42.52, 58.74),
      Offset(43.12, 58.76),
      Offset(43.72, 58.76),
      Offset(44.32, 58.71),
      Offset(44.91, 58.59),
      Offset(45.48, 58.38),
      Offset(46.01, 58.08),
      Offset(46.49, 57.70),
      Offset(46.90, 57.24),
      Offset(47.23, 56.72),
      Offset(47.46, 56.15),
      Offset(47.58, 55.54),
      Offset(47.59, 54.92),
      Offset(47.48, 54.31),
      Offset(47.25, 53.74),
      Offset(46.93, 53.22),
      Offset(46.52, 52.76),
      Offset(46.04, 52.38),
      Offset(45.49, 52.10),
      Offset(44.91, 51.92),
      Offset(44.31, 51.82),
      Offset(43.71, 51.77),
      Offset(43.10, 51.75),
      Offset(42.50, 51.75),
      Offset(41.90, 51.75),
      Offset(41.29, 51.76),
      Offset(40.69, 51.76),
      Offset(40.09, 51.76),
      Offset(39.49, 51.76),
      Offset(38.88, 51.76),
      Offset(38.28, 51.76),
      Offset(37.68, 51.76),
      Offset(37.07, 51.76),
      Offset(36.47, 51.75),
      Offset(35.87, 51.75),
      Offset(35.27, 51.75),
      Offset(34.66, 51.75),
      Offset(34.06, 51.75),
      Offset(33.46, 51.75),
      Offset(32.85, 51.76),
      Offset(32.25, 51.76),
      Offset(31.65, 51.77),
      Offset(31.05, 51.78),
      Offset(30.44, 51.78),
      Offset(29.84, 51.74),
      Offset(29.24, 51.65),
      Offset(28.65, 51.50),
      Offset(28.08, 51.31),
      Offset(27.52, 51.06),
      Offset(26.98, 50.77),
      Offset(26.47, 50.44),
      Offset(25.99, 50.05),
      Offset(25.54, 49.63),
      Offset(25.13, 49.18),
      Offset(24.76, 48.69),
      Offset(24.43, 48.17),
      Offset(24.15, 47.63),
      Offset(23.92, 47.06),
      Offset(23.75, 46.48),
      Offset(23.62, 45.88),
      Offset(23.53, 45.28),
      Offset(23.47, 44.68),
      Offset(23.43, 44.08),
      Offset(23.41, 43.47),
      Offset(23.41, 42.87),
      Offset(23.41, 42.27),
      Offset(23.41, 41.67),
      Offset(23.41, 41.06),
      Offset(23.41, 40.46),
      Offset(23.41, 39.86),
      Offset(23.42, 39.25),
      Offset(23.43, 38.65),
      Offset(23.44, 38.05),
      Offset(23.45, 37.44),
      Offset(23.47, 36.84),
      Offset(23.48, 36.24),
      Offset(23.49, 35.63),
      Offset(23.48, 35.03),
      Offset(23.41, 34.42),
      Offset(23.27, 33.83),
      Offset(23.04, 33.26),
      Offset(22.71, 32.74),
      Offset(22.30, 32.28),
      Offset(21.81, 31.90),
      Offset(21.27, 31.61),
      Offset(20.68, 31.41),
      Offset(20.08, 31.32),
      Offset(19.46, 31.33),
      Offset(18.86, 31.45),
      Offset(18.28, 31.67),
      Offset(17.75, 31.97),
      Offset(17.27, 32.35),
    ],
    <Offset>[
      Offset(46.46, 6.41),
      Offset(46.00, 6.79),
      Offset(45.58, 7.22),
      Offset(45.20, 7.69),
      Offset(44.85, 8.18),
      Offset(44.53, 8.68),
      Offset(44.22, 9.20),
      Offset(43.93, 9.72),
      Offset(43.64, 10.25),
      Offset(43.35, 10.78),
      Offset(43.06, 11.31),
      Offset(42.77, 11.83),
      Offset(42.48, 12.36),
      Offset(42.19, 12.89),
      Offset(41.90, 13.42),
      Offset(41.61, 13.94),
      Offset(41.32, 14.47),
      Offset(41.03, 15.00),
      Offset(40.74, 15.53),
      Offset(40.46, 16.06),
      Offset(40.17, 16.59),
      Offset(39.88, 17.12),
      Offset(39.59, 17.64),
      Offset(39.30, 18.17),
      Offset(39.00, 18.69),
      Offset(38.71, 19.22),
      Offset(38.40, 19.74),
      Offset(38.10, 20.26),
      Offset(37.79, 20.77),
      Offset(37.48, 21.29),
      Offset(37.19, 21.82),
      Offset(36.93, 22.37),
      Offset(36.73, 22.95),
      Offset(36.62, 23.55),
      Offset(36.60, 24.17),
      Offset(36.69, 24.79),
      Offset(36.88, 25.38),
      Offset(37.19, 25.94),
      Offset(37.60, 26.42),
      Offset(38.10, 26.82),
      Offset(38.67, 27.10),
      Offset(39.30, 27.24),
      Offset(39.94, 27.23),
      Offset(40.55, 27.07),
      Offset(41.11, 26.78),
      Offset(41.60, 26.39),
      Offset(42.02, 25.93),
      Offset(42.38, 25.44),
      Offset(42.70, 24.92),
      Offset(43.00, 24.39),
      Offset(43.28, 23.86),
      Offset(43.56, 23.33),
      Offset(43.84, 22.79),
      Offset(44.12, 22.26),
      Offset(44.40, 21.73),
      Offset(44.68, 21.19),
      Offset(44.96, 20.66),
      Offset(45.24, 20.13),
      Offset(45.52, 19.59),
      Offset(45.79, 19.06),
      Offset(46.07, 18.52),
      Offset(46.34, 17.99),
      Offset(46.62, 17.45),
      Offset(46.90, 16.92),
      Offset(47.18, 16.38),
      Offset(47.47, 15.85),
      Offset(47.78, 15.32),
      Offset(48.13, 14.82),
      Offset(48.56, 14.37),
      Offset(49.08, 14.03),
      Offset(49.68, 13.88),
      Offset(50.29, 13.99),
      Offset(50.81, 14.32),
      Offset(51.23, 14.77),
      Offset(51.58, 15.27),
      Offset(51.89, 15.79),
      Offset(52.18, 16.32),
      Offset(52.46, 16.85),
      Offset(52.75, 17.38),
      Offset(53.04, 17.91),
      Offset(53.32, 18.44),
      Offset(53.61, 18.97),
      Offset(53.90, 19.50),
      Offset(54.19, 20.03),
      Offset(54.47, 20.56),
      Offset(54.75, 21.09),
      Offset(55.02, 21.63),
      Offset(55.30, 22.17),
      Offset(55.57, 22.70),
      Offset(55.83, 23.24),
      Offset(56.10, 23.78),
      Offset(56.38, 24.32),
      Offset(56.67, 24.85),
      Offset(56.98, 25.37),
      Offset(57.33, 25.87),
      Offset(57.74, 26.32),
      Offset(58.23, 26.71),
      Offset(58.78, 26.99),
      Offset(59.38, 27.15),
      Offset(60.01, 27.16),
      Offset(60.61, 27.02),
      Offset(61.17, 26.76),
      Offset(61.66, 26.38),
      Offset(62.06, 25.92),
      Offset(62.38, 25.40),
      Offset(62.60, 24.84),
      Offset(62.72, 24.25),
      Offset(62.74, 23.66),
      Offset(62.66, 23.07),
      Offset(62.50, 22.49),
      Offset(62.29, 21.94),
      Offset(62.03, 21.39),
      Offset(61.76, 20.86),
      Offset(61.48, 20.32),
      Offset(61.20, 19.79),
      Offset(60.91, 19.26),
      Offset(60.63, 18.73),
      Offset(60.34, 18.20),
      Offset(60.06, 17.67),
      Offset(59.77, 17.14),
      Offset(59.49, 16.61),
      Offset(59.20, 16.08),
      Offset(58.92, 15.55),
      Offset(58.63, 15.02),
      Offset(58.34, 14.49),
      Offset(58.06, 13.96),
      Offset(57.78, 13.43),
      Offset(57.49, 12.90),
      Offset(57.21, 12.37),
      Offset(56.93, 11.84),
      Offset(56.65, 11.30),
      Offset(56.37, 10.77),
      Offset(56.09, 10.24),
      Offset(55.80, 9.71),
      Offset(55.50, 9.19),
      Offset(55.19, 8.67),
      Offset(54.86, 8.16),
      Offset(54.51, 7.66),
      Offset(54.12, 7.20),
      Offset(53.69, 6.77),
      Offset(53.21, 6.39),
      Offset(52.70, 6.06),
      Offset(52.16, 5.78),
      Offset(51.60, 5.56),
      Offset(51.01, 5.40),
      Offset(50.42, 5.29),
      Offset(49.82, 5.26),
      Offset(49.22, 5.29),
      Offset(48.62, 5.40),
      Offset(48.05, 5.57),
      Offset(47.49, 5.79),
      Offset(46.96, 6.07),
    ],
    <Offset>[
      Offset(11.09, 6.35),
      Offset(10.63, 6.72),
      Offset(10.20, 7.14),
      Offset(9.80, 7.59),
      Offset(9.44, 8.07),
      Offset(9.10, 8.56),
      Offset(8.79, 9.07),
      Offset(8.49, 9.60),
      Offset(8.19, 10.12),
      Offset(7.89, 10.64),
      Offset(7.60, 11.17),
      Offset(7.30, 11.69),
      Offset(7.00, 12.21),
      Offset(6.71, 12.74),
      Offset(6.42, 13.27),
      Offset(6.13, 13.79),
      Offset(5.84, 14.32),
      Offset(5.56, 14.85),
      Offset(5.27, 15.38),
      Offset(4.99, 15.91),
      Offset(4.71, 16.45),
      Offset(4.43, 16.98),
      Offset(4.14, 17.51),
      Offset(3.86, 18.04),
      Offset(3.58, 18.57),
      Offset(3.29, 19.10),
      Offset(3.00, 19.63),
      Offset(2.71, 20.16),
      Offset(2.42, 20.68),
      Offset(2.12, 21.21),
      Offset(1.84, 21.74),
      Offset(1.59, 22.28),
      Offset(1.38, 22.84),
      Offset(1.25, 23.43),
      Offset(1.21, 24.03),
      Offset(1.28, 24.63),
      Offset(1.46, 25.21),
      Offset(1.74, 25.75),
      Offset(2.11, 26.24),
      Offset(2.57, 26.64),
      Offset(3.11, 26.94),
      Offset(3.70, 27.10),
      Offset(4.31, 27.13),
      Offset(4.90, 27.01),
      Offset(5.46, 26.77),
      Offset(5.95, 26.42),
      Offset(6.38, 25.99),
      Offset(6.75, 25.52),
      Offset(7.07, 25.01),
      Offset(7.37, 24.49),
      Offset(7.66, 23.97),
      Offset(7.95, 23.44),
      Offset(8.23, 22.91),
      Offset(8.52, 22.38),
      Offset(8.81, 21.85),
      Offset(9.09, 21.32),
      Offset(9.38, 20.79),
      Offset(9.66, 20.26),
      Offset(9.95, 19.73),
      Offset(10.23, 19.19),
      Offset(10.51, 18.66),
      Offset(10.79, 18.13),
      Offset(11.07, 17.60),
      Offset(11.35, 17.07),
      Offset(11.64, 16.53),
      Offset(11.92, 16.00),
      Offset(12.22, 15.47),
      Offset(12.56, 14.96),
      Offset(12.96, 14.48),
      Offset(13.45, 14.09),
      Offset(14.04, 13.87),
      Offset(14.67, 13.90),
      Offset(15.23, 14.18),
      Offset(15.69, 14.61),
      Offset(16.06, 15.10),
      Offset(16.38, 15.63),
      Offset(16.66, 16.17),
      Offset(16.94, 16.70),
      Offset(17.21, 17.24),
      Offset(17.49, 17.77),
      Offset(17.77, 18.31),
      Offset(18.04, 18.84),
      Offset(18.32, 19.37),
      Offset(18.60, 19.90),
      Offset(18.89, 20.44),
      Offset(19.17, 20.97),
      Offset(19.44, 21.50),
      Offset(19.72, 22.04),
      Offset(20.00, 22.57),
      Offset(20.27, 23.11),
      Offset(20.54, 23.65),
      Offset(20.81, 24.19),
      Offset(21.09, 24.72),
      Offset(21.40, 25.24),
      Offset(21.73, 25.75),
      Offset(22.12, 26.23),
      Offset(22.57, 26.65),
      Offset(23.10, 26.98),
      Offset(23.70, 27.19),
      Offset(24.34, 27.26),
      Offset(24.97, 27.17),
      Offset(25.57, 26.94),
      Offset(26.11, 26.59),
      Offset(26.56, 26.14),
      Offset(26.92, 25.62),
      Offset(27.18, 25.04),
      Offset(27.32, 24.42),
      Offset(27.36, 23.80),
      Offset(27.29, 23.18),
      Offset(27.15, 22.59),
      Offset(26.93, 22.02),
      Offset(26.67, 21.47),
      Offset(26.39, 20.94),
      Offset(26.09, 20.41),
      Offset(25.79, 19.89),
      Offset(25.50, 19.36),
      Offset(25.20, 18.84),
      Offset(24.91, 18.31),
      Offset(24.62, 17.78),
      Offset(24.33, 17.26),
      Offset(24.05, 16.73),
      Offset(23.76, 16.20),
      Offset(23.47, 15.67),
      Offset(23.18, 15.14),
      Offset(22.90, 14.61),
      Offset(22.61, 14.08),
      Offset(22.32, 13.56),
      Offset(22.03, 13.03),
      Offset(21.74, 12.50),
      Offset(21.45, 11.97),
      Offset(21.16, 11.44),
      Offset(20.87, 10.92),
      Offset(20.57, 10.39),
      Offset(20.27, 9.87),
      Offset(19.97, 9.35),
      Offset(19.66, 8.83),
      Offset(19.36, 8.32),
      Offset(19.02, 7.82),
      Offset(18.65, 7.35),
      Offset(18.24, 6.91),
      Offset(17.79, 6.52),
      Offset(17.30, 6.17),
      Offset(16.77, 5.88),
      Offset(16.22, 5.65),
      Offset(15.65, 5.47),
      Offset(15.06, 5.34),
      Offset(14.46, 5.29),
      Offset(13.86, 5.31),
      Offset(13.27, 5.39),
      Offset(12.69, 5.55),
      Offset(12.13, 5.76),
      Offset(11.60, 6.03),
    ],
  ];

  static Path _path() {
    final path = Path();
    for (final s in shapes) {
      path.addPolygon(s, true);
    }
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide / 64;
    canvas.save();
    canvas.translate((size.width - 64 * s) / 2, (size.height - 64 * s) / 2);
    canvas.scale(s);
    canvas.drawPath(
      _path(),
      Paint()
        ..color = color
        ..style = PaintingStyle.fill
        ..isAntiAlias = true,
    );
    canvas.restore();
  }

  @override
  bool shouldRepaint(CompanyLogoPainter old) => old.color != color;
}

/// 앱을 켤 때마다 잠깐 나오는 로고 화면(조각 맞춤 + 윙크, 3.3초).
/// 먹빛 남색 바탕에서 왼눈·오른눈·입이 각자 다른 쪽에서 날아와 맞춰지고,
/// 잠깐 멈춘 뒤 오른쪽 눈을 찡긋하고 사라진다. 누르면 바로 넘어간다.
class CompanyLogoSplash extends StatefulWidget {
  const CompanyLogoSplash({super.key, required this.onDone, this.sound = true, this.volume = 0.7, this.onPrepare, this.onExitStart});

  final VoidCallback onDone;

  /// 다음 화면을 로고 뒤에서 미리 그려 둘 때(윙크 중) 한 번 불린다.
  final VoidCallback? onPrepare;

  /// 로고가 사라지기 시작할 때(다음 화면이 번져 나오기 시작할 때) 한 번 불린다.
  final VoidCallback? onExitStart;

  /// 찡긋 소리를 낼지(앱의 소리 끄기 설정을 따른다).
  final bool sound;

  /// 찡긋 소리 크기(0~1).
  final double volume;

  /// 전체 길이(초). 시간표는 [LogoAssembly] 에 있다.
  static const Duration total = Duration(milliseconds: 4000);

  /// 로고 색: 한지 미색.
  static const Color logoColor = Color(0xFFF3EAD8);

  @override
  State<CompanyLogoSplash> createState() => _CompanyLogoSplashState();
}

/// 로고 조각 맞춤 + 윙크 시간표(초). 모든 값은 시각 t 하나로 정해진다.
class LogoAssembly {
  LogoAssembly._();

  // 조각이 날아오는 구간: 0.1초부터 차례로, 마지막 조각(입)이 2.0초에 맞춰진다.
  static const double eyeLFrom = 0.10, eyeRFrom = 0.44, mouthFrom = 0.84;
  static const double fly = 1.16;

  /// 윙크 시작 — 마지막 조각(입)이 맞춰지고 잠깐 멈춘 뒤.
  static const double wink = 2.30;
  static const double fadeFrom = 3.05, fadeSec = 0.95;

  /// 다음 화면이 로고 가운데에서 빛처럼 번져 나오기 시작하는 때(윙크가 끝난 직후).
  static const double exitFrom = 3.05;

  /// 다음 화면을 로고 뒤에서 미리 그려 두기 시작하는 때(화면이 바뀌는 순간 끊기지 않게).
  static const double prepareFrom = 2.35;
  static const double total = 4.00;

  /// GSAP back.out(1.6)과 같은 곡선: 살짝 지나쳤다가 돌아오며 제자리에 맞는다.
  static double backOut(double x, [double s = 1.6]) {
    final u = x - 1;
    return 1 + (s + 1) * u * u * u + s * u * u;
  }

  static double _seg(double t, double from, double len) =>
      ((t - from) / len).clamp(0.0, 1.0);

  /// 조각 하나가 날아온 정도(0 → 1, 끝에서 살짝 넘침).
  static double flyK(double t, double from) => backOut(_seg(t, from, fly));

  // 윙크: 눈 감기와 입 벌어짐이 한 곡선(winkAmount)을 함께 따른다 → 같이 시작해 같이 돌아온다.
  static const double winkClose = 0.12, winkHold = 0.05, winkOpen = 0.22;

  /// 윙크 정도(0 → 1 → 0): 0.12초에 다 감고, 0.05초 멈췄다가, 0.22초에 돌아온다.
  static double winkAmount(double t) {
    if (t < wink) return 0;
    if (t < wink + winkClose) {
      final k = _seg(t, wink, winkClose);
      return k * k; // power2.in
    }
    if (t < wink + winkClose + winkHold) return 1;
    final k = _seg(t, wink + winkClose + winkHold, winkOpen);
    return 1 - (1 - (1 - k) * (1 - k)); // power2.out 으로 돌아옴
  }

  /// 오른쪽 눈 세로 크기: 1 → 0.18 → 1.
  static double eyeRScaleY(double t) => 1 - 0.82 * winkAmount(t);

  /// 입 가로 크기: 1 → 1.08 → 1 (눈과 같은 곡선).
  static double mouthScaleX(double t) => 1 + 0.08 * winkAmount(t);

  /// 전체 투명도: 끝에서 0.4초 동안 사라진다.
  static double opacity(double t) {
    final k = _seg(t, fadeFrom, fadeSec);
    return 1 - k * k * (3 - 2 * k); // 천천히 시작해 천천히 끝나게
  }
}

class _CompanyLogoSplashState extends State<CompanyLogoSplash>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: CompanyLogoSplash.total,
  );
  bool _finished = false;
  bool _winked = false;
  bool _exiting = false;
  bool _prepared = false;
  AudioPlayer? _player;

  @override
  void initState() {
    super.initState();
    // 찡긋 소리는 소리 설정을 따른다(꺼 두면 나지 않음). 재생 순간 멈추지 않게 미리 불러 둔다.
    if (widget.sound && !_inTest) {
      _player = AudioPlayer();
      _player!
          .setSource(AssetSource(kWinkSound))
          .then((_) => _player?.setVolume(widget.volume))
          .catchError((_) {});
    }
    _c.addListener(_maybeWink);
    _c.addStatusListener((s) {
      if (s == AnimationStatus.completed) _finish();
    });
    // 앱을 켠 직후엔 화면이 바빠 첫 장면이 건너뛰어지기 쉽다. 시작 화면과 같은 하늘색을
    // 보이며 화면이 매끄러워질 때까지 잠깐 기다렸다가 시작한다.
    waitForSteadyFrames().then((_) {
      if (mounted && !_finished) _c.forward();
    });
  }

  /// 눈을 감기 시작하는 순간에 풍경 소리 한 번.
  void _maybeWink() {
    if (!_prepared && !_finished && _c.value * LogoAssembly.total >= LogoAssembly.prepareFrom) {
      _prepared = true;
      widget.onPrepare?.call();
    }
    if (!_exiting && !_finished && _c.value * LogoAssembly.total >= LogoAssembly.exitFrom) {
      _exiting = true;
      widget.onExitStart?.call();
    }
    if (_winked || _finished) return;
    if (_c.value * LogoAssembly.total >= LogoAssembly.wink) {
      _winked = true;
      _player?.resume().catchError((_) {});
    }
  }

  void _finish() {
    if (_finished) return;
    _finished = true;
    widget.onDone();
  }

  @override
  void dispose() {
    _c.dispose();
    // 소리가 끝까지 울리도록 조금 뒤에 정리한다(화면은 이미 넘어갔어도).
    final p = _player;
    if (p != null) {
      Future<void>.delayed(const Duration(seconds: 2), () {
        p.dispose().catchError((_) {});
      });
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final side = (MediaQuery.sizeOf(context).shortestSide * 0.26).clamp(
      72.0,
      132.0,
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: _finish,
      child: ColoredBox(
        color: kLogoSky,
        child: Center(
          child: Semantics(
            label: tr('로고'),
            child: SizedBox.square(
              dimension: side,
              child: AnimatedBuilder(
                animation: _c,
                builder: (_, _) => CustomPaint(
                  painter: LogoAssemblyPainter(
                    t: _c.value * LogoAssembly.total,
                    color: CompanyLogoSplash.logoColor,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// 시각 t 의 로고(조각 위치·회전·윙크)를 그린다. 좌표는 로고의 64×64 단위.
class LogoAssemblyPainter extends CustomPainter {
  const LogoAssemblyPainter({required this.t, required this.color});

  final double t;
  final Color color;

  static Path _shape(int i) =>
      Path()..addPolygon(CompanyLogoPainter.shapes[i], true);

  @override
  void paint(Canvas canvas, Size size) {
    final alpha = LogoAssembly.opacity(t);
    if (alpha <= 0) return;
    final s = size.shortestSide / 64;
    canvas.save();
    canvas.translate((size.width - 64 * s) / 2, (size.height - 64 * s) / 2);
    canvas.scale(s);

    void part(int i, double from, void Function(double k) move) {
      final k = LogoAssembly.flyK(t, from);
      final a = (k.clamp(0.0, 1.0)) * alpha;
      if (a <= 0) return;
      canvas.save();
      move(k);
      canvas.drawPath(
        _shape(i),
        Paint()
          ..color = color.withValues(alpha: color.a * a)
          ..isAntiAlias = true,
      );
      canvas.restore();
    }

    // shapes: 0 = 입, 1 = 오른쪽 눈, 2 = 왼쪽 눈
    part(2, LogoAssembly.eyeLFrom, (k) {
      // 왼쪽에서 돌며 날아온다(중심 13,16)
      canvas.translate(-70 * (1 - k), 0);
      canvas.translate(13, 16);
      canvas.rotate(-120 * (1 - k) * 3.141592653589793 / 180);
      canvas.translate(-13, -16);
    });
    part(1, LogoAssembly.eyeRFrom, (k) {
      canvas.translate(70 * (1 - k), 0);
      canvas.translate(50, 17);
      canvas.rotate(120 * (1 - k) * 3.141592653589793 / 180);
      canvas.scale(1, LogoAssembly.eyeRScaleY(t));
      canvas.translate(-50, -17);
    });
    part(0, LogoAssembly.mouthFrom, (k) {
      canvas.translate(0, 70 * (1 - k));
      canvas.translate(32, 50);
      canvas.scale(LogoAssembly.mouthScaleX(t), 1);
      canvas.translate(-32, -50);
    });
    canvas.restore();
  }

  @override
  bool shouldRepaint(LogoAssemblyPainter old) =>
      old.t != t || old.color != color;
}
