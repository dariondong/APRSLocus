import 'package:flutter/material.dart';

import '../../model/log_entry.dart';
import '../theme/theme.dart';

String logLevelName(LogLevel l) {
  switch (l) {
    case LogLevel.debug:
      return '调试';
    case LogLevel.info:
      return '信息';
    case LogLevel.warn:
      return '警告';
    case LogLevel.error:
      return '错误';
  }
}

Color logLevelColor(LogLevel l) {
  switch (l) {
    case LogLevel.debug:
      return C.grey;
    case LogLevel.info:
      return C.blue;
    case LogLevel.warn:
      return C.yellow;
    case LogLevel.error:
      return C.red;
  }
}
