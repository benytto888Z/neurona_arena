import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../shared/models/category_model.dart';
import '../controllers/category_management_controller.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/values/color_values.dart';
import '../../../core/styles/app_styles.dart';
import '../../../core/utils/helpers.dart';

class CategoryManagementScreen extends StatelessWidget {
  const CategoryManagementScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(CategoryManagementController());
    final r = Responsive(context);

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorValues.buttonSecondary,
        title: Text('Gestion des catégories'),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: r.iconMD),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.add, size: r.iconMD),
            onPressed: () => _showCategoryDialog(controller),
            tooltip: 'Nouvelle catégorie',
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.categories.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.categories.isEmpty) {
          return _buildEmpty(r, controller);
        }

        final useGrid = r.shouldUseGrid;

        if (!useGrid) {
          // Mobile portrait : liste verticale avec ExpansionTile
          return ListView.builder(
            padding: r.pagePaddingAll,
            itemCount: controller.categories.length,
            itemBuilder: (context, index) {
              final category = controller.categories[index];
              return _buildCategoryTile(r, category, controller);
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
              mainAxisExtent: r.scale(240),
            ),
            itemCount: controller.categories.length,
            itemBuilder: (context, index) {
              final category = controller.categories[index];
              return _buildCategoryCard(r, category, controller);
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

  // Version liste (mobile portrait)
  Widget _buildCategoryTile(Responsive r, CategoryModel category, CategoryManagementController controller) {
    return Card(
      margin: EdgeInsets.only(bottom: r.spaceSM),
      child: ExpansionTile(
        leading: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(
            color: Helpers.hexToColor(category.color ?? '#6366f1').withOpacity(0.1),
            borderRadius: BorderRadius.circular(r.radiusMD),
          ),
          child: Center(
            child: Text(
              category.icon ?? '📁',
              style: TextStyle(fontSize: r.fontLG),
            ),
          ),
        ),
        title: Text(category.name, style: TextStyle(fontSize: r.fontMD, fontWeight: FontWeight.bold)),
        subtitle: Text('${category.children.length} sous-catégories', style: TextStyle(fontSize: r.fontXS)),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: Icon(Icons.edit, size: r.iconSM, color: Colors.blue),
              onPressed: () => _showCategoryDialog(controller, category: category),
            ),
            IconButton(
              icon: Icon(Icons.delete, size: r.iconSM, color: Colors.red),
              onPressed: () => controller.deleteCategory(category),
            ),
          ],
        ),
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: r.paddingMD),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: TextButton.icon(
                    onPressed: () => _showSubCategoryDialog(controller, category.id),
                    icon: Icon(Icons.add, size: r.iconSM),
                    label: Text('Ajouter une sous-catégorie', style: TextStyle(fontSize: r.fontSM)),
                  ),
                ),
                ...category.children.map((sub) => ListTile(
                  leading: Icon(Icons.subdirectory_arrow_right, size: r.iconSM, color: Colors.grey),
                  title: Text(sub.name, style: TextStyle(fontSize: r.fontSM)),
                  trailing: IconButton(
                    icon: Icon(Icons.delete, size: r.iconSM, color: Colors.red),
                    onPressed: () => controller.deleteSubCategory(sub),
                  ),
                )),
                SizedBox(height: r.spaceSM),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // Version grille (paysage / tablette / desktop)
  Widget _buildCategoryCard(Responsive r, CategoryModel category, CategoryManagementController controller) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.radiusMD)),
      child: Padding(
        padding: r.cardPaddingAll,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // En-tête
            Row(
              children: [
                Container(
                  width: 40,
                  height: 40,
                  decoration: BoxDecoration(
                    color: Helpers.hexToColor(category.color ?? '#6366f1').withOpacity(0.1),
                    borderRadius: BorderRadius.circular(r.radiusMD),
                  ),
                  child: Center(child: Text(category.icon ?? '📁', style: TextStyle(fontSize: r.fontLG))),
                ),
                SizedBox(width: r.spaceSM),
                Expanded(
                  child: Text(
                    category.name,
                    style: TextStyle(fontSize: r.fontMD, fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
              ],
            ),
            SizedBox(height: r.spaceSM),
            Text('${category.children.length} sous-catégories', style: TextStyle(fontSize: r.fontXS, color: Colors.grey)),
            const Spacer(),
            // Boutons d'action
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                IconButton(
                  icon: Icon(Icons.add, size: r.iconSM, color: Colors.green),
                  onPressed: () => _showSubCategoryDialog(controller, category.id),
                ),
                IconButton(
                  icon: Icon(Icons.edit, size: r.iconSM, color: Colors.blue),
                  onPressed: () => _showCategoryDialog(controller, category: category),
                ),
                IconButton(
                  icon: Icon(Icons.delete, size: r.iconSM, color: Colors.red),
                  onPressed: () => controller.deleteCategory(category),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEmpty(Responsive r, CategoryManagementController controller) {
    return Center(
      child: Padding(
        padding: r.pagePaddingAll,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.category_outlined, size: r.iconSize(64), color: Colors.grey),
            SizedBox(height: r.spaceMD),
            Text('Aucune catégorie', style: TextStyle(fontSize: r.fontLG)),
            SizedBox(height: r.spaceSM),
            Text('Créez votre première catégorie', style: TextStyle(fontSize: r.fontSM)),
            SizedBox(height: r.spaceLG),
            ElevatedButton.icon(
              onPressed: () => _showCategoryDialog(controller),
              icon: Icon(Icons.add, size: r.iconSM),
              label: Text('Nouvelle catégorie'),
            ),
          ],
        ),
      ),
    );
  }

  void _showCategoryDialog(CategoryManagementController controller, {CategoryModel? category}) {
    final isEditing = category != null;
    final nameCtrl = TextEditingController(text: category?.name);
    final descCtrl = TextEditingController(text: category?.description);
    final iconCtrl = TextEditingController(text: category?.icon ?? '📁');
    final colorCtrl = TextEditingController(text: category?.color ?? '#6366f1');
    var isActive = category?.isActive ?? true;

    Get.dialog(
      AlertDialog(
        title: Text(isEditing ? 'Modifier la catégorie' : 'Nouvelle catégorie'),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nom')),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description (optionnelle)')),
              TextField(controller: iconCtrl, decoration: const InputDecoration(labelText: 'Icône (emoji)')),
              TextField(controller: colorCtrl, decoration: const InputDecoration(labelText: 'Couleur (hex)')),
              Row(
                children: [
                  const Text('Active'),
                  Checkbox(
                    value: isActive,
                    onChanged: (v) => isActive = v ?? true,
                  ),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isEmpty) {
                Get.snackbar('Erreur', 'Le nom est requis');
                return;
              }
              Get.back();
              if (isEditing) {
                await controller.updateCategory(
                  category!, nameCtrl.text, descCtrl.text.isNotEmpty ? descCtrl.text : null,
                  iconCtrl.text, colorCtrl.text, isActive,
                );
              } else {
                await controller.createCategory(
                  nameCtrl.text, descCtrl.text.isNotEmpty ? descCtrl.text : null,
                  iconCtrl.text, colorCtrl.text,
                );
              }
            },
            child: Text(isEditing ? 'Modifier' : 'Créer'),
          ),
        ],
      ),
    );
  }

  void _showSubCategoryDialog(CategoryManagementController controller, int categoryId) {
    final nameCtrl = TextEditingController();
    final descCtrl = TextEditingController();

    Get.dialog(
      AlertDialog(
        title: const Text('Nouvelle sous-catégorie'),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(controller: nameCtrl, decoration: const InputDecoration(labelText: 'Nom')),
              TextField(controller: descCtrl, decoration: const InputDecoration(labelText: 'Description (optionnelle)')),
            ],
          ),
        ),
        actions: [
          TextButton(onPressed: () => Get.back(), child: const Text('Annuler')),
          ElevatedButton(
            onPressed: () async {
              if (nameCtrl.text.isEmpty) {
                Get.snackbar('Erreur', 'Le nom est requis');
                return;
              }
              Get.back();
              await controller.createSubCategory(categoryId, nameCtrl.text, descCtrl.text.isNotEmpty ? descCtrl.text : null);
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorValues.buttonPrimary,
              foregroundColor: Colors.white, // Texte blanc
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: const Text('Créer'),
          ),
        ],
      ),
    );
  }
}