import 'package:flutter/material.dart';
import '../extensions/color_extensions.dart';


class AppChip extends StatelessWidget {
  final String label;
  final Widget? avatar;
  final Color? backgroundColor;
  final Color? textColor;
  final Color? borderColor;
  final double? elevation;
  final VoidCallback? onTap;
  final VoidCallback? onDeleted;
  final bool selected;
  final bool showCheckmark;
  final EdgeInsetsGeometry? padding;
  final double? borderRadius;

  const AppChip({
    super.key,
    required this.label,
    this.avatar,
    this.backgroundColor,
    this.textColor,
    this.borderColor,
    this.elevation,
    this.onTap,
    this.onDeleted,
    this.selected = false,
    this.showCheckmark = true,
    this.padding,
    this.borderRadius,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final effectiveBackgroundColor =
        backgroundColor ?? theme.colorScheme.primary.withOpacity(0.1);
    final effectiveTextColor = textColor ?? theme.colorScheme.primary;
    final effectiveBorderColor = borderColor ?? theme.colorScheme.primary;

    return ChoiceChip(
      label: Text(
        label,
        style: TextStyle(color: effectiveTextColor),
      ),
      avatar: avatar,
      backgroundColor: effectiveBackgroundColor,
      selectedColor: effectiveBackgroundColor.darken(0.1),
      labelPadding: padding,
      shape: RoundedRectangleBorder(
        side: BorderSide(
          color: selected ? effectiveBorderColor.darken(0.2) : effectiveBorderColor,
          width: 1,
        ),
        borderRadius: BorderRadius.circular(borderRadius ?? 16),
      ),
      elevation: elevation,
      pressElevation: 0,
      selected: selected,
      showCheckmark: showCheckmark,
      onSelected: onTap != null ? (_) => onTap!() : null,
      deleteIcon: onDeleted != null
          ? Icon(
              Icons.close,
              size: 18,
              color: effectiveTextColor,
            )
          : null,
      onDeleted: onDeleted,
    );
  }
}