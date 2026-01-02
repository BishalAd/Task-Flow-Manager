import 'package:flutter/material.dart';

class AppCheckbox extends StatelessWidget {
  final bool value;
  final void Function(bool?) onChanged;
  final String? label;
  final Widget? labelWidget;
  final bool enabled;
  final EdgeInsetsGeometry padding;
  final VisualDensity? visualDensity;
  final Color? activeColor;
  final Color? checkColor;
  final Color? fillColor;
  final bool tristate;

  const AppCheckbox({
    super.key,
    required this.value,
    required this.onChanged,
    this.label,
    this.labelWidget,
    this.enabled = true,
    this.padding = EdgeInsets.zero,
    this.visualDensity,
    this.activeColor,
    this.checkColor,
    this.fillColor,
    this.tristate = false,
  }) : assert(label == null || labelWidget == null,
            'Cannot provide both label and labelWidget');

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveActiveColor = activeColor ?? theme.colorScheme.primary;

    return Padding(
      padding: padding,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Checkbox(
            value: value,
            onChanged: enabled ? onChanged : null,
            visualDensity: visualDensity,
            activeColor: effectiveActiveColor,
            checkColor: checkColor,
            fillColor: fillColor != null
                ? MaterialStateProperty.all(fillColor)
                : null,
            tristate: tristate,
          ),
          if (label != null || labelWidget != null) ...[
            const SizedBox(width: 8),
            labelWidget ??
                Text(
                  label!,
                  style: TextStyle(
                    color: enabled
                        ? theme.colorScheme.onSurface
                        : theme.disabledColor,
                  ),
                ),
          ],
        ],
      ),
    );
  }
}