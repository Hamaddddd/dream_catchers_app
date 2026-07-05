import 'package:flutter/material.dart';

import '../../../core/utils/app_colors.dart';

class UserAvatar extends StatelessWidget {
  final String? username;
  final double radius;

  const UserAvatar({
    super.key,
    this.username,
    this.radius = 20,
  });

  String get _initials {
    if (username == null || username!.isEmpty) return '?';
    final parts = username!.trim().split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return username![0].toUpperCase();
  }

  @override
  Widget build(BuildContext context) {
    return CircleAvatar(
      radius: radius,
      backgroundColor: AppColors.buttonBlue.withValues(alpha: 0.15),
      child: Text(
        _initials,
        style: TextStyle(
          fontSize: radius * 0.7,
          fontWeight: FontWeight.w700,
          color: AppColors.buttonBlue,
        ),
      ),
    );
  }
}
