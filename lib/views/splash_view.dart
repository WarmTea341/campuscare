import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/auth_controller.dart';

/// Shown twice: first by BootApp while Supabase starts (AuthController does not exist yet),
/// then as the first route. AuthController navigates away by itself when restore() finishes.
class SplashView extends StatelessWidget {
  const SplashView({super.key});

  @override
  Widget build(BuildContext context) {
    final auth = Get.isRegistered<AuthController>()
        ? Get.find<AuthController>()
        : null;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: auth == null
              ? const _Branding(busy: true)
              : Obx(() {
                  final failed =
                      !auth.isRestoring.value &&
                      auth.errorMessage.value.isNotEmpty;
                  return _Branding(
                    busy: !failed,
                    message: failed ? auth.errorMessage.value : null,
                    onRetry: failed ? auth.restore : null,
                  );
                }),
        ),
      ),
    );
  }
}

class _Branding extends StatelessWidget {
  const _Branding({required this.busy, this.message, this.onRetry});

  final bool busy;
  final String? message;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(Icons.apartment_rounded, size: 72, color: scheme.primary),
          const SizedBox(height: 12),
          Text('CampusCare', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 32),
          if (busy) const CircularProgressIndicator(),
          if (message != null) ...[
            Text(
              message!,
              textAlign: TextAlign.center,
              style: TextStyle(color: scheme.error),
            ),
            const SizedBox(height: 16),
            FilledButton.tonal(
              onPressed: onRetry,
              child: const Text('Try again'),
            ),
          ],
        ],
      ),
    );
  }
}
