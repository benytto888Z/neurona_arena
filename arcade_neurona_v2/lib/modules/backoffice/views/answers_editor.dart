import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../controllers/question_form_controller.dart';
import '../../../core/utils/responsive.dart';
import '../../../core/utils/dimens.dart';

class AnswersEditor extends StatelessWidget {
  final QuestionFormController controller;

  const AnswersEditor({super.key, required this.controller});

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    return Obx(() {
      return Column(
        children: controller.answers.map((answer) {
          return Padding(
            padding: EdgeInsets.only(bottom: r.spaceSM),
            child: Row(
              children: [
                Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: answer.isCorrect ? Colors.green.shade100 : Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(r.radiusMD),
                  ),
                  child: IconButton(
                    icon: Icon(
                      answer.isCorrect ? Icons.check_circle : Icons.radio_button_unchecked,
                      color: answer.isCorrect ? Colors.green : Colors.grey,
                    ),
                    onPressed: () => controller.setCorrectAnswer(answer.letter),
                  ),
                ),
                SizedBox(width: r.spaceSM),
                Expanded(
                  child: TextFormField(
                    initialValue: answer.text,
                    decoration: InputDecoration(
                      labelText: 'Réponse ${answer.letter}',
                      border: const OutlineInputBorder(),
                    ),
                    maxLines: 2,
                    onChanged: (value) => controller.updateAnswerText(answer.letter, value),
                  ),
                ),
              ],
            ),
          );
        }).toList(),
      );
    });
  }
}