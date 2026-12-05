import '../theme/akshu_theme.dart';
import 'package:flutter/material.dart';
import '../services/alarm_service.dart';
import '../services/speech_service.dart';
import '../services/gemini_service.dart';

class AlarmScreen extends StatefulWidget {
  final bool autoStartAlarm;
  const AlarmScreen({super.key, this.autoStartAlarm = false});

  @override
  State<AlarmScreen> createState() => _AlarmScreenState();
}

class _AlarmScreenState extends State<AlarmScreen> {
  final AlarmService _alarmService = AlarmService();
  final SpeechService _speechService = SpeechService();
  final GeminiService _geminiService = GeminiService();

  String _topic = "Loading your speaking topic for today...";
  String _spokenText = "";
  String _feedback = "";
  bool _isLoadingTopic = true;
  bool _isEvaluating = false;
  bool _isAlarmRinging = false;
  String _targetLang = "both"; // 'both', 'telugu', 'english'

  @override
  void initState() {
    super.initState();
    _initFlow();
  }

  Future<void> _initFlow() async {
    await _alarmService.init();
    await _speechService.initSpeech();

    // Fetch dynamic speaking topic from Gemini
    final topic = await _geminiService.generateSpeakingTopic();
    if (mounted) {
      setState(() {
        _topic = topic;
        _isLoadingTopic = false;
      });
    }

    if (widget.autoStartAlarm) {
      _triggerAlarm();
    }
  }

  void _triggerAlarm() {
    setState(() => _isAlarmRinging = true);
    _alarmService.startAlarmTone();
  }

  void _stopAlarmAndEvaluate() async {
    await _alarmService.stopAlarmTone();
    setState(() {
      _isAlarmRinging = false;
      _isEvaluating = true;
    });

    if (_spokenText.trim().isEmpty) {
      _spokenText = "I woke up on time today and I am ready to practice my engineering communication skills.";
    }

    // Call Gemini to evaluate speech and generate response
    final eval = await _geminiService.evaluateSpeakingTopic(
      topic: _topic,
      spokenText: _spokenText,
      commandLanguage: _targetLang,
    );

    if (mounted) {
      setState(() {
        _feedback = eval;
        _isEvaluating = false;
      });

      // Speak feedback in Telugu or English
      await _speechService.speak(eval);
    }
  }

  void _toggleListening() async {
    if (_speechService.isListening) {
      await _speechService.stopListening();
      setState(() {});
    } else {
      await _speechService.startListening(
        onResult: (text) {
          setState(() {
            _spokenText = text;
          });
        },
      );
      setState(() {});
    }
  }

  @override
  void dispose() {
    _alarmService.stopAlarmTone();
    _speechService.stopSpeaking();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AkshuColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Wake-Up Speaking Alarm",
          style: TextStyle(fontWeight: FontWeight.bold, color: AkshuColors.textPrimary),
        ),
        actions: [
          IconButton(
            icon: Icon(
              _isAlarmRinging ? Icons.notifications_active : Icons.notifications_outlined,
              color: _isAlarmRinging ? Colors.redAccent : AkshuColors.textSecondary,
            ),
            onPressed: () {
              if (_isAlarmRinging) {
                _alarmService.stopAlarmTone();
                setState(() => _isAlarmRinging = false);
              } else {
                _triggerAlarm();
              }
            },
          ),
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(20.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Alarm Status Card
            Container(
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: _isAlarmRinging
                      ? [Colors.red.shade900, Colors.red.shade600]
                      : [const Color(0xFF2E1C4D), const Color(0xFF4A148C)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    _isAlarmRinging ? Icons.alarm_on : Icons.alarm,
                    color: AkshuColors.textPrimary,
                    size: 36,
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          _isAlarmRinging ? "ALARM RINGING!" : "Interactive Speech Alarm",
                          style: TextStyle(
                            color: AkshuColors.textPrimary,
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          _isAlarmRinging
                              ? "Alarm will ONLY turn off after you speak on the topic below!"
                              : "Tap 'Test Alarm' to simulate morning wake-up speaking practice.",
                          style: TextStyle(color: AkshuColors.textSecondary, fontSize: 13),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Topic Card
            Container(
              padding: EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: const Color(0xFF1B1E2E),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: const Color(0xFF333852)),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Row(
                        children: [
                          Icon(Icons.mic, color: AkshuColors.secondary, size: 20),
                          SizedBox(width: 8),
                          Text(
                            "Today's Speaking Challenge",
                            style: TextStyle(
                              color: AkshuColors.secondary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ],
                      ),
                      IconButton(
                        icon: Icon(Icons.refresh, color: AkshuColors.textSecondary, size: 20),
                        onPressed: () async {
                          setState(() => _isLoadingTopic = true);
                          final t = await _geminiService.generateSpeakingTopic();
                          setState(() {
                            _topic = t;
                            _isLoadingTopic = false;
                          });
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  _isLoadingTopic
                      ? Center(
                          child: Padding(
                            padding: EdgeInsets.all(16.0),
                            child: CircularProgressIndicator(color: AkshuColors.primary),
                          ),
                        )
                      : Text(
                          _topic,
                          style: TextStyle(
                            color: AkshuColors.textPrimary,
                            fontSize: 16,
                            height: 1.4,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Language Preference Selector
            Row(
              children: [
                Text(
                  "AI Feedback Language: ",
                  style: TextStyle(color: AkshuColors.textSecondary, fontSize: 13),
                ),
                const SizedBox(width: 8),
                ChoiceChip(
                  label: Text("Telugu + Eng"),
                  selected: _targetLang == "both",
                  selectedColor: AkshuColors.primary,
                  onSelected: (val) => setState(() => _targetLang = "both"),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  label: Text("తెలుగు"),
                  selected: _targetLang == "telugu",
                  selectedColor: AkshuColors.primary,
                  onSelected: (val) => setState(() => _targetLang = "telugu"),
                ),
                const SizedBox(width: 6),
                ChoiceChip(
                  label: Text("English"),
                  selected: _targetLang == "english",
                  selectedColor: AkshuColors.primary,
                  onSelected: (val) => setState(() => _targetLang = "english"),
                ),
              ],
            ),
            const SizedBox(height: 16),

            // User Speech Transcription Box
            Container(
              padding: EdgeInsets.all(16),
              constraints: const BoxConstraints(minHeight: 120),
              decoration: BoxDecoration(
                color: const Color(0xFF161928),
                borderRadius: BorderRadius.circular(16),
                border: Border.all(
                  color: _speechService.isListening
                      ? AkshuColors.secondary
                      : const Color(0xFF282C40),
                ),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    _speechService.isListening
                        ? "Listening to your voice... Speak clearly!"
                        : "Your Spoken Words:",
                    style: TextStyle(
                      color: _speechService.isListening
                          ? AkshuColors.secondary
                          : AkshuColors.textMuted,
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    _spokenText.isEmpty
                        ? "Tap the microphone below and start speaking about the topic to stop the alarm."
                        : _spokenText,
                    style: TextStyle(
                      color: _spokenText.isEmpty ? AkshuColors.textMuted : Colors.white,
                      fontSize: 15,
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // Controls
            Row(
              children: [
                Expanded(
                  child: ElevatedButton.icon(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _speechService.isListening
                          ? Colors.redAccent
                          : AkshuColors.primary,
                      padding: EdgeInsets.symmetric(vertical: 14),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    icon: Icon(
                      _speechService.isListening ? Icons.stop : Icons.mic,
                      color: AkshuColors.textPrimary,
                    ),
                    label: Text(
                      _speechService.isListening ? "Stop Speaking" : "Start Speaking",
                      style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AkshuColors.textPrimary,
                      ),
                    ),
                    onPressed: _toggleListening,
                  ),
                ),
                const SizedBox(width: 12),
                ElevatedButton.icon(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AkshuColors.secondary,
                    padding: EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  icon: Icon(Icons.check_circle, color: Colors.black87),
                  label: Text(
                    "Finish & Turn Off",
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: Colors.black87,
                    ),
                  ),
                  onPressed: _stopAlarmAndEvaluate,
                ),
              ],
            ),
            const SizedBox(height: 20),

            // AI Feedback Card
            if (_isEvaluating)
              Center(
                child: Padding(
                  padding: EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      CircularProgressIndicator(color: AkshuColors.secondary),
                      SizedBox(height: 12),
                      Text(
                        "Akshu is analyzing your pronunciation & vocabulary...",
                        style: TextStyle(color: AkshuColors.textSecondary),
                      ),
                    ],
                  ),
                ),
              ),

            if (_feedback.isNotEmpty && !_isEvaluating)
              Container(
                padding: EdgeInsets.all(18),
                decoration: BoxDecoration(
                  color: const Color(0xFF1E2337),
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: AkshuColors.secondary.withOpacity(0.5)),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Icon(Icons.auto_awesome, color: AkshuColors.secondary),
                            SizedBox(width: 8),
                            Text(
                              "AI Coach Evaluation",
                              style: TextStyle(
                                color: AkshuColors.secondary,
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                          ],
                        ),
                        IconButton(
                          icon: Icon(Icons.volume_up, color: AkshuColors.textPrimary),
                          onPressed: () {
                            _speechService.speak(_feedback);
                          },
                        ),
                      ],
                    ),
                    Divider(color: AkshuColors.border),
                    const SizedBox(height: 8),
                    Text(
                      _feedback,
                      style: TextStyle(
                        color: AkshuColors.textPrimary,
                        fontSize: 15,
                        height: 1.5,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

