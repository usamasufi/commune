import 'package:commune/res/styles/app_styles.dart';
import 'package:flutter/material.dart';

Widget logo() {
  return Container(
    height: 80,
    width: 80,
    decoration: BoxDecoration(
      color: AppStyles.black,
      borderRadius: BorderRadius.circular(20),
    ),
    child: const Icon(Icons.chat_bubble, color: AppStyles.white, size: 50),
  );
}
