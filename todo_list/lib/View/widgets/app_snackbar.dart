import 'package:flutter/material.dart';

void showSuccessSnackbar(BuildContext context, String message) {
  _showSnackbar(
    context: context,
    message: message,
    backgroundColor: const Color(0xFF388E3C),
    icon: Icons.check_circle_outline_rounded,
  );
}

void showErrorSnackbar(BuildContext context, String message) {
  _showSnackbar(
    context: context,
    message: message,
    backgroundColor: const Color(0xFFC62828),
    icon: Icons.error_outline_rounded,
  );
}

void _showSnackbar({
  required BuildContext context,
  required String message,
  required Color backgroundColor,
  required IconData icon,
}) {
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(icon, color: Colors.white, size: 20),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                message,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w500,
                  fontSize: 14,
                ),
              ),
            ),
          ],
        ),
        backgroundColor: backgroundColor,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        margin: const EdgeInsets.all(16),
        duration: const Duration(seconds: 3),
      ),
    );
}
