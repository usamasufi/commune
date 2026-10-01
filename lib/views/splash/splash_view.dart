import 'dart:async';

import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/widgets/logo.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer(const Duration(seconds: 2), _route);
  }

  void _route() {
    if (!mounted) return;
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      Navigator.pushNamedAndRemoveUntil(context, '/register', (r) => false);
    } else if (user.emailVerified) {
      Navigator.pushNamedAndRemoveUntil(context, '/home', (r) => false);
    } else {
      Navigator.pushNamedAndRemoveUntil(
        context,
        '/varification',
        (r) => false,
        arguments: user.email ?? '',
      );
    }
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              logo(),
              AppSpacing.v20,
              Text('Commune', style: TextTheme.of(context).headlineLarge),
            ],
          ),
        ),
      ),
    );
  }
}
