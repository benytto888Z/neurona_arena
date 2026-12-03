import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';
import '../../../routes/app_pages.dart';
import '../../../shared/models/quiz_model.dart';
import '../controllers/quiz_controller.dart';
import 'widgets/quiz_card.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/widgets/common/na_button.dart';
import '../../../shared/widgets/common/na_loading.dart';
import '../../../shared/widgets/layout/main_layout.dart';

class QuizListScreen extends GetView<QuizController> {
  const QuizListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    if (!Get.isRegistered<QuizController>()) Get.put(QuizController());

    return MainLayout(
      title: 'my_quizzes'.tr,
      actions: [
        IconButton(
          icon: Icon(Icons.refresh, size: r.iconMD),
          onPressed: controller.refreshList,
          tooltip: 'Actualiser',
        ),
      ],
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Get.toNamed(AppRoutes.BACKOFFICE_QUIZ_FORM),
        icon: Icon(Icons.add, size: r.iconSize(20)),
        label: Text('new_quiz'.tr, style: TextStyle(fontSize: r.fontSM)),
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.quizzes.isEmpty) {
          return NaLoading(message: 'Chargement des quiz...');
        }

        if (controller.quizzes.isEmpty && !controller.isLoading.value) {
          return _buildEmpty(r);
        }

        return RefreshIndicator(
          onRefresh: controller.refreshList,
          child: CustomScrollView(
            controller: controller.scrollController,
            slivers: [
              SliverPadding(
                padding: r.pagePaddingAll,
                sliver: _buildQuizListSliver(r),
              ),
              if (controller.hasMore.value)
                const SliverToBoxAdapter(child: NaLoading(message: 'Chargement...')),
              SliverToBoxAdapter(child: SizedBox(height: r.paddingXXL + 40)),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildQuizListSliver(Responsive r) {
    final columns = _getGridColumns(r);

    if (columns <= 1) {
      // Mobile : liste verticale
      return SliverList(
        delegate: SliverChildBuilderDelegate(
              (context, index) {
            final quiz = controller.quizzes[index];
            return Padding(
              padding: EdgeInsets.only(bottom: r.spaceSM + 4),
              child: QuizCard(
                quiz: quiz,
                onTap: () => _goToDetail(quiz),
                onQuestions: () => _goToQuestions(quiz),
                onDuplicate: () => controller.duplicateQuiz(quiz),
                onDelete: () => controller.deleteQuiz(quiz),
                onExport: () => controller.exportQuiz(quiz),
                onPublish: quiz.status == 'draft' ? () => controller.publishQuiz(quiz) : null,
                onShare: quiz.status == 'published' ? () => _shareQuiz(quiz) : null,
              ),
            );
          },
          childCount: controller.quizzes.length,
        ),
      );
    } else {
      // Tablette / Desktop : grille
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
            return QuizCard(
              quiz: quiz,
              onTap: () => _goToDetail(quiz),
              onQuestions: () => _goToQuestions(quiz),
              onDuplicate: () => controller.duplicateQuiz(quiz),
              onDelete: () => controller.deleteQuiz(quiz),
              onExport: () => controller.exportQuiz(quiz),
              onPublish: quiz.status == 'draft' ? () => controller.publishQuiz(quiz) : null,
              onShare: quiz.status == 'published' ? () => _shareQuiz(quiz) : null,
            );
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
    if (r.isExtraLarge) return r.scale(340);
    if (r.isLargeScreen) return r.scale(360);
    if (r.isDesktop) return r.scale(380);
    if (r.isTablet) return r.scale(400);
    return 420;
  }

  Widget _buildEmpty(Responsive r) {
    return Center(
      child: Padding(
        padding: r.pagePaddingAll,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.quiz_outlined, size: r.iconSize(72), color: Colors.grey.shade300),
            SizedBox(height: r.spaceLG),
            Text('no_quizzes'.tr, style: TextStyle(fontSize: r.fontSize(18), fontWeight: FontWeight.w600)),
            SizedBox(height: r.spaceSM),
            Text('Créez votre premier quiz ou générez-en un avec NeuroBot AI', style: TextStyle(fontSize: r.fontSM)),
            SizedBox(height: r.spaceLG),
            r.isMobilePhone
                ? Column(
              children: [
                NaButton(
                  text: 'new_quiz'.tr,
                  onPressed: () => Get.toNamed(AppRoutes.BACKOFFICE_QUIZ_FORM),
                  icon: Icons.add,
                ),
                SizedBox(height: r.spaceSM),
                if (Get.find<StorageService>().canUseNeuroBot)
                  NaButton(
                    text: 'neurobot_ai'.tr,
                    onPressed: () => Get.toNamed(AppRoutes.BACKOFFICE_NEUROBOT),
                    type: NaButtonType.secondary,
                    icon: Icons.auto_awesome,
                  ),
              ],
            )
                : Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                NaButton(
                  text: 'new_quiz'.tr,
                  onPressed: () => Get.toNamed(AppRoutes.BACKOFFICE_QUIZ_FORM),
                  icon: Icons.add,
                  isFullWidth: false,
                ),
                SizedBox(width: r.spaceMD),
                if (Get.find<StorageService>().canUseNeuroBot)
                  NaButton(
                    text: 'neurobot_ai'.tr,
                    onPressed: () => Get.toNamed(AppRoutes.BACKOFFICE_NEUROBOT),
                    type: NaButtonType.secondary,
                    icon: Icons.auto_awesome,
                    isFullWidth: false,
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _goToDetail(QuizModel quiz) {
    Get.toNamed(AppRoutes.BACKOFFICE_QUIZ_EDIT, arguments: {'quiz_id': quiz.quizId});
  }

  void _goToQuestions(QuizModel quiz) {
    Get.toNamed(AppRoutes.BACKOFFICE_QUESTION_LIST, arguments: {
      'quiz_id': quiz.quizId,
      'quiz_title': quiz.title,
    });
  }

  void _shareQuiz(QuizModel quiz) {
    Get.toNamed(AppRoutes.BACKOFFICE_SHARES, arguments: {'quiz_id': quiz.quizId, 'quiz_title': quiz.title});
  }
}