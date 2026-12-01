import 'dart:js_interop';

@JS('window.isSecureContext')
external JSBoolean get _browserIsSecureContext;

/// True on HTTPS and on localhost. Browsers refuse the microphone otherwise.
bool get browserIsSecureContext => _browserIsSecureContext.toDart;
