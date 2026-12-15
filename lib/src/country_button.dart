import 'package:circle_flags/circle_flags.dart';
import 'package:material_ui/material_ui.dart';
import 'package:phone_form_field/country_selector.dart';

class CountryButton extends StatelessWidget {
  final Function()? onTap;
  final IsoCode isoCode;
  final TextStyle? textStyle;
  final EdgeInsets padding;
  final double flagSize;
  final bool showFlag;
  final bool showDialCode;
  final bool showIsoCode;
  final bool showDropdownIcon;
  final BorderRadius? borderRadius;
  final Color? dropdownIconColor;
  final bool enabled;

  /// {@macro phone_form_field.CountryButtonStyle.suffix}
  final Widget? suffix;

  /// {@macro phone_form_field.CountryButtonStyle.flagBuilder}
  final CountryFlagBuilder? flagBuilder;

  const CountryButton({
    super.key,
    required this.isoCode,
    required this.onTap,
    this.textStyle,
    this.padding = const EdgeInsets.all(0),
    this.flagSize = 20,
    this.showFlag = true,
    this.showDialCode = true,
    this.showIsoCode = false,
    this.showDropdownIcon = true,
    this.dropdownIconColor,
    this.enabled = true,
    this.borderRadius,
    this.suffix,
    this.flagBuilder,
  });

  @override
  Widget build(BuildContext context) {
    final textStyle = this.textStyle ??
        Theme.of(context).textTheme.bodyMedium?.copyWith(fontSize: 16) ??
        const TextStyle();
    final countryLocalization = CountrySelectorLocalization.of(context) ??
        CountrySelectorLocalizationEn();
    final countryDialCode = '+ ${countryLocalization.countryDialCode(isoCode)}';
    final countryName = countryLocalization.countryName(isoCode);
    final suffix = this.suffix;

    return Semantics(
      label: '$countryName $countryDialCode',
      button: true,
      enabled: enabled,
      child: InkWell(
        onTap: onTap,
        borderRadius: borderRadius,
        child: Padding(
          padding: padding,
          child: _fitContentHeight(Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              if (showIsoCode) ...[
                Text(
                  isoCode.name,
                  style: textStyle.copyWith(
                    color: enabled ? null : Theme.of(context).disabledColor,
                  ),
                ),
                const SizedBox(width: 8),
              ],
              if (showFlag) ...[
                flagBuilder?.call(
                      context,
                      CountryFlagDetails(
                        isoCode: isoCode,
                        size: flagSize,
                        enabled: enabled,
                      ),
                    ) ??
                    GrayScale(
                      visible: !enabled,
                      child: CircleFlag(
                        isoCode.name,
                        size: flagSize,
                      ),
                    ),
                const SizedBox(width: 8),
              ],
              if (showDialCode) ...[
                Text(
                  countryDialCode,
                  style: textStyle.copyWith(
                    color: enabled ? null : Theme.of(context).disabledColor,
                  ),
                ),
              ],
              if (showDropdownIcon)
                Icon(
                  Icons.arrow_drop_down,
                  color: dropdownIconColor,
                ),
              if (suffix != null) suffix,
            ],
          )),
        ),
      ),
    );
  }

  /// Sizes the row to its content height, so that a suffix such as a
  /// VerticalDivider neither collapses nor fills the min height of the parent
  /// (eg: the 48px box of InputDecoration.prefixIcon).
  Widget _fitContentHeight(Widget row) {
    if (suffix == null) return row;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      widthFactor: 1.0,
      heightFactor: 1.0,
      child: IntrinsicHeight(child: row),
    );
  }
}

class GrayScale extends StatelessWidget {
  final bool visible;
  final Widget child;

  const GrayScale({
    super.key,
    required this.child,
    this.visible = false,
  });

  @override
  Widget build(BuildContext context) {
    if (!visible) {
      return child;
    }

    return ColorFiltered(
      colorFilter: const ColorFilter.matrix(<double>[
        0.2126, 0.7152, 0.0722, 0, 0, //
        0.2126, 0.7152, 0.0722, 0, 0,
        0.2126, 0.7152, 0.0722, 0, 0,
        0, 0, 0, 1, 0,
      ]),
      child: child,
    );
  }
}
