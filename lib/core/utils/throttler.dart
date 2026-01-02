import 'package:flutter/material.dart';
import 'dart:async';

class Throttler {
  final int milliseconds;
  Timer? _timer;
  bool _isReady = true;

  Throttler({required this.milliseconds});

  void run(VoidCallback action) {
    if (_isReady) {
      action();
      _isReady = false;
      _timer = Timer(Duration(milliseconds: milliseconds), () {
        _isReady = true;
      });
    }
  }

  void cancel() {
    _timer?.cancel();
    _isReady = true;
  }
}