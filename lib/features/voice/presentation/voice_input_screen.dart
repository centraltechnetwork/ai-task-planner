import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../../core/utils/task_parser.dart';
import '../../../services/speech_service.dart';
import '../../tasks/presentation/add_task_screen.dart';

final speechServiceProvider = Provider<SpeechService>((ref) => SpeechService());

class VoiceInputScreen extends ConsumerStatefulWidget {
  const VoiceInputScreen({super.key});

  @override
  ConsumerState<VoiceInputScreen> createState() => _VoiceInputScreenState();
}

class _VoiceInputScreenState extends ConsumerState<VoiceInputScreen>
    with SingleTickerProviderStateMixin {
  late AnimationController _animController;
  bool _isListening = false;
  String _spokenText = '';
  String _partialText = '';
  bool _hasResult = false;

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    );
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  Future<void> _startListening() async {
    final speechService = ref.read(speechServiceProvider);
    setState(() {
      _isListening = true;
      _spokenText = '';
      _partialText = '';
      _hasResult = false;
    });
    _animController.repeat(reverse: true);

    await speechService.startListening(
      onResult: (text) {
        setState(() {
          _spokenText = text;
          _isListening = false;
          _hasResult = true;
        });
        _animController.stop();
        _animController.reset();
      },
      onPartialResult: (text) {
        setState(() => _partialText = text);
      },
    );
  }

  Future<void> _stopListening() async {
    final speechService = ref.read(speechServiceProvider);
    await speechService.stopListening();
    setState(() => _isListening = false);
    _animController.stop();
    _animController.reset();
  }

  void _createTaskFromVoice() {
    if (_spokenText.isEmpty) return;

    final parsedTask = TaskParser.parseVoiceInput(_spokenText);
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => AddTaskScreen(existingTask: parsedTask),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: const Text('Voice Input')),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              // Instructions
              Text(
                _isListening
                    ? 'Listening...'
                    : _hasResult
                        ? 'Task recognized!'
                        : 'Tap the microphone and speak your task',
                style: theme.textTheme.titleMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 8),
              Text(
                'Example: "Meeting with team tomorrow at 3pm high priority"',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant.withValues(alpha: 0.7),
                ),
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 40),

              // Mic button with animation
              AnimatedBuilder(
                animation: _animController,
                builder: (context, child) {
                  return Container(
                    width: 120 + (_animController.value * 30),
                    height: 120 + (_animController.value * 30),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isListening
                          ? theme.colorScheme.primary.withValues(
                              alpha: 0.1 + (_animController.value * 0.1),
                            )
                          : theme.colorScheme.primary.withValues(alpha: 0.1),
                    ),
                    child: child,
                  );
                },
                child: GestureDetector(
                  onTap: _isListening ? _stopListening : _startListening,
                  child: Container(
                    width: 100,
                    height: 100,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: _isListening
                          ? Colors.red
                          : theme.colorScheme.primary,
                      boxShadow: [
                        BoxShadow(
                          color: (_isListening
                                  ? Colors.red
                                  : theme.colorScheme.primary)
                              .withValues(alpha: 0.3),
                          blurRadius: 20,
                          spreadRadius: 5,
                        ),
                      ],
                    ),
                    child: Icon(
                      _isListening ? Icons.stop : Icons.mic,
                      color: Colors.white,
                      size: 40,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 40),

              // Spoken text display
              if (_partialText.isNotEmpty && _isListening)
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.surfaceContainerHighest,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _partialText,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      fontStyle: FontStyle.italic,
                    ),
                    textAlign: TextAlign.center,
                  ),
                ),

              if (_hasResult && _spokenText.isNotEmpty) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: theme.colorScheme.primaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    children: [
                      Text(
                        '"$_spokenText"',
                        style: theme.textTheme.bodyLarge?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 24),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    OutlinedButton.icon(
                      onPressed: _startListening,
                      icon: const Icon(Icons.refresh),
                      label: const Text('Try Again'),
                    ),
                    const SizedBox(width: 16),
                    FilledButton.icon(
                      onPressed: _createTaskFromVoice,
                      icon: const Icon(Icons.check),
                      label: const Text('Create Task'),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
