import 'package:flutter/material.dart';
import 'core/theme.dart';
import 'routes/app_router.dart';

class FruitScanApp extends StatelessWidget {
  const FruitScanApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp.router(
        title: 'FruitScan',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        routerConfig: appRouter,
      );
}
