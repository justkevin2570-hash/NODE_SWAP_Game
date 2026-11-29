import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'providers/sound_provider.dart';
import 'screens/game_screen.dart';
import 'widgets/logo_splash.dart';

void main() {
  runApp(const ProviderScope(child: NodeSwapApp()));
}

class NodeSwapApp extends StatelessWidget {
  const NodeSwapApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Node Swap: Symmetry',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: const Color(0xFF3949AB),
        useMaterial3: true,
      ),
      home: const StartGate(),
    );
  }
}

/// 앱을 켜면 로고(조각 맞춤 + 윙크)를 한 번 보여 주고 게임 화면으로 넘어간다.
class StartGate extends ConsumerStatefulWidget {
  const StartGate({super.key});

  @override
  ConsumerState<StartGate> createState() => _StartGateState();
}

class _StartGateState extends ConsumerState<StartGate> {
  bool _logoDone = false;

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 300),
      child: _logoDone
          ? const GameScreen()
          : CompanyLogoSplash(
              // soundProvider 의 값은 '소리 끔' 여부다.
              sound: !ref.read(soundProvider),
              onDone: () => setState(() => _logoDone = true),
            ),
    );
  }
}
