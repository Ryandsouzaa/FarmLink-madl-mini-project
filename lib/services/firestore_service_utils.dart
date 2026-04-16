import 'package:firebase_auth/firebase_auth.dart';

class FirestoreServiceUtils {
  const FirestoreServiceUtils._();

  static String get currentUid =>
      FirebaseAuth.instance.currentUser?.uid ?? 'guest-user';

  static String? asString(dynamic value) {
    if (value == null) {
      return null;
    }

    final String normalized = value.toString().trim();
    return normalized.isEmpty ? null : normalized;
  }

  static int? asInt(dynamic value) {
    if (value is int) {
      return value;
    }
    if (value is double) {
      return value.round();
    }
    if (value is String) {
      return double.tryParse(value.trim())?.round();
    }
    return null;
  }

  static double? asDouble(dynamic value) {
    if (value is double) {
      return value;
    }
    if (value is int) {
      return value.toDouble();
    }
    if (value is String) {
      return double.tryParse(value.trim());
    }
    return null;
  }

  static bool? asBool(dynamic value) {
    if (value is bool) {
      return value;
    }

    if (value is int) {
      if (value == 1) {
        return true;
      }
      if (value == 0) {
        return false;
      }
    }

    if (value is String) {
      final String normalized = value.trim().toLowerCase();
      if (normalized == 'true' || normalized == '1') {
        return true;
      }
      if (normalized == 'false' || normalized == '0') {
        return false;
      }
    }

    return null;
  }

  static T enumByName<T extends Enum>(
    Iterable<T> values,
    dynamic raw, {
    required T fallback,
  }) {
    final String target = asString(raw)?.toLowerCase() ?? '';
    if (target.isEmpty) {
      return fallback;
    }

    for (final T value in values) {
      if (value.name.toLowerCase() == target) {
        return value;
      }
    }

    return fallback;
  }

  static String dateLabelFrom(DateTime dateTime) {
    final String month = switch (dateTime.month) {
      1 => 'Jan',
      2 => 'Feb',
      3 => 'Mar',
      4 => 'Apr',
      5 => 'May',
      6 => 'Jun',
      7 => 'Jul',
      8 => 'Aug',
      9 => 'Sep',
      10 => 'Oct',
      11 => 'Nov',
      _ => 'Dec',
    };

    return '$month ${dateTime.day}, ${dateTime.year}';
  }
}
