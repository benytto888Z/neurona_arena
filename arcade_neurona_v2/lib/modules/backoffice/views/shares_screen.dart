import 'package:arcade_neurona_v2/core/constants/api_constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/share_controller.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/values/color_values.dart';
import '../../../core/styles/app_styles.dart';
import '../../../core/utils/helpers.dart';
import '../../../shared/services/api_service.dart';
import 'widgets/share_dialog.dart';

class SharesScreen extends StatelessWidget {
  const SharesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(ShareController());
    final r = Responsive(context);

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: Text('Partages'),
          centerTitle: true,
          leading: IconButton(
            icon: Icon(Icons.arrow_back, size: r.iconMD),
            onPressed: () => Get.back(),
          ),
          bottom: const TabBar(
            tabs: [
              Tab(text: 'Mes partages'),
              Tab(text: 'Partagés avec moi'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildMyShares(r, controller),
            _buildSharedWithMe(r, controller),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () => _showCreateShareDialog(),
          icon: Icon(Icons.add, size: r.iconMD),
          label: Text('Créer un partage', style: TextStyle(fontSize: r.fontSM)),
        ),
      ),
    );
  }

  Widget _buildMyShares(Responsive r, ShareController controller) {
    return Obx(() {
      if (controller.isLoading.value && controller.myShares.isEmpty) {
        return const Center(child: CircularProgressIndicator());
      }
      if (controller.myShares.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.share, size: r.iconSize(64), color: Colors.grey),
              SizedBox(height: r.spaceMD),
              Text('Aucun partage créé', style: TextStyle(fontSize: r.fontMD)),
              SizedBox(height: r.spaceSM),
              Text('Cliquez sur le bouton + pour créer un lien', style: TextStyle(fontSize: r.fontSM)),
            ],
          ),
        );
      }
      return ListView.builder(
        padding: r.pagePaddingAll,
        itemCount: controller.myShares.length,
        itemBuilder: (context, index) {
          final share = controller.myShares[index];
          final quiz = share['quiz'];
          return Card(
            margin: EdgeInsets.only(bottom: r.spaceSM),
            child: ListTile(
              leading: Icon(Icons.link, color: ColorValues.gamePrimary),
              title: Text(quiz['title'] ?? 'Quiz', style: TextStyle(fontSize: r.fontMD)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Code: ${share['share_code']}', style: TextStyle(fontSize: r.fontXS)),
                  Text('Permission: ${share['permission']}', style: TextStyle(fontSize: r.fontXS)),
                  if (share['expires_at'] != null && share['expires_at'] != 'null')
                    Text('Expire: ${Helpers.formatDate(share['expires_at'])}', style: TextStyle(fontSize: r.fontXS)),
                  if (share['max_uses'] != null)
                    Text('Utilisations: ${share['use_count']}/${share['max_uses']}', style: TextStyle(fontSize: r.fontXS)),
                ],
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: Icon(Icons.copy, size: r.iconSM),
                    onPressed: () => _copyLink(share['share_code']),
                    tooltip: 'Copier le lien',
                  ),
                  IconButton(
                    icon: Icon(Icons.delete, size: r.iconSM, color: Colors.red),
                    onPressed: () => controller.deleteShare(share['share_code']),
                    tooltip: 'Supprimer',
                  ),
                ],
              ),
            ),
          );
        },
      );
    });
  }

  Widget _buildSharedWithMe(Responsive r, ShareController controller) {
    return Obx(() {
      if (controller.sharedWithMe.isEmpty) {
        return Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.share, size: r.iconSize(64), color: Colors.grey),
              SizedBox(height: r.spaceMD),
              Text('Aucun quiz partagé avec vous', style: TextStyle(fontSize: r.fontMD)),
            ],
          ),
        );
      }
      return ListView.builder(
        padding: r.pagePaddingAll,
        itemCount: controller.sharedWithMe.length,
        itemBuilder: (context, index) {
          final share = controller.sharedWithMe[index];
          final quiz = share['quiz'];
          return Card(
            margin: EdgeInsets.only(bottom: r.spaceSM),
            child: ListTile(
              leading: Icon(Icons.quiz, color: ColorValues.gameSecondary),
              title: Text(quiz['title'] ?? 'Quiz', style: TextStyle(fontSize: r.fontMD)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Partagé par: ${share['shared_by']}', style: TextStyle(fontSize: r.fontXS)),
                  Text('Permission: ${share['permission']}', style: TextStyle(fontSize: r.fontXS)),
                ],
              ),
              trailing: ElevatedButton(
                onPressed: () {
                  // Ouvrir le quiz avec le share_code
                  Get.toNamed('/game/home', arguments: {'share_code': share['share_code']});
                },
                child: Text('Jouer'),
              ),
            ),
          );
        },
      );
    });
  }

  void _copyLink(String shareCode) {
    final url = '${ApiConstants.baseUrl}/shared/$shareCode';
    Clipboard.setData(ClipboardData(text: url));
    Helpers.showSuccess('Lien copié');
  }

  void _showCreateShareDialog() {
    // Récupérer d'abord la liste des quiz publiés de l'utilisateur
    Get.dialog(
      FutureBuilder(
        future: Get.find<ApiService>().getQuizzes(status: 'published', perPage: 100),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (!snapshot.hasData || snapshot.data?['data'] == null) {
            return const AlertDialog(
              title: Text('Erreur'),
              content: Text('Aucun quiz publié trouvé'),
            );
          }
          final quizzes = snapshot.data?['data'] as List;
          if (quizzes.isEmpty) {
            return const AlertDialog(
              title: Text('Aucun quiz'),
              content: Text('Vous n’avez aucun quiz publié. Publiez un quiz d’abord.'),
            );
          }
          return Dialog(
            child: Container(
              width: 400,
              padding: const EdgeInsets.all(16),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('Choisir un quiz à partager', style: TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 16),
                  ...quizzes.map((quiz) => ListTile(
                    title: Text(quiz['title']),
                    subtitle: Text('Code: ${quiz['quiz_id']}'),
                    onTap: () {
                      Get.back();
                      Get.dialog(ShareDialog(
                        quizId: quiz['quiz_id'],
                        quizTitle: quiz['title'],
                      ));
                    },
                  )),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}