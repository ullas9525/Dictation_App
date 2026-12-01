import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter_markdown/flutter_markdown.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'download_text.dart';
import 'main.dart';
import 'web_support.dart';

const Color _accent = Color(0xFF6D5EF5);

ThemeData webDesktopTheme(Brightness brightness) {
  final bool dark = brightness == Brightness.dark;
  final Color canvas = dark ? const Color(0xFF0F1117) : const Color(0xFFF8FAFC);
  final Color panel = dark ? const Color(0xFF161922) : Colors.white;
  final Color border = dark ? const Color(0xFF262A36) : const Color(0xFFE2E8F0);
  final Color ink = dark ? const Color(0xFFE7E9EE) : const Color(0xFF0F172A);
  final Color muted = dark ? const Color(0xFF9AA3B5) : const Color(0xFF64748B);
  final ColorScheme scheme = ColorScheme.fromSeed(
    seedColor: _accent,
    brightness: brightness,
  ).copyWith(
    primary: _accent,
    surface: panel,
    onSurface: ink,
  );
  final OutlineInputBorder outline = OutlineInputBorder(
    borderRadius: BorderRadius.circular(10),
    borderSide: BorderSide(color: border),
  );
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: canvas,
    dividerColor: border,
    hintColor: muted,
    splashFactory: InkRipple.splashFactory,
    visualDensity: VisualDensity.standard,
    appBarTheme: AppBarTheme(
      backgroundColor: canvas,
      foregroundColor: ink,
      elevation: 0,
      scrolledUnderElevation: 0,
    ),
    cardTheme: CardThemeData(
      color: panel,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: border),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: dark ? const Color(0xFF0F1117) : const Color(0xFFF8FAFC),
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
      border: outline,
      enabledBorder: outline,
      focusedBorder: outline.copyWith(
        borderSide: const BorderSide(color: _accent, width: 1.4),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        elevation: 0,
        backgroundColor: _accent,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: ink,
        side: BorderSide(color: border),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: ink,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    ),
    listTileTheme: ListTileThemeData(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
    ),
    dividerTheme: DividerThemeData(color: border, space: 1, thickness: 1),
    textTheme: (dark ? Typography.material2021().white : Typography.material2021().black)
        .apply(bodyColor: ink, displayColor: ink),
  );
}

Widget desktopSnackBarBuilder(BuildContext context, Widget? child) {
  final double width = MediaQuery.sizeOf(context).width;
  final ThemeData theme = Theme.of(context);
  return Theme(
    data: theme.copyWith(
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        elevation: 0,
        width: null,
        backgroundColor: theme.colorScheme.surface,
        contentTextStyle: TextStyle(color: theme.colorScheme.onSurface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(10),
          side: BorderSide(color: theme.dividerColor),
        ),
        insetPadding: EdgeInsets.only(
          left: width > 460 ? width - 420 : 16,
          right: 16,
          bottom: 16,
          top: 16,
        ),
      ),
    ),
    child: child ?? const SizedBox.shrink(),
  );
}

class WebDesktopShell extends StatefulWidget {
  const WebDesktopShell({super.key});

  @override
  State<WebDesktopShell> createState() => _WebDesktopShellState();
}

class _WebDesktopShellState extends State<WebDesktopShell> {
  int _section = 0;
  bool _groqReady = false;
  bool _primaryReady = false;
  String _sttModel = 'whisper-large-v3';
  String _primaryName = 'No LLM';
  String _primaryModel = '';

  @override
  void initState() {
    super.initState();
    settingsRevision.addListener(_loadStatus);
    _loadStatus();
  }

  @override
  void dispose() {
    settingsRevision.removeListener(_loadStatus);
    super.dispose();
  }

  Future<void> _loadStatus() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<LlmProvider> providers = await ProviderRegistry.load(prefs);
    final String primaryId = ProviderRegistry.resolvePrimaryId(
      providers,
      prefs.getString('primary_provider_id') ?? '',
    );
    LlmProvider? primary;
    for (final LlmProvider provider in providers) {
      if (provider.id == primaryId) primary = provider;
    }
    if (!mounted) return;
    setState(() {
      _groqReady = (prefs.getString('groq_api_key') ?? '').trim().isNotEmpty;
      _sttModel = prefs.getString('groq_stt_model') ?? 'whisper-large-v3';
      _primaryName = primary?.name ?? 'No LLM';
      _primaryModel = primary?.model ?? '';
      _primaryReady = primary?.isConfigured ?? false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        final bool wide = constraints.maxWidth >= 900;
        final Widget page = _section == 1
            ? const SettingsPage()
            : WebStudio(onOpenSettings: () => setState(() => _section = 1));
        if (!wide) {
          return Scaffold(
            body: Column(
              children: [
                _TopBar(
                  section: _section,
                  groqReady: _groqReady,
                  primaryReady: _primaryReady,
                  sttModel: _sttModel,
                  primaryName: _primaryName,
                  onSelect: (int index) => setState(() => _section = index),
                ),
                Expanded(child: page),
              ],
            ),
          );
        }
        return Scaffold(
          body: Row(
            children: [
              _Sidebar(
                section: _section,
                groqReady: _groqReady,
                primaryReady: _primaryReady,
                sttModel: _sttModel,
                primaryName: _primaryName,
                primaryModel: _primaryModel,
                onSelect: (int index) => setState(() => _section = index),
              ),
              Expanded(child: page),
            ],
          ),
        );
      },
    );
  }
}

class _Sidebar extends StatelessWidget {
  const _Sidebar({
    required this.section,
    required this.groqReady,
    required this.primaryReady,
    required this.sttModel,
    required this.primaryName,
    required this.primaryModel,
    required this.onSelect,
  });

  final int section;
  final bool groqReady;
  final bool primaryReady;
  final String sttModel;
  final String primaryName;
  final String primaryModel;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      width: 260,
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(right: BorderSide(color: theme.dividerColor)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 22, 18, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Voice Notes', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700)),
                const SizedBox(height: 2),
                Text('Dictation studio', style: TextStyle(color: theme.hintColor, fontSize: 12)),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: _StatusPill(
              groqReady: groqReady,
              primaryReady: primaryReady,
              sttModel: sttModel,
              primaryName: primaryName,
              primaryModel: primaryModel,
            ),
          ),
          const SizedBox(height: 16),
          _NavItem(
            icon: Icons.mic_none,
            label: 'Dictation studio',
            selected: section == 0,
            onTap: () => onSelect(0),
          ),
          _NavItem(
            icon: Icons.settings_outlined,
            label: 'Settings',
            selected: section == 1,
            onTap: () => onSelect(1),
          ),
          const Spacer(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 18),
            child: Text(
              'Space  record / stop\n⌘/Ctrl Enter  record / stop\nEsc  cancel\n⌘/Ctrl Shift C  copy',
              style: TextStyle(color: theme.hintColor, fontSize: 11.5, height: 1.55),
            ),
          ),
        ],
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const _TopBar({
    required this.section,
    required this.groqReady,
    required this.primaryReady,
    required this.sttModel,
    required this.primaryName,
    required this.onSelect,
  });

  final int section;
  final bool groqReady;
  final bool primaryReady;
  final String sttModel;
  final String primaryName;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        border: Border(bottom: BorderSide(color: theme.dividerColor)),
      ),
      child: Row(
        children: [
          const Text('Voice Notes', style: TextStyle(fontWeight: FontWeight.w700)),
          const SizedBox(width: 12),
          _NavItem(icon: Icons.mic_none, label: 'Studio', selected: section == 0, onTap: () => onSelect(0), compact: true),
          _NavItem(icon: Icons.settings_outlined, label: 'Settings', selected: section == 1, onTap: () => onSelect(1), compact: true),
          const Spacer(),
          if (!groqReady || !primaryReady)
            const Icon(Icons.error_outline, color: Color(0xFFE11D48), size: 18)
          else
            Text(primaryName, style: TextStyle(color: theme.hintColor, fontSize: 12)),
        ],
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.icon,
    required this.label,
    required this.selected,
    required this.onTap,
    this.compact = false,
  });

  final IconData icon;
  final String label;
  final bool selected;
  final VoidCallback onTap;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: compact ? 4 : 10, vertical: 2),
      child: Material(
        color: selected ? _accent.withValues(alpha: 0.12) : Colors.transparent,
        borderRadius: BorderRadius.circular(10),
        child: InkWell(
          borderRadius: BorderRadius.circular(10),
          onTap: onTap,
          hoverColor: _accent.withValues(alpha: 0.08),
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: compact ? 10 : 12, vertical: compact ? 8 : 10),
            child: Row(
              mainAxisSize: compact ? MainAxisSize.min : MainAxisSize.max,
              children: [
                Icon(icon, size: 18, color: selected ? _accent : theme.colorScheme.onSurface),
                const SizedBox(width: 10),
                Text(
                  label,
                  style: TextStyle(
                    fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
                    color: selected ? _accent : theme.colorScheme.onSurface,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.groqReady,
    required this.primaryReady,
    required this.sttModel,
    required this.primaryName,
    required this.primaryModel,
  });

  final bool groqReady;
  final bool primaryReady;
  final String sttModel;
  final String primaryName;
  final String primaryModel;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          _StatusLine(label: 'STT', value: 'Groq · $sttModel', ready: groqReady),
          const SizedBox(height: 8),
          _StatusLine(
            label: 'Brain',
            value: primaryModel.isEmpty ? primaryName : '$primaryName · $primaryModel',
            ready: primaryReady,
          ),
        ],
      ),
    );
  }
}

class _StatusLine extends StatelessWidget {
  const _StatusLine({required this.label, required this.value, required this.ready});

  final String label;
  final String value;
  final bool ready;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(ready ? Icons.check_circle : Icons.error_outline, size: 14, color: ready ? const Color(0xFF16A34A) : const Color(0xFFE11D48)),
        const SizedBox(width: 6),
        Expanded(
          child: Text(
            '$label  $value',
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: const TextStyle(fontSize: 12, height: 1.3),
          ),
        ),
      ],
    );
  }
}

class WebStudio extends StatefulWidget {
  const WebStudio({super.key, required this.onOpenSettings});

  final VoidCallback onOpenSettings;

  @override
  State<WebStudio> createState() => _WebStudioState();
}

class _WebStudioState extends State<WebStudio> {
  final TranscriptionService _service = TranscriptionService();
  final TextEditingController _editor = TextEditingController();
  int _tab = 2;
  bool _editing = false;
  bool _showTranslated = false;
  bool _processing = false;
  ProcessingStep _step = ProcessingStep.uploading;
  String _stageLabel = 'Ready';
  String _error = '';
  List<String> _retryOptions = <String>[];
  String _selectedRetry = '';
  ProviderResult? _sttResult;
  ProviderResult? _cleanedResult;
  final Set<String> _failedProviderIds = <String>{};
  String? _audioPath;
  Uint8List? _audioBytes;
  String? _audioFilename;
  String _lastEditorSource = '';

  @override
  void dispose() {
    _editor.dispose();
    super.dispose();
  }

  bool _typing() {
    final BuildContext? focusContext = FocusManager.instance.primaryFocus?.context;
    if (focusContext == null) return false;
    return focusContext.findAncestorWidgetOfExactType<EditableText>() != null;
  }

  void _toggleRecord(RecordingProvider recorder) {
    if (_typing() || _processing) return;
    if (recorder.isSessionActive) {
      _stopAndProcess(recorder);
    } else {
      _start(recorder);
    }
  }

  Future<void> _start(RecordingProvider recorder) async {
    await recorder.startRecording();
    if (!mounted) return;
    if (!recorder.isSessionActive) {
      _toast(recorder.lastMicError ?? 'The microphone could not start.');
    } else {
      setState(() => _stageLabel = 'Recording');
    }
  }

  Future<void> _stopAndProcess(RecordingProvider recorder) async {
    if (!recorder.isSessionActive) return;
    final Duration duration = recorder.duration;
    await recorder.stopRecording();
    if (!mounted) return;
    if (duration.inMilliseconds < 1000) {
      _toast('Recording too short. Please record for at least 1 second.');
      setState(() => _stageLabel = 'Ready');
      return;
    }
    if (recorder.audioBytes == null || recorder.audioBytes!.isEmpty) {
      _toast(recorder.lastMicError ?? 'The recording could not be read.');
      return;
    }
    _audioPath = recorder.audioPath;
    _audioBytes = recorder.audioBytes;
    _audioFilename = recorder.audioFilename;
    _sttResult = null;
    _cleanedResult = null;
    await _runPipeline();
  }

  Future<void> _pickAudio() async {
    final result = await FilePicker.platform.pickFiles(
      type: FileType.custom,
      allowedExtensions: const <String>['wav', 'mp3', 'm4a', 'aac', 'ogg', 'webm', 'mp4', 'flac'],
      withData: true,
    );
    if (result == null || !mounted) return;
    final file = result.files.single;
    if (file.bytes == null || file.bytes!.isEmpty) {
      _toast('The browser did not provide that audio file.');
      return;
    }
    _audioPath = file.path ?? file.name;
    _audioBytes = file.bytes;
    _audioFilename = file.name;
    _sttResult = null;
    _cleanedResult = null;
    await _runPipeline();
  }

  Future<void> _runPipeline() async {
    final String? path = _audioPath;
    final Uint8List? bytes = _audioBytes;
    if ((path == null || path.isEmpty) && (bytes == null || bytes.isEmpty)) return;
    setState(() {
      _processing = true;
      _error = '';
      _failedProviderIds.clear();
      _step = _sttResult == null ? ProcessingStep.uploading : ProcessingStep.processing;
      _stageLabel = _sttResult == null ? 'Transcribing via Groq' : 'Polishing';
    });
    try {
      final ProviderResult stt = _sttResult ??
          await _service.transcribe(
            path ?? _audioFilename ?? 'voice_note.webm',
            audioBytes: bytes,
            filename: _audioFilename,
          );
      _sttResult = stt;
      if (!mounted) return;
      setState(() {
        _step = ProcessingStep.processing;
        _stageLabel = 'Cleaning, then polishing';
      });
      final ProviderResult cleaned = _cleanedResult ??
          await _service.clean(
            stt.content,
            onProviderFailed: _failedProviderIds.add,
          );
      _cleanedResult = cleaned;
      final ProviderResult polished = await _service.polish(
        stt.content,
        preferredProviderId: cleaned.providerId,
        skipProviderIds: _failedProviderIds,
      );
      String rawTranslated = '';
      String cleanedTranslated = '';
      String polishedTranslated = '';
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      if (prefs.getBool('enable_translation') ?? false) {
        final String language = prefs.getString('target_language') ?? 'English';
        if (mounted) setState(() => _stageLabel = 'Translating into $language');
        rawTranslated = (await _service.translate(stt.content, language)).content;
        cleanedTranslated = (await _service.translate(cleaned.content, language)).content;
        polishedTranslated = (await _service.translate(polished.content, language)).content;
      }
      if (!mounted) return;
      context.read<NoteProvider>().updateTranscripts(<String, String>{
        'rawTranscript': stt.content,
        'rawProvider': stt.providerName,
        'rawModel': stt.model,
        'raw_translated': rawTranslated,
        'cleanedTranscript': cleaned.content,
        'cleanedProvider': cleaned.providerName,
        'cleanedModel': cleaned.model,
        'cleaned_translated': cleanedTranslated,
        'polishedNote': polished.content,
        'polishedProvider': polished.providerName,
        'polishedModel': polished.model,
        'polished_translated': polishedTranslated,
      });
      setState(() {
        _processing = false;
        _step = ProcessingStep.completed;
        _stageLabel = 'Polished via ${polished.providerName}';
        _tab = 2;
        _editing = false;
      });
      await _autoCopy();
    } catch (error) {
      final List<String> options = await _loadRetryOptions();
      if (!mounted) return;
      setState(() {
        _processing = false;
        _error = describeBrowserRequestFailure(error);
        _retryOptions = options;
        if (!options.contains(_selectedRetry)) {
          _selectedRetry = options.isEmpty ? '' : options.first;
        }
        _stageLabel = 'Needs attention';
      });
    }
  }

  Future<List<String>> _loadRetryOptions() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<LlmProvider> providers = await ProviderRegistry.load(prefs);
    final String primaryId = prefs.getString('primary_provider_id') ?? '';
    final List<String> options = <String>[];
    for (final LlmProvider provider in ProviderRegistry.orderedForFallback(providers, primaryId)) {
      if (!provider.isConfigured) continue;
      final List<String> models = provider.models.isEmpty ? <String>[provider.model] : provider.models;
      for (final String model in models) {
        if (model.trim().isEmpty) continue;
        options.add('${provider.id}|$model');
      }
    }
    return options;
  }

  Future<void> _retry() async {
    final List<String> parts = _selectedRetry.split('|');
    if (parts.length == 2) {
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final List<LlmProvider> providers = await ProviderRegistry.load(prefs);
      final int index = providers.indexWhere((LlmProvider provider) => provider.id == parts[0]);
      if (index >= 0) {
        providers[index].model = parts[1];
        await ProviderRegistry.save(prefs, providers, providers[index].id);
        settingsRevision.value++;
      }
    }
    await _runPipeline();
  }

  Future<void> _autoCopy() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    if (!mounted || !(prefs.getBool('auto_copy_enabled') ?? false)) return;
    final String target = prefs.getString('auto_copy_target') ?? 'polished';
    final NoteProvider note = context.read<NoteProvider>();
    final String text = target == 'clean' ? note.cleanedTranscript : note.polishedTranscript;
    final bool copied = await copyPlainText(
      () => Clipboard.setData(ClipboardData(text: stripMarkdown(text))),
    );
    if (mounted) _toast(copied ? 'Copied to the clipboard' : 'The browser blocked clipboard access.');
  }

  Future<void> _copyActive(NoteProvider note) async {
    final bool copied = await copyPlainText(
      () => Clipboard.setData(ClipboardData(text: stripMarkdown(_textFor(note)))),
    );
    if (mounted) {
      _toast(copied ? 'Copied' : 'The browser blocked clipboard access. Select the text and copy it manually.');
    }
  }

  Future<void> _repolish(String providerId, String model) async {
    final NoteProvider note = context.read<NoteProvider>();
    final String source = note.rawTranscript.trim();
    if (source.length < 3 || _isPlaceholder(source)) {
      _toast('Record a note before re-polishing.');
      return;
    }
    note.setPolishing(true);
    try {
      final ProviderResult result = await _service.rePolishWithFallback(
        note.rawTranscript,
        providerId: providerId,
        model: model,
      );
      note.updatePolishedNote(
        result.content,
        providerName: result.providerName,
        model: result.model,
      );
      if (mounted) {
        setState(() {
          _tab = 2;
          _editing = false;
          _stageLabel = 'Polished via ${result.providerName}';
        });
        _toast('Re-polished');
      }
    } catch (error) {
      if (mounted) _toast(describeBrowserRequestFailure(error));
    } finally {
      note.setPolishing(false);
    }
  }

  void _clear() {
    context.read<RecordingProvider>().cancelRecording();
    context.read<NoteProvider>().clearNote();
    setState(() {
      _processing = false;
      _error = '';
      _stageLabel = 'Ready';
      _editing = false;
      _tab = 2;
      _sttResult = null;
      _cleanedResult = null;
      _audioBytes = null;
      _audioPath = null;
    });
  }

  void _toast(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  bool _isPlaceholder(String text) {
    return text == 'Record a new note from the Home screen.' ||
        text == 'Your cleaned note will appear here.' ||
        text == 'Your polished note will appear here.';
  }

  String _textFor(NoteProvider note) {
    if (_showTranslated) {
      return switch (_tab) {
        0 => note.rawTranscriptTranslated,
        1 => note.cleanedTranscriptTranslated,
        _ => note.polishedTranscriptTranslated,
      };
    }
    return switch (_tab) {
      0 => note.rawTranscript,
      1 => note.cleanedTranscript,
      _ => note.polishedTranscript,
    };
  }

  void _writeTab(NoteProvider note, String value) {
    if (_showTranslated) {
      switch (_tab) {
        case 0:
          note.updateRawTranscriptTranslated(value);
        case 1:
          note.updateCleanedTranscriptTranslated(value);
        default:
          note.updatePolishedNoteTranslated(value);
      }
      return;
    }
    switch (_tab) {
      case 0:
        note.updateRawTranscript(value);
      case 1:
        note.updateCleanedTranscript(value);
      default:
        note.updatePolishedNote(value);
    }
  }

  (String, String) _brain(NoteProvider note) {
    return switch (_tab) {
      0 => (note.rawProviderName, note.rawModel),
      1 => (note.cleanedProviderName, note.cleanedModel),
      _ => (note.polishedProviderName, note.polishedModel),
    };
  }

  @override
  Widget build(BuildContext context) {
    final RecordingProvider recorder = context.watch<RecordingProvider>();
    final NoteProvider note = context.watch<NoteProvider>();
    final String shown = _textFor(note);
    if (!_editing && shown != _lastEditorSource) {
      _lastEditorSource = shown;
      _editor.text = _isPlaceholder(shown) ? '' : shown;
    }
    return CallbackShortcuts(
      bindings: <ShortcutActivator, VoidCallback>{
        const SingleActivator(LogicalKeyboardKey.space): () => _toggleRecord(recorder),
        const SingleActivator(LogicalKeyboardKey.enter, control: true): () => _toggleRecord(recorder),
        const SingleActivator(LogicalKeyboardKey.enter, meta: true): () => _toggleRecord(recorder),
        const SingleActivator(LogicalKeyboardKey.keyC, control: true, shift: true): () => _copyActive(note),
        const SingleActivator(LogicalKeyboardKey.keyC, meta: true, shift: true): () => _copyActive(note),
        const SingleActivator(LogicalKeyboardKey.escape): () {
          if (!_typing() && recorder.isSessionActive) recorder.cancelRecording();
        },
      },
      child: Focus(
        autofocus: true,
        child: LayoutBuilder(
          builder: (BuildContext context, BoxConstraints constraints) {
            final bool wide = constraints.maxWidth >= 900;
            final Widget capture = _CaptureDeck(
              recorder: recorder,
              processing: _processing,
              step: _step,
              stageLabel: _stageLabel,
              error: _error,
              retryOptions: _retryOptions,
              selectedRetry: _selectedRetry,
              onRetryChanged: (String value) => setState(() => _selectedRetry = value),
              onRetry: _retry,
              onToggle: () => _toggleRecord(recorder),
              onUpload: _pickAudio,
              onClear: _clear,
              onOpenSettings: widget.onOpenSettings,
              note: note,
              onRepolish: _repolish,
            );
            final Widget canvas = _DocumentCanvas(
              note: note,
              tab: _tab,
              editing: _editing,
              showTranslated: _showTranslated,
              editor: _editor,
              onTab: (int tab) => setState(() {
                _tab = tab;
                _editing = false;
              }),
              onEdit: () => setState(() => _editing = !_editing),
              onTranslated: (bool value) => setState(() => _showTranslated = value),
              onChanged: (String value) {
                _lastEditorSource = value;
                _writeTab(note, value);
              },
              onCopy: () => _copyActive(note),
              text: shown,
              placeholder: _isPlaceholder(shown),
              brain: _brain(note),
            );
            if (!wide) {
              return ListView(
                padding: const EdgeInsets.all(16),
                children: [
                  SizedBox(height: 640, child: capture),
                  const SizedBox(height: 16),
                  SizedBox(height: 720, child: canvas),
                ],
              );
            }
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(flex: 2, child: capture),
                  const SizedBox(width: 16),
                  Expanded(flex: 3, child: canvas),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

class _CaptureDeck extends StatelessWidget {
  const _CaptureDeck({
    required this.recorder,
    required this.processing,
    required this.step,
    required this.stageLabel,
    required this.error,
    required this.retryOptions,
    required this.selectedRetry,
    required this.onRetryChanged,
    required this.onRetry,
    required this.onToggle,
    required this.onUpload,
    required this.onClear,
    required this.onOpenSettings,
    required this.note,
    required this.onRepolish,
  });

  final RecordingProvider recorder;
  final bool processing;
  final ProcessingStep step;
  final String stageLabel;
  final String error;
  final List<String> retryOptions;
  final String selectedRetry;
  final ValueChanged<String> onRetryChanged;
  final VoidCallback onRetry;
  final VoidCallback onToggle;
  final VoidCallback onUpload;
  final VoidCallback onClear;
  final VoidCallback onOpenSettings;
  final NoteProvider note;
  final Future<void> Function(String providerId, String model) onRepolish;

  String _clock(Duration duration) {
    final String minutes = duration.inMinutes.remainder(60).toString().padLeft(2, '0');
    final String seconds = duration.inSeconds.remainder(60).toString().padLeft(2, '0');
    return '$minutes:$seconds';
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool live = recorder.isSessionActive;
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Text('Voice capture', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
              const Spacer(),
              Text(stageLabel, style: TextStyle(color: theme.hintColor, fontSize: 12)),
            ],
          ),
          const SizedBox(height: 18),
          Text(
            _clock(recorder.duration),
            textAlign: TextAlign.center,
            style: theme.textTheme.displaySmall?.copyWith(fontWeight: FontWeight.w500, letterSpacing: -1),
          ),
          const SizedBox(height: 8),
          Text(
            live ? (recorder.isPaused ? 'Paused' : 'Listening') : 'Ready to record',
            textAlign: TextAlign.center,
            style: TextStyle(color: theme.hintColor),
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 84,
            child: live
                ? AudioWaveformVisualizer(decibelLevel: recorder.decibelLevel, isPaused: recorder.isPaused)
                : DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: theme.dividerColor),
                    ),
                    child: Center(child: Text('Waveform appears while you speak', style: TextStyle(color: theme.hintColor, fontSize: 12))),
                  ),
          ),
          const SizedBox(height: 18),
          Center(
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _RecordButton(recording: live, busy: processing, onPressed: processing ? null : onToggle),
                const SizedBox(width: 8),
                if (live)
                  IconButton(
                    tooltip: recorder.isPaused ? 'Resume' : 'Pause',
                    onPressed: recorder.isPaused ? recorder.resumeRecording : recorder.pauseRecording,
                    icon: Icon(recorder.isPaused ? Icons.play_arrow : Icons.pause),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          if (processing) ...[
            const SizedBox(height: 72, child: AiBrainAnimation()),
            const SizedBox(height: 8),
            ProcessingStepper(currentStep: step, transcriptionLabel: stageLabel),
          ],
          if (error.isNotEmpty) ...[
            const SizedBox(height: 12),
            Text(error, style: const TextStyle(color: Color(0xFFE11D48), height: 1.4)),
            if (retryOptions.isNotEmpty) ...[
              const SizedBox(height: 8),
              DropdownButtonFormField<String>(
                value: retryOptions.contains(selectedRetry) ? selectedRetry : retryOptions.first,
                decoration: const InputDecoration(labelText: 'Retry with'),
                isExpanded: true,
                items: retryOptions
                    .map((String option) {
                      final List<String> parts = option.split('|');
                      final String label = parts.length == 2 ? parts[1] : option;
                      return DropdownMenuItem<String>(value: option, child: Text(label, overflow: TextOverflow.ellipsis));
                    })
                    .toList(),
                onChanged: (String? value) {
                  if (value != null) onRetryChanged(value);
                },
              ),
              const SizedBox(height: 8),
              OutlinedButton(onPressed: onRetry, child: const Text('Retry')),
            ],
          ],
          const Spacer(),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              OutlinedButton.icon(onPressed: processing ? null : onUpload, icon: const Icon(Icons.upload_file, size: 18), label: const Text('Upload audio')),
              OutlinedButton.icon(onPressed: onClear, icon: const Icon(Icons.refresh, size: 18), label: const Text('New recording')),
              _RepolishButton(note: note, busy: processing, onRepolish: onRepolish, onOpenSettings: onOpenSettings),
            ],
          ),
        ],
      ),
    );
  }
}

class _RecordButton extends StatelessWidget {
  const _RecordButton({required this.recording, required this.busy, required this.onPressed});

  final bool recording;
  final bool busy;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final Color color = recording ? const Color(0xFFE11D48) : _accent;
    return Material(
      color: color,
      shape: const CircleBorder(),
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onPressed,
        child: SizedBox(
          width: 72,
          height: 72,
          child: Icon(busy ? Icons.hourglass_top : (recording ? Icons.stop : Icons.mic), color: Colors.white, size: 30),
        ),
      ),
    );
  }
}

class _RepolishButton extends StatefulWidget {
  const _RepolishButton({
    required this.note,
    required this.busy,
    required this.onRepolish,
    required this.onOpenSettings,
  });

  final NoteProvider note;
  final bool busy;
  final Future<void> Function(String providerId, String model) onRepolish;
  final VoidCallback onOpenSettings;

  @override
  State<_RepolishButton> createState() => _RepolishButtonState();
}

class _RepolishButtonState extends State<_RepolishButton> {
  List<LlmProvider> _providers = <LlmProvider>[];
  String _choice = '';

  @override
  void initState() {
    super.initState();
    settingsRevision.addListener(_load);
    _load();
  }

  @override
  void dispose() {
    settingsRevision.removeListener(_load);
    super.dispose();
  }

  Future<void> _load() async {
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final List<LlmProvider> all = await ProviderRegistry.load(prefs);
    final String primaryId = prefs.getString('primary_provider_id') ?? '';
    final List<LlmProvider> ready =
        ProviderRegistry.orderedForFallback(all, primaryId).where((LlmProvider provider) => provider.isConfigured).toList();
    if (!mounted) return;
    setState(() {
      _providers = ready;
      if (_choice.isEmpty && ready.isNotEmpty) {
        _choice = '${ready.first.id}|${ready.first.model}';
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_providers.isEmpty) {
      return OutlinedButton.icon(
        onPressed: widget.onOpenSettings,
        icon: const Icon(Icons.auto_awesome, size: 18),
        label: const Text('Connect a model'),
      );
    }
    final List<String> options = <String>[
      for (final LlmProvider provider in _providers)
        for (final String model in (provider.models.isEmpty ? <String>[provider.model] : provider.models))
          if (model.trim().isNotEmpty) '${provider.id}|$model',
    ];
    if (options.isEmpty) {
      return OutlinedButton.icon(
        onPressed: widget.onOpenSettings,
        icon: const Icon(Icons.auto_awesome, size: 18),
        label: const Text('Connect a model'),
      );
    }
    final String selected = options.contains(_choice) ? _choice : options.first;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: 220,
          child: DropdownButtonFormField<String>(
            value: selected,
            isExpanded: true,
            decoration: const InputDecoration(labelText: 'Re-polish model'),
            items: options.map((String option) {
              final List<String> parts = option.split('|');
              return DropdownMenuItem<String>(
                value: option,
                child: Text(parts.length == 2 ? parts[1] : option, overflow: TextOverflow.ellipsis),
              );
            }).toList(),
            onChanged: widget.busy
                ? null
                : (String? value) {
                    if (value == null) return;
                    setState(() => _choice = value);
                  },
          ),
        ),
        const SizedBox(width: 8),
        FilledButton.icon(
          onPressed: widget.busy || widget.note.isPolishing
              ? null
              : () {
                  final List<String> parts = selected.split('|');
                  if (parts.length == 2) widget.onRepolish(parts[0], parts[1]);
                },
          icon: widget.note.isPolishing
              ? const SizedBox(width: 16, height: 16, child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
              : const Icon(Icons.auto_awesome, size: 18),
          label: const Text('Re-polish'),
        ),
      ],
    );
  }
}

class _DocumentCanvas extends StatelessWidget {
  const _DocumentCanvas({
    required this.note,
    required this.tab,
    required this.editing,
    required this.showTranslated,
    required this.editor,
    required this.onTab,
    required this.onEdit,
    required this.onTranslated,
    required this.onChanged,
    required this.onCopy,
    required this.text,
    required this.placeholder,
    required this.brain,
  });

  final NoteProvider note;
  final int tab;
  final bool editing;
  final bool showTranslated;
  final TextEditingController editor;
  final ValueChanged<int> onTab;
  final VoidCallback onEdit;
  final ValueChanged<bool> onTranslated;
  final ValueChanged<String> onChanged;
  final VoidCallback onCopy;
  final String text;
  final bool placeholder;
  final (String, String) brain;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool hasTranslation = note.rawTranscriptTranslated.isNotEmpty ||
        note.cleanedTranscriptTranslated.isNotEmpty ||
        note.polishedTranscriptTranslated.isNotEmpty;
    final String filename = tab == 2 ? 'voice-note.md' : 'voice-note.txt';
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                SegmentedButton<int>(
                  segments: const <ButtonSegment<int>>[
                    ButtonSegment<int>(value: 0, label: Text('Raw')),
                    ButtonSegment<int>(value: 1, label: Text('Cleaned')),
                    ButtonSegment<int>(value: 2, label: Text('Polished')),
                  ],
                  selected: <int>{tab},
                  onSelectionChanged: (Set<int> value) => onTab(value.first),
                ),
                if (brain.$1.isNotEmpty)
                  Container(
                    padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(color: theme.dividerColor),
                    ),
                    child: Text(
                      'Provider: ${brain.$1}${brain.$2.isEmpty ? '' : '  ·  Model: ${brain.$2}'}',
                      style: const TextStyle(fontSize: 12),
                    ),
                  ),
                OutlinedButton.icon(onPressed: onCopy, icon: const Icon(Icons.copy, size: 16), label: const Text('Copy')),
                OutlinedButton.icon(
                  onPressed: onEdit,
                  icon: Icon(editing ? Icons.check : Icons.edit, size: 16),
                  label: Text(editing ? 'Done' : 'Edit'),
                ),
                OutlinedButton.icon(
                  onPressed: placeholder
                      ? null
                      : () => downloadTextFile(filename, tab == 2 ? text : stripMarkdown(text)),
                  icon: const Icon(Icons.download, size: 16),
                  label: Text(tab == 2 ? 'Download .md' : 'Download .txt'),
                ),
                if (hasTranslation)
                  Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(showTranslated ? 'Translated' : 'Original', style: const TextStyle(fontSize: 12)),
                      Switch(value: showTranslated, onChanged: onTranslated),
                    ],
                  ),
              ],
            ),
          ),
          Divider(color: theme.dividerColor, height: 1),
          Expanded(
            child: placeholder && !editing
                ? Center(
                    child: Text(
                      'Your note will appear here after you record.',
                      style: TextStyle(color: theme.hintColor, fontSize: 16),
                    ),
                  )
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 28),
                    child: Align(
                      alignment: Alignment.topCenter,
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 760),
                        child: editing
                            ? TextField(
                                controller: editor,
                                onChanged: onChanged,
                                maxLines: null,
                                style: const TextStyle(fontSize: 16.5, height: 1.65),
                                decoration: const InputDecoration(
                                  border: InputBorder.none,
                                  enabledBorder: InputBorder.none,
                                  focusedBorder: InputBorder.none,
                                  filled: false,
                                  hintText: 'Edit this version…',
                                ),
                              )
                            : tab == 2
                                ? MarkdownBody(data: text, styleSheet: _markdown(theme))
                                : SelectableText(text, style: const TextStyle(fontSize: 16.5, height: 1.65)),
                      ),
                    ),
                  ),
          ),
        ],
      ),
    );
  }

  MarkdownStyleSheet _markdown(ThemeData theme) {
    final TextStyle body = TextStyle(fontSize: 16.5, height: 1.7, color: theme.colorScheme.onSurface);
    return MarkdownStyleSheet.fromTheme(theme).copyWith(
      p: body,
      h1: theme.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
      h2: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w600, height: 1.3),
      listBullet: body,
      blockquote: body.copyWith(color: theme.hintColor),
      blockquoteDecoration: BoxDecoration(
        border: Border(left: BorderSide(color: theme.colorScheme.primary, width: 3)),
      ),
      blockquotePadding: const EdgeInsets.only(left: 14),
      code: TextStyle(
        fontFamily: 'monospace',
        fontSize: 13.5,
        backgroundColor: theme.scaffoldBackgroundColor,
        color: theme.colorScheme.onSurface,
      ),
    );
  }
}
