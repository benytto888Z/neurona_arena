import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/dimens.dart';
import '../../../core/utils/orientation_helper.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/values/color_values.dart';
import '../../../routes/app_pages.dart';


class MainLayout extends StatelessWidget {
  final String title;
  final Widget body;
  final List<Widget>? actions;
  final Widget? floatingActionButton;

  const MainLayout({
    super.key,
    required this.title,
    required this.body,
    this.actions,
    this.floatingActionButton,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(title.toUpperCase(), style: TextStyle(fontSize: r.fontSize(18), color: Colors.black),),
        centerTitle: true,
        actions: actions,
      ),
      drawer: _buildDrawer(r),
      body: body,
      floatingActionButton: floatingActionButton,
    );
  }

  Widget _buildDrawer(Responsive r) {
    final currentRoute = Get.currentRoute;
    return Drawer(
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          DrawerHeader(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [Color(0xFF79923A), Color(0xFF549028)],
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                const Icon(Icons.quiz, size: 48, color: Colors.white),
                SizedBox(height: r.spaceSM),
                Text('Neurona Arena', style: TextStyle(fontSize: r.fontH4, color: Colors.white)),
                Text('Backoffice', style: TextStyle(fontSize: r.fontSM*1.2, color: Colors.white70)),
              ],
            ),
          ),
          _drawerItem(r, 'Dashboard', Icons.dashboard, AppRoutes.BACKOFFICE_DASHBOARD, currentRoute),
          _drawerItem(r, 'Mes quiz', Icons.quiz, AppRoutes.BACKOFFICE_QUIZ_LIST, currentRoute),

          if (Get.find<StorageService>().userRole == 'super_admin')
            ListTile(
              leading: Icon(Icons.category, color: ColorValues.gamePrimary),
              title: Text('Gestion des catégories'),
              onTap: () {
                Get.back();
                Get.toNamed(AppRoutes.BACKOFFICE_CATEGORY_MANAGEMENT);
              },
            ),

          //_drawerItem(r, 'Catégories', Icons.category, AppRoutes.BACKOFFICE_CATEGORIES, currentRoute),
          _drawerItem(r, 'Partages', Icons.share, AppRoutes.BACKOFFICE_SHARES, currentRoute),
          ListTile(
            leading: Icon(Icons.sports_esports, color: ColorValues.gamePrimary),
            title: Text('Neurona Arena (Jeu)'),
            onTap: () {
              Get.back(); // fermer le drawer

              OrientationHelper.setGameOrientation(); // force paysage
              Get.toNamed(AppRoutes.GAME_HOME);
            },
          ),
          const Divider(),
          _drawerItem(r, 'Paramètres', Icons.settings, AppRoutes.BACKOFFICE_SETTINGS, currentRoute),
          if (Get.find<StorageService>().userRole == 'super_admin')
            ListTile(
              leading: Icon(Icons.people, color: ColorValues.gamePrimary),
              title: Text('Utilisateurs'),
              onTap: () {
                Get.back();
                Get.toNamed('/backoffice/users');
              },
            ),
        ],
      ),
    );
  }

  Widget _drawerItem(Responsive r, String title, IconData icon, String route, String currentRoute) {
    return ListTile(
      leading: Icon(icon, color: currentRoute == route ? ColorValues.gamePrimary : null),
      title: Text(title,style: TextStyle(fontSize: r.fontSize(16)),),
      selected: currentRoute == route,
      onTap: () {
        if (currentRoute != route) {
          Get.offAllNamed(route);
        } else {
          Get.back();
        }
      },
    );
  }
}