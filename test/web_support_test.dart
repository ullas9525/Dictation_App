import 'package:flutter_test/flutter_test.dart';
import 'package:record/record.dart';
import 'package:voice_notes_app/web_support.dart';

void main() {
  group('GitHub Pages base href', () {
    test('project sites keep a trailing slash', () {
      expect(githubPagesBaseHref('/Dictation_App'), '/Dictation_App/');
      expect(githubPagesBaseHref('Dictation_App'), '/Dictation_App/');
      expect(githubPagesBaseHref('/Dictation_App/'), '/Dictation_App/');
    });

    test('user sites and an empty path stay at the root', () {
      expect(githubPagesBaseHref(null), '/');
      expect(githubPagesBaseHref(''), '/');
      expect(githubPagesBaseHref('/'), '/');
      expect(githubPagesBaseHref('   '), '/');
    });
  });

  group('browser recording format', () {
    test('mobile stays on AAC', () {
      expect(
        chooseRecordingEncoder(
          web: false,
          opusSupported: true,
          aacSupported: true,
        ),
        AudioEncoder.aacLc,
      );
      expect(
        recordingFileExtension(AudioEncoder.aacLc, web: false),
        'm4a',
      );
    });

    test('web prefers opus in a webm container, then aac, then wav', () {
      expect(
        chooseRecordingEncoder(
          web: true,
          opusSupported: true,
          aacSupported: true,
        ),
        AudioEncoder.opus,
      );
      expect(
        recordingFileExtension(AudioEncoder.opus, web: true),
        'webm',
      );
      expect(
        chooseRecordingEncoder(
          web: true,
          opusSupported: false,
          aacSupported: true,
        ),
        AudioEncoder.aacLc,
      );
      expect(
        chooseRecordingEncoder(
          web: true,
          opusSupported: false,
          aacSupported: false,
        ),
        AudioEncoder.wav,
      );
    });

    test('the blob content type wins over the encoder guess', () {
      expect(
        audioExtensionForContentType(
          'audio/webm; codecs=opus',
          AudioEncoder.opus,
          web: true,
        ),
        'webm',
      );
      expect(
        audioExtensionForContentType(
          'audio/mp4;codecs=mp4a',
          AudioEncoder.aacLc,
          web: true,
        ),
        'm4a',
      );
      expect(
        audioExtensionForContentType(
          'audio/opus',
          AudioEncoder.opus,
          web: true,
        ),
        'ogg',
      );
      expect(
        audioExtensionForContentType(null, AudioEncoder.wav, web: true),
        'wav',
      );
      expect(replaceFileExtension('voice_note_1.webm', 'm4a'), 'voice_note_1.m4a');
    });
  });

  group('browser errors', () {
    test('microphone denials, missing devices, and insecure pages are named', () {
      expect(
        describeMicrophoneFailure(Exception('DOMException: NotAllowedError')),
        contains('denied'),
      );
      expect(
        describeMicrophoneFailure('NotFoundError: Requested device not found'),
        contains('No microphone'),
      );
      expect(
        describeMicrophoneFailure('SecurityError'),
        insecureMicrophoneMessage,
      );
    });

    test('a fetch failure is explained without hiding an API error', () {
      expect(
        describeBrowserRequestFailure(Exception('ClientException: Failed to fetch')),
        contains('browser blocked'),
      );
      expect(
        describeBrowserRequestFailure(Exception('Invalid Groq API Key. Please check Settings.')),
        'Invalid Groq API Key. Please check Settings.',
      );
    });
  });

  test('the web settings copy tells the user where keys live', () {
    expect(webApiKeyNotice, contains('local storage'));
    expect(webApiKeyNotice, contains('shared or public computer'));
    expect(webOverlayNote, contains('Android'));
  });
}
