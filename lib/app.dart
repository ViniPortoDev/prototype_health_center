import "package:flutter/material.dart";
import "package:prototype_health_center/core/theme/app_theme.dart";
import "package:prototype_health_center/features/auth/presentation/pages/splash_page.dart";

class SaudeFacilApp extends StatelessWidget {
  const SaudeFacilApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: "SaúdeFácil",
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      home: const SplashPage(),
    );
  }
}
