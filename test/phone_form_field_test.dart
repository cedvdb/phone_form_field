import 'package:circle_flags/circle_flags.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:phone_form_field/country_selector.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:phone_form_field/phone_form_field.dart';

void main() {
  group('PhoneFormField', () {
    final formKey = GlobalKey<FormState>();
    final phoneKey = GlobalKey<FormFieldState<PhoneNumber>>();

    Widget getWidget({
      Function(PhoneNumber?)? onChanged,
      Function(PhoneNumber?)? onSaved,
      Function(PointerDownEvent)? onTapOutside,
      Function(PointerUpEvent)? onTapUpOutside,
      PhoneNumber? initialValue,
      PhoneController? controller,
      FocusNode? focusNode,
      bool showFlagInInput = true,
      bool showDialCode = true,
      bool showDropdownIcon = true,
      PhoneNumberInputValidator Function(BuildContext)? validatorBuilder,
      bool enabled = true,
      bool limitLength = false,
      bool readOnly = false,
      bool canRequestFocus = true,
    }) =>
        MaterialApp(
          localizationsDelegates: PhoneFieldLocalization.delegates,
          supportedLocales: const [Locale('en')],
          home: Scaffold(
            body: Builder(builder: (context) {
              return Form(
                key: formKey,
                child: PhoneFormField(
                  key: phoneKey,
                  initialValue: initialValue,
                  onChanged: onChanged,
                  onSaved: onSaved,
                  onTapOutside: onTapOutside,
                  onTapUpOutside: onTapUpOutside,
                  countryButtonStyle: CountryButtonStyle(
                    showFlag: showFlagInInput,
                    showDialCode: showDialCode,
                    showDropdownIcon: showDropdownIcon,
                  ),
                  controller: controller,
                  focusNode: focusNode,
                  validator: validatorBuilder?.call(context),
                  enabled: enabled,
                  readOnly: readOnly,
                  canRequestFocus: canRequestFocus,
                  autovalidateMode: AutovalidateMode.onUserInteraction,
                  shouldLimitLengthByCountry: limitLength,
                ),
              );
            }),
          ),
        );

    testWidgets('Should display input', (tester) async {
      await tester.pumpWidget(
        getWidget(initialValue: PhoneNumber.parse('+33')),
      );
      expect(find.byType(PhoneFormField), findsOneWidget);
    });

    testWidgets('Should display country code', (tester) async {
      await tester.pumpWidget(getWidget());
      expect(find.byType(CountryButton), findsWidgets);
    });

    testWidgets('Should display flag', (tester) async {
      await tester.pumpWidget(getWidget());
      final countryButtonFinder = find.byType(CountryButton);

      expect(
        find.descendant(
          of: countryButtonFinder,
          matching: find.byType(CircleFlag),
        ),
        findsOneWidget,
      );

      expect(
        find.descendant(
          of: countryButtonFinder,
          matching: find.byType(ColorFiltered),
        ),
        findsNothing,
      );
    });

    testWidgets(
        'Should not show country selection when disabled and country chip is tapped',
        (tester) async {
      await tester.pumpWidget(getWidget(enabled: false));
      final countryChip =
          tester.widget<CountryButton>(find.byType(CountryButton));
      expect(countryChip.enabled, false);

      await tester.tap(find.byType(CountryButton), warnIfMissed: false);
      await tester.pumpAndSettle();

      expect(find.byType(CountrySelectorSheet), findsNothing);
      expect(find.byType(CountrySelectorPage), findsNothing);
    });

    group('Country code', () {
      testWidgets('Should open dialog when country code is clicked',
          (tester) async {
        await tester.pumpWidget(getWidget());
        expect(find.byType(CountrySelectorPage), findsNothing);
        await tester.tap(find.byType(PhoneFormField));
        await tester.pump(const Duration(seconds: 1));
        await tester.tap(find.byType(CountryButton));
        await tester.pumpAndSettle();
        expect(find.byType(CountrySelectorPage), findsOneWidget);
      });

      testWidgets('Should grey scale flag when disabled', (tester) async {
        await tester.pumpWidget(getWidget(enabled: false));
        final colorFil = find.byType(ColorFiltered);
        expect(colorFil, findsOne);

        expect(
          find.descendant(
            of: colorFil,
            matching: find.byType(CircleFlag),
          ),
          findsOneWidget,
        );
      });

      testWidgets('Should hide flag', (tester) async {
        await tester.pumpWidget(getWidget(showFlagInInput: false));
        expect(find.byType(CircleFlag), findsNothing);
      });

      testWidgets('Should format phone number', (tester) async {
        PhoneNumber? phoneNumber = PhoneNumber.parse(
          '',
          destinationCountry: IsoCode.FR,
        );

        await tester.pumpWidget(getWidget(initialValue: phoneNumber));
        await tester.pump(const Duration(seconds: 1));
        final phoneField = find.byType(PhoneFormField);
        await tester.enterText(phoneField, '677777777');
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('6 77 77 77 77'), findsOneWidget);
      });

      testWidgets('Can delete phone number', (tester) async {
        final controller = PhoneController(
          initialValue: PhoneNumber.parse('+64'),
        );

        await tester.pumpWidget(getWidget(controller: controller));
        await tester.pump(const Duration(seconds: 1));
        final phoneField = find.byType(PhoneFormField);
        await tester.enterText(phoneField, '+64210000000');
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('+ 64'), findsOneWidget);
        expect(find.text('210 000 000'), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.pump();

        expect(controller.value.nsn, equals(''));
        controller.dispose();
      });

      testWidgets('Can delete phone number with area code in parentheses',
          (tester) async {
        final controller = PhoneController(
          initialValue: PhoneNumber.parse('+1'),
        );

        await tester.pumpWidget(getWidget(controller: controller));
        await tester.pump(const Duration(seconds: 1));
        final phoneField = find.byType(PhoneFormField);
        await tester.enterText(phoneField, '+14165555555');
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('+ 1'), findsOneWidget);
        expect(find.text('(416) 555-5555'), findsOneWidget);

        // delete all digits up to the area code (416)
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);

        // attempt to delete area code
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);

        expect(find.text('(416'), findsOneWidget);

        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);
        await tester.sendKeyEvent(LogicalKeyboardKey.backspace);

        expect(find.text('(416)'), findsNothing);
        expect(controller.value.nsn, equals(''));
        controller.dispose();
      });

      testWidgets('Can enter phone number with area code', (tester) async {
        final controller = PhoneController(
          initialValue: PhoneNumber.parse('+1'),
        );

        await tester.pumpWidget(getWidget(controller: controller));
        await tester.pump(const Duration(seconds: 1));
        final phoneField = find.byType(PhoneFormField);

        await tester.enterText(phoneField, '(416');

        await tester.pump(const Duration(seconds: 1));

        expect(find.text('+ 1'), findsOneWidget);
        expect(find.text('(416)'), findsOneWidget);
        controller.dispose();
      });

      testWidgets('Should show dial code when showDialCode is true',
          (tester) async {
        PhoneNumber phoneNumber = PhoneNumber.parse('+33');

        await tester.pumpWidget(
          getWidget(
            initialValue: phoneNumber,
            showDialCode: true,
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('+ 33'), findsOneWidget);
      });

      testWidgets('Should hide dial code when showDialCode is false',
          (tester) async {
        PhoneNumber phoneNumber = PhoneNumber.parse('+33');

        await tester.pumpWidget(
          getWidget(
            initialValue: phoneNumber,
            showDialCode: false,
          ),
        );
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('+ 33'), findsNothing);
      });
    });

    testWidgets('Should hide dropdown icon when showDropDownIcon is false',
        (tester) async {
      await tester.pumpWidget(getWidget(showDropdownIcon: false));
      expect(find.byIcon(Icons.arrow_drop_down), findsNothing);
    });

    testWidgets('Should display initial value', (tester) async {
      await tester.pumpWidget(
        getWidget(
          initialValue: PhoneNumber.parse('+33478787827'),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.text('+ 33'), findsWidgets);
      expect(find.text('4 78 78 78 27'), findsOneWidget);
    });

    testWidgets('Should change value of controller', (tester) async {
      final controller = PhoneController(
        initialValue: PhoneNumber.parse('+1'),
      );
      PhoneNumber? newValue;
      controller.addListener(() {
        newValue = controller.value;
      });
      await tester.pumpWidget(getWidget(controller: controller));
      final phoneField = find.byType(PhoneFormField);
      await tester.tap(phoneField);
      // non digits should not work
      await tester.enterText(phoneField, '123456789');
      expect(
        newValue,
        equals(PhoneNumber.parse('+1 123456789')),
      );
      controller.dispose();
    });

    testWidgets('Should get value of controller as initial value',
        (tester) async {
      final controller = PhoneController();
      final phoneNumber = PhoneNumber.parse('+33488997722');
      controller.value = phoneNumber;
      await tester.pumpWidget(getWidget(controller: controller));

      final PhoneFormFieldState phoneFieldState =
          tester.state(find.byType(PhoneFormField));
      expect(phoneFieldState.value, equals(phoneNumber));
      controller.dispose();
    });

    testWidgets('Should keep the value assigned to the controller',
        (tester) async {
      final controller = PhoneController();
      await tester.pumpWidget(getWidget(controller: controller));
      // the national prefix is part of the nsn, assigning the value must not
      // parse it back and strip it
      const phoneNumber = PhoneNumber(isoCode: IsoCode.FR, nsn: '0612345678');

      controller.value = phoneNumber;
      await tester.pumpAndSettle();

      expect(controller.value, equals(phoneNumber));
      expect(find.text(phoneNumber.format(format: PhoneNumberFormat.nsn)),
          findsOneWidget);
      controller.dispose();
    });

    testWidgets('Should reset to the exact initial value', (tester) async {
      const phoneNumber = PhoneNumber(isoCode: IsoCode.FR, nsn: '0612345678');
      final controller = PhoneController(initialValue: phoneNumber);
      await tester.pumpWidget(getWidget(controller: controller));
      final phoneField = find.byType(PhoneFormField);
      await tester.enterText(phoneField, '488997722');
      await tester.pumpAndSettle();
      expect(controller.value.nsn, equals('488997722'));

      formKey.currentState?.reset();
      await tester.pumpAndSettle();

      expect(controller.value, equals(phoneNumber));
      controller.dispose();
    });

    testWidgets(
        'Should reset the form value of a rebuilt field with a controller',
        (tester) async {
      PhoneNumber? saved;
      const initialValue = PhoneNumber(isoCode: IsoCode.FR, nsn: '');
      final controller = PhoneController(initialValue: initialValue);
      Widget build() => getWidget(
            controller: controller,
            onSaved: (phoneNumber) => saved = phoneNumber,
            validatorBuilder: (context) =>
                PhoneValidator.required(context, errorText: 'required'),
          );
      await tester.pumpWidget(build());
      await tester.enterText(find.byType(PhoneFormField), '488997722');
      // eg: the parent calls setState when the number changes
      await tester.pumpWidget(build());

      formKey.currentState?.reset();
      await tester.pumpAndSettle();

      expect(controller.value, equals(initialValue));
      expect(phoneKey.currentState?.value, equals(initialValue));
      expect(find.text('required'), findsNothing);
      formKey.currentState?.save();
      expect(saved, equals(initialValue));
      expect(formKey.currentState?.validate(), isFalse);
      controller.dispose();
    });

    testWidgets('Should change value of input when controller changes',
        (tester) async {
      final controller = PhoneController();
      await tester.pumpWidget(getWidget(controller: controller));
      controller.value = PhoneNumber.parse('+33488997722');

      await tester.pumpAndSettle();

      expect(find.text('+ 33'), findsWidgets);
      expect(
        find.text(
          controller.value.format(format: controller.displayFormat),
        ),
        findsOneWidget,
      );
      controller.dispose();
    });

    testWidgets(
        'Should change value of country code chip when full number copy pasted',
        (tester) async {
      final controller = PhoneController();
      // ignore: unused_local_variable
      PhoneNumber? newValue;
      controller.addListener(() {
        newValue = controller.value;
      });
      await tester.pumpWidget(getWidget(controller: controller));
      final phoneField = find.byType(PhoneFormField);
      await tester.tap(phoneField);
      // non digits should not work
      await tester.enterText(phoneField, '+33 0488 99 77 22');
      await tester.pump();
      expect(controller.value.isoCode, equals(IsoCode.FR));
      expect(controller.value.nsn, equals('488997722'));
      controller.dispose();
    });

    testWidgets(
        'Should keep a national number that starts with the country calling code',
        (tester) async {
      final controller = PhoneController(
        initialValue: const PhoneNumber(isoCode: IsoCode.NO, nsn: ''),
      );
      await tester.pumpWidget(getWidget(controller: controller));
      final phoneField = find.byType(PhoneFormField);

      await tester.enterText(phoneField, '4705555');
      await tester.pumpAndSettle();

      expect(
        controller.value,
        equals(const PhoneNumber(isoCode: IsoCode.NO, nsn: '4705555')),
        reason: 'the 47 calling code must not be removed from the typed nsn',
      );
      controller.dispose();
    });

    testWidgets(
        'Should strip the calling code of a pasted international number',
        (tester) async {
      final controller = PhoneController(
        initialValue: const PhoneNumber(isoCode: IsoCode.FR, nsn: ''),
      );
      await tester.pumpWidget(getWidget(controller: controller));
      final phoneField = find.byType(PhoneFormField);

      await tester.enterText(phoneField, '33612345678');
      await tester.pumpAndSettle();

      expect(
        controller.value,
        equals(const PhoneNumber(isoCode: IsoCode.FR, nsn: '612345678')),
      );
      controller.dispose();
    });

    testWidgets('Should keep typing a number that starts like a local number',
        (tester) async {
      final controller = PhoneController(
        initialValue: const PhoneNumber(isoCode: IsoCode.GG, nsn: ''),
      );
      await tester.pumpWidget(getWidget(controller: controller));
      final phoneField = find.byType(PhoneFormField);

      // in Guernsey 778144 alone is a local number for +44 1481 778144
      await tester.enterText(phoneField, '778144');
      await tester.pumpAndSettle();
      expect(controller.value.nsn, equals('778144'));

      final textField = tester.widget<TextField>(find.byType(TextField));
      await tester.enterText(phoneField, '${textField.controller!.text}1151');
      await tester.pumpAndSettle();

      expect(
        controller.value,
        equals(const PhoneNumber(isoCode: IsoCode.GG, nsn: '7781441151')),
      );
      controller.dispose();
    });

    testWidgets('Should strip the national prefix of a typed national number',
        (tester) async {
      final controller = PhoneController(
        initialValue: const PhoneNumber(isoCode: IsoCode.FR, nsn: ''),
      );
      await tester.pumpWidget(getWidget(controller: controller));
      final phoneField = find.byType(PhoneFormField);

      await tester.enterText(phoneField, '0612345678');
      await tester.pumpAndSettle();

      expect(
        controller.value,
        equals(const PhoneNumber(isoCode: IsoCode.FR, nsn: '612345678')),
      );
      controller.dispose();
    });

    testWidgets('Should call onChange', (tester) async {
      bool changed = false;
      PhoneNumber? phoneNumber =
          PhoneNumber.parse('', destinationCountry: IsoCode.FR);
      void onChanged(PhoneNumber? p) {
        changed = true;
        phoneNumber = p;
      }

      await tester.pumpWidget(
        getWidget(
          initialValue: phoneNumber,
          onChanged: onChanged,
        ),
      );
      final phoneField = find.byType(PhoneFormField);
      await tester.tap(phoneField);
      // non digits should not work
      await tester.enterText(phoneField, 'aaa');
      await tester.pump(const Duration(seconds: 1));
      expect(changed, equals(false));
      await tester.enterText(phoneField, '123');
      await tester.pump(const Duration(seconds: 1));
      expect(changed, equals(true));
      expect(
        phoneNumber,
        equals(PhoneNumber.parse('123', destinationCountry: IsoCode.FR)),
      );
    });

    testWidgets('Should call onChange when countryCode updated',
        (tester) async {
      bool changed = false;
      PhoneNumber? phoneNumber =
          PhoneNumber.parse('', destinationCountry: IsoCode.FR);
      void onChanged(PhoneNumber? p) {
        changed = true;
        phoneNumber = p;
      }

      await tester.pumpWidget(
        getWidget(
          initialValue: phoneNumber,
          onChanged: onChanged,
        ),
      );
      await tester.tap(find.byType(CountryButton));
      await tester.pumpAndSettle();
      expect(find.byType(CountrySelectorPage), findsOneWidget);
      await tester.tap(find.byType(ListTile).first);
      expect(changed, equals(true));
      expect(
        phoneNumber,
        equals(PhoneNumber.parse('', destinationCountry: IsoCode.AF)),
      );
    });

    group('validator', () {
      testWidgets(
          'Should display invalid message when PhoneValidator.valid is used '
          'and the phone number is invalid', (tester) async {
        PhoneNumber? phoneNumber = PhoneNumber.parse('+33');
        await tester.pumpWidget(
          getWidget(
            initialValue: phoneNumber,
            validatorBuilder: (context) => PhoneValidator.valid(context),
          ),
        );
        final phoneField = find.byType(PhoneFormField);
        await tester.enterText(phoneField, '9984');
        await tester.pumpAndSettle(const Duration(seconds: 1));

        expect(
          find.text(PhoneFieldLocalizationImplEn().invalidPhoneNumber),
          findsOneWidget,
        );
      });

      testWidgets(
          'Should display invalid mobile phone when PhoneValidator.validMobile'
          ' is used and the phone number is not a mobile phone number',
          (tester) async {
        PhoneNumber? phoneNumber = PhoneNumber.parse('+33');
        await tester.pumpWidget(getWidget(
          initialValue: phoneNumber,
          validatorBuilder: (context) => PhoneValidator.validMobile(context),
        ));
        final phoneField = find.byType(PhoneFormField);
        await tester.enterText(phoneField, '6 99 99 99 99');
        await tester.pumpAndSettle();
        expect(
          find.text(PhoneFieldLocalizationImplEn().invalidMobilePhoneNumber),
          findsNothing,
        );
        await tester.enterText(phoneField, '777');
        await tester.pumpAndSettle();
        expect(
          find.text(PhoneFieldLocalizationImplEn().invalidMobilePhoneNumber),
          findsOneWidget,
        );
      });

      testWidgets(
          'Should display invalid fixed line phone when PhoneValidator.validFixedLine'
          ' is used and the phone number is not a fixed line phone number',
          (tester) async {
        PhoneNumber? phoneNumber = PhoneNumber.parse('+32');
        await tester.pumpWidget(getWidget(
          initialValue: phoneNumber,
          validatorBuilder: (context) => PhoneValidator.validFixedLine(context),
        ));
        final phoneField = find.byType(PhoneFormField);
        await tester.enterText(phoneField, '67777777');
        await tester.pumpAndSettle();
        expect(
          find.text(PhoneFieldLocalizationImplEn().invalidFixedLinePhoneNumber),
          findsNothing,
        );
        await tester.enterText(phoneField, '777');
        await tester.pumpAndSettle();
        expect(
          find.text(PhoneFieldLocalizationImplEn().invalidFixedLinePhoneNumber),
          findsOneWidget,
        );
      });

      testWidgets(
          'should display error when PhoneValidator.required is used and the nsn is empty',
          (WidgetTester tester) async {
        final controller =
            PhoneController(initialValue: PhoneNumber.parse('+32 444'));
        await tester.pumpWidget(getWidget(
          controller: controller,
          validatorBuilder: (context) => PhoneValidator.required(context),
        ));
        controller.changeNationalNumber('');
        await tester.pumpAndSettle();

        expect(
          find.text(PhoneFieldLocalizationImplEn().requiredPhoneNumber),
          findsOneWidget,
        );
        controller.dispose();
      });

      testWidgets(
        'should show error message when PhoneValidator.validCountry '
        'is used and the current country is invalid',
        (WidgetTester tester) async {
          final controller =
              PhoneController(initialValue: PhoneNumber.parse('+32 444'));
          await tester.pumpWidget(getWidget(
            controller: controller,
            validatorBuilder: (context) =>
                PhoneValidator.validCountry(context, [IsoCode.FR, IsoCode.BE]),
          ));
          controller.changeCountry(IsoCode.US);
          await tester.pumpAndSettle();
          expect(
            find.text(PhoneFieldLocalizationImplEn().invalidCountry),
            findsOneWidget,
          );
          controller.dispose();
        },
      );

      testWidgets('should validate against all validators when compose is used',
          (WidgetTester tester) async {
        bool first = false;
        bool second = false;
        bool last = false;

        final validator = PhoneValidator.compose([
          (PhoneNumber? p) {
            first = true;
            return null;
          },
          (PhoneNumber? p) {
            second = true;
            return null;
          },
          (PhoneNumber? p) {
            last = true;
            return null;
          },
        ]);

        await tester.pumpWidget(
          getWidget(
            initialValue: PhoneNumber.parse('+33'),
            validatorBuilder: (context) => validator,
          ),
        );
        final phoneField = find.byType(PhoneFormField);
        await tester.enterText(phoneField, '9999');
        await tester.pumpAndSettle();
        expect(first, isTrue);
        expect(second, isTrue);
        expect(last, isTrue);
      });

      testWidgets(
          'should stop and return first validator failure when compose is used',
          (WidgetTester tester) async {
        bool firstValidationDone = false;
        bool lastValidationDone = false;
        final validator = PhoneValidator.compose([
          (PhoneNumber? p) {
            firstValidationDone = true;
            return null;
          },
          (PhoneNumber? p) {
            return 'validation failed';
          },
          (PhoneNumber? p) {
            lastValidationDone = true;
            return null;
          },
        ]);
        await tester.pumpWidget(
          getWidget(
            initialValue: PhoneNumber.parse('+33'),
            validatorBuilder: (context) => validator,
          ),
        );
        final phoneField = find.byType(PhoneFormField);
        await tester.enterText(phoneField, '9999');
        await tester.pumpAndSettle();

        expect(find.text('validation failed'), findsOneWidget);
        expect(firstValidationDone, isTrue);
        expect(lastValidationDone, isFalse);
      });
    });

    group('Format', () {
      testWidgets('Should format when shouldFormat is true', (tester) async {
        PhoneNumber? phoneNumber = PhoneNumber.parse(
          '',
          destinationCountry: IsoCode.FR,
        );

        await tester.pumpWidget(getWidget(initialValue: phoneNumber));
        await tester.pump(const Duration(seconds: 1));
        final phoneField = find.byType(PhoneFormField);
        await tester.enterText(phoneField, '677777777');
        await tester.pump(const Duration(seconds: 1));
        expect(find.text('6 77 77 77 77'), findsOneWidget);
      });
    });

    group('form field', () {
      testWidgets('Should call onSaved', (tester) async {
        bool saved = false;
        PhoneNumber? phoneNumber = PhoneNumber.parse(
          '',
          destinationCountry: IsoCode.FR,
        );
        void onSaved(PhoneNumber? p) {
          saved = true;
          phoneNumber = p;
        }

        await tester.pumpWidget(getWidget(
          initialValue: phoneNumber,
          onSaved: onSaved,
        ));
        final phoneField = find.byType(PhoneFormField);
        await tester.enterText(phoneField, '477889922');
        await tester.pump(const Duration(seconds: 1));
        formKey.currentState?.save();
        await tester.pump(const Duration(seconds: 1));
        expect(saved, isTrue);
        expect(
          phoneNumber,
          equals(
            PhoneNumber.parse(
              '477 88 99 22',
              destinationCountry: IsoCode.FR,
            ),
          ),
        );
      });

      testWidgets('Should call onTapOutside', (tester) async {
        PhoneNumber? phoneNumber = PhoneNumber.parse(
          '',
          destinationCountry: IsoCode.FR,
        );

        void onTapOutside(PointerDownEvent event) {
          FocusManager.instance.primaryFocus?.unfocus();
        }

        await tester.pumpWidget(getWidget(
          initialValue: phoneNumber,
          onTapOutside: onTapOutside,
        ));

        final FocusScopeNode primaryFocus =
            FocusManager.instance.primaryFocus as FocusScopeNode;

        // Verify that the PhoneFormField is unfocused
        expect(primaryFocus.focusedChild, isNull);

        // Tap on the PhoneFormField to focus it
        final phoneField = find.byType(PhoneFormField);
        await tester.enterText(phoneField, '488 22 33 44');
        await tester.pump(const Duration(seconds: 1));

        // Verify that the PhoneFormField has focus
        expect(primaryFocus.focusedChild, isNotNull);

        // Tap outside the PhoneFormField to unfocus it
        await tester.tap(find.byType(Scaffold));
        await tester.pumpAndSettle();

        // Verify that the PhoneFormField is unfocused
        expect(primaryFocus.focusedChild, isNull);
      });
      testWidgets(
          'Should call onTapOutside not unfocus keyboard if already unfocused',
          (tester) async {
        PhoneNumber? phoneNumber = PhoneNumber.parse(
          '',
          destinationCountry: IsoCode.FR,
        );

        void onTapOutside(PointerDownEvent event) {
          FocusManager.instance.primaryFocus?.unfocus();
        }

        await tester.pumpWidget(getWidget(
          initialValue: phoneNumber,
          onTapOutside: onTapOutside,
        ));

        // Verify that the PhoneFormField is unfocused initially
        expect(
          (FocusManager.instance.primaryFocus as FocusScopeNode).focusedChild,
          isNull,
        );
        // Tap outside the PhoneFormField
        await tester.tap(find.byType(Scaffold));
        await tester.pump();

        // Verify that the PhoneFormField is still unfocused
        expect(
          (FocusManager.instance.primaryFocus as FocusScopeNode).focusedChild,
          isNull,
        );
      });

      // New tests for onTapUpOutside
      testWidgets('Should call onTapUpOutside', (tester) async {
        PhoneNumber? phoneNumber = PhoneNumber.parse(
          '',
          destinationCountry: IsoCode.FR,
        );

        bool called = false;
        void onTapUpOutside(PointerUpEvent event) {
          FocusManager.instance.primaryFocus?.unfocus();
          called = true;
        }

        await tester.pumpWidget(getWidget(
          initialValue: phoneNumber,
          onTapUpOutside: onTapUpOutside,
        ));

        final FocusScopeNode primaryFocus =
            FocusManager.instance.primaryFocus as FocusScopeNode;

        // Verify that the PhoneFormField is unfocused
        expect(primaryFocus.focusedChild, isNull);

        // Tap on the PhoneFormField to focus it
        final phoneField = find.byType(PhoneFormField);
        await tester.enterText(phoneField, '488 22 33 44');
        await tester.pump(const Duration(seconds: 1));

        // Verify that the PhoneFormField has focus
        expect(primaryFocus.focusedChild, isNotNull);

        // Tap outside the PhoneFormField to trigger pointer up outside
        await tester.tap(find.byType(Scaffold));
        await tester.pumpAndSettle();

        // Verify that the PhoneFormField is unfocused and callback was called
        expect(primaryFocus.focusedChild, isNull);
        expect(called, isTrue);
      });

      testWidgets('Should reset with form state', (tester) async {
        PhoneNumber? phoneNumber = PhoneNumber.parse('+32');

        await tester.pumpWidget(getWidget(initialValue: phoneNumber));
        await tester.pump(const Duration(seconds: 1));
        const national = '477 88 99 22';
        final phoneField = find.byType(PhoneFormField);
        await tester.enterText(phoneField, national);
        await tester.pumpAndSettle();
        expect(find.text(national), findsOneWidget);
        formKey.currentState?.reset();
        await tester.pumpAndSettle();
        expect(find.text(national), findsNothing);
      });

      testWidgets(
          'Should cut off the TextField value when limitLength is true and an nsn longer than the limit for the selected country is provided',
          (tester) async {
        PhoneNumber? phoneNumber = PhoneNumber.parse('+32');

        await tester.pumpWidget(
            getWidget(initialValue: phoneNumber, limitLength: true));
        await tester.pump(const Duration(seconds: 1));
        const national = '477 88 99 22';
        const extraNonAllowedNumber = '2';
        final phoneField = find.byType(PhoneFormField);
        await tester.enterText(phoneField, national + extraNonAllowedNumber);
        await tester.pumpAndSettle();
        expect(find.text(national), findsOneWidget);
      });

      testWidgets(
          'Should follow the country of the controller when limitLength is true',
          (tester) async {
        final controller = PhoneController(
          initialValue:
              PhoneNumber.parse('+33', destinationCountry: IsoCode.FR),
        );
        await tester
            .pumpWidget(getWidget(controller: controller, limitLength: true));
        await tester.pumpAndSettle();

        // France allows 9 digits, the United States 10. Changing the country
        // through the controller must also change the length limit.
        controller.changeCountry(IsoCode.US);
        await tester.pumpAndSettle();
        await tester.enterText(find.byType(PhoneFormField), '4165551234');
        await tester.pumpAndSettle();

        expect(controller.value.nsn, equals('4165551234'));
        expect(controller.value.isoCode, equals(IsoCode.US));
        controller.dispose();
      });
    });

    testWidgets(
        'Should display the national prefix only when the dial code is hidden',
        (tester) async {
      final controller = PhoneController(
        initialValue: PhoneNumber(isoCode: IsoCode.BE, nsn: '477889922'),
      );
      // the dial code is displayed: the text must not repeat the trunk prefix,
      // otherwise `+32` followed by `0477 88 99 22` reads as an invalid number.
      await tester.pumpWidget(getWidget(controller: controller));
      await tester.pumpAndSettle();
      expect(find.text('477 88 99 22'), findsOneWidget);

      // without the dial code the text has to be dialable on its own.
      await tester.pumpWidget(
        getWidget(controller: controller, showDialCode: false),
      );
      await tester.pumpAndSettle();
      expect(find.text('0477 88 99 22'), findsOneWidget);
      expect(controller.value.nsn, equals('477889922'));
      controller.dispose();
    });

    testWidgets('Should keep the national prefix within the length limit',
        (tester) async {
      final controller = PhoneController(
        initialValue: PhoneNumber.parse('+32'),
      );
      await tester.pumpWidget(
        getWidget(
          controller: controller,
          limitLength: true,
          showDialCode: false,
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(PhoneFormField), '4778899222');
      await tester.pumpAndSettle();
      expect(find.text('0477 88 99 22'), findsOneWidget);
      expect(controller.value.nsn, equals('477889922'));
      expect(controller.value.isValid(), isTrue);
      controller.dispose();
    });

    testWidgets(
        'Should cut off the TextField value when limitLength is true and an nsn with format characters longer than the limit for the selected country is provided',
        (tester) async {
      PhoneNumber? phoneNumber = PhoneNumber.parse('+1');

      await tester
          .pumpWidget(getWidget(initialValue: phoneNumber, limitLength: true));
      await tester.pump(const Duration(seconds: 1));
      const national = '212 555 45672';
      const nationalFormatted = '(212) 555-4567';
      const extraNonAllowedNumber = '2';
      final phoneField = find.byType(PhoneFormField);
      await tester.enterText(phoneField, national + extraNonAllowedNumber);
      await tester.pumpAndSettle();
      expect(find.text(nationalFormatted), findsOneWidget);
    });

    group('Directionality', () {
      testWidgets('Using textDirection.LTR on RTL context', (tester) async {
        await tester.pumpWidget(Directionality(
          textDirection: TextDirection.rtl,
          child: getWidget(),
        ));
        final finder = find.byType(Directionality);
        final widget = finder.at(1).evaluate().single.widget as Directionality;
        expect(widget.textDirection, TextDirection.ltr);
      });

      for (final textDirection in TextDirection.values) {
        testWidgets(
            'Should display the phone number left to right '
            '(${textDirection.name})', (tester) async {
          await tester.pumpWidget(MaterialApp(
            localizationsDelegates: PhoneFieldLocalization.delegates,
            supportedLocales: const [Locale('en')],
            // below MaterialApp, which otherwise resets the direction
            home: Directionality(
              textDirection: textDirection,
              child: Scaffold(
                body: PhoneFormField(
                  initialValue: PhoneNumber.parse('+33612345678'),
                ),
              ),
            ),
          ));
          final editable = tester.widget<EditableText>(
            find.byType(EditableText),
          );
          expect(editable.textDirection, TextDirection.ltr);
          expect(editable.textAlign, TextAlign.left);
        });
      }
    });

    group('Dispose controller', () {
      testWidgets('Should dispose internal controller', (tester) async {
        await tester.pumpWidget(getWidget());

        var state =
            tester.state<PhoneFormFieldState>(find.byType(PhoneFormField));

        await tester.pumpWidget(Container());

        expect(
            () => state.controller.dispose(),
            throwsA((e) => '$e'.contains(
                'A TextEditingController was used after being disposed')));
      });

      testWidgets('Should not dispose provided controller', (tester) async {
        var controller = PhoneController();
        await tester.pumpWidget(getWidget(controller: controller));
        await tester.pumpWidget(Container());
        controller.dispose();
      });
    });

    group('Dispose focus node', () {
      testWidgets('Should dispose internal focus node', (tester) async {
        await tester.pumpWidget(getWidget());

        var state =
            tester.state<PhoneFormFieldState>(find.byType(PhoneFormField));

        await tester.pumpWidget(Container());

        expect(
            () => state.focusNode.dispose(),
            throwsA((e) =>
                '$e'.contains('A FocusNode was used after being disposed')));
      });

      testWidgets('Should not dispose provided focus node', (tester) async {
        var focusNode = FocusNode();
        await tester.pumpWidget(getWidget(focusNode: focusNode));
        await tester.pumpWidget(Container());
        focusNode.dispose();
      });
    });

    group('readOnly parameter', () {
      testWidgets('Should respect readOnly parameter', (tester) async {
        final controller = PhoneController(
          initialValue: PhoneNumber.parse('+1'),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          getWidget(
            controller: controller,
            enabled: true,
            onChanged: (_) {},
          ),
        );

        final textField = find.byType(TextField);
        expect(
          tester.widget<TextField>(textField).readOnly,
          isFalse,
        );

        await tester.pumpWidget(
          getWidget(
            controller: controller,
            enabled: true,
            onChanged: (_) {},
            readOnly: true,
          ),
        );

        expect(
          tester.widget<TextField>(textField).readOnly,
          isTrue,
        );
      });

      testWidgets('Should not allow text input when readOnly is true',
          (tester) async {
        final controller = PhoneController(
          initialValue: PhoneNumber.parse('+1'),
        );
        addTearDown(controller.dispose);

        await tester.pumpWidget(
          getWidget(
            controller: controller,
            enabled: true,
            onChanged: (_) {},
            readOnly: true,
          ),
        );

        final textField = find.byType(TextField);
        await tester.enterText(textField, '12345');

        expect(controller.value.nsn, isEmpty);
      });
    });

    group('canRequestFocus parameter', () {
      testWidgets('Should allow focus when canRequestFocus is true',
          (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await tester.pumpWidget(
          getWidget(
            focusNode: focusNode,
            canRequestFocus: true,
          ),
        );

        final textField = find.byType(TextField);
        expect(
          tester.widget<TextField>(textField).canRequestFocus,
          isTrue,
        );
      });

      testWidgets('Should prevent focus when canRequestFocus is false',
          (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await tester.pumpWidget(
          getWidget(
            focusNode: focusNode,
            canRequestFocus: false,
          ),
        );

        final textField = find.byType(TextField);
        expect(
          tester.widget<TextField>(textField).canRequestFocus,
          isFalse,
        );
      });

      testWidgets(
          'Should not receive focus when canRequestFocus is false and focus is requested',
          (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await tester.pumpWidget(
          getWidget(
            focusNode: focusNode,
            canRequestFocus: false,
          ),
        );

        expect(focusNode.hasFocus, isFalse);

        focusNode.requestFocus();
        await tester.pumpAndSettle();

        expect(focusNode.hasFocus, isFalse);
      });

      testWidgets(
          'Should receive focus when canRequestFocus is true and focus is requested',
          (tester) async {
        final focusNode = FocusNode();
        addTearDown(focusNode.dispose);

        await tester.pumpWidget(
          getWidget(
            focusNode: focusNode,
            canRequestFocus: true,
          ),
        );

        expect(focusNode.hasFocus, isFalse);

        focusNode.requestFocus();
        await tester.pumpAndSettle();

        expect(focusNode.hasFocus, isTrue);
      });
    });
  });

  group('PhoneFieldLocalization.delegates', () {
    testWidgets(
      'Should provide the material_ui localizations for non english locales',
      (tester) async {
        await tester.pumpWidget(
          MaterialApp(
            locale: const Locale('fr'),
            supportedLocales: const [Locale('en'), Locale('fr')],
            localizationsDelegates: PhoneFieldLocalization.delegates,
            home: Scaffold(
              body: CountrySelector.page(
                onCountrySelected: (c) {},
                favoriteCountries: const [IsoCode.FR],
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('France'), findsOneWidget);
      },
    );
  });
}
