// lib/main.dart
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:pdam_app/constants/app_constants.dart';
import 'package:pdam_app/constants/app_routes.dart';
import 'package:pdam_app/constants/app_theme.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PDAMApp());
}

class PDAMApp extends StatelessWidget {
  const PDAMApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      title: 'PDAM Mobile',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.theme,
      initialRoute: AppConstants.splashRoute,
      getPages: AppRoutes.routes,
    );
  }
}