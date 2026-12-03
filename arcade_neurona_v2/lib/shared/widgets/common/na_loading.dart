import 'package:flutter/material.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/values/color_values.dart';

class NaLoading extends StatelessWidget {
  final String? message;

  const NaLoading({super.key, this.message});

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            strokeWidth: r.isMobilePhone ? 2.5 : 3.0,
            valueColor: AlwaysStoppedAnimation<Color>(ColorValues.gamePrimary),
          ),
          if (message != null) ...[
            SizedBox(height: r.spaceMD),
            Text(message!, style: TextStyle(fontSize: r.fontSM, color: ColorValues.textSecondary)),
          ],
        ],
      ),
    );
  }
}