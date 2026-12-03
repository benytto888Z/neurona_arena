import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../controllers/auth_controller.dart';
import '../../../core/values/color_values.dart';
import '../../../core/styles/app_styles.dart';
import '../../../core/utils/dimens.dart';


class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  late AuthController controller;

  @override
  void initState() {
    super.initState();
    if (Get.isRegistered<AuthController>()) {
      controller = Get.find<AuthController>();
    } else {
      controller = Get.put(AuthController());
    }
    //controller.resetControllers();
  }
  @override
  Widget build(BuildContext context) {
    final controller = Get.put(AuthController());

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF00D2FF), Color(0xFF7C3AED)],
          ),
        ),
        child: SafeArea(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final isLandscape = constraints.maxWidth > constraints.maxHeight;

              return SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                child: ConstrainedBox(
                  constraints: BoxConstraints(
                    minHeight: constraints.maxHeight,
                  ),
                  child: IntrinsicHeight(
                    child: Center(
                      child: Padding(
                        padding: EdgeInsets.all(isLandscape ? Dimens.twentyW : Dimens.twentyFour),
                        child: Card(
                          elevation: 8,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(Dimens.twenty),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(isLandscape ? Dimens.sixTeen : Dimens.twentyFour),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Logo
                                Container(
                                  width: isLandscape ? Dimens.sixty : Dimens.eighty,
                                  height: isLandscape ? Dimens.sixty : Dimens.eighty,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF00D2FF), Color(0xFF7C3AED)],
                                    ),
                                    borderRadius: BorderRadius.circular(isLandscape ? Dimens.sixTeen : Dimens.twenty),
                                  ),
                                  child: Icon(
                                    Icons.person_add,
                                    size: isLandscape ? 30 : 40,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: isLandscape ? Dimens.sixTeen : Dimens.twentyFour),

                                Text(
                                  'Inscription',
                                  style: AppStyles.style28Bold.copyWith(
                                    fontSize: isLandscape ? 24.sp : 28.sp,
                                    color: ColorValues.gamePrimary,
                                  ),
                                ),
                                SizedBox(height: isLandscape ? Dimens.four : Dimens.eight),

                                Text(
                                  'Créez votre compte gratuitement',
                                  style: AppStyles.style14NormalGrey.copyWith(
                                    fontSize: isLandscape ? 12.sp : 14.sp,
                                  ),
                                ),
                                SizedBox(height: isLandscape ? Dimens.twenty : Dimens.thirtyTwo),

                                // Name
                                Obx(() => TextField(
                                  controller: controller.nameController,
                                  decoration: InputDecoration(
                                    prefixIcon: const Icon(Icons.person_outline),
                                    labelText: 'Nom complet',
                                    errorText: controller.nameError.value.isNotEmpty
                                        ? controller.nameError.value
                                        : null,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: Dimens.sixTeen,
                                      vertical: isLandscape ? Dimens.twelve : Dimens.sixTeen,
                                    ),
                                  ),
                                )),
                                SizedBox(height: isLandscape ? Dimens.twelve : Dimens.sixTeen),

                                // Email
                                Obx(() => TextField(
                                  controller: controller.emailController,
                                  keyboardType: TextInputType.emailAddress,
                                  decoration: InputDecoration(
                                    prefixIcon: const Icon(Icons.email_outlined),
                                    labelText: 'Email',
                                    hintText: 'exemple@email.com',
                                    errorText: controller.emailError.value.isNotEmpty
                                        ? controller.emailError.value
                                        : null,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: Dimens.sixTeen,
                                      vertical: isLandscape ? Dimens.twelve : Dimens.sixTeen,
                                    ),
                                  ),
                                )),
                                SizedBox(height: isLandscape ? Dimens.twelve : Dimens.sixTeen),

                                // Password
                                Obx(() => TextField(
                                  controller: controller.passwordController,
                                  obscureText: controller.obscurePassword.value,
                                  decoration: InputDecoration(
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    labelText: 'Mot de passe',
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        controller.obscurePassword.value
                                            ? Icons.visibility_off
                                            : Icons.visibility,
                                      ),
                                      onPressed: controller.togglePasswordVisibility,
                                    ),
                                    errorText: controller.passwordError.value.isNotEmpty
                                        ? controller.passwordError.value
                                        : null,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: Dimens.sixTeen,
                                      vertical: isLandscape ? Dimens.twelve : Dimens.sixTeen,
                                    ),
                                  ),
                                )),
                                SizedBox(height: isLandscape ? Dimens.twelve : Dimens.sixTeen),

                                // Confirm Password
                                Obx(() => TextField(
                                  controller: controller.confirmPasswordController,
                                  obscureText: controller.obscureConfirmPassword.value,
                                  decoration: InputDecoration(
                                    prefixIcon: const Icon(Icons.lock_outline),
                                    labelText: 'Confirmer le mot de passe',
                                    suffixIcon: IconButton(
                                      icon: Icon(
                                        controller.obscureConfirmPassword.value
                                            ? Icons.visibility_off
                                            : Icons.visibility,
                                      ),
                                      onPressed: controller.toggleConfirmPasswordVisibility,
                                    ),
                                    errorText: controller.confirmPasswordError.value.isNotEmpty
                                        ? controller.confirmPasswordError.value
                                        : null,
                                    contentPadding: EdgeInsets.symmetric(
                                      horizontal: Dimens.sixTeen,
                                      vertical: isLandscape ? Dimens.twelve : Dimens.sixTeen,
                                    ),
                                  ),
                                )),
                                SizedBox(height: isLandscape ? Dimens.twenty : Dimens.twentyFour),

                                // Register Button
                                Obx(() => SizedBox(
                                  width: double.infinity,
                                  height: isLandscape ? Dimens.fourty : Dimens.fifty,
                                  child: ElevatedButton(
                                    onPressed: controller.isLoading.value
                                        ? null
                                        : controller.register,
                                    child: controller.isLoading.value
                                        ? SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                        : Text(isLandscape ? "INSCRIPTION" : "S'INSCRIRE"),
                                  ),
                                )),
                                SizedBox(height: isLandscape ? Dimens.twelve : Dimens.sixTeen),

                                // Login link
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Déjà un compte ?',
                                      style: AppStyles.style14NormalGrey.copyWith(
                                        fontSize: isLandscape ? 12.sp : 14.sp,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => Get.toNamed(AppRoutes.LOGIN),
                                      child: Text(
                                        'Se connecter',
                                        style: TextStyle(
                                          fontSize: isLandscape ? 12.sp : 14.sp,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}