import 'dart:io';

/// True only on an Android process. Widget tests run on the host VM, so this
/// stays false there even though Flutter's default target platform is Android.
bool get isAndroidDevice => Platform.isAndroid;
