import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/question_controller.dart';
import '../../../core/utils/responsive.dart';
import '../../../shared/models/question_model.dart';

class QuestionListScreen extends StatelessWidget {
  const QuestionListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(QuestionController());
    final r = Responsive(context);

    return Scaffold(
      appBar: AppBar(
        title: Text('Questions - ${controller.quizTitle}'),
        centerTitle: true,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, size: r.iconMD),
          onPressed: () => Get.back(),
        ),
        actions: [
          PopupMenuButton<int>(
            onSelected: (round) => controller.addQuestion(round),
            itemBuilder: (context) => [
              const PopupMenuItem(value: 1, child: Text('Round 1 - Sélection')),
              const PopupMenuItem(value: 2, child: Text('Round 2 - Hot Challenge')),
              const PopupMenuItem(value: 3, child: Text('Round 3 - Défi')),
              const PopupMenuItem(value: 4, child: Text('Round 4 - Finale')),
            ],
            child: const Icon(Icons.add),
          ),
        ],
      ),
      body: Obx(() {
        if (controller.isLoading.value) {
          return const Center(child: CircularProgressIndicator());
        }

        bool hasAnyQuestion = controller.questionsByRound.values.any((list) => list.isNotEmpty);
        if (!hasAnyQuestion) {
          return _buildEmpty(r, controller);
        }

        return DefaultTabController(
          length: 4,
          child: Column(
            children: [
              const TabBar(
                tabs: [
                  Tab(text: 'Round 1\nSélection'),
                  Tab(text: 'Round 2\nHot Challenge'),
                  Tab(text: 'Round 3\nDéfi'),
                  Tab(text: 'Round 4\nFinale'),
                ],
                labelStyle: TextStyle(fontWeight: FontWeight.bold),
              ),
              Expanded(
                child: TabBarView(
                  children: List.generate(4, (index) {
                    final roundNum = index + 1;
                    final questions = controller.questionsByRound[roundNum] ?? [];
                    return _RoundQuestionsList(
                      roundNumber: roundNum,
                      questions: questions,
                      controller: controller,
                    );
                  }),
                ),
              ),
            ],
          ),
        );
      }),
    );
  }

  Widget _buildEmpty(Responsive r, QuestionController controller) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.question_mark, size: r.iconSize(64), color: Colors.grey),
          SizedBox(height: r.spaceMD),
          Text('Aucune question pour ce quiz', style: TextStyle(fontSize: r.fontMD)),
          SizedBox(height: r.spaceLG),
          ElevatedButton(
            onPressed: () => controller.addQuestion(1),
            child: Text('Ajouter une question', style: TextStyle(fontSize: r.fontSM)),
          ),
        ],
      ),
    );
  }
}

class _RoundQuestionsList extends StatelessWidget {
  final int roundNumber;
  final List<QuestionModel> questions;
  final QuestionController controller;

  const _RoundQuestionsList({
    required this.roundNumber,
    required this.questions,
    required this.controller,
  });

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    if (questions.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.question_mark, size: r.iconSize(48), color: Colors.grey),
            SizedBox(height: r.spaceMD),
            Text('Aucune question pour ce round', style: TextStyle(fontSize: r.fontSM)),
            SizedBox(height: r.spaceLG),
            ElevatedButton(
              onPressed: () => controller.addQuestion(roundNumber),
              child: Text('Ajouter une question', style: TextStyle(fontSize: r.fontSM)),
            ),
          ],
        ),
      );
    }

    final columns = _getGridColumns(r);
    if (columns <= 1) {
      // Mobile : liste verticale
      return ListView.builder(
        padding: r.pagePaddingAll,
        itemCount: questions.length,
        itemBuilder: (context, index) {
          final q = questions[index];
          return Card(
            margin: EdgeInsets.only(bottom: r.spaceSM),
            child: ListTile(
              leading: CircleAvatar(child: Text('${index + 1}')),
              title: Text(
                q.text,
                maxLines: 2,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: r.fontSM, fontWeight: FontWeight.w600),
              ),
              subtitle: Text(
                'Timer: ${q.timerSeconds}s • ${q.difficultyLabel} • ${q.hasMedia ? 'Média' : 'Texte'}',
                style: TextStyle(fontSize: r.fontXS),
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  // Menu déroulant pour déplacer
                  PopupMenuButton<int>(
                    icon: Icon(Icons.drive_file_move, size: r.iconSM),
                    onSelected: (targetRound) => controller.moveToRound(q, targetRound),
                    tooltip: 'Déplacer vers un autre round',
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 1, child: Text('Round 1 - Sélection')),
                      const PopupMenuItem(value: 2, child: Text('Round 2 - Hot Challenge')),
                      const PopupMenuItem(value: 3, child: Text('Round 3 - Défi')),
                      const PopupMenuItem(value: 4, child: Text('Round 4 - Finale')),
                    ],
                  ),
                  IconButton(
                    icon: Icon(Icons.edit, size: r.iconSM, color: Colors.blue),
                    onPressed: () => controller.editQuestion(q),
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, size: r.iconSM, color: Colors.red),
                    onPressed: () => controller.deleteQuestion(q),
                  ),
                ],
              ),
            ),
          );
        },
      );
    } else {
      // Tablette / Desktop : grille
      final cardHeight = _getCardHeight(r, columns);
      return GridView.builder(
        padding: r.pagePaddingAll,
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: columns,
          crossAxisSpacing: r.gridSpacing,
          mainAxisSpacing: r.gridSpacing,
          mainAxisExtent: cardHeight,
        ),
        itemCount: questions.length,
        itemBuilder: (context, index) {
          final q = questions[index];
          return Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.radiusMD)),
            child: Padding(
              padding: r.cardPaddingAll,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      CircleAvatar(
                        radius: r.scale(18),
                        child: Text('${index + 1}', style: TextStyle(fontSize: r.fontSM)),
                      ),
                      SizedBox(width: r.spaceSM),
                      Expanded(
                        child: Text(
                          q.text,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: r.fontSM, fontWeight: FontWeight.w600),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: r.spaceSM),
                  Text(
                    'Timer: ${q.timerSeconds}s • ${q.difficultyLabel} • ${q.hasMedia ? 'Média' : 'Texte'}',
                    style: TextStyle(fontSize: r.fontXS),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: r.spaceSM),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      // Menu déroulant pour déplacer
                      PopupMenuButton<int>(
                        icon: Icon(Icons.drive_file_move, size: r.iconSM),
                        onSelected: (targetRound) => controller.moveToRound(q, targetRound),
                        tooltip: 'Déplacer',
                        itemBuilder: (context) => [
                          const PopupMenuItem(value: 1, child: Text('Round 1')),
                          const PopupMenuItem(value: 2, child: Text('Round 2')),
                          const PopupMenuItem(value: 3, child: Text('Round 3')),
                          const PopupMenuItem(value: 4, child: Text('Round 4')),
                        ],
                      ),
                      IconButton(
                        icon: Icon(Icons.edit, size: r.iconSM, color: Colors.blue),
                        onPressed: () => controller.editQuestion(q),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, size: r.iconSM, color: Colors.red),
                        onPressed: () => controller.deleteQuestion(q),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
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
    if (r.isExtraLarge) return r.scale(240);
    if (r.isLargeScreen) return r.scale(260);
    if (r.isDesktop) return r.scale(280);
    if (r.isTablet) return r.scale(300);
    return 320;
  }
}