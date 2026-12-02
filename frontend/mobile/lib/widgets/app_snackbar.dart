import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Notifikasi berhasil (hijau).
void showSuccessSnackBar(BuildContext context, String message) {
  _show(
    context,
    message: message,
    color: AppColors.success,
    icon: Icons.check_circle_rounded,
  );
}

/// Notifikasi gagal (merah).
void showErrorSnackBar(BuildContext context, String message) {
  _show(
    context,
    message: message,
    color: AppColors.danger,
    icon: Icons.error_rounded,
  );
}

/// Notifikasi informasi (biru).
void showInfoSnackBar(BuildContext context, String message) {
  _show(
    context,
    message: message,
    color: AppColors.primary,
    icon: Icons.info_rounded,
  );
}

void _show(
  BuildContext context, {
  required String message,
  required Color color,
  required IconData icon,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        backgroundColor: color,
        behavior: SnackBarBehavior.floating,
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 22),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(color: Colors.white, height: 1.4),
              ),
            ),
          ],
        ),
      ),
    );
}
