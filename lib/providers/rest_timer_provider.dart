import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

class RestTimerProvider extends ChangeNotifier {
  //TODO: 1. lama istirahat default (detik), bisa ditambah/dikurangi lewat tombol di bar
  static const int defaultSeconds = 90;

  Timer? _timer;
  DateTime? _endsAt;
  int _total = 0;
  int _remaining = 0;

  int get remaining => _remaining;
  int get total => _total;
  bool get isRunning => _remaining > 0;

  //TODO: 2. mulai timer istirahat, kalau ada timer lama dibatalin dulu
  void start([int seconds = defaultSeconds]) {
    _timer?.cancel();
    _total = seconds;
    _remaining = seconds;
    _endsAt = DateTime.now().add(Duration(seconds: seconds));
    _timer = Timer.periodic(const Duration(milliseconds: 500), (_) => _tick());
    notifyListeners();
  }

  //TODO: 3. sisa waktu dihitung dari jam (bukan dikurangin 1 tiap detik), biar tetap akurat kalau app sempat di background
  void _tick() {
    final endsAt = _endsAt;
    if (endsAt == null) return;

    final milliseconds = endsAt.difference(DateTime.now()).inMilliseconds;
    final seconds = (milliseconds / 1000).ceil();

    if (seconds <= 0) {
      _finish();
    } else if (seconds != _remaining) {
      _remaining = seconds;
      notifyListeners();
    }
  }

  //TODO: 4. waktu habis: timer berhenti dan hp getar
  void _finish() {
    _stop();
    HapticFeedback.heavyImpact();
    notifyListeners();
  }

  //TODO: 5. tambah atau kurangi waktu istirahat (misal +15 / -15 detik)
  void adjust(int deltaSeconds) {
    final endsAt = _endsAt;
    if (endsAt == null) return;

    final newEnd = endsAt.add(Duration(seconds: deltaSeconds));
    if (!newEnd.isAfter(DateTime.now())) {
      skip();
      return;
    }

    _endsAt = newEnd;
    _total = (_total + deltaSeconds).clamp(1, 3600).toInt();
    _tick();
    notifyListeners();
  }

  //TODO: 6. skip timer tanpa getar
  void skip() {
    _stop();
    notifyListeners();
  }

  void _stop() {
    _timer?.cancel();
    _timer = null;
    _endsAt = null;
    _remaining = 0;
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }
}