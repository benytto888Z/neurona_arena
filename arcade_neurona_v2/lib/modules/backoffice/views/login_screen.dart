import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:get/get.dart';
import '../../../routes/app_pages.dart';
import '../controllers/auth_controller.dart';
import '../../../core/values/color_values.dart';
import '../../../core/styles/app_styles.dart';
import '../../../core/utils/dimens.dart';


class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {

  late AuthController controller;

  @override
  void initState() {
    super.initState();
    // S'assurer que le contrôleur existe et est propre
    if (Get.isRegistered<AuthController>()) {
      controller = Get.find<AuthController>();
    } else {
      controller = Get.put(AuthController());
    }
    // Réinitialiser les contrôleurs texte pour éviter l'erreur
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
              // Déterminer si on est en paysage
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
                        padding: EdgeInsets.all(isLandscape ? Dimens.twentyW : Dimens.twentyFourW),
                        child: Card(
                          elevation: 8,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(Dimens.twenty),
                          ),
                          child: Padding(
                            padding: EdgeInsets.all(isLandscape ? Dimens.sixTeen : Dimens.twentyFourW),
                            child: Column(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                // Logo (plus petit en paysage)
                                Container(
                                  width: isLandscape ? Dimens.thirtyH*2.2 : Dimens.eightH * 10.2,
                                  height: isLandscape ? Dimens.thirtyH*2.2  : Dimens.eightH * 10.2,
                                  decoration: BoxDecoration(
                                    gradient: const LinearGradient(
                                      colors: [Color(0xFF00D2FF), Color(0xFF7C3AED)],
                                    ),
                                    borderRadius: BorderRadius.circular(isLandscape ? Dimens.sixTeen : Dimens.twenty),
                                  ),
                                  child: Icon(
                                    Icons.quiz,
                                    size: isLandscape ? 30 : 40,
                                    color: Colors.white,
                                  ),
                                ),
                                SizedBox(height: isLandscape ? Dimens.sixTeen : Dimens.twentyFour),

                                Text(
                                  'Neurona Arena',
                                  style: AppStyles.style28Bold.copyWith(
                                    fontSize: isLandscape ? 24.sp : 28.sp,
                                    color: ColorValues.gamePrimary,
                                  ),
                                ),
                                SizedBox(height: isLandscape ? Dimens.four : Dimens.eight),

                                Text(
                                  'Connectez-vous à votre compte',
                                  style: AppStyles.style14NormalGrey.copyWith(
                                    fontSize: isLandscape ? 12.sp : 14.sp,
                                  ),
                                ),
                                SizedBox(height: isLandscape ? Dimens.twenty : Dimens.thirtyTwo),

                                // Email
                                Obx(() => Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextField(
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
                                    ),
                                  ],
                                )),
                                SizedBox(height: isLandscape ? Dimens.twelve : Dimens.sixTeen),

                                // Password
                                Obx(() => Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    TextField(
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
                                    ),
                                  ],
                                )),
                                SizedBox(height: isLandscape ? Dimens.twenty : Dimens.twentyFour),

                                // Login Button
                                Obx(() => SizedBox(
                                  width: double.infinity,
                                  height: isLandscape ? Dimens.fourty : Dimens.fifty,
                                  child: ElevatedButton(
                                    onPressed: controller.isLoading.value
                                        ? null
                                        : controller.login,
                                    child: controller.isLoading.value
                                        ? SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: Colors.white,
                                      ),
                                    )
                                        : Text(isLandscape ? 'CONNEXION' : 'SE CONNECTER'),
                                  ),
                                )),
                                SizedBox(height: isLandscape ? Dimens.twelve : Dimens.sixTeen),

                                // Register link
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'Pas de compte ?',
                                      style: AppStyles.style14NormalGrey.copyWith(
                                        fontSize: isLandscape ? Dimens.fourTeenH*1.2 : Dimens.twelveH*1.2,
                                      ),
                                    ),
                                    TextButton(
                                      onPressed: () => Get.toNamed(AppRoutes.REGISTER),
                                      child: Text(
                                        'Créer un compte',
                                        style: TextStyle(
                                          fontSize: isLandscape ? Dimens.fourTeenH*1.1 : Dimens.twelveH*1.1,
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