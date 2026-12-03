import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../shared/models/user_model.dart';
import '../controllers/user_management_controller.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/values/color_values.dart';
import '../../../core/styles/app_styles.dart';

class UserManagementScreen extends StatelessWidget {
  const UserManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(UserManagementController());
    final r = Responsive(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Gestion des utilisateurs'),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: r.iconMD),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.users.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.users.isEmpty) {
          return _buildEmpty(r);
        }

        final useGrid = r.shouldUseGrid;

        if (!useGrid) {
          // Mobile portrait : liste verticale
          return ListView.builder(
            padding: r.pagePaddingAll,
            itemCount: controller.users.length,
            itemBuilder: (context, index) {
              final user = controller.users[index];
              return _buildUserListTile(r, user, controller);
            },
          );
        } else {
          // Mobile paysage / Tablette / Desktop : grille
          final columns = _getGridColumns(r);
          return GridView.builder(
            padding: r.pagePaddingAll,
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: columns,
              crossAxisSpacing: r.gridSpacing,
              mainAxisSpacing: r.gridSpacing,
              mainAxisExtent: r.scale(180),
            ),
            itemCount: controller.users.length,
            itemBuilder: (context, index) {
              final user = controller.users[index];
              return _buildUserGridCard(r, user, controller);
            },
          );
        }
      }),
    );
  }

  int _getGridColumns(Responsive r) {
    if (r.width >= 1200) return 4;
    if (r.width >= 900) return 3;
    if (r.width >= 600) return 2;
    return 1;
  }

  Widget _buildEmpty(Responsive r) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: r.iconSize(64), color: Colors.grey),
          SizedBox(height: r.spaceMD),
          Text('Aucun utilisateur', style: TextStyle(fontSize: r.fontLG)),
        ],
      ),
    );
  }

  // Version liste (mobile portrait)
  Widget _buildUserListTile(Responsive r, UserModel user, UserManagementController controller) {
    return Card(
      margin: EdgeInsets.only(bottom: r.spaceSM),
      child: ListTile(
        leading: CircleAvatar(
          child: Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U'),
        ),
        title: Text(user.name, style: TextStyle(fontSize: r.fontMD)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(user.email, style: TextStyle(fontSize: r.fontSM)),
            Text('Rôle: ${_roleLabel(user.role)}', style: TextStyle(fontSize: r.fontXS, color: Colors.grey)),
          ],
        ),
        trailing: PopupMenuButton<String>(
          onSelected: (value) async {
            if (value == 'role') {
              _showRoleDialog(controller, user);
            } else if (value == 'delete') {
              await controller.deleteUser(user);
            }
          },
          itemBuilder: (context) => [
            const PopupMenuItem(value: 'role', child: Text('Changer rôle')),
            const PopupMenuItem(value: 'delete', child: Text('Supprimer')),
          ],
        ),
      ),
    );
  }

  // Version grille (paysage / tablette / desktop)
  Widget _buildUserGridCard(Responsive r, UserModel user, UserManagementController controller) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.radiusMD)),
      child: Padding(
        padding: r.cardPaddingAll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  radius: r.scale(24),
                  child: Text(user.name.isNotEmpty ? user.name[0].toUpperCase() : 'U',
                      style: TextStyle(fontSize: r.fontMD)),
                ),
                SizedBox(width: r.spaceSM),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: TextStyle(fontSize: r.fontMD, fontWeight: FontWeight.bold)),
                      Text(user.email, style: TextStyle(fontSize: r.fontXS), maxLines: 1, overflow: TextOverflow.ellipsis),
                    ],
                  ),
                ),
              ],
            ),
            SizedBox(height: r.spaceSM),
            Text('Rôle: ${_roleLabel(user.role)}', style: TextStyle(fontSize: r.fontSM)),
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Icon(Icons.edit, size: r.iconSM, color: Colors.blue),
                  onPressed: () => _showRoleDialog(controller, user),
                ),
                IconButton(
                  icon: Icon(Icons.delete, size: r.iconSM, color: Colors.red),
                  onPressed: () => controller.deleteUser(user),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _roleLabel(String role) {
    switch (role) {
      case 'super_admin': return 'Super Admin';
      case 'professor': return 'Professeur';
      default: return 'Utilisateur';
    }
  }

  void _showRoleDialog(UserManagementController controller, UserModel user) {
    final roles = ['user', 'professor', 'super_admin'];
    Get.dialog(
      AlertDialog(
        title: Text('Changer rôle de ${user.name}'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: roles.map((role) {
            return ListTile(
              title: Text(_roleLabel(role)),
              leading: Radio<String>(
                value: role,
                groupValue: user.role,
                onChanged: (value) async {
                  Get.back();
                  await controller.updateRole(user, value!);
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }
}