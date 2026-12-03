import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:image_picker/image_picker.dart';
import '../../../shared/services/api_service.dart';
import '../../../shared/models/question_model.dart';
import '../../../shared/models/answer_model.dart';
import '../../../core/services/media_service.dart';
import '../../../core/services/storage_service.dart';
import '../../../core/utils/helpers.dart';

class QuestionFormController extends GetxController {
  final ApiService _api = Get.find();
  final MediaService _media = Get.find();
  final StorageService _storage = Get.find();

  final String quizId = Get.arguments['quiz_id'];
  final QuestionModel? existingQuestion = Get.arguments['question'];
  final int? preSelectedRound = Get.arguments['round_number'];

  final isEditing = false.obs;
  final isLoading = false.obs;
  final isUploadingMedia = false.obs;

  final formKey = GlobalKey<FormState>();
  final roundNumber = 1.obs;
  final textController = TextEditingController();
  final mediaType = 'none'.obs;
  final mediaUrl = ''.obs;
  final difficulty = 'moyen'.obs;
  final timerController = TextEditingController();
  final explanationController = TextEditingController();

  final answers = <AnswerModel>[].obs;
  final pickedMediaFile = Rxn<XFile>();
  final previewBytes = Rxn<Uint8List>(); // Pour Web
  final previewFilePath = Rxn<String>(); // Pour mobile

  @override
  void onInit() {
    super.onInit();
    if (existingQuestion != null) {
      isEditing.value = true;
      _loadQuestionData();
    } else {
      roundNumber.value = preSelectedRound ?? 1;
      _initEmptyAnswers();
    }
  }

  void _loadQuestionData() {
    final q = existingQuestion!;
    roundNumber.value = q.roundNumber;
    textController.text = q.text;
    mediaType.value = q.mediaType;
    mediaUrl.value = q.mediaUrl ?? '';
    difficulty.value = q.difficulty;
    timerController.text = q.timerSeconds.toString();
    explanationController.text = q.explanation ?? '';
    answers.assignAll(q.answers);
    if (answers.length != 4) _initEmptyAnswers();
  }

  void _initEmptyAnswers() {
    answers.assignAll([
      AnswerModel(id: 0, letter: 'A', text: '', isCorrect: false),
      AnswerModel(id: 0, letter: 'B', text: '', isCorrect: false),
      AnswerModel(id: 0, letter: 'C', text: '', isCorrect: false),
      AnswerModel(id: 0, letter: 'D', text: '', isCorrect: false),
    ]);
  }

  void updateAnswerText(String letter, String text) {
    final index = answers.indexWhere((a) => a.letter == letter);
    if (index != -1) {
      final old = answers[index];
      answers[index] = AnswerModel(
        id: old.id,
        letter: old.letter,
        text: text,
        isCorrect: old.isCorrect,
      );
      answers.refresh();
    }
  }

  void setCorrectAnswer(String letter) {
    for (int i = 0; i < answers.length; i++) {
      final old = answers[i];
      answers[i] = AnswerModel(
        id: old.id,
        letter: old.letter,
        text: old.text,
        isCorrect: old.letter == letter,
      );
    }
    answers.refresh();
  }

  Future<void> pickMedia() async {
    final picker = ImagePicker();
    XFile? file;
    if (mediaType.value == 'image') {
      file = await picker.pickImage(source: ImageSource.gallery);
    } else if (mediaType.value == 'audio') {
      file = await picker.pickMedia();
    }
    if (file != null) {
      pickedMediaFile.value = file;

      // Preview : pour mobile, on stocke le chemin, pour Web on lit les bytes
      if (kIsWeb) {
        final bytes = await file.readAsBytes();
        previewBytes.value = bytes;
      } else {
        previewFilePath.value = file.path;
      }
    }
  }

  Future<String?> uploadMedia() async {
    if (pickedMediaFile.value == null) return null;
    isUploadingMedia.value = true;
    try {
      final file = pickedMediaFile.value!;
      Map<String, dynamic> result;

      if (mediaType.value == 'image') {
        if (kIsWeb) {
          // Web : envoyer bytes
          final bytes = await file.readAsBytes();
          result = await _media.uploadImageFromBytes(
            bytes: bytes,
            fileName: file.name,
            questionId: existingQuestion?.id,
          );
        } else {
          // Mobile / Desktop : utiliser le chemin
          result = await _media.uploadImageFromFile(
            filePath: file.path,
            questionId: existingQuestion?.id,
          );
        }
      } else {
        if (kIsWeb) {
          final bytes = await file.readAsBytes();
          result = await _media.uploadAudioFromBytes(
            bytes: bytes,
            fileName: file.name,
            questionId: existingQuestion?.id,
          );
        } else {
          result = await _media.uploadAudioFromFile(
            filePath: file.path,
            questionId: existingQuestion?.id,
          );
        }
      }
      return result['url'];
    } catch (e) {
      Helpers.showError('Erreur upload média: ${e.toString()}');
      return null;
    } finally {
      isUploadingMedia.value = false;
    }
  }

  Future<void> deleteMedia() async {
    if (existingQuestion != null && existingQuestion!.id != 0) {
      try {
        await _media.deleteMedia(existingQuestion!.id);
      } catch (e) {}
    }
    mediaUrl.value = '';
    pickedMediaFile.value = null;
    previewBytes.value = null;
    previewFilePath.value = null;
  }

  Future<void> saveQuestion() async {
    if (!formKey.currentState!.validate()) return;
    if (answers.any((a) => a.text.isEmpty)) {
      Helpers.showError('Les 4 réponses doivent être remplies');
      return;
    }
    if (answers.where((a) => a.isCorrect).length != 1) {
      Helpers.showError('Il doit y avoir exactement une bonne réponse');
      return;
    }

    isLoading.value = true;
    try {
      String? uploadedUrl;
      if (pickedMediaFile.value != null) {
        uploadedUrl = await uploadMedia();
        if (uploadedUrl == null) throw Exception('Upload échoué');
        mediaUrl.value = uploadedUrl;
      }

      final questionData = {
        'round_number': roundNumber.value,
        'question_text': textController.text,
        'media_type': mediaType.value,
        'media_url': mediaUrl.value.isEmpty ? null : mediaUrl.value,
        'difficulty': difficulty.value,
        'timer_seconds': int.tryParse(timerController.text) ?? 15,
        'explanation': explanationController.text.isEmpty ? null : explanationController.text,
        'answers': answers.map((a) => {
          'letter': a.letter,
          'text': a.text,
          'is_correct': a.isCorrect,
        }).toList(),
      };

      if (isEditing.value) {
        await _api.updateQuestion(existingQuestion!.id, questionData);
      } else {
        await _api.addQuestion(quizId, questionData);
      }

      Helpers.showSuccess(isEditing.value ? 'Question modifiée' : 'Question ajoutée');
      Get.back(result: true);
    } catch (e) {
      Helpers.showError('Erreur: ${e.toString()}');
    } finally {
      isLoading.value = false;
    }
  }

  @override
  void onClose() {
    textController.dispose();
    timerController.dispose();
    explanationController.dispose();
    super.onClose();
  }
}