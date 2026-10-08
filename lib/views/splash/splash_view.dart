import 'package:commune/controllers/chat_controller.dart';
import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/routes/app_routes.dart';
import 'package:commune/utils/context_extensions.dart';
import 'package:commune/widgets/app_logo.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  /// Keeps the logo on screen long enough to register, even when everything
  /// is already cached.
  static const _minDuration = Duration(seconds: 1);

  @override
  void initState() {
    super.initState();
    _start();
  }

  Future<void> _start() async {
    final user = FirebaseAuth.instance.currentUser;
    await Future.wait([
      Future<void>.delayed(_minDuration),
      // Load the home data while the logo is showing, so home opens ready.
      if (user != null && user.emailVerified) ChatController.warmUp(),
    ]);
    _route();
  }

  void _route() {
    if (!mounted) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.register,
        (r) => false,
      );
    } else if (user.emailVerified) {
      Navigator.pushNamedAndRemoveUntil(context, AppRoutes.home, (r) => false);
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context,
        AppRoutes.varification,
        (r) => false,
        arguments: user.email ?? '',
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const AppLogo(),
              AppSpacing.s20.vGap,
              Text('Commune', style: context.text.headlineLarge),
            ],
          ),
        ),
      ),
    );
  }
}
