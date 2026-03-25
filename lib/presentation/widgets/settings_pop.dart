import 'dart:io';
import 'dart:ui';
import 'package:bytebudget/data/services/local_notification_service.dart';
import 'package:bytebudget/presentation/controllers/profile_controller.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

class SettingsPop extends StatefulWidget {
  const SettingsPop({super.key});

  @override
  State<SettingsPop> createState() => _SettingsPopState();
}

class _SettingsPopState extends State<SettingsPop> {
  TimeOfDay? _reminderTime;
  bool _loadingReminder = true;
  late final TextEditingController _nameController;

  @override
  void initState() {
    super.initState();
    _loadReminderTime();
    final profile = context.read<ProfileController>();
    _nameController = TextEditingController(text: profile.name ?? '');
  }

  Future<void> _loadReminderTime() async {
    final saved = await getSavedDailyReminderTime();
    if (!mounted) return;
    setState(() {
      _reminderTime = saved;
      _loadingReminder = false;
    });
  }

  Future<void> _showPhotoOptions(BuildContext context) async {
    final action = await showModalBottomSheet<String>(
      context: context,
      backgroundColor: const Color(0xFF1A1F4A),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (_) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_library, color: Colors.white),
                title: const Text(
                  'Pick from gallery',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.pop(context, 'gallery'),
              ),
              ListTile(
                leading: const Icon(Icons.photo_camera, color: Colors.white),
                title: const Text(
                  'Take a photo',
                  style: TextStyle(color: Colors.white),
                ),
                onTap: () => Navigator.pop(context, 'camera'),
              ),
              ListTile(
                leading: const Icon(Icons.delete, color: Colors.redAccent),
                title: const Text(
                  'Remove photo',
                  style: TextStyle(color: Colors.redAccent),
                ),
                onTap: () => Navigator.pop(context, 'remove'),
              ),
              const SizedBox(height: 8),
            ],
          ),
        );
      },
    );

    if (action == null || !context.mounted) return;

    if (action == 'remove') {
      await context.read<ProfileController>().setPhotoPath(null);
      return;
    }

    final source = action == 'camera'
        ? ImageSource.camera
        : ImageSource.gallery;
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: source, imageQuality: 85);
    if (picked == null || !context.mounted) return;

    await context.read<ProfileController>().setPhotoPath(picked.path);
  }

  Future<void> _pickReminderTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _reminderTime ?? const TimeOfDay(hour: 20, minute: 0),
    );

    if (picked == null) return;

    try {
      await scheduleDailyReminder(picked);
      if (!mounted) return;
      setState(() {
        _reminderTime = picked;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Reminder disimpan: ${_formatReminderTime(picked)}'),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text('Gagal set reminder: $e')));
    }
  }

  Future<void> _removeReminder() async {
    await cancelDailyReminder();
    if (!mounted) return;
    setState(() {
      _reminderTime = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.symmetric(horizontal: 10, vertical: 18),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(22),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 14, sigmaY: 14),
          child: Container(
            constraints: const BoxConstraints(maxWidth: 380, maxHeight: 350),
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              border: Border.all(color: const Color(0x447C8DFF)),
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xAA3D2E73), Color(0xAA3A4F9B)],
              ),
              boxShadow: const [
                BoxShadow(
                  color: Color(0x33000000),
                  blurRadius: 22,
                  offset: Offset(0, 12),
                ),
              ],
            ),
            child: SingleChildScrollView(
              child: Column(
                children: [
                  const SizedBox(height: 30),
                  ProfilePicture(onEditTap: () => _showPhotoOptions(context)),
                  const SizedBox(height: 30),
                  Container(
                    width: double.infinity,
                    decoration: BoxDecoration(
                      color: const Color.fromARGB(100, 25, 23, 60),
                      border: Border.all(color: Colors.white.withAlpha(51)),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: TextFormField(
                      controller: _nameController,
                      onChanged: (value) {
                        context.read<ProfileController>().setName(value);
                      },
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
                      decoration: const InputDecoration(
                        hintText: 'Name',
                        hintStyle: TextStyle(color: Colors.white70),
                        border: InputBorder.none,
                        enabledBorder: InputBorder.none,
                        focusedBorder: InputBorder.none,
                        filled: false,
                        contentPadding: EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 16,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  GestureDetector(
                    onTap: _pickReminderTime,
                    child: Container(
                      width: double.infinity,
                      decoration: BoxDecoration(
                        color: const Color.fromARGB(100, 25, 23, 60),
                        border: Border.all(color: Colors.white.withAlpha(51)),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(16.0),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            Text(
                              'Notification',
                              style: TextStyle(
                                color: Colors.white.withAlpha(150),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            const Spacer(),
                            Text(
                              _loadingReminder
                                  ? 'Loading...'
                                  : _formatReminderTime(_reminderTime),
                              style: TextStyle(
                                color: Colors.white.withAlpha(150),
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (!_loadingReminder && _reminderTime != null) ...[
                              const SizedBox(width: 8),
                              GestureDetector(
                                onTap: _removeReminder,
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white70,
                                  size: 16,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 30),
                  Savebutton(),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String _formatReminderTime(TimeOfDay? time) {
    if (time == null) return 'Off';
    final hour12 = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
    final minute = time.minute.toString().padLeft(2, '0');
    final period = time.period == DayPeriod.am ? 'AM' : 'PM';
    return '$hour12:$minute $period';
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }
}

class ProfilePicture extends StatelessWidget {
  final VoidCallback onEditTap;

  const ProfilePicture({super.key, required this.onEditTap});

  @override
  Widget build(BuildContext context) {
    final profilePath = context.watch<ProfileController>().path;
    final hasPhoto = profilePath != null && profilePath.isNotEmpty;

    return Stack(
      children: [
        Container(
          width: 100,
          height: 100,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.white, width: 2),
          ),
          child: ClipOval(
            child: hasPhoto
                ? Image.file(
                    File(profilePath),
                    fit: BoxFit.cover,
                    errorBuilder: (_, _, _) {
                      return _defaultAvatar();
                    },
                  )
                : _defaultAvatar(),
          ),
        ),
        Positioned(
          bottom: 5,
          right: 5,
          child: Center(
            child: Container(
              width: 25,
              height: 25,
              decoration: const BoxDecoration(
                color: Colors.white,
                shape: BoxShape.circle,
              ),
              child: IconButton(
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(),
                iconSize: 15,
                icon: const Icon(Icons.edit, color: Colors.black),
                onPressed: onEditTap,
              ),
            ),
          ),
        ),
      ],
    );
  }

  Widget _defaultAvatar() {
    return Container(
      color: const Color(0x22FFFFFF),
      alignment: Alignment.center,
      child: const Icon(Icons.person, color: Colors.white70, size: 44),
    );
  }
}

class Savebutton extends StatelessWidget {
  const Savebutton({super.key});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SizedBox(
        width: 120,
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [
                Color.fromARGB(255, 227, 130, 60),
                Color.fromARGB(255, 227, 60, 60),
              ],
            ),
            borderRadius: BorderRadius.circular(14),
          ),
          child: ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.transparent,
              shadowColor: Colors.transparent,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14),
              ),
              padding: const EdgeInsets.symmetric(vertical: 14),
            ),
            onPressed: () {
              Navigator.pop(context);
            },
            child: const Text(
              'Save',
              style: TextStyle(
                color: Colors.white,
                fontSize: 14,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
