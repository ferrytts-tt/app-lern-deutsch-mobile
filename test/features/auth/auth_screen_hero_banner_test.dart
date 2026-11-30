import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:app_lern_deutsch_mobile/core/widgets/mascot_widget.dart';
import 'package:app_lern_deutsch_mobile/features/auth/presentation/auth_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    MascotWidget.enableAnimations = false;
  });

  tearDown(() {
    MascotWidget.enableAnimations = true;
  });

  testWidgets(
    'AuthScreen remplace la bannière verte, l\'écureuil et MascotWidget par l\'image auth_hero_banner',
    (tester) async {
      addTearDown(() {
        tester.view.resetPhysicalSize();
        tester.view.resetDevicePixelRatio();
      });

      for (final size in const [Size(1080, 1920), Size(440, 956)]) {
        tester.view.physicalSize = size;
        tester.view.devicePixelRatio = 1.0;

        await tester.pumpWidget(
          const ProviderScope(
            child: MaterialApp(
              home: AuthScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Espace Candidat'), findsOneWidget);
        expect(find.byType(MascotWidget), findsNothing);
        expect(find.textContaining('🐿️'), findsNothing);
        expect(find.textContaining('Prêt pour tes révisions'), findsNothing);
        expect(find.text('Espace de Réussite Candidat'), findsNothing);

        final bannerFinder = find.byKey(const ValueKey('auth_hero_banner'));
        expect(bannerFinder, findsOneWidget);

        final imageFinder = find.descendant(
          of: bannerFinder,
          matching: find.byType(Image),
        );
        expect(imageFinder, findsOneWidget);
        final imageWidget = tester.widget<Image>(imageFinder);
        expect(
          imageWidget.image,
          const AssetImage('assets/images/auth_hero_banner.jpg'),
        );
        expect(tester.takeException(), isNull);
      }
    },
  );
}
