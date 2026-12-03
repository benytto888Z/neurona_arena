import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../controllers/question_form_controller.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/values/color_values.dart';
import '../../../core/styles/app_styles.dart';
import '../../../core/utils/dimens.dart';
import 'answers_editor.dart';

class QuestionFormScreen extends StatelessWidget {
  const QuestionFormScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.put(QuestionFormController());
    final r = Responsive(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(controller.isEditing.value ? 'Modifier la question' : 'Nouvelle question'),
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
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Round
                DropdownButtonFormField<int>(
                  value: controller.roundNumber.value,
                  items: const [
                    DropdownMenuItem(value: 1, child: Text('Round 1 - La Sélection')),
                    DropdownMenuItem(value: 2, child: Text('Round 2 - Hot Challenge')),
                    DropdownMenuItem(value: 3, child: Text('Round 3 - Le Défi')),
                    DropdownMenuItem(value: 4, child: Text('Round 4 - Finale Ultime')),
                  ],
                  onChanged: (v) => controller.roundNumber.value = v!,
                  decoration: const InputDecoration(labelText: 'Round'),
                ),
                SizedBox(height: r.spaceMD),

                // Texte de la question
                TextFormField(
                  controller: controller.textController,
                  decoration: const InputDecoration(labelText: 'Question'),
                  maxLines: 3,
                  validator: (v) => v == null || v.isEmpty ? 'Requis' : null,
                ),
                SizedBox(height: r.spaceMD),

                // Type de média + choix fichier
                Row(
                  children: [
                    Expanded(
                      child: DropdownButtonFormField<String>(
                        value: controller.mediaType.value,
                        items: const [
                          DropdownMenuItem(value: 'none', child: Text('Aucun média')),
                          DropdownMenuItem(value: 'image', child: Text('Image')),
                          DropdownMenuItem(value: 'audio', child: Text('Audio')),
                        ],
                        onChanged: (v) => controller.mediaType.value = v!,
                        decoration: const InputDecoration(labelText: 'Type de média'),
                      ),
                    ),
                    SizedBox(width: r.spaceSM),
                    if (controller.mediaType.value != 'none')
                      Expanded(
                        child: ElevatedButton.icon(
                          onPressed: controller.pickMedia,
                          icon: Icon(Icons.upload_file, size: r.iconSM),
                          label: Text(
                            controller.pickedMediaFile.value == null ? 'Choisir' : 'Remplacer',
                            style: TextStyle(fontSize: r.fontSM),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: r.spaceSM),

                // Aperçu média et suppression

                Obx(() {
                  final hasPreview = (controller.mediaType.value == 'image' &&
                      (controller.previewBytes.value != null ||
                          controller.previewFilePath.value != null ||
                          controller.mediaUrl.value.isNotEmpty)) ||
                      (controller.mediaType.value == 'audio' &&
                          (controller.pickedMediaFile.value != null ||
                              controller.mediaUrl.value.isNotEmpty));

                  if (!hasPreview) return const SizedBox.shrink();

                  if (controller.mediaType.value == 'image') {
                    Widget imageWidget;
                    if (controller.previewBytes.value != null) {
                      // Web : bytes
                      imageWidget = Image.memory(controller.previewBytes.value!,
                          height: 150, width: double.infinity, fit: BoxFit.cover);
                    } else if (controller.previewFilePath.value != null) {
                      // Mobile : fichier local
                      imageWidget = Image.file(File(controller.previewFilePath.value!),
                          height: 150, width: double.infinity, fit: BoxFit.cover);
                    } else {
                      // URL déjà uploadée
                      imageWidget = Image.network(controller.mediaUrl.value,
                          height: 150, width: double.infinity, fit: BoxFit.cover);
                    }
                    return Column(
                      children: [
                        imageWidget,
                        TextButton(
                          onPressed: controller.deleteMedia,
                          child: Text('Supprimer ce média', style: TextStyle(color: ColorValues.error)),
                        ),
                      ],
                    );
                  } else {
                    // Audio
                    return Column(
                      children: [
                        const Icon(Icons.audio_file, size: 50),
                        TextButton(
                          onPressed: controller.deleteMedia,
                          child: Text('Supprimer ce média', style: TextStyle(color: ColorValues.error)),
                        ),
                      ],
                    );
                  }
                }),
                SizedBox(height: r.spaceMD),

                // Difficulté
                DropdownButtonFormField<String>(
                  value: controller.difficulty.value,
                  items: const [
                    DropdownMenuItem(value: 'facile', child: Text('Facile')),
                    DropdownMenuItem(value: 'moyen', child: Text('Moyen')),
                    DropdownMenuItem(value: 'difficile', child: Text('Difficile')),
                  ],
                  onChanged: (v) => controller.difficulty.value = v!,
                  decoration: const InputDecoration(labelText: 'Difficulté'),
                ),
                SizedBox(height: r.spaceMD),

                // Timer
                TextFormField(
                  controller: controller.timerController,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(labelText: 'Timer (secondes)'),
                  validator: (v) {
                    if (v == null || v.isEmpty) return null;
                    if (int.tryParse(v) == null) return 'Nombre requis';
                    return null;
                  },
                ),
                SizedBox(height: r.spaceMD),

                // Explication
                TextFormField(
                  controller: controller.explanationController,
                  decoration: const InputDecoration(labelText: 'Explication (optionnelle)'),
                  maxLines: 2,
                ),
                SizedBox(height: r.spaceXL),

                // Réponses
                const Text('Réponses (A, B, C, D)', style: TextStyle(fontWeight: FontWeight.bold)),
                SizedBox(height: r.spaceSM),
                AnswersEditor(controller: controller),
                SizedBox(height: r.spaceXL),

                // Bouton sauvegarder
                SizedBox(
                  width: double.infinity,
                  height: r.buttonHeight,
                  child: ElevatedButton(
                    onPressed: controller.isUploadingMedia.value ? null : controller.saveQuestion,
                    child: controller.isUploadingMedia.value
                        ? const Center(child: CircularProgressIndicator())
                        : Text(controller.isEditing.value ? 'Mettre à jour' : 'Créer'),
                  ),
                ),
              ],
            ),
          ),
        );
      }),
    );
  }
}