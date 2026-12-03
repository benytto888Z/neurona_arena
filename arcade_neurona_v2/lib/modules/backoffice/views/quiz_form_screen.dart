import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/values/color_values.dart';
import '../controllers/quiz_form_controller.dart';
import '../../../core/utils/responsive.dart';


class QuizFormScreen extends StatelessWidget {
  const QuizFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<QuizFormController>();
    final r = Responsive(context);

    final useTwoColumns = r.shouldUseGrid; // largeur >= 600

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorValues.buttonSecondary,
        title: Text(controller.quizId.value.isEmpty ? 'Nouveau Quiz' : 'Modifier Quiz'),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: r.iconMD),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }
        return Form(
          key: controller.formKey,
          child: SingleChildScrollView(
            padding: r.pagePaddingAll,
            child: useTwoColumns
                ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: _buildLeftColumn(r, controller),
                ),
                SizedBox(width: r.spaceLG),
                Expanded(
                  child: _buildRightColumn(r, controller),
                ),
              ],
            )
                : Column(
              children: [
                _buildLeftColumn(r, controller),
                _buildRightColumn(r, controller),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildLeftColumn(Responsive r, QuizFormController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: controller.titleController,
          decoration:  InputDecoration(labelText: 'Titre du quiz',
          labelStyle: TextStyle(fontSize: r.fontSize(18)),),
          validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
        ),
        SizedBox(height: r.spaceMD),
        TextFormField(
          controller: controller.descriptionController,
          decoration:  InputDecoration(labelText: 'Description',
            labelStyle: TextStyle(fontSize: r.fontSize(18)),),
          maxLines: 3,
        ),
        SizedBox(height: r.spaceMD),
        Obx(() => DropdownButtonFormField<int>(
          value: controller.selectedCategory.value,
          items: [
            const DropdownMenuItem(value: null, child: Text('Aucune catégorie')),
            ...controller.categories.map((cat) => DropdownMenuItem(
              value: cat.id,
              child: Text(cat.name),
            )),
          ],
          onChanged: controller.onCategoryChanged,
          decoration:  InputDecoration(labelText: 'Catégorie',
            labelStyle: TextStyle(fontSize: r.fontSize(18.7)),),
        )),
        SizedBox(height: r.spaceMD),
        Obx(() {
          if (controller.isLoadingSubcategories.value) {
            return const Padding(
              padding: EdgeInsets.all(8.0),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return DropdownButtonFormField<int>(
            value: controller.selectedSubcategory.value,
            items: [
              const DropdownMenuItem(value: null, child: Text('Aucune sous-catégorie')),
              ...controller.subcategories.map((sub) => DropdownMenuItem(
                value: sub.id,
                child: Text(sub.name),
              )),
            ],
            onChanged: (v) => controller.selectedSubcategory.value = v,
            decoration:  InputDecoration(labelText: 'Sous-catégorie',
              labelStyle: TextStyle(fontSize: r.fontSize(18.7)),),
          );
        }),
      ],
    );
  }

  Widget _buildRightColumn(Responsive r, QuizFormController controller) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        DropdownButtonFormField<String>(
          value: controller.selectedLanguage.value,
          items: const [
            DropdownMenuItem(value: 'fr', child: Text('Français')),
            DropdownMenuItem(value: 'en', child: Text('English')),
            DropdownMenuItem(value: 'es', child: Text('Español')),
            DropdownMenuItem(value: 'de', child: Text('Deutsch')),
          ],
          onChanged: (v) => controller.selectedLanguage.value = v!,
          decoration:  InputDecoration(labelText: 'Langue',
            labelStyle: TextStyle(fontSize: r.fontSize(18.7)),),
        ),
        SizedBox(height: r.spaceMD),
        DropdownButtonFormField<String>(
          value: controller.selectedDifficulty.value,
          items: const [
            DropdownMenuItem(value: 'facile', child: Text('Facile')),
            DropdownMenuItem(value: 'moyen', child: Text('Moyen')),
            DropdownMenuItem(value: 'difficile', child: Text('Difficile')),
          ],
          onChanged: (v) => controller.selectedDifficulty.value = v!,
          decoration:  InputDecoration(labelText: 'Difficulté',
            labelStyle: TextStyle(fontSize: r.fontSize(18.7)),),
        ),
        SizedBox(height: r.spaceMD),
        DropdownButtonFormField<String>(
          value: controller.selectedGameMode.value,
          items: const [
            DropdownMenuItem(value: '1_player', child: Text('1 Joueur')),
            DropdownMenuItem(value: '2_players', child: Text('2 Joueurs')),
            DropdownMenuItem(value: '3_players', child: Text('3 Joueurs')),
            DropdownMenuItem(value: '4_players', child: Text('4 Joueurs')),
          ],
          onChanged: (v) => controller.selectedGameMode.value = v!,
          decoration:  InputDecoration(labelText: 'Mode de jeu',
            labelStyle: TextStyle(fontSize: r.fontSize(18.7)),),
        ),
        SizedBox(height: r.spaceMD),
        Obx(() => SwitchListTile(
          title: const Text('Quiz public'),
          value: controller.isPublic.value,
          onChanged: (v) => controller.isPublic.value = v,
        )),
        SizedBox(height: r.spaceLG),
        SizedBox(
          width: double.infinity,
          height: r.buttonHeight,
          child: ElevatedButton(
            onPressed: controller.saveQuiz,
            style: ElevatedButton.styleFrom(
              backgroundColor: ColorValues.buttonPrimary,
              foregroundColor: Colors.white, // Texte blanc
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            child: Text(controller.quizId.value.isEmpty ? 'Créer' : 'Mettre à jour'),
          )
        ),
      ],
    );
  }
}