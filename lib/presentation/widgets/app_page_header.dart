import 'dart:io';

import 'package:bytebudget/presentation/controllers/profile_controller.dart';
import 'package:bytebudget/presentation/widgets/settings_pop.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AppPageHeader extends StatelessWidget {
  final String title;
  final bool showAvatar;
  final bool showSettings;

  const AppPageHeader({
    super.key,
    required this.title,
    this.showAvatar = true,
    this.showSettings = false,
  });

  @override
  Widget build(BuildContext context) {
    final profilePath = context.watch<ProfileController?>()?.path;
    final hasPhoto = profilePath != null && profilePath.isNotEmpty;

    final avatar = ClipOval(
      child: Container(
        width: 36,
        height: 36,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(color: Colors.white24),
        ),
        child: hasPhoto
            ? Image.file(
                File(profilePath),
                fit: BoxFit.cover,
                errorBuilder: (_, _, _) => _defaultHeaderAvatar(),
              )
            : _defaultHeaderAvatar(),
      ),
    );

    return Container(
      color: Colors.transparent,
      child: Row(
        children: [
          Text(
            title,
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.w700,
              fontSize: 30,
              letterSpacing: -0.7,
            ),
          ),
          const Spacer(),
          if (showAvatar && showSettings)
            GestureDetector(
              onTap: () => showDialog(
                context: context,
                builder: (_) {
                  return const SettingsPop();
                },
              ),
              child: avatar,
            ),
          if (showAvatar && !showSettings) avatar,
        ],
      ),
    );
  }

  Widget _defaultHeaderAvatar() {
    return Container(
      color: const Color(0x22FFFFFF),
      alignment: Alignment.center,
      child: const Icon(Icons.person, color: Colors.white, size: 22),
    );
  }
}
