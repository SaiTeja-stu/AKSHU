import '../theme/akshu_theme.dart';
import 'package:flutter/material.dart';
import '../models/tamil_word.dart';
import '../services/gemini_service.dart';
import '../services/speech_service.dart';

class TamilLearningScreen extends StatefulWidget {
  const TamilLearningScreen({super.key});

  @override
  State<TamilLearningScreen> createState() => _TamilLearningScreenState();
}

class _TamilLearningScreenState extends State<TamilLearningScreen> {
  final GeminiService _geminiService = GeminiService();
  final SpeechService _speechService = SpeechService();

  TamilWord? _todayWord;
  bool _isLoading = true;
  bool _isQuizMode = false;
  bool _isEvaluating = false;
  String _userSpokenAnswer = "";
  String _quizFeedback = "";

  @override
  void initState() {
    super.initState();
    _loadWord();
  }

  Future<void> _loadWord() async {
    final word = await _geminiService.generateTamilWordOfTheDay();
    if (mounted) {
      setState(() {
        _todayWord = word;
        _isLoading = false;
      });
    }
  }

  void _pronounceTamil(String text) async {
    await _speechService.speak(text, forcedLanguage: 'ta-IN');
  }

  void _toggleQuizVoice() async {
    await _speechService.initSpeech();
    if (_speechService.isListening) {
      await _speechService.stopListening();
      setState(() {});
    } else {
      await _speechService.startListening(
        onResult: (words) {
          setState(() {
            _userSpokenAnswer = words;
          });
        },
      );
      setState(() {});
    }
  }

  void _submitQuizAnswer() async {
    if (_todayWord == null) return;
    setState(() => _isEvaluating = true);

    final result = await _geminiService.evaluateTamilQuiz(
      word: _todayWord!,
      userSpokenAnswer: _userSpokenAnswer.isEmpty ? "I forgot" : _userSpokenAnswer,
    );

    if (mounted) {
      setState(() {
        _quizFeedback = result;
        _isEvaluating = false;
      });
      await _speechService.speak(result);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AkshuColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Daily Tamil Vocabulary",
          style: TextStyle(fontWeight: FontWeight.bold, color: AkshuColors.textPrimary),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: AkshuColors.textSecondary),
            onPressed: () {
              setState(() => _isLoading = true);
              _loadWord();
            },
          ),
        ],
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AkshuColors.primary))
          : SingleChildScrollView(
              padding: EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  // Morning Vocabulary Card
                  Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [Color(0xFF2D1B4E), Color(0xFF1F1A3A)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                      border: Border.all(color: AkshuColors.primary.withOpacity(0.4)),
                    ),
                    child: Column(
                      children: [
                        Text(
                          "WORD OF THE DAY",
                          style: TextStyle(
                            color: AkshuColors.secondary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.2,
                          ),
                        ),
                        const SizedBox(height: 16),
                        Text(
                          _todayWord?.tamil ?? "",
                          style: TextStyle(
                            color: AkshuColors.textPrimary,
                            fontSize: 38,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          "\"${_todayWord?.transliteration}\"",
                          style: TextStyle(
                            color: Color(0xFFa29bfe),
                            fontSize: 20,
                            fontStyle: FontStyle.italic,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: AkshuColors.border,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            _todayWord?.englishMeaning ?? "",
                            style: TextStyle(
                              color: AkshuColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                        const SizedBox(height: 16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: AkshuColors.secondary,
                                foregroundColor: Colors.black87,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(12),
                                ),
                              ),
                              icon: Icon(Icons.volume_up, size: 20),
                              label: Text(
                                "Listen Pronunciation",
                                style: TextStyle(fontWeight: FontWeight.bold),
                              ),
                              onPressed: () {
                                if (_todayWord != null) {
                                  _pronounceTamil(_todayWord!.tamil);
                                }
                              },
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Example Sentence Card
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
                        Text(
                          "Everyday Usage Example",
                          style: TextStyle(
                            color: AkshuColors.secondary,
                            fontSize: 13,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _todayWord?.exampleSentence ?? "",
                          style: TextStyle(
                            color: AkshuColors.textSecondary,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),

                  // Evening Quiz Section Header
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        "EVENING RECALL QUIZ",
                        style: TextStyle(
                          color: AkshuColors.secondary,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 1.2,
                        ),
                      ),
                      Switch(
                        value: _isQuizMode,
                        activeColor: AkshuColors.secondary,
                        onChanged: (val) => setState(() => _isQuizMode = val),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),

                  if (!_isQuizMode)
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: const Color(0xFF161928),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.quiz_outlined, color: AkshuColors.textMuted),
                          SizedBox(width: 12),
                          Expanded(
                            child: Text(
                              "Toggle the switch above to take your evening recall quiz with Akshu!",
                              style: TextStyle(color: AkshuColors.textMuted, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),

                  if (_isQuizMode) ...[
                    Container(
                      padding: EdgeInsets.all(18),
                      decoration: BoxDecoration(
                        color: const Color(0xFF1B1E2E),
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(color: AkshuColors.primary),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            "What is the Tamil word for: '${_todayWord?.englishMeaning}'?",
                            style: TextStyle(
                              color: AkshuColors.textPrimary,
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 14),
                          Container(
                            padding: EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: const Color(0xFF161928),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Text(
                              _userSpokenAnswer.isEmpty
                                  ? "Tap microphone below and speak the Tamil word..."
                                  : _userSpokenAnswer,
                              style: TextStyle(
                                color: _userSpokenAnswer.isEmpty
                                    ? AkshuColors.textMuted
                                    : Colors.white,
                                fontSize: 15,
                              ),
                            ),
                          ),
                          const SizedBox(height: 14),
                          Row(
                            children: [
                              Expanded(
                                child: ElevatedButton.icon(
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: _speechService.isListening
                                        ? Colors.redAccent
                                        : AkshuColors.primary,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(10),
                                    ),
                                  ),
                                  icon: Icon(
                                    _speechService.isListening ? Icons.stop : Icons.mic,
                                    color: AkshuColors.textPrimary,
                                  ),
                                  label: Text(
                                    _speechService.isListening ? "Stop" : "Speak Answer",
                                    style: TextStyle(color: AkshuColors.textPrimary),
                                  ),
                                  onPressed: _toggleQuizVoice,
                                ),
                              ),
                              const SizedBox(width: 10),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AkshuColors.secondary,
                                  foregroundColor: Colors.black87,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                ),
                                onPressed: _submitQuizAnswer,
                                child: Text(
                                  "Submit",
                                  style: TextStyle(fontWeight: FontWeight.bold),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    if (_isEvaluating)
                      Center(
                        child: CircularProgressIndicator(color: AkshuColors.secondary),
                      ),
                    if (_quizFeedback.isNotEmpty && !_isEvaluating)
                      Container(
                        padding: EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: const Color(0xFF232B42),
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(color: AkshuColors.secondary),
                        ),
                        child: Text(
                          _quizFeedback,
                          style: TextStyle(
                            color: AkshuColors.textPrimary,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                      ),
                  ],
                ],
              ),
            ),
    );
  }
}

