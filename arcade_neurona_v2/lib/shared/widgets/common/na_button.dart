import 'package:flutter/material.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/values/color_values.dart';

enum NaButtonType { primary, secondary, outline, danger, text }

class NaButton extends StatelessWidget {
  final String text;
  final VoidCallback? onPressed;
  final NaButtonType type;
  final bool isLoading;
  final bool isFullWidth;
  final IconData? icon;

  const NaButton({
    super.key,
    required this.text,
    this.onPressed,
    this.type = NaButtonType.primary,
    this.isLoading = false,
    this.isFullWidth = true,
    this.icon,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final height = r.buttonHeight;
    final fontSize = r.fontSM;
    final iconSize = r.iconSize(20);
    final borderRadius = r.buttonRadius;

    Widget child = isLoading
        ? SizedBox(
      width: iconSize,
      height: iconSize,
      child: CircularProgressIndicator(
        strokeWidth: 2,
        color: type == NaButtonType.outline ? ColorValues.gamePrimary : Colors.white,
      ),
    )
        : (icon != null
        ? Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: iconSize),
        SizedBox(width: r.spaceSM),
        Flexible(child: Text(text, overflow: TextOverflow.ellipsis)),
      ],
    )
        : Text(text));

    return SizedBox(
      width: isFullWidth ? double.infinity : null,
      height: height,
      child: _buildButton(r, child, fontSize, borderRadius),
    );
  }

  Widget _buildButton(Responsive r, Widget child, double fontSize, double borderRadius) {
    switch (type) {
      case NaButtonType.primary:
        return ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: ColorValues.gamePrimary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
            textStyle: TextStyle(fontSize: fontSize),
          ),
          child: child,
        );
      case NaButtonType.secondary:
        return ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: ColorValues.gameSecondary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
            textStyle: TextStyle(fontSize: fontSize),
          ),
          child: child,
        );
      case NaButtonType.outline:
        return OutlinedButton(
          onPressed: isLoading ? null : onPressed,
          style: OutlinedButton.styleFrom(
            foregroundColor: ColorValues.gamePrimary,
            side: const BorderSide(color: ColorValues.gamePrimary),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
            textStyle: TextStyle(fontSize: fontSize),
          ),
          child: child,
        );
      case NaButtonType.danger:
        return ElevatedButton(
          onPressed: isLoading ? null : onPressed,
          style: ElevatedButton.styleFrom(
            backgroundColor: ColorValues.errorColor,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
            textStyle: TextStyle(fontSize: fontSize),
          ),
          child: child,
        );
      case NaButtonType.text:
        return TextButton(
          onPressed: isLoading ? null : onPressed,
          style: TextButton.styleFrom(
            foregroundColor: ColorValues.gamePrimary,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(borderRadius)),
            textStyle: TextStyle(fontSize: fontSize),
          ),
          child: child,
        );
    }
  }
}