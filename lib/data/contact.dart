import 'package:flutter/services.dart';

import '../pro/pro.dart';

/// Writing to the author from Profilo: opens the phone's mail app with a
/// message to finish. The app itself sends nothing.
abstract final class Contact {
  /// Set by the official builds. Without it, as in a build from this
  /// repository alone, Profilo has no "Scrivimi" row.
  static const officialAddress = String.fromEnvironment('STILLSET_CONTACT');

  static const _channel = MethodChannel('app.stillset/contact');

  /// "Android 16, asus AI2302"; empty when the phone doesn't say.
  static Future<String> device() async {
    try {
      return await _channel.invokeMethod<String>('device') ?? '';
    } on PlatformException {
      return '';
    } on MissingPluginException {
      return '';
    }
  }

  /// Whether a mail app opened.
  static Future<bool> compose({required String to, required String subject, required String body}) async {
    try {
      return await _channel.invokeMethod<bool>('compose', {'to': to, 'subject': subject, 'body': body}) ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  /// The order number instead of a plain yes: a yes can be typed by anyone,
  /// an order number can be looked up in Play Console. Null in a build without
  /// Pro, whose messages don't mention it.
  static String? proLine(Pro pro, {required String yes, required String no, required String Function(String) order}) {
    if (!pro.unlocked) return pro.available ? no : null;
    final id = pro.orderId;
    return id == null ? yes : order(id);
  }
}
