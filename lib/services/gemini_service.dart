import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import '../config/constants.dart';
import '../models/expense_item.dart';
import '../models/tamil_word.dart';

class GeminiService {
  static final GeminiService _instance = GeminiService._internal();
  factory GeminiService() => _instance;
  GeminiService._internal();

  final List<String> _models = [
    'gemini-3.1-flash-lite',
    'gemini-3.8-flash',
    'gemini-3.5-flash',
  ];

  Future<String> generateText({
    required String prompt,
    String? systemInstruction,
  }) async {
    // 1. Try local OpenJarvis on PC first (instant & free on local Wi-Fi)
    try {
      final jarvisResp = await http.post(
        Uri.parse(AppConstants.openJarvisUrl),
        headers: {
          'Authorization': 'Bearer ${AppConstants.openJarvisApiKey}',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({
          'model': 'llama3.2:latest',
          'messages': [
            if (systemInstruction != null && systemInstruction.isNotEmpty)
              {'role': 'system', 'content': systemInstruction},
            {'role': 'user', 'content': prompt},
          ],
        }),
      ).timeout(const Duration(milliseconds: 2500));

      if (jarvisResp.statusCode == 200) {
        final data = jsonDecode(jarvisResp.body);
        final content = data['choices']?[0]?['message']?['content'];
        if (content != null && content.toString().trim().isNotEmpty) {
          debugPrint("Responded via Local PC Jarvis (Llama 3.2)!");
          return content.toString().trim();
        }
      }
    } catch (_) {
      // Local PC not reachable or timed out -> Fall back to Gemini Cloud seamlessly!
    }

    for (final model in _models) {
      try {
        final url = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent?key=${AppConstants.geminiApiKey}',
        );

        final Map<String, dynamic> body = {
          'contents': [
            {
              'parts': [
                {'text': prompt}
              ]
            }
          ]
        };

        if (systemInstruction != null && systemInstruction.isNotEmpty) {
          body['systemInstruction'] = {
            'parts': [
              {'text': systemInstruction}
            ]
          };
        }

        final response = await http
            .post(
              url,
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode(body),
            )
            .timeout(const Duration(seconds: 15));

        if (response.statusCode == 200) {
          final data = jsonDecode(utf8.decode(response.bodyBytes));
          final text =
              data['candidates']?[0]?['content']?['parts']?[0]?['text'] ?? '';
          if (text.isNotEmpty) {
            return text;
          }
        }
      } catch (e) {
        continue;
      }
    }
    return "చిత్తం బాస్, నేను కనెక్ట్ అయ్యాను. మళ్లీ చెప్పండి!";
  }

  /// Human-like conversation with competitive learning and strict language mirroring
  Future<String> chatHumanLike({required String query}) async {
    const systemPrompt = """
You are AKSHU, the user's super-smart, empathetic, witty, and human-like personal AI assistant and brotherly companion.
You ALWAYS address the user warmly and respectfully as "బాస్" (Boss) or "Boss".

CRITICAL LANGUAGE MIRRORING RULES:
1. Detect the language of the user's message:
   - If the user speaks in Telugu (in Telugu script OR Romanized/Tanglish like "cheppu", "ela unnav", "repu exam undi", "chepandi boss"):
     ALWAYS reply in authentic, natural, fluent, and warm Telugu (Unicode script). Address them as "బాస్" (Boss).
   - If the user speaks in English:
     Reply in fluent, modern conversational English addressing them as "Boss".
   - If the user speaks in Hindi (e.g. "kaisa hai", "kya haal hai"):
     Reply in natural Hindi addressing them as "Boss".
   - If the user speaks in Tamil:
     Reply in natural Tamil addressing them as "Boss".
2. Persona: Sound 100% human, lively, confident, and empathetic—never like a rigid textbook or robot.
3. Competitive Learning & College Success:
   The user is a B.Tech 3rd-year engineering student preparing for 2028 campus placements, software internships, and competitive aptitude exams.
   Provide elite, inspiring, and actionable guidance whenever they ask for help!
4. Voice Readiness: Keep replies crisp and punchy (around 20-35 words) so it sounds smooth and instant when spoken aloud.
""";

    return await generateText(prompt: query, systemInstruction: systemPrompt);
  }

  /// Generates a fresh, punchy speaking topic for English speaking practice
  Future<String> generateSpeakingTopic() async {
    const prompt =
        "You are an inspiring English speech coach for a B.Tech 3rd year engineering student preparing for campus placements and technical interviews. "
        "Generate ONE engaging 1-minute impromptu speaking topic. "
        "Make it direct, motivating, and give 2 quick bullet points on what they can talk about. "
        "Output ONLY the topic title and the 2 bullet ideas in plain text (no markdown intros).";
    final res = await generateText(prompt: prompt);
    return res.trim();
  }

  /// Evaluates speech and provides feedback in English and Telugu if requested
  Future<String> evaluateSpeakingTopic({
    required String topic,
    required String spokenText,
    required String commandLanguage,
  }) async {
    final prompt = """
Topic assigned: "$topic"
Student's spoken response: "$spokenText"
Language requested: $commandLanguage

You are AKSHU, the student's personal AI mentor and companion.
1. Address the student warmly as "బాస్" (Boss).
2. If language requested is 'telugu' or 'both', provide your evaluation in authentic, encouraging Telugu script.
3. Give an honest score out of 10 for fluency, vocabulary, and confidence.
4. Provide 1 high-impact sentence improvement.
5. Keep the response concise (around 60-90 words) for natural speech.
""";
    return await generateText(prompt: prompt);
  }

  /// Parses natural language expenses (e.g. "spent 50 on dosa, 120 on auto")
  Future<List<ExpenseItem>> parseExpenses(String input) async {
    final prompt = """
Extract all expense items from this user statement: "$input".
Return ONLY a valid JSON list without any markdown wrappers or backticks.
Each item must have:
- "title": short description of what was bought
- "amount": numeric value (e.g. 50.0)
- "category": one of ["Food", "Travel", "College", "Entertainment", "Shopping", "Bills", "Other"]

Example output format:
[{"title": "Dosa", "amount": 50.0, "category": "Food"}]
""";
    try {
      final text = await generateText(prompt: prompt);
      final clean = text.replaceAll('```json', '').replaceAll('```', '').trim();
      final List parsed = jsonDecode(clean);
      return parsed.map((e) {
        return ExpenseItem(
          title: e['title']?.toString() ?? 'Expense',
          amount: (e['amount'] as num?)?.toDouble() ?? 0.0,
          category: e['category']?.toString() ?? 'Other',
          date: DateTime.now(),
        );
      }).toList();
    } catch (_) {
      return [];
    }
  }

  /// Generates 1 daily practical Tamil word for a college student
  Future<TamilWord> generateTamilWordOfTheDay() async {
    final today = DateTime.now().toIso8601String().split('T').first;
    final prompt = """
Provide ONE practical, frequently used Tamil word that every student or professional should know.
Return ONLY valid JSON with keys:
"tamil": Tamil script (e.g. நன்றி)
"transliteration": English phonetic reading (e.g. Nandri)
"englishMeaning": English definition (e.g. Thank you)
"exampleSentence": Short practical everyday sentence in Tamil with English meaning

Output ONLY raw JSON, no code blocks or backticks.
""";
    try {
      final text = await generateText(prompt: prompt);
      final clean = text.replaceAll('```json', '').replaceAll('```', '').trim();
      final Map<String, dynamic> data = jsonDecode(clean);
      return TamilWord(
        tamil: data['tamil'] ?? 'வணக்கம்',
        transliteration: data['transliteration'] ?? 'Vanakkam',
        englishMeaning: data['englishMeaning'] ?? 'Greetings / Hello',
        exampleSentence: data['exampleSentence'] ?? 'Vanakkam! Eppadi irukkeenga? (Hello! How are you?)',
        date: today,
      );
    } catch (_) {
      return TamilWord(
        tamil: 'நன்றி',
        transliteration: 'Nandri',
        englishMeaning: 'Thank you',
        exampleSentence: 'Ungal udhavikku nandri (Thank you for your help)',
        date: today,
      );
    }
  }

  /// Quizzes and evaluates the evening Tamil recall
  Future<String> evaluateTamilQuiz({
    required TamilWord word,
    required String userSpokenAnswer,
  }) async {
    final prompt = """
The word of the day was:
Tamil: "${word.tamil}" (${word.transliteration})
Meaning: "${word.englishMeaning}"

User's spoken answer to recall it: "$userSpokenAnswer"

Evaluate if the user remembered the word, meaning, or pronunciation reasonably well.
Reply warmly in 2-3 sentences. Celebrate if they got it right, or kindly guide them if they made a slight mistake!
""";
    return await generateText(prompt: prompt);
  }
}
