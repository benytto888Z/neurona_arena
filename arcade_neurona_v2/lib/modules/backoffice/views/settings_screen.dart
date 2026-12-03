import 'package:arcade_neurona_v2/routes/app_pages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/settings_controller.dart';
import '../../../core/constants/app_icons.dart';
import '../../../core/services/localization_service.dart';
import '../../../core/values/color_values.dart';
import '../../../core/styles/app_styles.dart';
import '../../../core/utils/dimens.dart';
import '../../../core/utils/responsive.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(SettingsController());
    final r = Responsive(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('settings'.tr),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: r.iconMD),
          onPressed: () => Get.toNamed(AppRoutes.BACKOFFICE_DASHBOARD),
        ),
      ),
      body: ListView(
        padding: r.pagePaddingAll,
        children: [
          // Langue
          Card(
            child: ListTile(
              leading: Icon(AppIcons.language, color: ColorValues.gamePrimary, size: r.iconMD),
              title: Text('language'.tr, style: TextStyle(fontSize: r.fontMD)),
              subtitle: Text(
                LocalizationService.languageNames[controller.selectedLanguage.value] ?? 'Français',
                style: TextStyle(fontSize: r.fontSM),
              ),
              trailing: DropdownButton<String>(
                value: controller.selectedLanguage.value,
                items: LocalizationService.languageNames.entries.map((entry) {
                  return DropdownMenuItem(
                    value: entry.key,
                    child: Text(entry.value, style: TextStyle(fontSize: r.fontSM)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) controller.changeLanguage(value);
                },
              ),
            ),
          ),
          SizedBox(height: r.spaceMD),

          // Thème
          Card(
            child: ListTile(
              leading: Icon(AppIcons.theme, color: ColorValues.gamePrimary, size: r.iconMD),
              title: Text('theme'.tr, style: TextStyle(fontSize: r.fontMD)),
              subtitle: Text(
                controller.selectedTheme.value.tr,
                style: TextStyle(fontSize: r.fontSM),
              ),
              trailing: DropdownButton<String>(
                value: controller.selectedTheme.value,
                items: ['light', 'dark', 'system'].map((mode) {
                  return DropdownMenuItem(
                    value: mode,
                    child: Text(mode.tr, style: TextStyle(fontSize: r.fontSM)),
                  );
                }).toList(),
                onChanged: (value) {
                  if (value != null) controller.changeTheme(value);
                },
              ),
            ),
          ),
          SizedBox(height: r.spaceXL),

          // Informations
          Card(
            child: Padding(
              padding: r.cardPaddingAll,
              child: Column(
                children: [
                  Icon(AppIcons.neuroBot, size: r.iconXL, color: ColorValues.gamePrimary),
                  SizedBox(height: r.spaceSM),
                  Text('NeuroBot AI', style: TextStyle(fontSize: r.fontLG, fontWeight: FontWeight.bold)),
                  Text('Version 1.0.0', style: TextStyle(fontSize: r.fontSM, color: ColorValues.textSecondary)),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}