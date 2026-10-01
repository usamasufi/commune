import 'package:commune/controllers/auth_controller.dart';
import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/res/styles/app_styles.dart';
import 'package:commune/utils/input_formatters.dart';
import 'package:commune/widgets/custom_field.dart';
import 'package:commune/widgets/logo.dart';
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
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              AppSpacing.v48,
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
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
                        "Register yourself to connect\nwith friends.",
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
              Text(
                "Register",
                style: Theme.of(context).textTheme.headlineLarge,
              ),
              AppSpacing.v48,
              Obx(
                () => customField(
                  context,
                  hintText: "Name",
                  textCapitliz: TextCapitalization.words,
                  preefixIcon: Icon(CupertinoIcons.person),
                  kType: TextInputType.name,
                  controller: registerController.nameController,
                  errorText: registerController.nameError.value.isEmpty
                      ? null
                      : registerController.nameError.value,
                ),
              ),
              AppSpacing.v10,
              Obx(
                () => customField(
                  context,
                  hintText: "Phone Number (03000000000)",
                  preefixIcon: Icon(CupertinoIcons.phone),
                  kType: TextInputType.numberWithOptions(),
                  controller: registerController.numberController,
                  inputFormatters: [PkPhoneFormatter()],
                  errorText: registerController.numberError.value.isEmpty
                      ? null
                      : registerController.numberError.value,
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
              AppSpacing.v10,
              Obx(
                () => customField(
                  context,
                  hintText: "Email (commune@example.com)",
                  preefixIcon: Icon(Icons.alternate_email),
                  kType: TextInputType.emailAddress,
                  controller: registerController.emailController,
                  inputFormatters: [EmailFormatter()],
                  errorText: registerController.emailError.value.isEmpty
                      ? null
                      : registerController.emailError.value,
                ),
              ),
              AppSpacing.v10,
              Obx(
                () => customField(
                  context,
                  hintText: "Password",
                  suffixIcon: GestureDetector(
                    onTap: () => registerController.toggleObscure(),
                    child: Icon(
                      registerController.obsure.value
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                  ),
                  isObscure: registerController.obsure.value,
                  preefixIcon: Icon(CupertinoIcons.lock),
                  kType: TextInputType.visiblePassword,
                  controller: registerController.passwordController,
                  inputFormatters: [LengthLimitingTextInputFormatter(64)],
                  errorText: registerController.passwordError.value.isEmpty
                      ? null
                      : registerController.passwordError.value,
                ),
              ),

              AppSpacing.v48,
              Obx(
                () => ElevatedButton(
                  onPressed: registerController.isLoading.value
                      ? null
                      : () => registerController.registerUser(context),
                  child: registerController.isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AppStyles.blue),
                        )
                      : const Text('Verify Email'),
                ),
              ),
              AppSpacing.v16,
              Text.rich(
                TextSpan(
                  text: "Already have an account? ",
                  children: [
                    TextSpan(
                      text: "Login",
                      style: TextTheme.of(
                        context,
                      ).bodyMedium?.copyWith(color: AppStyles.blue),
                      recognizer: TapGestureRecognizer()
                        ..onTap = () {
                          Navigator.pushNamedAndRemoveUntil(
                            context,
                            "/login",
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

  PhoneNumberFormatter({this.maxLength = 10});

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    String text = newValue.text;

    // Always keep prefix +92
    if (!text.startsWith("+92")) {
      text = "+92";
    }

    // Remove +92, 92, or 0 from user input (normalize suggestion/paste)
    String digits = text
        .replaceAll("+92", "")
        .replaceAll("92", "")
        .replaceAll(RegExp(r'[^0-9]'), ""); // keep only digits

    if (digits.startsWith("0")) {
      digits = digits.substring(1);
    }

    // Keep maxLength digits only
    if (digits.length > maxLength) {
      digits = digits.substring(0, maxLength);
    }

    // Final formatted text
    final formatted = "+92$digits";

    return TextEditingValue(
      text: formatted,
      selection: TextSelection.fromPosition(
        TextPosition(offset: formatted.length),
      ),
    );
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
