import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/library_controller.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/values/color_values.dart';
import '../models/public_quiz_model.dart';

class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(LibraryController());
    final r = Responsive(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Bibliothèque publique'),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: r.iconMD),
          onPressed: () => Get.back(),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.filter_list, size: r.iconMD),
            onPressed: () => _showFilterDialog(controller, r),
          ),
          IconButton(
            icon: Icon(Icons.refresh, size: r.iconMD),
            onPressed: controller.refreshQuizzes,
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.quizzes.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.quizzes.isEmpty && !controller.isLoading.value) {
          return _buildEmpty(r, controller);
        }

        return RefreshIndicator(
          onRefresh: controller.refreshQuizzes,
          child: CustomScrollView(
            controller: controller.scrollController,
            slivers: [
              SliverPadding(
                padding: r.pagePaddingAll,
                sliver: _buildQuizListSliver(r, controller),
              ),
              if (controller.isLoading.value && controller.quizzes.isNotEmpty)
                const SliverToBoxAdapter(child: Center(child: CircularProgressIndicator())),
              SliverToBoxAdapter(child: SizedBox(height: r.paddingXXL)),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildQuizListSliver(Responsive r, LibraryController controller) {
    final columns = _getGridColumns(r);

    if (columns <= 1) {
      return SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            final quiz = controller.quizzes[index];
            return Padding(
              padding: EdgeInsets.only(bottom: r.spaceSM),
              child: _buildQuizCard(r, quiz, controller),
            );
          },
          childCount: controller.quizzes.length,
        ),
      );
    } else {
      final cardHeight = _getCardHeight(r, columns);
      return SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: r.gridSpacing,
          mainAxisSpacing: r.gridSpacing,
          mainAxisExtent: cardHeight,
        ),
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            final quiz = controller.quizzes[index];
            return _buildQuizCard(r, quiz, controller);
          },
          childCount: controller.quizzes.length,
        ),
      );
    }
  }

  int _getGridColumns(Responsive r) {
    if (r.isExtraLarge) return 4;
    if (r.isLargeScreen) return 3;
    if (r.isDesktop) return 3;
    if (r.isTablet) return 2;
    return 1;
  }

  double _getCardHeight(Responsive r, int columns) {
    if (r.isExtraLarge) return r.scale(280);
    if (r.isLargeScreen) return r.scale(290);
    if (r.isDesktop) return r.scale(300);
    if (r.isTablet) return r.scale(310);
    return 320;
  }

  Widget _buildQuizCard(Responsive r, PublicQuizModel quiz, LibraryController controller) {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.radiusMD)),
      child: InkWell(
        onTap: () => _showQuizDetails(quiz, controller),
        borderRadius: BorderRadius.circular(r.radiusMD),
        child: Padding(
          padding: r.cardPaddingAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // En-tête avec icône et titre
              Row(
                children: [
                  Container(
                    width: r.iconLG,
                    height: r.iconLG,
                    decoration: BoxDecoration(
                      color: (quiz.categoryColor != null
                          ? Color(int.parse(quiz.categoryColor!.replaceFirst('#', '0xFF')))
                          : ColorValues.gamePrimary)
                          .withOpacity(0.1),
                      borderRadius: BorderRadius.circular(r.radiusMD),
                    ),
                    child: Center(
                      child: Text(
                        quiz.categoryIcon ?? '📚',
                        style: TextStyle(fontSize: r.iconMD),
                      ),
                    ),
                  ),
                  SizedBox(width: r.spaceSM),
                  Expanded(
                    child: Text(
                      quiz.title,
                      style: TextStyle(fontSize: r.fontMD, fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: r.spaceSM),

              // Catégorie
              Text(
                quiz.categoryDisplay,
                style: TextStyle(fontSize: r.fontXS, color: Colors.grey),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(height: r.spaceSM),

              // Tags (difficulté, mode, nombre de questions)
              Wrap(
                spacing: r.spaceXS,
                children: [
                  _buildTag(r, quiz.difficultyLabel, quiz.difficultyColor),
                  _buildTag(r, quiz.gameModeLabel, ColorValues.gameSecondary),
                  _buildTag(r, '${quiz.questionCount} questions', ColorValues.info),
                ],
              ),
              const Spacer(),

              // Auteur et bouton dupliquer
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    quiz.author,
                    style: TextStyle(fontSize: r.fontXS, color: Colors.grey),
                  ),
                  ElevatedButton(
                    onPressed: () => controller.duplicateQuiz(quiz),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: ColorValues.gamePrimary,
                      foregroundColor: Colors.white,
                      padding: EdgeInsets.symmetric(horizontal: r.paddingMD, vertical: r.paddingSM),
                    ),
                    child: Text('Dupliquer', style: TextStyle(fontSize: r.fontXS)),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTag(Responsive r, String label, Color color) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: r.paddingSM, vertical: r.paddingXS),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(r.radiusSM),
      ),
      child: Text(label, style: TextStyle(fontSize: r.fontXS, color: color)),
    );
  }

  Widget _buildEmpty(Responsive r, LibraryController controller) {
    return Center(
      child: Padding(
        padding: r.pagePaddingAll,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.library_books, size: r.iconSize(64), color: Colors.grey),
            SizedBox(height: r.spaceMD),
            Text('Aucun quiz public', style: TextStyle(fontSize: r.fontLG)),
            SizedBox(height: r.spaceSM),
            Text('Modifiez les filtres ou réessayez', style: TextStyle(fontSize: r.fontSM)),
            SizedBox(height: r.spaceLG),
            OutlinedButton.icon(
              onPressed: controller.resetFilters,
              icon: Icon(Icons.refresh, size: r.iconSM),
              label: Text('Réinitialiser les filtres'),
            ),
          ],
        ),
      ),
    );
  }

  void _showQuizDetails(PublicQuizModel quiz, LibraryController controller) {
    Get.dialog(
      AlertDialog(
        title: Text(quiz.title),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Catégorie: ${quiz.categoryDisplay}'),
            Text('Difficulté: ${quiz.difficultyLabel}'),
            Text('Mode: ${quiz.gameModeLabel}'),
            Text('Questions: ${quiz.questionCount}'),
            Text('Auteur: ${quiz.author}'),
            Text('Créé le: ${_formatDate(quiz.createdAt)}'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Get.back(),
            child: const Text('Fermer'),
          ),
          ElevatedButton(
            onPressed: () {
              Get.back();
              controller.duplicateQuiz(quiz);
            },
            child: const Text('Dupliquer'),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showFilterDialog(LibraryController controller, Responsive r) {
    Get.dialog(
      Dialog(
        child: Container(
          padding: r.cardPaddingAll,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('Filtres', style: TextStyle(fontSize: r.fontLG, fontWeight: FontWeight.bold)),
              SizedBox(height: r.spaceMD),
              DropdownButtonFormField<String>(
                value: controller.selectedDifficulty.value,
                hint: const Text('Difficulté'),
                items: const [
                  DropdownMenuItem(value: null, child: Text('Toutes')),
                  DropdownMenuItem(value: 'facile', child: Text('Facile')),
                  DropdownMenuItem(value: 'moyen', child: Text('Moyen')),
                  DropdownMenuItem(value: 'difficile', child: Text('Difficile')),
                ],
                onChanged: (v) => controller.selectedDifficulty.value = v,
              ),
              SizedBox(height: r.spaceMD),
              DropdownButtonFormField<String>(
                value: controller.selectedGameMode.value,
                hint: const Text('Mode de jeu'),
                items: const [
                  DropdownMenuItem(value: null, child: Text('Tous')),
                  DropdownMenuItem(value: '1_player', child: Text('1 Joueur')),
                  DropdownMenuItem(value: '2_players', child: Text('2 Joueurs')),
                  DropdownMenuItem(value: '3_players', child: Text('3 Joueurs')),
                  DropdownMenuItem(value: '4_players', child: Text('4 Joueurs')),
                ],
                onChanged: (v) => controller.selectedGameMode.value = v,
              ),
              SizedBox(height: r.spaceMD),
              TextField(
                onChanged: controller.search,
                decoration: const InputDecoration(
                  labelText: 'Rechercher',
                  prefixIcon: Icon(Icons.search),
                ),
              ),
              SizedBox(height: r.spaceLG),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: controller.resetFilters,
                      child: const Text('Réinitialiser'),
                    ),
                  ),
                  SizedBox(width: r.spaceSM),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: () {
                        Get.back();
                        controller.applyFilters();
                      },
                      child: const Text('Appliquer'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}