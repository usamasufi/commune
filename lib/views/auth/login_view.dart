// ignore_for_file: use_build_context_synchronously

import 'package:commune/controllers/auth_controller.dart';
import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/res/styles/app_styles.dart';
import 'package:commune/utils/utils.dart';
import 'package:commune/widgets/custom_field.dart';
import 'package:commune/widgets/logo.dart';
import 'package:firebase_auth/firebase_auth.dart';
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AppSpacing.v48,
              Row(
                children: [
                  logo(),
                  AppSpacing.h12,
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        "Commune",
                        style: TextTheme.of(context).headlineLarge,
                      ),
                      AppSpacing.v8,
                      Text(
                        "Welcom! Login to connect\nwith friends.",
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[500],
                        ),
                        textAlign: TextAlign.left,
                      ),
                    ],
                  ),
                ],
              ),
              AppSpacing.v48,
              Text("Login", style: Theme.of(context).textTheme.headlineLarge),
              AppSpacing.v48,
              Obx(
                () => customField(
                  context,
                  hintText: "Email",
                  preefixIcon: Icon(Icons.alternate_email),
                  kType: TextInputType.emailAddress,
                  controller: loginController.loginEmailController,
                  inputFormatters: [EmailFormatter()],
                  errorText: loginController.loginEmailError.value.isEmpty
                      ? null
                      : loginController.loginEmailError.value,
                ),
              ),
              AppSpacing.v10,
              Obx(
                () => customField(
                  context,
                  hintText: "Password",
                  suffixIcon: GestureDetector(
                    onTap: () => loginController.toggleLoginObscure(),
                    child: Icon(
                      loginController.loginObsure.value
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                  isObscure: loginController.loginObsure.value,
                  preefixIcon: Icon(CupertinoIcons.lock),
                  kType: TextInputType.visiblePassword,
                  controller: loginController.loginPassController,
                  inputFormatters: [PasswordFormatter()],
                  errorText: loginController.loginPassError.value.isEmpty
                      ? null
                      : loginController.loginPassError.value,
                ),
              ),
              AppSpacing.v48,
              ElevatedButton(
                onPressed: () async {
                  loginController.loginValidations();
                  if (loginController.loginEmailController.text.isNotEmpty &&
                      loginController.loginPassController.text.isNotEmpty) {
                    final userCredential = await loginController
                        .loginUserWithEmailPassword(context);

                    if (userCredential != null) {
                      User? user = FirebaseAuth.instance.currentUser;
                      await user?.reload();
                        user = FirebaseAuth.instance.currentUser;

                        if (user != null && user.emailVerified) {
                          context.showSnackBar("✅ Login successful!");
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            "/home",
                            (route) => false,
                          );
                          loginController.clearLoginFields();
                      } else {
                        context.showSnackBar(
                          "⚠️ Please verify your email before logging in.",
                        );
                        await FirebaseAuth.instance.signOut();
                      }
                    }
                  } else {
                    context.showSnackBar("Please fill all the fields");
                  }
                },
                child: Text("Login"),
              ),
              AppSpacing.v16,
              Text.rich(
                TextSpan(
                  text: "Don't have an account? ",
                  children: [
                    TextSpan(
                      text: "Register",
                      style: TextTheme.of(
                        context,
                      ).bodyMedium?.copyWith(color: AppStyles.blue),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            "/register",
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

class PhoneNumberFormatter extends TextInputFormatter {
  final int maxLength;

  PhoneNumberFormatter({this.maxLength = 11});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    final regExp = RegExp(r'^[0-9]*$');
    if (!regExp.hasMatch(newValue.text)) return oldValue;

    if (newValue.text.length > maxLength) return oldValue;

    return newValue;
  }
}

class EmailFormatter extends TextInputFormatter {
  final RegExp _regExp = RegExp(r'^[a-zA-Z0-9._%+-]*@[a-zA-Z0-9.-]*$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (_regExp.hasMatch(newValue.text)) {
      return newValue;
    }
    return oldValue;
  }
}

class PasswordFormatter extends TextInputFormatter {
  final int maxLength;

  PasswordFormatter({this.maxLength = 20});

  final RegExp _regExp = RegExp(r'^[a-zA-Z0-9!@#$%^&*()_+=-]*$');

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (!_regExp.hasMatch(newValue.text)) return oldValue;
    if (newValue.text.length > maxLength) return oldValue;
    return newValue;
  }
}
