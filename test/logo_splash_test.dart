import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:node_swap_game/app.dart';
import 'package:node_swap_game/audio/audio_engine.dart';
import 'package:node_swap_game/core/storage.dart';
import 'package:node_swap_game/online/leaderboard.dart';
import 'package:node_swap_game/ui/screens/title_screen.dart';
import 'package:node_swap_game/ui/widgets/logo_splash.dart';

Future<void> _pumpApp(WidgetTester tester) async {
  SharedPreferences.setMockInitialValues({});
  final prefs = await SharedPreferences.getInstance();
  await tester.pumpWidget(ProviderScope(
    overrides: [
      prefsProvider.overrideWithValue(prefs),
      audioProvider.overrideWithValue(AudioEngine.silent()),
      leaderboardProvider.overrideWithValue(const DisabledLeaderboard()),
    ],
    child: const SymmetryRushApp(showLogo: true),
  ));
}

void main() {
  testWidgets('앱을 켜면 로고가 먼저 나오고 4초 뒤 빛이 번지며 타이틀로 넘어간다', (tester) async {
    await _pumpApp(tester);
    expect(find.byType(CompanyLogoSplash), findsOneWidget);
    expect(find.byType(TitleScreen), findsNothing);
    for (var i = 0; i < 60; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(CompanyLogoSplash), findsNothing);
    expect(find.byType(TitleScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });

  testWidgets('로고를 누르면 바로 넘어간다', (tester) async {
    await _pumpApp(tester);
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byType(CompanyLogoSplash));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(TitleScreen), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 3));
  });

  test('윙크는 마지막 조각이 맞춰진 뒤, 사라지기 전에 한다', () {
    expect(LogoAssembly.winkAmount(LogoAssembly.wink - 0.01), 0);
    expect(LogoAssembly.winkAmount(LogoAssembly.wink + 0.14), 1);
    expect(LogoAssembly.mouthFrom + LogoAssembly.fly, lessThan(LogoAssembly.wink));
    expect(LogoAssembly.wink + 0.39, lessThan(LogoAssembly.fadeFrom));
  });
}
