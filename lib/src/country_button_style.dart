import 'package:material_ui/material_ui.dart';
import 'package:phone_form_field/country_selector.dart' show CountryFlagBuilder;

class CountryButtonStyle {
  /// Text style of the country dial code inside the country button
  final TextStyle? textStyle;

  /// padding inside country button,
  /// this can be used to align the country button with the phone number
  /// and is mostly useful when using [isCountryButtonPersistent] as true.
  final EdgeInsets? padding;

  /// The radius of the flag in the country button
  final double flagSize;

  /// Whether to show the country flag in the country button
  final bool showFlag;

  /// Whether to show Dial Code in the country button
  /// setting this to false will hide, for example, (+1)
  final bool showDialCode;

  /// Wether to show the country iso code in the country button
  final bool showIsoCode;

  /// Wether to show the dropdown icon in the country button
  final bool showDropdownIcon;

  /// Color for the dropdown icon. Only used while [showDropdownIcon] is true.
  final Color? dropdownIconColor;

  final BorderRadius? borderRadius;

  /// {@template phone_form_field.CountryButtonStyle.suffix}
  /// A widget displayed at the end of the country button, after the dropdown
  /// icon, typically a [VerticalDivider] separating the button from the phone
  /// number.
  ///
  /// The suffix is as tall as the rest of the button content and is part of
  /// the button: tapping it opens the country selector. Its intrinsic height
  /// is measured, so it must not contain a [LayoutBuilder].
  /// {@endtemplate}
  final Widget? suffix;

  /// {@template phone_form_field.CountryButtonStyle.flagBuilder}
  /// Builds the flag of the country button in place of the default
  /// circle flag, eg: square or rounded flags, or flags from the app's own
  /// assets. It is called again when the country changes. To change the flags
  /// of the country selector too, pass the same builder to
  /// [CountrySelectorNavigator].
  ///
  /// It is only shown when [showFlag] is true, and receives [flagSize] and
  /// whether the field is enabled in its [CountryFlagDetails]: unlike the
  /// default flag, it is not grayscaled by the package while the field is
  /// disabled (wrap it in a [GrayScale] for that).
  /// {@endtemplate}
  final CountryFlagBuilder? flagBuilder;

  const CountryButtonStyle({
    this.textStyle,
    this.padding,
    this.flagSize = 20,
    this.showFlag = true,
    this.showDialCode = true,
    this.showIsoCode = false,
    this.showDropdownIcon = true,
    this.dropdownIconColor,
    this.borderRadius,
    this.suffix,
    this.flagBuilder,
  });

  CountryButtonStyle copyWith({
    TextStyle? textStyle,
    EdgeInsets? padding,
    double? flagSize,
    bool? showFlag,
    bool? showDialCode,
    bool? showIsoCode,
    bool? showDropdownIcon,
    Color? dropdownIconColor,
    BorderRadius? borderRadius,
    Widget? suffix,
    CountryFlagBuilder? flagBuilder,
  }) {
    return CountryButtonStyle(
      textStyle: textStyle ?? this.textStyle,
      padding: padding ?? this.padding,
      flagSize: flagSize ?? this.flagSize,
      showFlag: showFlag ?? this.showFlag,
      showDialCode: showDialCode ?? this.showDialCode,
      showIsoCode: showIsoCode ?? this.showIsoCode,
      showDropdownIcon: showDropdownIcon ?? this.showDropdownIcon,
      dropdownIconColor: dropdownIconColor ?? this.dropdownIconColor,
      borderRadius: borderRadius ?? this.borderRadius,
      suffix: suffix ?? this.suffix,
      flagBuilder: flagBuilder ?? this.flagBuilder,
    );
  }
}
