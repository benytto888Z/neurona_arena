import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../core/values/color_values.dart';
import '../../../routes/app_pages.dart';
import '../../../shared/services/api_service.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/styles/app_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../shared/models/category_model.dart';
import '../../backoffice/controllers/dashboard_controller.dart';
import '../controllers/quiz_controller.dart';

class NeuroBotGenerateScreen extends StatefulWidget {
  const NeuroBotGenerateScreen({super.key});

  @override
  State<NeuroBotGenerateScreen> createState() =>
      _NeuroBotGenerateScreenState();
}

class _NeuroBotGenerateScreenState extends State<NeuroBotGenerateScreen> {
  final ApiService _api = Get.find();

  final formKey = GlobalKey<FormState>();

  // Paramètres
  final gameMode = '3_players'.obs;
  final categoryId = Rxn<int>();
  final subcategoryId = Rxn<int>();
  final language = 'fr'.obs;
  final difficulty = 'moyen'.obs;
  final customTopic = ''.obs;
  final title = ''.obs;

  // États de chargement
  final isLoading = false.obs;
  final isGenerating = false.obs;
  final isLoadingSubcategories = false.obs;
  final currentMessage = ''.obs;

  // Listes pour les dropdowns
  final categories = <CategoryModel>[].obs;
  final subcategories = <SubCategoryModel>[].obs;

  @override
  void initState() {
    super.initState();
    loadCategories();
  }

  Future<void> loadCategories() async {
    try {
      categories.value = await _api.getCategories();
    } catch (e) {
      Helpers.showError('Erreur chargement catégories');
    }
  }

  Future<void> onCategoryChanged(int? catId) async {
    categoryId.value = catId;
    subcategoryId.value = null;
    if (catId != null) {
      isLoadingSubcategories.value = true;
      try {
        subcategories.value = await _api.getSubCategories(catId);
      } catch (e) {
        subcategories.clear();
      } finally {
        isLoadingSubcategories.value = false;
      }
    } else {
      subcategories.clear();
    }
  }

  Future<void> generateQuiz() async {
    if (!formKey.currentState!.validate()) return;

    if (subcategoryId.value != null && categoryId.value == null) {
      Helpers.showError('Veuillez d’abord choisir une catégorie');
      return;
    }

    isGenerating.value = true;
    isLoading.value = true;
    currentMessage.value =
    'Génération en cours... (peut prendre 1 à 2 minutes)';

    try {
      final response = await _api.generateQuizWithLongTimeout({
        'game_mode': gameMode.value,
        'category_id': categoryId.value,
        'subcategory_id': subcategoryId.value,
        'language': language.value,
        'difficulty': difficulty.value,
        'custom_topic': customTopic.value.isEmpty ? null : customTopic.value,
        'title': title.value.isEmpty ? null : title.value,
      });

      if (response['success'] == true) {
        Helpers.showSuccess('Quiz généré avec succès !');
        _refreshQuizLists();
        Get.offNamed(AppRoutes.BACKOFFICE_QUIZ_LIST);
      } else {
        Helpers.showError(response['message'] ?? 'Erreur génération');
      }
    } catch (e) {
      Helpers.showError('Erreur : $e');
    } finally {
      isGenerating.value = false;
      isLoading.value = false;
    }
  }

  void _refreshQuizLists() {
    if (Get.isRegistered<DashboardController>()) {
      Get.find<DashboardController>().loadDashboardData();
    }
    if (Get.isRegistered<QuizController>()) {
      Get.find<QuizController>().refreshList();
    }
  }

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final useTwoColumns = r.shouldUseGrid; // largeur >= 600

    return Scaffold(
      appBar: AppBar(
        backgroundColor: ColorValues.buttonSecondary,
        title: Text('neurobot_ai'.tr, style: TextStyle(color: Colors.white)),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Colors.white),
          onPressed: () => Get.back(),
        ),
      ),
      body: Obx(() {
        if (isGenerating.value) {
          return _buildProgressView(r);
        }
        return Form(
          key: formKey,
          child: SingleChildScrollView(
            padding: r.pagePaddingAll,
            child: useTwoColumns
                ? Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: _buildLeftColumn(r)),
                SizedBox(width: r.spaceLG),
                Expanded(child: _buildRightColumn(r)),
              ],
            )
                : Column(
              children: [
                _buildLeftColumn(r),
                _buildRightColumn(r),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildProgressView(Responsive r) {
    return Center(
      child: Padding(
        padding: r.pagePaddingAll,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const CircularProgressIndicator(),
            SizedBox(height: r.spaceLG),
            Text(
              currentMessage.value,
              style: AppStyles.style16Bold,
              textAlign: TextAlign.center,
            ),
            SizedBox(height: r.spaceMD),
            const LinearProgressIndicator(),
          ],
        ),
      ),
    );
  }

  Widget _buildLeftColumn(Responsive r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Mode de jeu
        DropdownButtonFormField<String>(
          value: gameMode.value,
          items: const [
            DropdownMenuItem(value: '1_player', child: Text('1 Joueur')),
            DropdownMenuItem(value: '2_players', child: Text('2 Joueurs')),
            DropdownMenuItem(value: '3_players', child: Text('3 Joueurs')),
            DropdownMenuItem(value: '4_players', child: Text('4 Joueurs')),
          ],
          onChanged: (v) => gameMode.value = v!,
          decoration: InputDecoration(
            labelText: 'Mode de jeu',
            labelStyle: TextStyle(fontSize: r.fontSize(19.5)),
          ),
        ),
        SizedBox(height: r.spaceMD),

        // Catégorie
        Obx(() => DropdownButtonFormField<int>(
          value: categoryId.value,
          items: [
            const DropdownMenuItem(value: null, child: Text('Aucune catégorie')),
            ...categories.map(
                  (cat) => DropdownMenuItem(value: cat.id, child: Text(cat.name)),
            ),
          ],
          onChanged: onCategoryChanged,
          decoration: InputDecoration(
            labelText: 'Catégorie (optionnelle)',
            labelStyle: TextStyle(fontSize: r.fontSize(19.5)),
          ),
        )),
        SizedBox(height: r.spaceMD),

        // Sous-catégorie
        Obx(() {
          if (isLoadingSubcategories.value) {
            return const Padding(
              padding: EdgeInsets.all(8.0),
              child: Center(child: CircularProgressIndicator()),
            );
          }
          return DropdownButtonFormField<int>(
            value: subcategoryId.value,
            items: [
              const DropdownMenuItem(value: null, child: Text('Aucune sous-catégorie')),
              ...subcategories.map(
                    (sub) => DropdownMenuItem(value: sub.id, child: Text(sub.name)),
              ),
            ],
            onChanged: (v) => subcategoryId.value = v,
            decoration: InputDecoration(
              labelText: 'Sous-catégorie (optionnelle)',
              labelStyle: TextStyle(fontSize: r.fontSize(19.5)),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildRightColumn(Responsive r) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // Langue
        DropdownButtonFormField<String>(
          value: language.value,
          items: const [
            DropdownMenuItem(value: 'fr', child: Text('Français')),
            DropdownMenuItem(value: 'en', child: Text('English')),
            DropdownMenuItem(value: 'es', child: Text('Español')),
            DropdownMenuItem(value: 'de', child: Text('Deutsch')),
          ],
          onChanged: (v) => language.value = v!,
          decoration: InputDecoration(
            labelText: 'Langue',
            labelStyle: TextStyle(fontSize: r.fontSize(19.5)),
          ),
        ),
        SizedBox(height: r.spaceMD),

        // Difficulté
        DropdownButtonFormField<String>(
          value: difficulty.value,
          items: const [
            DropdownMenuItem(value: 'facile', child: Text('Facile')),
            DropdownMenuItem(value: 'moyen', child: Text('Moyen')),
            DropdownMenuItem(value: 'difficile', child: Text('Difficile')),
          ],
          onChanged: (v) => difficulty.value = v!,
          decoration: InputDecoration(
            labelText: 'Difficulté',
            labelStyle: TextStyle(fontSize: r.fontSize(19.5)),
          ),
        ),
        SizedBox(height: r.spaceMD),

        // Thème personnalisé
        TextFormField(
          onChanged: (v) => customTopic.value = v,
          decoration: InputDecoration(
            labelText: 'Thème personnalisé (optionnel)',
            labelStyle: TextStyle(fontSize: r.fontSize(18)),
            hintText: 'Ex: Capitales du monde',
          ),
        ),
        SizedBox(height: r.spaceMD),

        // Titre personnalisé
        TextFormField(
          onChanged: (v) => title.value = v,
          decoration: InputDecoration(
            labelText: 'Titre du quiz (optionnel)',
            labelStyle: TextStyle(fontSize: r.fontSize(18)),
          ),
        ),
        SizedBox(height: r.spaceLG),

        // Bouton générer
        SizedBox(
          width: double.infinity,
          height: r.buttonHeight,
          child: ElevatedButton.icon(
            onPressed: isLoading.value ? null : generateQuiz,
            style: ElevatedButton.styleFrom(
              backgroundColor:   ColorValues.buttonPrimary,
              foregroundColor: Colors.white,
              minimumSize: const Size(double.infinity, 50),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12),
              ),
            ),
            icon: const Icon(Icons.auto_awesome),
            label: Text(
              'Générer avec NeuroBot AI',
              style: TextStyle(fontSize: r.fontSize(18)),
            ),
          )
        ),
      ],
    );
  }
}