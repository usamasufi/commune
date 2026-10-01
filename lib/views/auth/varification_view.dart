import 'package:commune/controllers/auth_controller.dart';
import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/res/styles/app_styles.dart';
import 'package:commune/widgets/logo.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';

class VarificationView extends StatefulWidget {
  final String email;
  const VarificationView({super.key, required this.email});

  @override
  State<VarificationView> createState() => _VarificationViewState();
}

class _VarificationViewState extends State<VarificationView> {
  final varifyController = Get.put(AuthController());
  late final _resendTap = TapGestureRecognizer()
    ..onTap = () => varifyController.resendVerificationEmail(context);

  @override
  void dispose() {
    _resendTap.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 10.0, vertical: 5),
          child: Column(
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
                        "Click on the link sent to\nyour email.",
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
                "Varify your email",
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              AppSpacing.v48,
              // PinCodeTextField(
              //   useHapticFeedback: true,
              //   obscureText: true,
              //   backgroundColor: AppStyles.white,
              //   cursorHeight: 24,
              //   cursorColor: AppStyles.black,
              //   animationDuration: Duration(microseconds: 250),
              //   animationCurve: Curves.easeInOutCubicEmphasized,
              //   hapticFeedbackTypes: HapticFeedbackTypes.medium,
              //   pinTheme: PinTheme(
              //     activeColor: AppStyles.blue,
              //     disabledColor: AppStyles.grey,
              //     inactiveColor: AppStyles.grey,
              //     errorBorderColor: AppStyles.red,
              //     shape: PinCodeFieldShape.box,
              //     fieldHeight: 50,
              //     fieldWidth: 50,
              //     borderRadius: BorderRadius.circular(12),
              //   ),
              //   appContext: context,
              //   length: 6,
              // ),
              Icon(CupertinoIcons.mail_solid, size: 35, color: AppStyles.blue),
              AppSpacing.v10,
              Text(
                "We've sent an email to ${widget.email}.\nOpen the link in it, then tap the button below.",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              AppSpacing.v10,
              Text.rich(
                textAlign: TextAlign.center,
                TextSpan(
                  text: "Don't recieve an email?\n",
                  style: Theme.of(context).textTheme.bodySmall,
                  children: [
                    TextSpan(
                      text: "Click here!",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: AppStyles.blue,
                        fontWeight: FontWeight.bold,
                      ),
                      recognizer: TapGestureRecognizer()..onTap = () {},
                    ),
                  ],
                ),
              ),
              AppSpacing.v48,
              Obx(
                () => ElevatedButton(
                  onPressed: varifyController.isLoading.value
                      ? null
                      : () => varifyController.checkVerification(context),
                  child: varifyController.isLoading.value
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: AppStyles.blue,
                          ),
                        )
                      : const Text("I've verified, continue"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
