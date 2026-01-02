import 'package:flutter/material.dart';

class AppBottomSheet {
  static Future<T?> show<T>(
    BuildContext context, {
    required Widget child,
    bool isScrollControlled = false,
    bool useRootNavigator = false,
    bool isDismissible = true,
    bool enableDrag = true,
    Color? backgroundColor,
    double? elevation,
    ShapeBorder? shape,
    Clip? clipBehavior,
    BoxConstraints? constraints,
    Color? barrierColor,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      builder: (context) => child,
      isScrollControlled: isScrollControlled,
      useRootNavigator: useRootNavigator,
      isDismissible: isDismissible,
      enableDrag: enableDrag,
      backgroundColor: backgroundColor ?? Theme.of(context).canvasColor,
      elevation: elevation,
      shape: shape ??
          const RoundedRectangleBorder(
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(16),
            ),
          ),
      clipBehavior: clipBehavior ?? Clip.antiAlias,
      constraints: constraints,
      barrierColor: barrierColor,
    );
  }

  static Future<T?> showFullScreen<T>(
    BuildContext context, {
    required Widget child,
    bool useRootNavigator = false,
    bool isDismissible = true,
    Color? backgroundColor,
  }) {
    return showModalBottomSheet<T>(
      context: context,
      builder: (context) => child,
      isScrollControlled: true,
      useRootNavigator: useRootNavigator,
      isDismissible: isDismissible,
      enableDrag: false,
      backgroundColor: backgroundColor ?? Theme.of(context).canvasColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(16),
        ),
      ),
    );
  }

  static Widget buildBottomSheetContainer({
    required Widget child,
    EdgeInsetsGeometry padding = const EdgeInsets.all(16),
  }) {
    return Padding(
      padding: padding,
      child: child,
    );
  }

  static Widget buildBottomSheetWithHandle({
    required Widget child,
    Color? handleColor,
    double handleWidth = 40,
    double handleHeight = 4,
    double handleTopMargin = 8,
  }) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: handleWidth,
          height: handleHeight,
          margin: EdgeInsets.only(top: handleTopMargin),
          decoration: BoxDecoration(
            color: handleColor ?? Colors.grey.shade300,
            borderRadius: BorderRadius.circular(handleHeight / 2),
          ),
        ),
        child,
      ],
    );
  }
}