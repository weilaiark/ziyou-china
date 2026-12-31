// Profile builds only: startup markers for the CI smoothness test
// (.github/scripts/ziyou-perf.sh reads them from logcat). Release and debug
// builds print nothing.
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';

class PerfMarks {
  PerfMarks._();

  static bool _firstFrame = false;
  static final Set<String> _done = {};

  /// Milliseconds since this process was forked (Linux / Android), else -1.
  static int processAgeMs() {
    try {
      final stat = File('/proc/self/stat').readAsStringSync();
      final fields = stat.substring(stat.lastIndexOf(')') + 2).split(' ');
      final startTicks = int.parse(fields[19]);
      final uptime = double.parse(
        File('/proc/uptime').readAsStringSync().split(' ').first,
      );
      return (uptime * 1000 - startTicks * 10).round();
    } catch (_) {
      return -1;
    }
  }

  static int _now() => DateTime.now().millisecondsSinceEpoch;

  static void _log(String line) {
    // ignore: avoid_print
    print(line);
  }

  /// Logs the first rasterized frame once.
  static void watchFirstFrame() {
    if (!kProfileMode || _firstFrame) return;
    _firstFrame = true;
    final binding = WidgetsBinding.instance;
    if (binding.firstFrameRasterized) {
      _log('XB_FIRST_FRAME already ${processAgeMs()} @${_now()}');
      return;
    }
    binding.waitUntilFirstFrameRasterized.then(
      (_) => _log('XB_FIRST_FRAME ${processAgeMs()} @${_now()}'),
    );
  }

  /// Logs a startup step with the wall clock (profile builds only).
  static void step(String name) {
    if (!kProfileMode) return;
    _log('XB_STEP $name @${_now()}');
  }

  /// Logs once per [what] after the frame that shows it.
  static void ready(String what) {
    if (!kProfileMode || !_done.add(what)) return;
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => _log('XB_READY $what ${processAgeMs()} @${_now()}'),
    );
  }
}
