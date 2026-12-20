// lib/app.dart

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'core/router/app_router.dart';
import 'core/utils/device_service.dart';

class IlcinTvApp extends StatelessWidget {
  const IlcinTvApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      title: 'İlçin TV',
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(
        scaffoldBackgroundColor: const Color(0xFF0A0E17),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF0A0E17),
          elevation: 0,
        ),
      ),
      builder: (context, child) {
        // 1. Sistem font boyutunun tasarımı bozmasını engelle
        Widget wrappedChild = MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: const TextScaler.linear(1.0),
          ),
          child: child!,
        );

        // 2. Eğer cihaz TV ise D-pad kumanda odak yönetimini giydir
        if (DeviceService.isTV) {
          return FocusTraversalGroup(
            policy: WidgetOrderTraversalPolicy(), // Fix: Doğru sınıf adı
            child: Shortcuts(
              shortcuts: <LogicalKeySet, Intent>{
                LogicalKeySet(LogicalKeyboardKey.select): const ActivateIntent(),
              },
              child: wrappedChild,
            ),
          );
        }

        return wrappedChild;
      },
      routerConfig: appRouter,
    );
  }
}