import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

enum ContentType { success, failure, warning, info }

class AppSnackBar {
  static void show(
      BuildContext context, {
        required String message,
        ContentType type = ContentType.info,
      }) {
    final config = {
      ContentType.success: {
        'color': Colors.green.shade600,
        'icon': FontAwesomeIcons.circleCheck,
      },
      ContentType.failure: {
        'color': Colors.red.shade600,
        'icon': FontAwesomeIcons.circleXmark,
      },
      ContentType.warning: {
        'color': Colors.orange.shade700,
        'icon': FontAwesomeIcons.triangleExclamation,
      },
      ContentType.info: {
        'color': Colors.blueGrey.shade700,
        'icon': FontAwesomeIcons.circleInfo,
      },
    };

    final bgColor = config[type]!['color'] as Color;
    final icon = config[type]!['icon'] as IconData;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          behavior: SnackBarBehavior.floating,
          backgroundColor: bgColor,
          elevation: 2,
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
          duration: const Duration(seconds: 2),
          content: Row(
            children: [
              FaIcon(icon, color: Colors.white, size: 20),
              const SizedBox(width: 12),
              Expanded(
                child: Text(
                  message,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
        ),
      );
  }
}
