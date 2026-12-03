import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../controllers/share_controller.dart';

import '../../../../core/utils/responsive.dart';


class ShareDialog extends StatefulWidget {
  final String quizId;
  final String quizTitle;

  const ShareDialog({
    super.key,
    required this.quizId,
    required this.quizTitle,
  });

  @override
  State<ShareDialog> createState() => _ShareDialogState();
}

class _ShareDialogState extends State<ShareDialog> {
  final permission = 'play'.obs;
  final maxUses = Rxn<int>();
  final expiresIn = Rxn<int>();
  final sharedToEmail = TextEditingController();

  @override
  Widget build(BuildContext context) {
    final r = Responsive(context);
    final controller = Get.find<ShareController>();

    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(r.radiusXL)),
      child: Container(
        width: r.isMobilePhone ? r.width * 0.9 : 450,
        padding: r.cardPaddingAll,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Partager : ${widget.quizTitle}', style: TextStyle(fontSize: r.fontLG, fontWeight: FontWeight.bold)),
            SizedBox(height: r.spaceMD),

            // Permission
            DropdownButtonFormField<String>(
              value: permission.value,
              items: const [
                DropdownMenuItem(value: 'play', child: Text('Lecture seule')),
                DropdownMenuItem(value: 'duplicate', child: Text('Duplication')),
                DropdownMenuItem(value: 'edit', child: Text('Modification')),
              ],
              onChanged: (v) => permission.value = v!,
              decoration: const InputDecoration(labelText: 'Permission'),
            ),
            SizedBox(height: r.spaceSM),

            // Nombre max d'utilisations
            TextFormField(
              keyboardType: TextInputType.number,
              onChanged: (v) => maxUses.value = v.isEmpty ? null : int.parse(v),
              decoration: const InputDecoration(labelText: 'Nombre max d\'utilisations (optionnel)'),
            ),
            SizedBox(height: r.spaceSM),

            // Expiration (jours)
            TextFormField(
              keyboardType: TextInputType.number,
              onChanged: (v) => expiresIn.value = v.isEmpty ? null : int.parse(v),
              decoration: const InputDecoration(labelText: 'Expiration (jours, optionnel)'),
            ),
            SizedBox(height: r.spaceSM),

            // Email destinataire (optionnel)
            TextFormField(
              controller: sharedToEmail,
              decoration: const InputDecoration(labelText: 'Email du destinataire (optionnel)'),
            ),
            SizedBox(height: r.spaceLG),

            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Get.back(),
                    child: const Text('Annuler'),
                  ),
                ),
                SizedBox(width: r.spaceSM),
                Expanded(
                  child: ElevatedButton(
                    onPressed: () => controller.createShare(
                      widget.quizId,
                      widget.quizTitle,
                      permission: permission.value,
                      maxUses: maxUses.value,
                      expiresIn: expiresIn.value,
                      sharedToEmail: sharedToEmail.text.isEmpty ? null : sharedToEmail.text,
                    ),
                    child: const Text('Générer le lien'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}