import 'package:record/record.dart';

/// Shown in Settings on the web. Keys live in the browser, not in a private store.
const String webApiKeyNotice =
    'On the web, API keys are stored in this browser\'s local storage and are '
    'sent directly from this page to Groq and the LLM providers you configure. '
    'Do not save keys on a shared or public computer.';

/// Replaces the Android bubble setup when the app is running in a browser.
const String webOverlayNote =
    'The floating dictation bubble is part of the Android app. Browsers cannot '
    'draw an overlay or use an accessibility service, so on the web you record '
    'from Home and copy the finished note.';

const String insecureMicrophoneMessage =
    'The microphone only works on a secure page (HTTPS or localhost). '
    'Open this app over HTTPS and try again.';

/// GitHub Pages project sites are served from `/<repo>/`. A user or
/// organisation site (`*.github.io`) is served from `/`. Flutter's
/// `--base-href` must start and end with `/`.
String githubPagesBaseHref(String? basePath) {
  final String raw = (basePath ?? '').trim();
  if (raw.isEmpty || raw == '/') return '/';
  final String withLeading = raw.startsWith('/') ? raw : '/$raw';
  return withLeading.endsWith('/') ? withLeading : '$withLeading/';
}

/// Opus (WebM) on Chrome and Firefox, AAC (MP4) on Safari, WAV if neither
/// MediaRecorder mime type exists. Mobile keeps the existing AAC recording.
AudioEncoder chooseRecordingEncoder({
  required bool web,
  required bool opusSupported,
  required bool aacSupported,
}) {
  if (!web) return AudioEncoder.aacLc;
  if (opusSupported) return AudioEncoder.opus;
  if (aacSupported) return AudioEncoder.aacLc;
  return AudioEncoder.wav;
}

/// Extension Groq Whisper accepts. On the web, Opus is stored in a WebM
/// container even though the encoder name is `opus`.
String recordingFileExtension(AudioEncoder encoder, {required bool web}) {
  switch (encoder) {
    case AudioEncoder.aacLc:
    case AudioEncoder.aacEld:
    case AudioEncoder.aacHe:
      return 'm4a';
    case AudioEncoder.wav:
      return 'wav';
    case AudioEncoder.flac:
      return 'flac';
    case AudioEncoder.opus:
      return web ? 'webm' : 'opus';
    case AudioEncoder.amrNb:
    case AudioEncoder.amrWb:
      return '3gp';
    case AudioEncoder.pcm16bits:
      return web ? 'wav' : 'pcm';
  }
}

/// Prefer the blob's real content type. Groq rejects a file whose extension
/// does not match the container.
String audioExtensionForContentType(
  String? contentType,
  AudioEncoder fallback, {
  required bool web,
}) {
  final String type = (contentType ?? '').toLowerCase();
  if (type.contains('webm')) return 'webm';
  if (type.contains('mp4') || type.contains('aac') || type.contains('m4a')) {
    return 'm4a';
  }
  if (type.contains('wav')) return 'wav';
  if (type.contains('ogg') || type.contains('opus')) return 'ogg';
  if (type.contains('flac')) return 'flac';
  if (type.contains('mpeg') || type.contains('mp3')) return 'mp3';
  return recordingFileExtension(fallback, web: web);
}

String replaceFileExtension(String filename, String extension) {
  final String trimmed = filename.trim();
  final int dot = trimmed.lastIndexOf('.');
  final String stem =
      (dot <= 0) ? (trimmed.isEmpty ? 'voice_note' : trimmed) : trimmed.substring(0, dot);
  return '$stem.$extension';
}

/// Maps browser microphone failures to a sentence a user can act on.
String describeMicrophoneFailure(Object error) {
  final String detail =
      error.toString().replaceFirst(RegExp(r'^Exception:\s*'), '').trim();
  final String lower = detail.toLowerCase();
  if (lower.contains('notallowed') ||
      lower.contains('permission dismissed') ||
      lower.contains('permission denied') ||
      lower.contains('not allowed')) {
    return 'Microphone access was denied. Allow the microphone for this site '
        'in the browser address bar, then try again.';
  }
  if (lower.contains('notfound') || lower.contains('device not found')) {
    return 'No microphone was found. Connect a microphone and try again.';
  }
  if (lower.contains('notreadable') || lower.contains('trackstart')) {
    return 'The microphone is busy or could not be opened. Close other apps '
        'using it, then try again.';
  }
  if (lower.contains('security') ||
      lower.contains('insecure') ||
      lower.contains('https')) {
    return insecureMicrophoneMessage;
  }
  if (lower.contains('encoder') && lower.contains('not supported')) {
    return 'This browser cannot record a format Groq accepts. Try the latest '
        'Chrome, Firefox, or Safari.';
  }
  if (detail.isEmpty) {
    return 'The microphone could not start. Check the browser permission and try again.';
  }
  return 'The microphone could not start. $detail';
}

/// Network failures in the browser often have no HTTP status. Those are the
/// ones a CORS block looks like. Ordinary API errors are left unchanged.
String describeBrowserRequestFailure(Object error) {
  final String detail =
      error.toString().replaceFirst(RegExp(r'^Exception:\s*'), '').trim();
  final String lower = detail.toLowerCase();
  final bool blocked = lower.contains('failed to fetch') ||
      lower.contains('xmlhttprequest') ||
      lower.contains('networkerror') ||
      lower.contains('clientexception') ||
      lower.contains('cors');
  if (!blocked) {
    return detail.isEmpty ? 'The request failed.' : detail;
  }
  return 'The browser blocked the request before a response arrived. '
      'Calls go directly from this page to the provider, so this site must be '
      'HTTPS and the provider must allow this origin. Check the API key and try again.';
}

/// Copies text and reports whether the platform clipboard accepted it.
/// Web can reject the call when the page is not the active tab.
Future<bool> copyPlainText(Future<void> Function() write) async {
  try {
    await write();
    return true;
  } catch (_) {
    return false;
  }
}
