// ignore_for_file: use_build_context_synchronously

import 'package:commune/controllers/auth_controller.dart';
import 'package:commune/controllers/chat_controller.dart';
import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/routes/app_routes.dart';
import 'package:commune/utils/context_extensions.dart';
import 'package:commune/utils/input_formatters.dart';
import 'package:commune/widgets/app_button.dart';
import 'package:commune/widgets/app_text_field.dart';
import 'package:commune/widgets/auth_header.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final loginController = Get.put(AuthController());

  Future<void> _login() async {
    if (!loginController.loginValidations()) return;
    final cred = await loginController.loginUserWithEmailPassword(context);
    if (cred == null || !context.mounted) return;
    // Load the home data while the button still shows progress, so the chat
    // list opens ready instead of on a skeleton.
    loginController.isLoading.value = true;
    try {
      await ChatController.warmUp();
    } finally {
      loginController.isLoading.value = false;
    }
    if (!context.mounted) return;
    loginController.clearLoginFields();
    Navigator.pushNamedAndRemoveUntil(
      context,
      AppRoutes.home,
      (route) => false,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: AppInsets.authScreen,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AppSpacing.huge.vGap,
              const AuthHeader(
                subtitle: "Welcome! Login to connect\nwith friends.",
              ),
              AppSpacing.huge.vGap,
              Text("Login", style: context.text.headlineLarge),
              AppSpacing.huge.vGap,
              Obx(
                () => AppTextField(
                  hintText: "Email",
                  prefixIcon: const Icon(Icons.alternate_email),
                  keyboardType: TextInputType.emailAddress,
                  controller: loginController.loginEmailController,
                  inputFormatters: [EmailFormatter()],
                  errorText: loginController.loginEmailError.errorOrNull,
                ),
              ),
              AppSpacing.s10.vGap,
              Obx(
                () => AppTextField(
                  hintText: "Password",
                  suffixIcon: GestureDetector(
                    onTap: () => loginController.toggleLoginObscure(),
                    child: Icon(
                      loginController.loginObsure.value
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                  obscureText: loginController.loginObsure.value,
                  prefixIcon: const Icon(CupertinoIcons.lock),
                  keyboardType: TextInputType.visiblePassword,
                  controller: loginController.loginPassController,
                  inputFormatters: [LengthLimitingTextInputFormatter(64)],
                  errorText: loginController.loginPassError.errorOrNull,
                ),
              ),
              AppSpacing.huge.vGap,
              Obx(
                () => AppButton(
                  label: "Login",
                  isLoading: loginController.isLoading.value,
                  onPressed: _login,
                ),
              ),
              AppSpacing.lg.vGap,
              Text.rich(
                TextSpan(
                  text: "Don't have an account? ",
                  children: [
                    TextSpan(
                      text: "Register",
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.accent,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            AppRoutes.register,
                            (route) => false,
                          );
                        },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
