import 'dart:io';

import 'package:intl/intl.dart';
import 'package:path/path.dart' as p;

/// Small, dependency-free formatting helpers used across the UI.
class Formatters {
  const Formatters._();

  static final DateFormat _friendlyDate = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _fileStamp = DateFormat('yyyy-MM-dd_HH-mm-ss');

  static String date(DateTime value) => _friendlyDate.format(value.toLocal());

  static String fileStamp(DateTime value) => _fileStamp.format(value.toLocal());

  static String initials(String name) {
    final List<String> parts = name
        .trim()
        .split(RegExp(r'\s+'))
        .where((String part) => part.isNotEmpty)
        .toList();
    if (parts.isEmpty) return '?';
    if (parts.length == 1) {
      return parts.first.substring(0, 1).toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  static String firstName(String name) {
    final String trimmed = name.trim();
    if (trimmed.isEmpty) return 'there';
    return trimmed.split(RegExp(r'\s+')).first;
  }

  static String bytes(int value) {
    if (value < 1024) return '$value B';
    if (value < 1024 * 1024) {
      return '${(value / 1024).toStringAsFixed(1)} KB';
    }
    if (value < 1024 * 1024 * 1024) {
      return '${(value / (1024 * 1024)).toStringAsFixed(1)} MB';
    }
    return '${(value / (1024 * 1024 * 1024)).toStringAsFixed(1)} GB';
  }

  static String fileName(String path) => p.basename(path);

  static Future<int> fileSize(String path) async {
    try {
      return await File(path).length();
    } catch (_) {
      return 0;
    }
  }
}
