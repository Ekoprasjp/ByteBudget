import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileController extends ChangeNotifier {
  String? _name;
  String? get name => _name;

  String? _path;
  String? get path => _path;

  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _path = prefs.getString('profile_path');
    _name = prefs.getString('profile_name');
    notifyListeners();
  }

  String get displayName {
    final n = _name?.trim() ?? '';
    return n.isEmpty ? 'User' : n;
  }

  Future<void> setPhotoPath(String? path) async {
    final prefs = await SharedPreferences.getInstance();
    _path = path;
    if (path == null) {
      await prefs.remove('profile_path');
    } else {
      await prefs.setString('profile_path', path);
    }
    notifyListeners();
  }

  Future<void> setName(String? name) async {
    final prefs = await SharedPreferences.getInstance();
    final normalized = name?.trim();
    if (normalized == null || normalized.isEmpty) {
      _name = null;
      await prefs.remove('profile_name');
    } else {
      _name = normalized;
      await prefs.setString('profile_name', normalized);
    }
    notifyListeners();
  }
}
