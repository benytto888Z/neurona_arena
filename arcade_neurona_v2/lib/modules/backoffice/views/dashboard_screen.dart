import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../core/services/storage_service.dart';
import '../../../routes/app_pages.dart';
import '../controllers/dashboard_controller.dart';
import '../controllers/auth_controller.dart';
import '../../../core/values/color_values.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/models/quiz_model.dart';
import '../../../shared/widgets/layout/main_layout.dart';

class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final controller = Get.find<DashboardController>();
    final r = Responsive(context);

    return MainLayout(
      title: 'dashboard'.tr,
      actions: [
        IconButton(
          icon: Icon(Icons.settings, size: r.iconMD),
          onPressed: () => Get.toNamed(AppRoutes.BACKOFFICE_SETTINGS),
        ),
        IconButton(
          icon: Icon(Icons.logout, size: r.iconMD),
          onPressed: () => authController.logout(),
        ),
      ],
      body: Obx(() {
        if (controller.isLoading.value) {
          return Center(child: CircularProgressIndicator());
        }
        return SingleChildScrollView(
          padding: r.pagePaddingAll,
          child: ConstrainedBox(
            constraints: BoxConstraints(maxWidth: r.maxContentWidth),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildWelcomeBanner(r, controller),
                SizedBox(height: r.spaceLG),
                Text('statistics'.tr,
                    style: TextStyle(fontSize: r.fontH4, fontWeight: FontWeight.bold)),
                SizedBox(height: r.spaceMD),
                _buildStatsGrid(r, controller),
                SizedBox(height: r.spaceLG),
                Text('quick_actions'.tr,
                    style: TextStyle(fontSize: r.fontH4, fontWeight: FontWeight.bold)),
                SizedBox(height: r.spaceMD),
                _buildQuickActions(r),
                SizedBox(height: r.spaceLG),
                _buildRecentQuizzesSection(r, controller),
              ],
            ),
          ),
        );
      }),
    );
  }

  Widget _buildWelcomeBanner(Responsive r, DashboardController controller) {
    return Container(
      padding: r.cardPaddingAll,
      decoration: BoxDecoration(
        gradient: const LinearGradient(colors: [Color(0xFF25603D), Color(0xFF4FD22B)]),
        borderRadius: BorderRadius.circular(r.radiusXL),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: r.scale(32),
            backgroundColor: Colors.white,
            child: Text(
              controller.userName.value.isNotEmpty
                  ? controller.userName.value[0].toUpperCase()
                  : 'U',
              style: TextStyle(
                  fontSize: r.fontH4,
                  fontWeight: FontWeight.bold,
                  color: ColorValues.gamePrimary),
            ),
          ),
          SizedBox(width: r.spaceMD),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'welcome'.trParams({'name': controller.userName.value}),
                  style: TextStyle(
                      fontSize: r.fontH4,
                      fontWeight: FontWeight.bold,
                      color: Colors.white),
                ),
                Text(
                  controller.isSuperAdmin.value
                      ? 'super_admin'.tr
                      : 'quiz_creator'.tr,
                  style: TextStyle(fontSize: r.fontSM, color: Colors.white70),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsGrid(Responsive r, DashboardController controller) {
    final items = [
      {
        'title': 'total_quizzes'.tr,
        'value': controller.totalQuizzes.value.toString(),
        'icon': Icons.quiz,
        'color': ColorValues.gamePrimary
      },
      {
        'title': 'published'.tr,
        'value': controller.publishedQuizzes.value.toString(),
        'icon': Icons.public,
        'color': Colors.green
      },
      {
        'title': 'drafts'.tr,
        'value': controller.draftQuizzes.value.toString(),
        'icon': Icons.edit_note,
        'color': Colors.orange
      },
      {
        'title': 'total_plays'.tr,
        'value': controller.totalPlays.value.toString(),
        'icon': Icons.people,
        'color': ColorValues.gameSecondary
      },
      if (!r.isMobilePhone || r.width >= 600)
        {
          'title': 'public_quizzes'.tr,
          'value': controller.publicQuizzes.value.toString(),
          'icon': Icons.public,
          'color': ColorValues.gameTimer
        },
    ];

    int columns;
    if (r.isLandscape && r.isMobilePhone) {
      columns = 3;
    } else if (r.isTablet) {
      columns = r.isLandscape ? 4 : 2;
    } else if (r.isDesktop) {
      columns = 4;
    } else {
      columns = r.statsColumns;
    }

    final double aspectRatio = r.isLandscape && r.isMobilePhone ? 1.5 : 1.2;

    return GridView.count(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      crossAxisCount: columns,
      mainAxisSpacing: r.gridSpacing,
      crossAxisSpacing: r.gridSpacing,
      childAspectRatio: aspectRatio,
      children: items.map((item) {
        return Card(
          elevation: 2,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.radiusMD)),
          child: Padding(
            padding: r.cardPaddingAll,
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(item['icon'] as IconData,
                    size: r.iconLG * 1.2, color: item['color'] as Color),
                SizedBox(height: r.spaceSM),
                Text(
                  item['value'] as String,
                  style: TextStyle(
                      fontSize: r.fontSize(r.isLandscape ? 36 : 24),
                      fontWeight: FontWeight.bold),
                ),
                Text(
                  item['title'] as String,
                  style: TextStyle(fontSize: r.fontSM * 1.1),
                  textAlign: TextAlign.center,
                ),
              ],
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildQuickActions(Responsive r) {
    return Wrap(
      spacing: r.gridSpacing,
      runSpacing: r.gridSpacing,
      children: [
        _ActionCard(
          title: 'new_quiz'.tr,
          icon: Icons.add_circle_outline,
          color: ColorValues.gamePrimary,
          onTap: () => Get.toNamed(AppRoutes.BACKOFFICE_QUIZ_FORM),
        ),
        _ActionCard(
          title: 'library'.tr,
          icon: Icons.library_books,
          color: ColorValues.gameSecondary,
          onTap: () => Get.toNamed(AppRoutes.BACKOFFICE_LIBRARY),
        ),
        if (Get.find<StorageService>().canUseNeuroBot)
          _ActionCard(
            title: 'neurobot_ai'.tr,
            icon: Icons.auto_awesome,
            color: ColorValues.gameTimer,
            onTap: () => Get.toNamed(AppRoutes.BACKOFFICE_NEUROBOT),
          ),
      ],
    );
  }

  Widget _buildRecentQuizzesSection(Responsive r, DashboardController controller) {
    if (controller.recentQuizzes.isEmpty) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('recent_quizzes'.tr,
              style: TextStyle(fontSize: r.fontH4, fontWeight: FontWeight.bold)),
          SizedBox(height: r.spaceMD),
          Center(
            child: Padding(
              padding: r.pagePaddingAll,
              child: Text(
                'no_quizzes'.tr,
                style: TextStyle(fontSize: r.fontMD, color: Colors.grey),
              ),
            ),
          ),
        ],
      );
    }

    final columns = (r.isExtraLarge)
        ? 4
        : (r.isLargeScreen || r.isDesktop)
        ? 3
        : (r.isTablet)
        ? 2
        : 1;
    final cardWidth = columns == 1
        ? double.infinity
        : r.scale(columns == 2 ? 300 : (columns == 3 ? 280 : 250));
    final height = r.scale(180);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text('recent_quizzes'.tr,
                style: TextStyle(fontSize: r.fontH4, fontWeight: FontWeight.bold)),
            TextButton(
              onPressed: () => Get.toNamed(AppRoutes.BACKOFFICE_QUIZ_LIST),
              child: Text('view_all'.tr,
                  style: TextStyle(
                      fontSize: r.fontSM,
                      color: Colors.blue,
                      fontWeight: FontWeight.w800)),
            ),
          ],
        ),
        SizedBox(height: r.spaceMD),
        Wrap(
          spacing: r.gridSpacing,
          runSpacing: r.gridSpacing,
          children: controller.recentQuizzes.map((quiz) {
            return SizedBox(
              width: cardWidth,
              height: height,
              child: _RecentQuizCard(quiz: quiz),
            );
          }).toList(),
        ),
      ],
    );
  }
}

class _ActionCard extends StatelessWidget {
  final String title;
  final IconData icon;
  final Color color;
  final VoidCallback onTap;

  const _ActionCard({
    required this.title,
    required this.icon,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(r.radiusMD),
      child: Card(
        elevation: 2,
        shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(r.radiusMD)),
        child: SizedBox(
          width: r.scale(120),
          height: r.scale(100),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, size: r.iconLG, color: color),
              SizedBox(height: r.spaceSM),
              Text(title,
                  style: TextStyle(fontSize: r.fontSM, fontWeight: FontWeight.w500),
                  textAlign: TextAlign.center),
            ],
          ),
        ),
      ),
    );
  }
}

class _RecentQuizCard extends StatelessWidget {
  final QuizModel quiz;

  const _RecentQuizCard({required this.quiz});

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(r.radiusMD)),
      child: InkWell(
        onTap: () => Get.toNamed(AppRoutes.BACKOFFICE_QUIZ_EDIT,
            arguments: {'quiz_id': quiz.quizId}),
        borderRadius: BorderRadius.circular(r.radiusMD),
        child: Padding(
          padding: r.cardPaddingAll,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: r.iconLG,
                    height: r.iconLG,
                    decoration: BoxDecoration(
                      color: quiz.statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(r.radiusMD),
                    ),
                    child: Icon(Icons.quiz,
                        color: quiz.statusColor, size: r.iconMD),
                  ),
                  SizedBox(width: r.spaceSM),
                  Expanded(
                    child: Text(
                      quiz.title,
                      style: TextStyle(
                          fontSize: r.fontSM, fontWeight: FontWeight.bold),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
              SizedBox(height: r.spaceSM),
              Text(
                '${quiz.questionsCount} ${'questions'.tr} • ${quiz.playCount} ${'games'.tr}',
                style: TextStyle(fontSize: r.fontSM, color: Colors.grey[900]),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              const Spacer(),
              Container(
                padding: EdgeInsets.symmetric(
                    horizontal: r.paddingMD, vertical: r.paddingSM),
                decoration: BoxDecoration(
                  color: quiz.statusColor.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(r.radiusSM),
                ),
                child: Text(
                  quiz.statusLabel.tr,
                  style: TextStyle(
                      fontSize: r.fontXS,
                      fontWeight: FontWeight.w700,
                      color: quiz.statusColor),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}