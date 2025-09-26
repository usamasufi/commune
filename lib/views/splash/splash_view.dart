import 'dart:async';

import 'package:commune/res/spacing/app_spacing.dart';
import 'package:commune/widgets/logo.dart';
import 'package:flutter/material.dart';

class SplashView extends StatefulWidget {
  const SplashView({super.key});

  @override
  State<SplashView> createState() => _SplashViewState();
}

class _SplashViewState extends State<SplashView> {
  @override
  void initState() {
    super.initState();
    Timer(Duration(seconds: 3), () {
      Navigator.pushNamedAndRemoveUntil(context, "/register", (route) => false);
    });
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
              Text("Commune", style: TextTheme.of(context).headlineLarge),
            ],
          ),
        ),
      ),
    );
  }
}
