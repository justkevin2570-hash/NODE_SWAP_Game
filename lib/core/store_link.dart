import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../ui/widgets/bubbly.dart';
import 'l10n.dart';
import 'palette.dart';
import 'theme.dart';

/// 플레이 스토어의 앱 주소.
const String kPlayStoreUrl = 'https://play.google.com/store/apps/details?id=com.symmetryrush.game';

Future<void> openPlayStore() async {
  try {
    await launchUrl(Uri.parse(kPlayStoreUrl), mode: LaunchMode.externalApplication);
  } catch (_) {}
}

/// 웹 체험판: 랭킹은 안드로이드 앱에서만 된다고 알려 주고 플레이 스토어로 안내한다.
Future<void> showGetAppDialog(BuildContext context) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: Palette.cream,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      title: Text(tr('랭킹은 앱에서!'), style: TextStyles.title, textAlign: TextAlign.center),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            tr('안드로이드 앱에서 러시 점수로\n다른 사람들과 주간 랭킹을 겨룰 수 있어요.'),
            style: TextStyles.body,
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 18),
          BubblyButton(
            label: tr('Google Play에서 받기'),
            icon: Icons.shop_rounded,
            color: Palette.mint,
            deep: Palette.mintDeep,
            width: double.infinity,
            height: 56,
            fontSize: 19,
            onPressed: () {
              Navigator.pop(ctx);
              openPlayStore();
            },
          ),
        ],
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx), child: Text(tr('닫기'))),
      ],
    ),
  );
}
