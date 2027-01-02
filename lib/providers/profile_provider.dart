import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/workout.dart';

class ProfileProvider extends ChangeNotifier {
  //TODO: 1. key buat nyimpen data profil di device
  static const String _nameKey = 'profile_name';
  static const String _weightKey = 'profile_weight_kg';
  static const String _heightKey = 'profile_height_cm';
  static const String _useKgKey = 'profile_use_kg';

  static const double _lbPerKg = 2.20462;

  String _name = 'User Name';
  double? _weightKg;
  double? _heightCm;
  bool _useKg = true;

  String get name => _name;
  double? get weightKg => _weightKg;
  double? get heightCm => _heightCm;
  bool get useKg => _useKg;
  String get unitLabel => _useKg ? 'kg' : 'lb';

  //TODO: 2. konversi kg <-> lb, datanya selalu disimpen dalam kg
  double toDisplay(double kg) => _useKg ? kg : kg * _lbPerKg;
  double fromDisplay(double value) => _useKg ? value : value / _lbPerKg;

  //TODO: 3. bikin teks beban + satuannya, dibulatin 1 angka di belakang koma
  String weightText(double kg) {
    final value = double.parse(toDisplay(kg).toStringAsFixed(1));
    return '${formatWeight(value)} $unitLabel';
  }

  //TODO: 4. ambil data profil yang udah disimpen pas aplikasi dibuka
  Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    _name = prefs.getString(_nameKey) ?? _name;
    _weightKg = prefs.getDouble(_weightKey);
    _heightCm = prefs.getDouble(_heightKey);
    _useKg = prefs.getBool(_useKgKey) ?? true;
    notifyListeners();
  }

  //TODO: 5. simpen perubahan profil, field yang null dilewatin aja
  Future<void> updateProfile({
    String? name,
    double? weightKg,
    double? heightCm,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    if (name != null && name.isNotEmpty) {
      _name = name;
      await prefs.setString(_nameKey, _name);
    }
    if (weightKg != null) {
      _weightKg = weightKg;
      await prefs.setDouble(_weightKey, weightKg);
    }
    if (heightCm != null) {
      _heightCm = heightCm;
      await prefs.setDouble(_heightKey, heightCm);
    }
    notifyListeners();
  }

  //TODO: 6. ganti satuan kg/lb
  Future<void> setUseKg(bool value) async {
    _useKg = value;
    notifyListeners();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_useKgKey, value);
  }
}