import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../state/splash_controller.dart';

class SplashScreen extends ConsumerWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // ref.watch ile provider'ın durumunu anlık olarak takip ediyoruz
    final splashState = ref.watch(splashControllerProvider);

    splashState.whenData((hasSavedProfile) {
      // Çizim (render) çakışmasını önlemek için yönlendirmeyi bir sonraki frame'e alıyoruz
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (hasSavedProfile) {
          context.go('/home');
        } else {
          context.go('/add-profile');
        }
      });
    });

    final isPortrait = MediaQuery.of(context).orientation == Orientation.portrait;
    final String activeLogo = isPortrait ? 'assets/logo2.png' : 'assets/logo.png';

    return Scaffold(
      backgroundColor: const Color(0xFF0A0E17),
      body: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              activeLogo,
              width: isPortrait ? 180 : 260,
              height: isPortrait ? 180 : 120,
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) {
                return const Icon(
                  Icons.tv,
                  size: 100,
                  color: Colors.indigoAccent,
                );
              },
            ),
            const SizedBox(height: 24),
            const SizedBox(
              width: 28,
              height: 28,
              child: CircularProgressIndicator(
                color: Colors.indigoAccent,
                strokeWidth: 2.5,
              ),
            ),
          ],
        ),
      ),
    );
  }
}