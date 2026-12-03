import 'package:flutter/services.dart';

/// Text other apps «share» into Kifino (Android share sheet → «ثبت در
/// کیفینو»), typically a bank SMS. The Android side holds the text until
/// [takePending] asks for it on cold start and pushes later shares through
/// [listen].
class SharedTextReceiver {
  static const _channel = MethodChannel('ir.kifino.app/share');

  const SharedTextReceiver();

  /// Text the app was launched with, once; `null` if none (or no Android).
  Future<String?> takePending() async {
    try {
      final text = await _channel.invokeMethod<String>('takeSharedText');
      return (text == null || text.trim().isEmpty) ? null : text.trim();
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// Calls [onText] for every share that arrives while the app is running.
  /// One listener at a time; a new call replaces the old one.
  void listen(void Function(String text) onText) {
    _channel.setMethodCallHandler((call) async {
      if (call.method != 'onSharedText') return;
      final text = (call.arguments as String?)?.trim();
      if (text != null && text.isNotEmpty) onText(text);
    });
  }

  void stop() => _channel.setMethodCallHandler(null);
}
