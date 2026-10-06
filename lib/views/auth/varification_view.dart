import 'package:commune/controllers/auth_controller.dart';
import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/utils/context_extensions.dart';
import 'package:commune/widgets/app_button.dart';
import 'package:commune/widgets/auth_header.dart';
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
          padding: AppInsets.authScreen,
          child: Column(
            children: [
              AppSpacing.huge.vGap,
              const AuthHeader(
                alignment: MainAxisAlignment.center,
                subtitle: "Click on the link sent to\nyour email.",
              ),
              AppSpacing.huge.vGap,
              Text(
                "Verify your email",
                style: Theme.of(
                  context,
                ).textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.bold),
              ),
              AppSpacing.huge.vGap,
              Icon(
                CupertinoIcons.mail_solid,
                size: 35,
                color: context.colors.accent,
              ),
              AppSpacing.s10.vGap,
              Text(
                "We've sent an email to ${widget.email}.\nOpen the link in it, then tap the button below.",
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              AppSpacing.s10.vGap,
              Text.rich(
                textAlign: TextAlign.center,
                TextSpan(
                  text: "Don't receive an email?\n",
                  style: Theme.of(context).textTheme.bodySmall,
                  children: [
                    TextSpan(
                      text: "Click here!",
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: context.colors.accent,
                        fontWeight: FontWeight.bold,
                      ),
                      recognizer: _resendTap,
                    ),
                  ],
                ),
              ),
              AppSpacing.huge.vGap,
              Obx(
                () => AppButton(
                  label: "I've verified, continue",
                  isLoading: varifyController.isLoading.value,
                  onPressed: () => varifyController.checkVerification(context),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
