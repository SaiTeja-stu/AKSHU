import '../theme/akshu_theme.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../services/speech_service.dart';
import '../services/voice_command_service.dart';
import 'glowing_orb.dart';

class AssistantPopup extends StatefulWidget {
  final VoidCallback? onDismiss;

  const AssistantPopup({super.key, this.onDismiss});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      barrierColor: Colors.black.withOpacity(0.65),
      builder: (ctx) => const AssistantPopup(),
    );
  }

  @override
  State<AssistantPopup> createState() => _AssistantPopupState();
}

class _AssistantPopupState extends State<AssistantPopup> with SingleTickerProviderStateMixin {
  final SpeechService _speech = SpeechService();
  final VoiceCommandService _commandService = VoiceCommandService();

  String _spokenText = "";
  String _statusText = "LISTENING...";
  String _assistantReply = "చెప్పండి బాస్, వింటున్నాను...";
  bool _isProcessing = false;
  double _soundLevel = 0.0;

  StreamSubscription<double>? _soundSub;
  StreamSubscription<CommandResult>? _resultSub;
  StreamSubscription<String>? _statusSub;

  @override
  void initState() {
    super.initState();
    _initAndListen();
  }

  void _initAndListen() async {
    _soundSub = _speech.soundLevelStream.listen((lvl) {
      if (mounted) setState(() => _soundLevel = lvl);
    });

    _resultSub = _commandService.onCommandResult.listen((res) {
      if (mounted) {
        setState(() {
          _isProcessing = false;
          _statusText = "DONE";
          _assistantReply = res.displayText;
        });

        // Auto dismiss after completion if app was opened for a quick command
        Future.delayed(const Duration(milliseconds: 3200), () {
          if (mounted && Navigator.canPop(context)) {
            Navigator.pop(context);
          }
        });
      }
    });

    _statusSub = _commandService.onStatusUpdate.listen((st) {
      if (mounted) {
        setState(() => _statusText = st.toUpperCase());
      }
    });

    // Start single clean listening session immediately on popup
    Future.delayed(const Duration(milliseconds: 300), () {
      if (mounted) {
        _startListeningSession();
      }
    });
  }

  void _startListeningSession() async {
    setState(() {
      _spokenText = "";
      _statusText = "LISTENING...";
      _assistantReply = "Listening... Speak in Telugu, English, or Hindi!";
      _isProcessing = false;
    });

    await _speech.startListening(
      onResult: (words) {
        if (mounted) {
          setState(() {
            _spokenText = words;
            _statusText = "HEARING...";
          });
        }
      },
      onDone: (finalWords) {
        if (finalWords.trim().isNotEmpty) {
          _processCommand(finalWords.trim());
        } else if (mounted) {
          setState(() {
            _statusText = "IDLE";
            _assistantReply = "వినిపించలేదు బాస్. మైక్ నొక్కి మళ్లీ మాట్లాడండి.";
          });
        }
      },
      onError: (errMsg) {
        if (mounted) {
          setState(() {
            _statusText = "MIC ERROR";
            _assistantReply = errMsg;
          });
        }
      },
    );
  }

  void _processCommand(String query) async {
    setState(() {
      _spokenText = query;
      _isProcessing = true;
      _statusText = "PROCESSING...";
      _assistantReply = "Processing your command...";
    });

    await _commandService.executeCommand(query);
  }

  @override
  void dispose() {
    _soundSub?.cancel();
    _resultSub?.cancel();
    _statusSub?.cancel();
    _speech.stopListening();
    widget.onDismiss?.call();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isListening = _speech.isActiveListening || _speech.isListening;

    return Container(
      padding: EdgeInsets.only(
        left: 20,
        right: 20,
        top: 14,
        bottom: MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      decoration: BoxDecoration(
        color: const Color(0xFF101322).withOpacity(0.96),
        borderRadius: const BorderRadius.vertical(top: Radius.circular(32)),
        border: Border.all(
          color: const Color(0xFF00CEC9).withOpacity(0.35),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFF00CEC9).withOpacity(0.2),
            blurRadius: 30,
            spreadRadius: 2,
            offset: const Offset(0, -6),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Top pill grab handle
          Container(
            width: 44,
            height: 4,
            decoration: BoxDecoration(
              color: AkshuColors.border,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 12),

          // Header Row: Assistant Brand & Close Button
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF00CEC9), Color(0xFF6C5CE7)],
                      ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.auto_awesome, color: AkshuColors.textPrimary, size: 14),
                        SizedBox(width: 5),
                        Text(
                          "AKSHU ASSISTANT",
                          style: TextStyle(
                            color: AkshuColors.textPrimary,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: isListening ? const Color(0xFFFF7675).withOpacity(0.2) : AkshuColors.border,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: isListening ? const Color(0xFFFF7675) : AkshuColors.border,
                        width: 0.8,
                      ),
                    ),
                    child: Text(
                      _statusText,
                      style: TextStyle(
                        color: isListening ? const Color(0xFFFF7675) : AkshuColors.textSecondary,
                        fontSize: 10,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ],
              ),
              IconButton(
                icon: Icon(Icons.close, color: AkshuColors.textMuted, size: 20),
                onPressed: () => Navigator.pop(context),
              ),
            ],
          ),

          const SizedBox(height: 16),

          // Center: Glowing Voice Orb (Gemini Style)
          GestureDetector(
            onTap: () {
              if (isListening) {
                _speech.stopListening();
              } else {
                _startListeningSession();
              }
            },
            child: GlowingOrb(
              isListening: isListening,
              size: 110,
              onTap: () {
                if (isListening) {
                  _speech.stopListening();
                } else {
                  _startListeningSession();
                }
              },
            ),
          ),

          const SizedBox(height: 12),

          // Sound Wave Equalizer (5 pulsating cyan bars)
          if (isListening)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(7, (i) {
                final height = 6.0 + (_soundLevel * 28.0 * (1.0 - (i - 3).abs() * 0.18));
                return Container(
                  width: 3.5,
                  height: height.clamp(4.0, 32.0),
                  margin: EdgeInsets.symmetric(horizontal: 2.5),
                  decoration: BoxDecoration(
                    color: i % 2 == 0 ? const Color(0xFF00CEC9) : const Color(0xFF6C5CE7),
                    borderRadius: BorderRadius.circular(2),
                  ),
                );
              }),
            ),

          const SizedBox(height: 14),

          // Live Spoken Words or Prompt
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: const Color(0xFF16192B),
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF262C48)),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (_spokenText.isNotEmpty) ...[
                  Row(
                    children: [
                      Icon(Icons.record_voice_over, color: Color(0xFF00CEC9), size: 14),
                      const SizedBox(width: 6),
                      Text(
                        "YOU SAID:",
                        style: TextStyle(
                          color: const Color(0xFF00CEC9).withOpacity(0.8),
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _spokenText,
                    style: TextStyle(
                      color: AkshuColors.textPrimary,
                      fontSize: 15,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Divider(color: Color(0xFF262C48), height: 16),
                ],
                Text(
                  _assistantReply,
                  style: TextStyle(
                    color: _isProcessing ? const Color(0xFFFDCB6E) : AkshuColors.textSecondary,
                    fontSize: 13,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 14),

          // Tap to speak button
          SizedBox(
            width: double.infinity,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                backgroundColor: isListening ? const Color(0xFFFF7675) : const Color(0xFF6C5CE7),
                padding: EdgeInsets.symmetric(vertical: 12),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
              ),
              icon: Icon(isListening ? Icons.stop : Icons.mic, color: AkshuColors.textPrimary, size: 18),
              label: Text(
                isListening ? "Stop & Process" : "Tap to Speak",
                style: TextStyle(color: AkshuColors.textPrimary, fontWeight: FontWeight.bold, fontSize: 13),
              ),
              onPressed: () {
                if (isListening) {
                  _speech.stopListening();
                  if (_spokenText.trim().isNotEmpty) {
                    _processCommand(_spokenText.trim());
                  }
                } else {
                  _startListeningSession();
                }
              },
            ),
          ),
        ],
      ),
    );
  }
}

