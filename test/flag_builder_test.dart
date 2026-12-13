import 'package:circle_flags/circle_flags.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phone_form_field/phone_form_field.dart';

/// Shows the details it receives, so the tests can find them.
Widget textFlag(BuildContext context, CountryFlagDetails details) => Text(
      'flag-${details.isoCode.name} '
      'size:${details.size.toInt()} enabled:${details.enabled}',
    );

void main() {
  group('CountryButtonStyle.flagBuilder', () {
    Widget buildField({
      PhoneController? controller,
      CountryFlagBuilder? flagBuilder,
      bool showFlag = true,
      bool enabled = true,
    }) {
      return MaterialApp(
        localizationsDelegates: PhoneFieldLocalization.delegates,
        supportedLocales: const [Locale('en')],
        home: Scaffold(
          body: PhoneFormField(
            controller: controller,
            initialValue:
                controller == null ? PhoneNumber.parse('+33612345678') : null,
            enabled: enabled,
            countryButtonStyle: CountryButtonStyle(
              flagBuilder: flagBuilder,
              showFlag: showFlag,
              flagSize: 24,
            ),
          ),
        ),
      );
    }

    testWidgets('Should show the circle flag without flagBuilder',
        (tester) async {
      await tester.pumpWidget(buildField());
      expect(find.byType(CircleFlag), findsOneWidget);
    });

    testWidgets(
        'Should show the built flag with the country and the flag size '
        'instead of the circle flag', (tester) async {
      await tester.pumpWidget(buildField(flagBuilder: textFlag));
      expect(find.text('flag-FR size:24 enabled:true'), findsOneWidget);
      expect(find.byType(CircleFlag), findsNothing);
    });

    testWidgets('Should rebuild the flag when the country changes',
        (tester) async {
      final controller = PhoneController(
        initialValue: PhoneNumber.parse('+33612345678'),
      );
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        buildField(controller: controller, flagBuilder: textFlag),
      );

      controller.changeCountry(IsoCode.BE);
      await tester.pump();

      expect(find.text('flag-BE size:24 enabled:true'), findsOneWidget);
      expect(find.textContaining('flag-FR'), findsNothing);
    });

    testWidgets('Should not build the flag when showFlag is false',
        (tester) async {
      await tester.pumpWidget(
        buildField(flagBuilder: textFlag, showFlag: false),
      );
      expect(find.textContaining('flag-'), findsNothing);
    });

    testWidgets(
        'Should tell the built flag the field is disabled, '
        'without grayscaling it', (tester) async {
      await tester.pumpWidget(
        buildField(flagBuilder: textFlag, enabled: false),
      );
      final flag = find.text('flag-FR size:24 enabled:false');
      expect(flag, findsOneWidget);
      expect(
        find.ancestor(of: flag, matching: find.byType(ColorFiltered)),
        findsNothing,
      );
    });

    testWidgets('Should keep grayscaling the default flag when disabled',
        (tester) async {
      await tester.pumpWidget(buildField(enabled: false));
      expect(
        find.ancestor(
          of: find.byType(CircleFlag),
          matching: find.byType(ColorFiltered),
        ),
        findsOneWidget,
      );
    });
  });

  group('CountrySelectorNavigator.flagBuilder', () {
    Widget getApp(Function(BuildContext ctx) cb) => MaterialApp(
          home: Scaffold(
            body: Builder(
              builder: (ctx) => ElevatedButton(
                onPressed: () => cb(ctx),
                child: const Text('press'),
              ),
            ),
          ),
        );

    final navigators = {
      'page': CountrySelectorNavigator.page(
        countries: const [IsoCode.FR, IsoCode.BE],
        flagBuilder: textFlag,
      ),
      'dialog': CountrySelectorNavigator.dialog(
        countries: const [IsoCode.FR, IsoCode.BE],
        flagBuilder: textFlag,
      ),
      'bottom sheet': CountrySelectorNavigator.bottomSheet(
        countries: const [IsoCode.FR, IsoCode.BE],
        flagBuilder: textFlag,
      ),
      'modal bottom sheet': CountrySelectorNavigator.modalBottomSheet(
        countries: const [IsoCode.FR, IsoCode.BE],
        flagBuilder: textFlag,
      ),
      'draggable bottom sheet': CountrySelectorNavigator.draggableBottomSheet(
        countries: const [IsoCode.FR, IsoCode.BE],
        flagBuilder: textFlag,
      ),
    };

    for (final MapEntry(key: name, value: nav) in navigators.entries) {
      testWidgets('Should show the built flags in the $name', (tester) async {
        await tester.pumpWidget(getApp((ctx) => nav.show(ctx)));
        await tester.tap(find.byType(ElevatedButton));
        await tester.pumpAndSettle();
        expect(find.text('flag-FR size:40 enabled:true'), findsOneWidget);
        expect(find.text('flag-BE size:40 enabled:true'), findsOneWidget);
        expect(find.byType(CircleFlag), findsNothing);
      });
    }
  });
}
