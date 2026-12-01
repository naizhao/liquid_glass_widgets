import 'package:flutter/cupertino.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';

void main() {
  tearDown(() {
    GlassPlatformOptimization.debugOverrideIsHarmonyOS = null;
    GlassPlatformOptimization.backdropPolicy = GlassBackdropPolicy.auto;
  });

  testWidgets(
      'HarmonyOS auto policy bypasses BackdropFilter even with platformViewBackdrop',
      (tester) async {
    GlassPlatformOptimization.debugOverrideIsHarmonyOS = true;
    GlassPlatformOptimization.backdropPolicy = GlassBackdropPolicy.auto;

    await tester.pumpWidget(
      CupertinoApp(
        home: Center(
          child: AdaptiveGlass(
            shape: const LiquidRoundedSuperellipse(borderRadius: 18),
            settings: const LiquidGlassSettings(blur: 14),
            platformViewBackdrop: true,
            child: const SizedBox(width: 120, height: 48, child: Text('OHOS')),
          ),
        ),
      ),
    );

    expect(find.text('OHOS'), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
  });

  testWidgets('GlassBackdropPolicy.disabled eliminates BackdropFilter globally',
      (tester) async {
    GlassPlatformOptimization.debugOverrideIsHarmonyOS = false;
    GlassPlatformOptimization.backdropPolicy = GlassBackdropPolicy.disabled;

    await tester.pumpWidget(
      CupertinoApp(
        home: Center(
          child: GlassButton.custom(
            width: 50,
            height: 50,
            shape: const LiquidOval(),
            style: GlassButtonStyle.prominent,
            tintColor: CupertinoColors.activeBlue,
            platformViewBackdrop: true,
            onTap: () {},
            child: const Icon(CupertinoIcons.airplane),
          ),
        ),
      ),
    );

    expect(find.byIcon(CupertinoIcons.airplane), findsOneWidget);
    expect(find.byType(BackdropFilter), findsNothing);
  });
}
