import 'package:client/theme/app_colors.dart';
import 'package:flutter/material.dart';

class RulesScreen extends StatelessWidget {
  const RulesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Center(
          child: Text('Hello Worlds!', style: TextStyle(color: AppColors.text)),
        ),
      ),
    );
  }
}
