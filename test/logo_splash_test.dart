import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:node_swap_game/main.dart';
import 'package:node_swap_game/screens/game_screen.dart';
import 'package:node_swap_game/widgets/logo_splash.dart';

void main() {
  testWidgets('앱을 켜면 로고가 먼저 나오고 3.3초 뒤 게임 화면으로 넘어간다', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NodeSwapApp()));
    expect(find.byType(CompanyLogoSplash), findsOneWidget);
    expect(find.byType(GameScreen), findsNothing);
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    expect(find.byType(CompanyLogoSplash), findsNothing);
    expect(find.byType(GameScreen), findsOneWidget);
  });

  testWidgets('로고를 누르면 바로 넘어간다', (tester) async {
    await tester.pumpWidget(const ProviderScope(child: NodeSwapApp()));
    await tester.pump(const Duration(milliseconds: 500));
    await tester.tap(find.byType(CompanyLogoSplash));
    await tester.pump(const Duration(milliseconds: 400));
    expect(find.byType(GameScreen), findsOneWidget);
  });

  test('윙크는 마지막 조각이 맞춰진 뒤, 사라지기 전에 한다', () {
    expect(LogoAssembly.winkAmount(LogoAssembly.wink - 0.01), 0);
    expect(LogoAssembly.winkAmount(LogoAssembly.wink + 0.14), 1);
    expect(
      LogoAssembly.mouthFrom + LogoAssembly.fly,
      lessThan(LogoAssembly.wink),
    );
    expect(LogoAssembly.wink + 0.39, lessThan(LogoAssembly.fadeFrom));
  });
}
