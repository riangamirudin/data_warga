import 'package:flutter/material.dart';
import '../../core/constants/app_colors.dart';
import '../../core/constants/app_borders.dart';

enum AppButtonType {
  filled,
  outlined,
  text,
}

enum AppButtonSize {
  xsmall,
  small,
  medium,
  large,
}

class AppButton extends StatelessWidget {
  final String label;
  final VoidCallback? onPressed;
  final AppButtonType type;
  final AppButtonSize size;
  final IconData? icon;
  final bool isLoading;
  final double? width;
  final EdgeInsetsGeometry? padding;
  final Color? backgroundColor;
  final Color? foregroundColor;
  final Color? borderColor;

  const AppButton({
    super.key,
    required this.label,
    this.onPressed,
    this.type = AppButtonType.filled,
    this.size = AppButtonSize.small,
    this.icon,
    this.isLoading = false,
    this.width,
    this.padding,
    this.backgroundColor,
    this.foregroundColor,
    this.borderColor,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return _buildLoadingButton();
    }

    switch (type) {
      case AppButtonType.filled:
        return _buildFilledButton();
      case AppButtonType.outlined:
        return _buildOutlinedButton();
      case AppButtonType.text:
        return _buildTextButton();
    }
  }

  Widget _buildFilledButton() {
    final buttonPadding = padding ?? _getPadding();
    final fontSize = _getFontSize();
    final iconSize = _getIconSize();
    final borderRadius = _getBorderRadius();

    final button = icon != null
        ? TextButton.icon(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: backgroundColor ?? AppColors.primary,
              foregroundColor: foregroundColor ?? Colors.white,
              padding: buttonPadding,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              elevation: 0,
            ),
            icon: Icon(icon, size: iconSize),
            label: Text(
              label,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        : TextButton(
            onPressed: onPressed,
            style: ElevatedButton.styleFrom(
              backgroundColor: backgroundColor ?? AppColors.primary,
              foregroundColor: foregroundColor ?? Colors.white,
              padding: buttonPadding,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
              elevation: 0,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          );

    if (width != null) {
      return SizedBox(width: width, child: button);
    }
    return button;
  }

  Widget _buildOutlinedButton() {
    final borderColorValue = borderColor ?? AppColors.primary;
    final foregroundColorValue = foregroundColor ?? AppColors.primary;
    final buttonPadding = padding ?? _getPadding();
    final fontSize = _getFontSize();
    final iconSize = _getIconSize();
    final borderRadius = _getBorderRadius();
    
    final button = icon != null
        ? OutlinedButton.icon(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: foregroundColorValue,
              side: BorderSide(color: borderColorValue, width: 1.5),
              padding: buttonPadding,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ),
            icon: Icon(icon, size: iconSize),
            label: Text(
              label,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        : OutlinedButton(
            onPressed: onPressed,
            style: OutlinedButton.styleFrom(
              foregroundColor: foregroundColorValue,
              side: BorderSide(color: borderColorValue, width: 1.5),
              padding: buttonPadding,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(borderRadius),
              ),
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          );

    if (width != null) {
      return SizedBox(width: width, child: button);
    }
    return button;
  }

  Widget _buildTextButton() {
    final buttonPadding = padding ?? _getTextButtonPadding();
    final fontSize = _getFontSize();
    final iconSize = _getIconSize();

    final button = icon != null
        ? TextButton.icon(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              foregroundColor: foregroundColor ?? AppColors.primary,
              padding: buttonPadding,
            ),
            icon: Icon(icon, size: iconSize),
            label: Text(
              label,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          )
        : TextButton(
            onPressed: onPressed,
            style: TextButton.styleFrom(
              foregroundColor: foregroundColor ?? AppColors.primary,
              padding: buttonPadding,
            ),
            child: Text(
              label,
              style: TextStyle(
                fontSize: fontSize,
                fontWeight: FontWeight.w600,
              ),
            ),
          );

    if (width != null) {
      return SizedBox(width: width, child: button);
    }
    return button;
  }

  Widget _buildLoadingButton() {
    final buttonPadding = padding ?? _getPadding();
    final spinnerSize = _getSpinnerSize();
    final borderRadius = _getBorderRadius();

    return SizedBox(
      width: width,
      child: ElevatedButton(
        onPressed: null,
        style: ElevatedButton.styleFrom(
          backgroundColor: backgroundColor ?? AppColors.primary,
          foregroundColor: foregroundColor ?? Colors.white,
          padding: buttonPadding,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(borderRadius),
          ),
          elevation: 0,
        ),
        child: SizedBox(
          height: spinnerSize,
          width: spinnerSize,
          child: CircularProgressIndicator(
            strokeWidth: 2,
            valueColor: AlwaysStoppedAnimation<Color>(
              foregroundColor ?? Colors.white,
            ),
          ),
        ),
      ),
    );
  }

  EdgeInsetsGeometry _getPadding() {
    switch (size) {
      case AppButtonSize.xsmall:
        return const EdgeInsets.symmetric(horizontal: 10, vertical: 8);
      case AppButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 10);
      case AppButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 24, vertical: 16);
      case AppButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 32, vertical: 20);
    }
  }

  EdgeInsetsGeometry _getTextButtonPadding() {
    switch (size) {
      case AppButtonSize.xsmall:
        return const EdgeInsets.symmetric(horizontal: 8, vertical: 6);
      case AppButtonSize.small:
        return const EdgeInsets.symmetric(horizontal: 12, vertical: 8);
      case AppButtonSize.medium:
        return const EdgeInsets.symmetric(horizontal: 16, vertical: 12);
      case AppButtonSize.large:
        return const EdgeInsets.symmetric(horizontal: 20, vertical: 16);
    }
  }

  double _getFontSize() {
    switch (size) {
      case AppButtonSize.xsmall:
        return 12;
      case AppButtonSize.small:
        return 14;
      case AppButtonSize.medium:
        return 16;
      case AppButtonSize.large:
        return 18;
    }
  }

  double _getIconSize() {
    switch (size) {
      case AppButtonSize.xsmall:
        return 16;
      case AppButtonSize.small:
        return 18;
      case AppButtonSize.medium:
        return 20;
      case AppButtonSize.large:
        return 22;
    }
  }

  double _getSpinnerSize() {
    switch (size) {
      case AppButtonSize.xsmall:
        return 14;
      case AppButtonSize.small:
        return 16;
      case AppButtonSize.medium:
        return 20;
      case AppButtonSize.large:
        return 24;
    }
  }

  double _getBorderRadius() {
    switch (size) {
      case AppButtonSize.xsmall:
        return AppBorders.small;
      case AppButtonSize.small:
        return AppBorders.small;
      case AppButtonSize.medium:
        return AppBorders.medium;
      case AppButtonSize.large:
        return AppBorders.medium;
    }
  }
}

