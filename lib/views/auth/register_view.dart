import 'package:commune/controllers/auth_controller.dart';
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

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final registerController = Get.put(AuthController());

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
                alignment: MainAxisAlignment.center,
                subtitle: "Register yourself to connect\nwith friends.",
              ),
              AppSpacing.huge.vGap,
              Text("Register", style: context.text.headlineLarge),
              AppSpacing.huge.vGap,
              Obx(
                () => AppTextField(
                  hintText: "Name",
                  textCapitalization: TextCapitalization.words,
                  prefixIcon: const Icon(CupertinoIcons.person),
                  keyboardType: TextInputType.name,
                  controller: registerController.nameController,
                  errorText: registerController.nameError.errorOrNull,
                ),
              ),
              AppSpacing.s10.vGap,
              Obx(
                () => AppTextField(
                  hintText: "Phone Number (03000000000)",
                  prefixIcon: const Icon(CupertinoIcons.phone),
                  keyboardType: const TextInputType.numberWithOptions(),
                  controller: registerController.numberController,
                  inputFormatters: [PkPhoneFormatter()],
                  errorText: registerController.numberError.errorOrNull,
                  onTap: () {
                    if (registerController.numberController.text.isEmpty) {
                      registerController.numberController.text = "+92 ";
                      registerController
                          .numberController
                          .selection = TextSelection.fromPosition(
                        TextPosition(
                          offset:
                              registerController.numberController.text.length,
                        ),
                      );
                    }
                  },
                ),
              ),
              AppSpacing.s10.vGap,
              Obx(
                () => AppTextField(
                  hintText: "Email (commune@example.com)",
                  prefixIcon: const Icon(Icons.alternate_email),
                  keyboardType: TextInputType.emailAddress,
                  controller: registerController.emailController,
                  inputFormatters: [EmailFormatter()],
                  errorText: registerController.emailError.errorOrNull,
                ),
              ),
              AppSpacing.s10.vGap,
              Obx(
                () => AppTextField(
                  hintText: "Password",
                  suffixIcon: GestureDetector(
                    onTap: () => registerController.toggleObscure(),
                    child: Icon(
                      registerController.obsure.value
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                  obscureText: registerController.obsure.value,
                  prefixIcon: const Icon(CupertinoIcons.lock),
                  keyboardType: TextInputType.visiblePassword,
                  controller: registerController.passwordController,
                  inputFormatters: [LengthLimitingTextInputFormatter(64)],
                  errorText: registerController.passwordError.errorOrNull,
                ),
              ),
              AppSpacing.huge.vGap,
              Obx(
                () => AppButton(
                  label: 'Verify Email',
                  isLoading: registerController.isLoading.value,
                  onPressed: () => registerController.registerUser(context),
                ),
              ),
              AppSpacing.lg.vGap,
              Text.rich(
                TextSpan(
                  text: "Already have an account? ",
                  children: [
                    TextSpan(
                      text: "Login",
                      style: context.text.bodyMedium?.copyWith(
                        color: context.colors.accent,
                      ),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            AppRoutes.login,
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
