import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../../core/utils/responsive.dart';
import '../../../../core/values/color_values.dart';
import '../../../../core/styles/app_styles.dart';
import '../../../../shared/models/quiz_model.dart';

class QuizCard extends StatelessWidget {
  final QuizModel quiz;
  final VoidCallback onTap;
  final VoidCallback onExport;  // ← nouveau
  final VoidCallback onQuestions;
  final VoidCallback onDuplicate;
  final VoidCallback onDelete;
  final VoidCallback? onPublish;
  final VoidCallback? onShare;

  const QuizCard({
    super.key,
    required this.quiz,
    required this.onTap,
    required this.onExport,
    required this.onQuestions,
    required this.onDuplicate,
    required this.onDelete,
    this.onPublish,
    this.onShare,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.cardRadius)),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(r.cardRadius),
        child: Padding(
          padding: EdgeInsets.all(r.cardPadding),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              // En-tête : icône, titre, statut
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    width: r.quizCardIconSize,
                    height: r.quizCardIconSize,
                    decoration: BoxDecoration(
                      color: quiz.statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(r.radiusMD),
                    ),
                    child: Icon(Icons.quiz, color: quiz.statusColor, size: r.iconMD),
                  ),
                  SizedBox(width: r.spaceSM),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          quiz.title,
                          style: TextStyle(fontSize: r.quizCardTitleSize, fontWeight: FontWeight.bold),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                        ),
                        SizedBox(height: r.spaceXS),
                        Text(
                          quiz.categoryFullName,
                          style: TextStyle(fontSize: r.fontXS, color: ColorValues.textSecondary),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: r.paddingSM, vertical: r.paddingXS),
                    decoration: BoxDecoration(
                      color: quiz.statusColor.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(r.radiusSM),
                    ),
                    child: Text(
                      quiz.statusLabel,
                      style: TextStyle(fontSize: r.tagFontSize, color: quiz.statusColor),
                    ),
                  ),
                ],
              ),
              SizedBox(height: r.spaceMD),

              // ID copiable (Wrap pour éviter overflow)
              Flexible(
                child: InkWell(
                  onTap: () {
                    Clipboard.setData(ClipboardData(text: quiz.quizId));
                    Get.snackbar('Copié', 'Code ${quiz.quizId} copié', snackPosition: SnackPosition.BOTTOM);
                  },
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: r.paddingSM, vertical: r.paddingXS),
                    decoration: BoxDecoration(
                      color: ColorValues.gamePrimary.withOpacity(0.1),
                      borderRadius: BorderRadius.circular(r.radiusSM),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.tag, size: r.iconXS, color: ColorValues.gamePrimary),
                        SizedBox(width: r.spaceXS),
                        Flexible(
                          child: Text(
                            quiz.quizId,
                            style: TextStyle(fontSize: r.quizIdFontSize, fontFamily: 'monospace'),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                        SizedBox(width: r.spaceXS),
                        Icon(Icons.copy, size: r.iconXS, color: ColorValues.gamePrimary),
                      ],
                    ),
                  ),
                ),
              ),
              SizedBox(height: r.spaceSM),

              // Tags (Wrap gère déjà l'overflow)
              Wrap(
                spacing: r.spaceXS,
                runSpacing: r.spaceXS,
                children: [
                  _buildTag(r, quiz.difficultyLabel, _difficultyColor(quiz.difficulty)),
                  _buildTag(r, quiz.gameModeLabel, ColorValues.gameSecondary),
                  _buildTag(r, '${quiz.questionsCount} questions', ColorValues.info),
                  _buildTag(r, '${quiz.playCount} parties', ColorValues.textSecondary),
                ],
              ),
              SizedBox(height: r.spaceMD),

              // Actions : Wrap au lieu de Row
              Wrap(
                spacing: r.spaceSM,
                runSpacing: r.spaceSM,
                alignment: WrapAlignment.center,
                children: [
                  _actionButton(r, Icons.question_answer, 'Questions', onQuestions),
                  _actionButton(r, Icons.copy, 'Dupliquer', onDuplicate),
                  if (onPublish != null) _actionButton(r, Icons.publish, 'Publier', onPublish!),
                  if (onShare != null) _actionButton(r, Icons.share, 'Partager', onShare!),
                  _actionButton(r, Icons.delete, 'Supprimer', onDelete),
                  _actionButton(
                    r,
                    Icons.download,
                    'Exporter',
                    onExport,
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
      child: Text(label, style: TextStyle(fontSize: r.tagFontSize, color: color)),
    );
  }

  Widget _actionButton(Responsive r, IconData icon, String label, VoidCallback onTap) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(r.radiusSM),
      child: Padding(
        padding: EdgeInsets.symmetric(horizontal: r.paddingSM, vertical: r.paddingXS),
        child: Column(
          children: [
            Icon(icon, size: r.iconSM, color: ColorValues.gamePrimary),
            SizedBox(height: r.spaceXS),
            Text(label, style: TextStyle(fontSize: r.fontXS, color: ColorValues.gamePrimary)),
          ],
        ),
      ),
    );
  }

  Color _difficultyColor(String difficulty) {
    switch (difficulty) {
      case 'facile': return Colors.green;
      case 'moyen': return Colors.orange;
      case 'difficile': return Colors.red;
      default: return ColorValues.textSecondary;
    }
  }
}