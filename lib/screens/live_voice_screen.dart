import '../theme/akshu_theme.dart';
import 'dart:async';
import 'package:flutter/material.dart';
import '../widgets/glowing_orb.dart';
import '../services/speech_service.dart';
import '../services/voice_command_service.dart';
import 'disguise_screen.dart';

class LiveVoiceScreen extends StatefulWidget {
  final String? initialCommand;
  final bool autoStartListening;

  const LiveVoiceScreen({
    super.key,
    this.initialCommand,
    this.autoStartListening = false,
  });

  @override
  State<LiveVoiceScreen> createState() => _LiveVoiceScreenState();
}

class _LiveVoiceScreenState extends State<LiveVoiceScreen> with SingleTickerProviderStateMixin {
  final SpeechService _speechService = SpeechService();
  final VoiceCommandService _voiceCommandService = VoiceCommandService();
  final TextEditingController _textController = TextEditingController();

  String _spokenText = "";
  String _displayTitle = "Akshu Personal AI";
  String _aiResponse = "చెప్పండి బాస్, వింటున్నాను!";
  String _statusText = "IDLE";
  bool _isProcessing = false;
  String _selectedLocale = 'auto'; // 'auto', 'te_IN', 'en_IN'

  StreamSubscription? _resultSub;
  StreamSubscription? _statusSub;
  StreamSubscription<double>? _soundSub;
  double _currentSoundLevel = 0.0;

  @override
  void initState() {
    super.initState();
    _initEngine();
  }

  void _initEngine() async {
    await _speechService.initSpeech();

    _soundSub = _speechService.soundLevelStream.listen((level) {
      if (mounted) {
        setState(() {
          _currentSoundLevel = level;
        });
      }
    });

    _resultSub = _voiceCommandService.onCommandResult.listen((res) {
      if (mounted) {
        setState(() {
          _displayTitle = res.displayTitle;
          _aiResponse = res.displayText;
          _isProcessing = false;
          _statusText = "AKSHU SPEAKING";
        });
      }
    });

    _statusSub = _voiceCommandService.onStatusUpdate.listen((st) {
      if (mounted) {
        setState(() {
          _statusText = st.toUpperCase();
        });
      }
    });

    if (widget.initialCommand != null && widget.initialCommand!.trim().isNotEmpty) {
      _executeCommand(widget.initialCommand!);
    } else if (widget.autoStartListening) {
      Future.delayed(const Duration(milliseconds: 500), () {
        if (mounted) {
          _startVoiceCapture();
        }
      });
    }
  }

  void _toggleListening() async {
    if (_speechService.isActiveListening || _speechService.isListening) {
      await _speechService.stopListening();
      setState(() {
        _statusText = "IDLE";
      });
      if (_spokenText.trim().isNotEmpty) {
        _executeCommand(_spokenText);
      }
    } else {
      _startVoiceCapture();
    }
  }

  void _startVoiceCapture() async {
    setState(() {
      _spokenText = "";
      _statusText = "LISTENING...";
      _aiResponse = "Listening... Speak now in Telugu, English, Hindi, or Tamil!";
    });

    String? locId;
    if (_selectedLocale == 'te_IN') locId = 'te-IN';
    if (_selectedLocale == 'en_IN') locId = 'en-IN';

    final started = await _speechService.startListening(
      localeId: locId,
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
          _executeCommand(finalWords);
        } else if (mounted) {
          setState(() {
            _statusText = "IDLE";
            _aiResponse = "వినిపించలేదు బాస్. మైక్ నొక్కి మళ్లీ మాట్లాడండి!";
          });
        }
      },
      onError: (errMsg) {
        if (mounted) {
          setState(() {
            _statusText = "VOICE IDLE";
            _aiResponse = "$errMsg\nమైక్రోఫోన్ అనుమతి సరిచూసుకోండి.";
          });
        }
      },
    );

    if (!started && mounted) {
      setState(() {
        _statusText = "MIC PERMISSION";
        _aiResponse = "⚠️ మైక్రోఫోన్ అనుమతి అవసరం. దయచేసి సెట్టింగ్స్‌లో మైక్రోఫోన్ ఆన్ చేయండి.";
      });
    }
  }

  Future<void> _executeCommand(String query) async {
    final lower = query.toLowerCase();

    // Secret voice trigger for Stealth Disguise Screen
    if (lower.contains('stealth') ||
        lower.contains('disguise') ||
        lower.contains('స్టీల్త్') ||
        lower.contains('డిస్‌గైజ్') ||
        lower.contains('change icon') ||
        lower.contains('ఐకాన్ మార్చు')) {
      setState(() {
        _spokenText = query;
        _isProcessing = false;
        _statusText = "STEALTH VAULT";
        _aiResponse = "రహస్య స్టీల్త్ స్క్రీన్ తెరుస్తున్నాను బాస్!";
      });
      await _speechService.speak("రహస్య స్టీల్త్ స్క్రీన్ తెరుస్తున్నాను బాస్!", forcedLanguage: 'te-IN');
      if (mounted) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const DisguiseScreen()),
        );
      }
      return;
    }

    setState(() {
      _spokenText = query;
      _isProcessing = true;
      _statusText = "THINKING...";
      _aiResponse = "Akshu is processing your command...";
    });

    await _voiceCommandService.executeCommand(query);
  }

  @override
  void dispose() {
    _resultSub?.cancel();
    _statusSub?.cancel();
    _soundSub?.cancel();
    _speechService.stopListening();
    _speechService.stopSpeaking();
    _textController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final isListening = _speechService.isActiveListening || _speechService.isListening;

    return Scaffold(
      backgroundColor: const Color(0xFF0A0C16), // Premium Aceternity deep dark
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back_ios_new, color: AkshuColors.textPrimary, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
        title: Row(
          children: [
            Icon(Icons.bolt, color: AkshuColors.secondary, size: 20),
            SizedBox(width: 8),
            Text(
              "Akshu Core",
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: AkshuColors.textPrimary,
                letterSpacing: 1.1,
              ),
            ),
          ],
        ),
        actions: [
          // Locale Switcher Pill (Auto / Telugu / English)
          Container(
            margin: EdgeInsets.only(right: 12),
            padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
            decoration: BoxDecoration(
              color: AkshuColors.surfaceAlt,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: const Color(0xFF333856)),
            ),
            child: DropdownButtonHideUnderline(
              child: DropdownButton<String>(
                value: _selectedLocale,
                dropdownColor: const Color(0xFF16192E),
                style: TextStyle(color: AkshuColors.secondary, fontSize: 12, fontWeight: FontWeight.bold),
                icon: Icon(Icons.arrow_drop_down, color: AkshuColors.secondary, size: 18),
                items: [
                  DropdownMenuItem(value: 'auto', child: Text("🌐 Auto")),
                  DropdownMenuItem(value: 'te_IN', child: Text("🇮🇳 తెలుగు")),
                  DropdownMenuItem(value: 'en_IN', child: Text("🇬🇧 English")),
                ],
                onChanged: (val) {
                  if (val != null) {
                    setState(() => _selectedLocale = val);
                    _speechService.preferredLocale = val == 'auto' ? null : val;
                  }
                },
              ),
            ),
          ),
        ],
      ),
      body: SafeArea(
        child: Padding(
          padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
          child: Column(
            children: [
              // Top Status Badge (Aceternity UI glowing badge)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                decoration: BoxDecoration(
                  color: const Color(0xFF151828),
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(
                    color: isListening
                        ? const Color(0xFFFF7675)
                        : _isProcessing
                            ? const Color(0xFFFDCB6E)
                            : AkshuColors.secondary.withOpacity(0.5),
                  ),
                  boxShadow: [
                    if (isListening)
                      BoxShadow(
                        color: const Color(0xFFFF7675).withOpacity(0.3),
                        blurRadius: 12,
                        spreadRadius: 2,
                      ),
                  ],
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      width: 8,
                      height: 8,
                      decoration: BoxDecoration(
                        color: isListening
                            ? const Color(0xFFFF7675)
                            : _isProcessing
                                ? const Color(0xFFFDCB6E)
                                : AkshuColors.secondary,
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Text(
                      isListening
                          ? "MIC LISTENING..."
                          : _isProcessing
                              ? "PROCESSING INTENT"
                              : _statusText,
                      style: TextStyle(
                        color: AkshuColors.textPrimary,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.2,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 10),

              // 3D Glowing Live Orb Centerpiece with Sound Reactivity
              Column(
                children: [
                  GlowingOrb(
                    isListening: isListening,
                    onTap: _toggleListening,
                  ),
                  const SizedBox(height: 10),
                  // Audio Level Equalizer Bars (Reacts when speaking)
                  if (isListening)
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: List.generate(5, (index) {
                        final barHeight = 8.0 + (_currentSoundLevel * 24.0 * (1.0 - (index - 2).abs() * 0.2));
                        return Container(
                          width: 4,
                          height: barHeight.clamp(6.0, 32.0),
                          margin: EdgeInsets.symmetric(horizontal: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFFF7675),
                            borderRadius: BorderRadius.circular(3),
                          ),
                        );
                      }),
                    )
                  else
                    Text(
                      "Tap orb to talk to Akshu",
                      style: TextStyle(
                        color: AkshuColors.textMuted,
                        fontSize: 12,
                        letterSpacing: 0.8,
                      ),
                    ),
                ],
              ),

              const SizedBox(height: 12),

              // Quick Voice Command Pills (Horizontal Scroll)
              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    _buildPill("💬 చెప్పండి బాస్", "hey akshu"),
                    _buildPill("📱 Open WhatsApp", "open whatsapp"),
                    _buildPill("▶️ Open YouTube", "open youtube"),
                    _buildPill("📷 Open Camera", "open camera"),
                    _buildPill("☕ ఖర్చు ₹60 టీ", "spent 60 on tea"),
                    _buildPill("📅 ఈరోజు షెడ్యూల్", "ఈరోజు షెడ్యూల్ ఏమిటి"),
                    _buildPill("🔤 Today Tamil word", "today tamil word"),
                    _buildPill("🚀 2028 Internships", "internships for 2028 batch"),
                  ],
                ),
              ),

              const SizedBox(height: 12),

              // Live Transcription & Response Card (Glassmorphism & Shimmer Border)
              Expanded(
                child: Container(
                  width: double.infinity,
                  padding: EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: const Color(0xFF131627),
                    borderRadius: BorderRadius.circular(22),
                    border: Border.all(
                      color: _isProcessing
                          ? AkshuColors.primary
                          : isListening
                              ? const Color(0xFFFF7675).withOpacity(0.5)
                              : AkshuColors.border,
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.4),
                        blurRadius: 16,
                        offset: const Offset(0, 6),
                      ),
                    ],
                  ),
                  child: SingleChildScrollView(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (_spokenText.isNotEmpty) ...[
                          Row(
                            children: [
                              Icon(Icons.mic, color: AkshuColors.secondary, size: 14),
                              const SizedBox(width: 6),
                              Text(
                                "YOU SAID:",
                                style: TextStyle(
                                  color: AkshuColors.secondary,
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 1.1,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(
                            _spokenText,
                            style: TextStyle(
                              color: AkshuColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          Divider(color: AkshuColors.border, height: 22),
                        ],

                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: AkshuColors.primary.withOpacity(0.25),
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(color: AkshuColors.primary.withOpacity(0.5)),
                              ),
                              child: Icon(
                                Icons.auto_awesome,
                                color: Color(0xFFa29bfe),
                                size: 20,
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    _displayTitle.toUpperCase(),
                                    style: TextStyle(
                                      color: Color(0xFFa29bfe),
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                      letterSpacing: 1.2,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _aiResponse,
                                    style: TextStyle(
                                      color: AkshuColors.textPrimary,
                                      fontSize: 15,
                                      height: 1.45,
                                      fontWeight: FontWeight.w400,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 10),

              // Bottom Text Input Bar (Manual Fallback / Noisy Environment)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 14, vertical: 4),
                decoration: BoxDecoration(
                  color: AkshuColors.surface,
                  borderRadius: BorderRadius.circular(30),
                  border: Border.all(color: const Color(0xFF2B304C)),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: _textController,
                        style: TextStyle(color: AkshuColors.textPrimary, fontSize: 14),
                        decoration: InputDecoration(
                          hintText: "Type any command or task for Akshu...",
                          hintStyle: TextStyle(color: AkshuColors.textMuted, fontSize: 13),
                          border: InputBorder.none,
                          isDense: true,
                        ),
                        onSubmitted: (val) {
                          if (val.trim().isNotEmpty) {
                            _textController.clear();
                            _executeCommand(val);
                          }
                        },
                      ),
                    ),
                    IconButton(
                      icon: Icon(Icons.send, color: AkshuColors.secondary, size: 20),
                      onPressed: () {
                        final val = _textController.text.trim();
                        if (val.isNotEmpty) {
                          _textController.clear();
                          _executeCommand(val);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildPill(String title, String cmd) {
    return Padding(
      padding: EdgeInsets.only(right: 8.0),
      child: ActionChip(
        backgroundColor: const Color(0xFF1C2034),
        side: BorderSide(color: Color(0xFF2E3452)),
        label: Text(
          title,
          style: TextStyle(color: AkshuColors.textSecondary, fontSize: 12),
        ),
        onPressed: () => _executeCommand(cmd),
      ),
    );
  }
}
