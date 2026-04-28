
import 'package:flutter/foundation.dart';

void debugPrintToConsole(String msg, {String tag = 'LOG'}) {
  if (kDebugMode) {
    debugPrint('$tag : $msg');
  }
}
