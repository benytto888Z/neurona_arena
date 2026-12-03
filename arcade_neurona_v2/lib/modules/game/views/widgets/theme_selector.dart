// import 'package:flutter/material.dart';
// import 'package:get/get.dart';
// import '../../controllers/game_controller.dart';
// import '../../../../core/utils/responsive.dart';
//
// class ThemeSelector extends StatelessWidget {
//   final GameController controller;
//
//   const ThemeSelector({super.key, required this.controller});
//
//   @override
//   Widget build(BuildContext context) {
//     final r = Responsive(context);
//
//     return Obx(() => Row(
//       mainAxisAlignment: MainAxisAlignment.center,
//       children: [
//         _buildThemeButton(r, 'neon', 'Néon Arcade', Icons.bolt),
//         SizedBox(width: r.spaceMD),
//         _buildThemeButton(r, 'cartoon', 'Cartoon Pop', Icons.brush),
//       ],
//     ));
//   }
//
//   Widget _buildThemeButton(Responsive r, String themeId, String label, IconData icon) {
//     final isSelected = controller.selectedTheme.value == themeId;
//     return InkWell(
//       onTap: () => controller.setTheme(themeId),
//       borderRadius: BorderRadius.circular(r.radiusXL),
//       child: Container(
//         padding: EdgeInsets.symmetric(horizontal: r.paddingMD, vertical: r.paddingSM),
//         decoration: BoxDecoration(
//           color: isSelected
//               ? Colors.white.withOpacity(0.2)
//               : Colors.transparent,
//           borderRadius: BorderRadius.circular(r.radiusXL),
//           border: Border.all(
//             color: isSelected ? Colors.white : Colors.white.withOpacity(0.3),
//             width: isSelected ? 1.5 : 1,
//           ),
//         ),
//         child: Row(
//           children: [
//             Icon(icon, size: r.iconSM, color: Colors.white),
//             SizedBox(width: r.spaceSM),
//             Text(
//               label,
//               style: TextStyle(
//                 fontSize: r.fontSM,
//                 color: Colors.white,
//                 fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }
// }