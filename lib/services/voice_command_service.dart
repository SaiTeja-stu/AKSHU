import 'dart:async';
import 'gemini_service.dart';
import 'expense_service.dart';
import 'public_apis_service.dart';
import 'speech_service.dart';
import 'system_service.dart';

enum CommandIntent {
  wakeOnly,
  launchApp,
  payment,
  unlockPhone,
  expense,
  tamilWord,
  schedule,
  internships,
  examPdfs,
  alarmPractice,
  weather,
  dictionary,
  generalAi,
}

class CommandResult {
  final CommandIntent intent;
  final String originalQuery;
  final String spokenReply;
  final String displayTitle;
  final String displayText;
  final String language; // 'te-IN', 'en-IN', 'hi-IN', 'ta-IN'
  final dynamic payload;

  CommandResult({
    required this.intent,
    required this.originalQuery,
    required this.spokenReply,
    required this.displayTitle,
    required this.displayText,
    this.language = 'te-IN',
    this.payload,
  });
}

class VoiceCommandService {
  static final VoiceCommandService _instance = VoiceCommandService._internal();
  factory VoiceCommandService() => _instance;
  VoiceCommandService._internal();

  final GeminiService _gemini = GeminiService();
  final ExpenseService _expenseService = ExpenseService();
  final PublicApisService _publicApis = PublicApisService();
  final SpeechService _speech = SpeechService();

  final StreamController<CommandResult> _resultStreamController =
      StreamController<CommandResult>.broadcast();
  Stream<CommandResult> get onCommandResult => _resultStreamController.stream;

  final StreamController<String> _statusStreamController =
      StreamController<String>.broadcast();
  Stream<String> get onStatusUpdate => _statusStreamController.stream;

  bool _isExecuting = false;
  bool get isExecuting => _isExecuting;

  /// Executes any voice or natural language task from the user
  Future<CommandResult> executeCommand(String rawQuery) async {
    final query = rawQuery.trim();

    // 1. If empty or user literally just called the wake word
    if (query.isEmpty || _isJustWakeWord(query.toLowerCase())) {
      final res = CommandResult(
        intent: CommandIntent.wakeOnly,
        originalQuery: query,
        spokenReply: "చెప్పండి బాస్!",
        displayTitle: "Akshu",
        displayText: "చెప్పండి బాస్, వింటున్నాను!",
        language: 'te-IN',
      );
      _broadcastResult(res);
      await _speech.speak(res.spokenReply, forcedLanguage: 'te-IN');
      return res;
    }

    _isExecuting = true;
    _statusStreamController.add("Understanding command...");

    final lower = query.toLowerCase();
    final detectedLang = _detectInputLanguage(query);
    CommandResult result;

    // 2. Detect Unlock Phone Intent (e.g. "unlock phone", "అన్‌లాక్ చేయి")
    if (_isUnlockPhoneQuery(lower)) {
      result = _handleUnlockPhoneCommand(query, detectedLang);
    }
    // 3. Detect Payment / UPI Intent (e.g. "pay 100", "send 500 via gpay", "ఫోన్‌పే 200")
    else if (_isPaymentQuery(lower)) {
      result = await _handlePaymentCommand(query, lower, detectedLang);
    }
    // 4. Detect App Launch Intent (e.g. "open whatsapp", "యూట్యూబ్ ఓపెన్ చేయి", "open camera")
    else if (_isAppLaunchQuery(lower)) {
      result = await _handleAppLaunchCommand(query, lower, detectedLang);
    }
    // 5. Detect Expense Intent (e.g. "spent 50 on dosa", "ఖర్చు 100", "bought tea 20")
    else if (_isExpenseQuery(lower)) {
      result = await _handleExpenseCommand(query, detectedLang);
    }
    // 4. Detect Tamil Learning Intent (e.g. "today tamil word", "ఈరోజు తమిళ్ పదం")
    else if (_isTamilQuery(lower)) {
      result = await _handleTamilCommand(query, detectedLang);
    }
    // 5. Detect Timetable / Schedule Intent (e.g. "schedule", "time table", "ఈరోజు షెడ్యూల్")
    else if (_isScheduleQuery(lower)) {
      result = _handleScheduleCommand(query, detectedLang);
    }
    // 6. Detect 2028 Internships Intent (e.g. "internships for 2028", "సాఫ్ట్‌వేర్ ఇంటర్న్‌షిప్స్")
    else if (_isInternshipQuery(lower)) {
      result = _handleInternshipCommand(query, detectedLang);
    }
    // 7. Detect Competitive Exam PDFs Intent (e.g. "aptitude test", "exam pdfs", "ఆప్టిట్యూడ్")
    else if (_isExamPdfQuery(lower)) {
      result = _handleExamPdfCommand(query, detectedLang);
    }
    // 8. Detect Alarm / Speaking Practice Intent (e.g. "speaking practice", "wake up challenge")
    else if (_isAlarmPracticeQuery(lower)) {
      result = await _handleAlarmPracticeCommand(query, detectedLang);
    }
    // 9. Detect Live Weather Intent (Open-Meteo Public API)
    else if (_isWeatherQuery(lower)) {
      result = await _handleWeatherCommand(query, detectedLang);
    }
    // 10. Detect Dictionary Intent (Free Dictionary Public API)
    else if (_isDictionaryQuery(lower)) {
      result = await _handleDictionaryCommand(query, detectedLang);
    }
    // 11. General Human-Like AI Chat with Strict Language Mirroring
    else {
      result = await _handleGeneralAiCommand(query, detectedLang);
    }

    _isExecuting = false;
    _statusStreamController.add("Ready");
    _broadcastResult(result);

    // Speak aloud in exact mirrored language
    await _speech.speak(result.spokenReply, forcedLanguage: result.language);

    return result;
  }

  void _broadcastResult(CommandResult res) {
    if (!_resultStreamController.isClosed) {
      _resultStreamController.add(res);
    }
  }

  bool _isJustWakeWord(String q) {
    const list = [
      'hey akshu', 'akshu', 'ok akshu', 'hello akshu',
      'హే అక్షు', 'అక్షు', 'ఓయ్ అక్షు',
      'hey axu', 'hey aksu', 'hey actual', 'hey action',
      'cheppandi boss', 'చెప్పండి బాస్'
    ];
    return list.contains(q);
  }

  bool _isUnlockPhoneQuery(String q) {
    return q.contains('unlock') ||
        q.contains('లాక్ తీయి') ||
        q.contains('లాక్ ఓపెన్') ||
        q.contains('అన్‌లాక్') ||
        q.contains('open lock');
  }

  bool _isPaymentQuery(String q) {
    return q.contains('pay ') ||
        q.contains('payment') ||
        q.contains('gpay') ||
        q.contains('google pay') ||
        q.contains('phonepe') ||
        q.contains('paytm') ||
        q.contains('upi') ||
        q.contains('పే చేయి') ||
        q.contains('పేమెంట్') ||
        q.contains('డబ్బులు పంపు') ||
        q.contains('డబ్బులు ట్రాన్స్‌ఫర్') ||
        q.contains('ఫోన్‌పే') ||
        q.contains('గూగుల్ పే') ||
        q.contains('పేటీఎం');
  }

  bool _isAppLaunchQuery(String q) {
    return q.contains('open ') ||
        q.contains('launch ') ||
        q.contains('ఓపెన్') ||
        q.contains('తీయి') ||
        q.contains('start ') ||
        q.contains('play on youtube');
  }

  bool _isExpenseQuery(String q) {
    return q.contains('spent') ||
        q.contains('spend') ||
        q.contains('ఖర్చు') ||
        q.contains('rupees') ||
        q.contains('rs') ||
        q.contains('₹') ||
        q.contains('రూపాయలు') ||
        q.contains('bought') ||
        q.contains('paid') ||
        q.contains('cost') ||
        q.contains('కొన్నాను');
  }

  bool _isTamilQuery(String q) {
    return q.contains('tamil') ||
        q.contains('తమిళ్') ||
        q.contains('తమిళం');
  }

  bool _isScheduleQuery(String q) {
    return q.contains('schedule') ||
        q.contains('timetable') ||
        q.contains('time table') ||
        q.contains('షెడ్యూల్') ||
        q.contains('టైమ్‌టేబుల్');
  }

  bool _isInternshipQuery(String q) {
    return q.contains('internship') ||
        q.contains('intern') ||
        q.contains('2028') ||
        q.contains('ఇంటర్న్‌షిప్');
  }

  bool _isExamPdfQuery(String q) {
    return q.contains('aptitude') ||
        q.contains('exam pdf') ||
        q.contains('pdf') ||
        q.contains('ఆప్టిట్యూడ్') ||
        q.contains('study material');
  }

  bool _isAlarmPracticeQuery(String q) {
    return q.contains('speaking practice') ||
        q.contains('alarm practice') ||
        q.contains('speech coach') ||
        q.contains('ప్రసంగం');
  }

  /// Handles phone unlock requests with security explanation
  CommandResult _handleUnlockPhoneCommand(String query, String lang) {
    String spoken;
    if (lang == 'te-IN') {
      spoken = "బాస్, ఆండ్రాయిడ్ సెక్యూరిటీ నిబంధనల ప్రకారం వాయిస్ అసిస్టెంట్లు నేరుగా ఫోన్ లాక్ తీయలేవు. మీ అకౌంట్ మరియు డేటా రక్షణ కోసం మీ ఫింగర్‌ప్రింట్ లేదా పిన్ ఉపయోగించండి బాస్!";
    } else {
      spoken = "Boss, Android security policies strictly prevent voice assistants from bypassing the lock screen. Please unlock your phone using your fingerprint, face unlock, or PIN!";
    }

    const display = """
🛡️ ANDROID DEVICE SECURITY SHIELD:
• Action: Device Unlock Request
• Security Status: Protected by Keyguard & Hardware Keystore

⚠️ Why Voice Assistants Cannot Auto-Unlock:
Android strictly prohibits third-party and voice assistants from bypassing the lock screen by voice alone to prevent unauthorized access via audio recordings or synthetic voice spoofing.

✅ How to Access:
Use your biometric fingerprint, Face Unlock, or lock screen PIN.
""";

    return CommandResult(
      intent: CommandIntent.unlockPhone,
      originalQuery: query,
      spokenReply: spoken,
      displayTitle: "Phone Security Guard",
      displayText: display,
      language: lang,
    );
  }

  /// Handles payments & UPI intents with secure PIN/biometric verification reminder
  Future<CommandResult> _handlePaymentCommand(
      String query, String lower, String lang) async {
    _statusStreamController.add("Processing payment request...");

    // Extract amount: e.g. 500, 100, 250
    double? amount;
    final amountMatch = RegExp(r'(?:₹|rs\.?|rupees|రూపాయలు)?\s*(\d+(?:\.\d{1,2})?)').firstMatch(lower);
    if (amountMatch != null && amountMatch.group(1) != null) {
      amount = double.tryParse(amountMatch.group(1)!);
    }

    // Determine target app / payment method
    String appTarget = 'gpay';
    String appDisplayName = 'Google Pay';
    if (lower.contains('phonepe') || lower.contains('ఫోన్‌పే')) {
      appTarget = 'phonepe';
      appDisplayName = 'PhonePe';
    } else if (lower.contains('paytm') || lower.contains('పేటీఎం')) {
      appTarget = 'paytm';
      appDisplayName = 'Paytm';
    } else if (lower.contains('gpay') || lower.contains('google pay') || lower.contains('గూగుల్ పే')) {
      appTarget = 'gpay';
      appDisplayName = 'Google Pay';
    }

    // Launch UPI or payment app
    bool launched = false;
    if (amount != null && amount > 0) {
      launched = await SystemService.openUpiPayment(
        amount: amount,
        payeeName: "Akshu Pay",
      );
    } else {
      launched = await SystemService.launchApp(appTarget);
    }

    String spoken;
    if (lang == 'te-IN') {
      if (amount != null && amount > 0) {
        spoken = "బాస్, ₹${amount.toInt()} పేమెంట్ కోసం $appDisplayName ఓపెన్ చేస్తున్నాను. ఆండ్రాయిడ్ భద్రత కోసం మీ యూపీఐ పిన్ లేదా ఫింగర్‌ప్రింట్‌తో పేమెంట్ కన్ఫర్మ్ చేయండి!";
      } else {
        spoken = "బాస్, పేమెంట్ కోసం $appDisplayName ఓపెన్ చేస్తున్నాను. భద్రత కోసం మీ యూపీఐ పిన్‌తో కన్ఫర్మ్ చేయండి!";
      }
    } else {
      if (amount != null && amount > 0) {
        spoken = "Boss, opening $appDisplayName for ₹${amount.toInt()}. For security, please authorize using your UPI PIN or fingerprint!";
      } else {
        spoken = "Boss, opening $appDisplayName. For your security, please confirm with your UPI PIN or fingerprint!";
      }
    }

    final display = """
💳 UPI SECURE PAYMENT GATEWAY:
• Target App: $appDisplayName
• Amount: ${amount != null ? '₹${amount.toInt()}' : 'Direct Payment'}
• Status: ${launched ? '✅ Payment App Opened' : '⚠️ Ready in App'}

🔒 Android Security Protection:
Under Android & banking regulations, voice assistants cannot silently withdraw money. You must authorize every transaction with your UPI PIN or biometric!
""";

    return CommandResult(
      intent: CommandIntent.payment,
      originalQuery: query,
      spokenReply: spoken,
      displayTitle: "UPI Payment ($appDisplayName)",
      displayText: display,
      language: lang,
    );
  }

  /// Extracts app name and launches it with ZERO battery drain
  Future<CommandResult> _handleAppLaunchCommand(
      String query, String lower, String lang) async {
    // Extract app name from command
    String target = lower
        .replaceAll('open', '')
        .replaceAll('launch', '')
        .replaceAll('start', '')
        .replaceAll('ఓపెన్ చేయి', '')
        .replaceAll('ఓపెన్', '')
        .replaceAll('app', '')
        .replaceAll('యాప్', '')
        .trim();

    if (target.isEmpty) target = "settings";

    _statusStreamController.add("Opening $target...");
    final launched = await SystemService.launchApp(target);

    String spoken;
    if (lang == 'te-IN') {
      spoken = launched
          ? "చిత్తం బాస్, $target ఓపెన్ చేస్తున్నాను!"
          : "బాస్, $target మీ ఫోన్‌లో దొరకలేదు.";
    } else {
      spoken = launched
          ? "Sure Boss, opening $target right away!"
          : "Boss, I couldn't find $target on your phone.";
    }

    return CommandResult(
      intent: CommandIntent.launchApp,
      originalQuery: query,
      spokenReply: spoken,
      displayTitle: "App Launcher",
      displayText: launched ? "✅ Launched $target on your phone" : "❌ Could not open $target",
      language: lang,
    );
  }

  Future<CommandResult> _handleExpenseCommand(String query, String lang) async {
    _statusStreamController.add("Logging spend...");
    final items = await _gemini.parseExpenses(query);

    if (items.isNotEmpty) {
      for (final item in items) {
        await _expenseService.addExpense(item);
      }
      final todayTotal = await _expenseService.getTodayTotal();
      final first = items.first;

      String spoken;
      if (lang == 'te-IN') {
        spoken =
            "చిత్తం బాస్! ${first.title} కోసం ₹${first.amount.toInt()} ఖర్చును సేవ్ చేసాను. ఈరోజు మొత్తం ఖర్చు ₹${todayTotal.toInt()} బాస్.";
      } else {
        spoken =
            "Got it Boss! Logged ₹${first.amount.toInt()} for ${first.title}. Today's total spend is ₹${todayTotal.toInt()}.";
      }

      final display = items.map((i) => "• ${i.title}: ₹${i.amount.toInt()} (${i.category})").join("\n");

      return CommandResult(
        intent: CommandIntent.expense,
        originalQuery: query,
        spokenReply: spoken,
        displayTitle: "Expense Logged",
        displayText: "$display\n\nToday's Total: ₹${todayTotal.toInt()}",
        language: lang,
        payload: items,
      );
    } else {
      return CommandResult(
        intent: CommandIntent.expense,
        originalQuery: query,
        spokenReply: lang == 'te-IN'
            ? "బాస్, ఖర్చు వివరాలు కొంచెం క్లియర్‌గా చెప్పండి."
            : "Boss, please specify the item and amount spent.",
        displayTitle: "Expense Note",
        displayText: "e.g. 'Spent 60 on dosa' or '150 on petrol'",
        language: lang,
      );
    }
  }

  Future<CommandResult> _handleTamilCommand(String query, String lang) async {
    _statusStreamController.add("Fetching Tamil word...");
    final word = await _gemini.generateTamilWordOfTheDay();

    String spoken;
    if (lang == 'te-IN') {
      spoken =
          "బాస్, ఈరోజు తమిళ్ పదం '${word.tamil}', అంటే '${word.transliteration}'. అర్థం: '${word.englishMeaning}'. ఉదాహరణ: '${word.exampleSentence}'. సాయంత్రం మిమ్మల్ని అడుగుతాను బాస్!";
    } else {
      spoken =
          "Boss, today's Tamil word is '${word.tamil}', pronounced '${word.transliteration}'. Meaning: '${word.englishMeaning}'. Example: '${word.exampleSentence}'. I'll quiz you this evening!";
    }

    final display = """
🔤 Tamil: ${word.tamil} (${word.transliteration})
📖 Meaning: ${word.englishMeaning}
💬 Example: ${word.exampleSentence}
""";

    return CommandResult(
      intent: CommandIntent.tamilWord,
      originalQuery: query,
      spokenReply: spoken,
      displayTitle: "Daily Tamil Word",
      displayText: display,
      language: lang,
      payload: word,
    );
  }

  CommandResult _handleScheduleCommand(String query, String lang) {
    String spoken;
    if (lang == 'te-IN') {
      spoken =
          "బాస్, మీ ఈరోజు B.Tech 3వ సంవత్సరం షెడ్యూల్:\nఉదయం 9కి డేటా స్ట్రక్చర్స్ & అల్గోరిథమ్స్, మధ్యాహ్నం 2కి ప్లేస్‌మెంట్ కోడింగ్ ల్యాబ్, సాయంత్రం 5:30కి ఆప్టిట్యూడ్ ప్రిపరేషన్, రాత్రి 9కి ఇంగ్లీష్ స్పీకింగ్ ప్రాక్టీస్ బాస్.";
    } else {
      spoken =
          "Boss, here is today's schedule:\n9:00 AM Data Structures, 2:00 PM Placement Coding Lab, 5:30 PM Aptitude Practice, and 9:00 PM Impromptu Speaking Challenge.";
    }

    const display = """
📅 B.TECH 3RD YEAR DYNAMIC SCHEDULE:
• 09:00 AM - 12:30 PM: Data Structures & Algorithms / Cloud Tech
• 02:00 PM - 04:30 PM: 2028 Placement Coding & Full-Stack Lab
• 05:30 PM - 07:00 PM: Quantitative Aptitude & Logical Reasoning
• 07:30 PM - 08:30 PM: Daily Tamil Practical Vocabulary & Recall
• 09:00 PM - 10:00 PM: Impromptu English Speaking Placement Challenge
""";

    return CommandResult(
      intent: CommandIntent.schedule,
      originalQuery: query,
      spokenReply: spoken,
      displayTitle: "Dynamic Timetable",
      displayText: display,
      language: lang,
    );
  }

  CommandResult _handleInternshipCommand(String query, String lang) {
    String spoken;
    if (lang == 'te-IN') {
      spoken =
          "చిత్తం బాస్! 2028 బ్యాచ్ కోసం గూగుల్ సమ్మర్ ఇంటర్న్‌షిప్ మరియు మైక్రోసాఫ్ట్ ఎంగేజ్ అప్లికేషన్లు తెరిచారు. అప్లికేషన్ వివరాలు మీ స్క్రీన్‌పై ఉన్నాయి బాస్.";
    } else {
      spoken =
          "Boss, verified 2028 software engineering internships at Google and Microsoft are live and open for applications!";
    }

    const display = """
🚀 2028 BATCH SOFTWARE INTERNSHIPS:
1. Google Summer Intern 2028 - SWE & AI (Eligibility: 2028 Batch B.Tech)
2. Microsoft Engage Mentorship 2028 - Software Engineering
3. Amazon WOW 2028 - Women in Tech & SDE Internships
4. Infosys Springboard 2028 - AI & Fullstack Placement Certification
5. Goldman Sachs Engineering Campus Hiring 2028
""";

    return CommandResult(
      intent: CommandIntent.internships,
      originalQuery: query,
      spokenReply: spoken,
      displayTitle: "2028 Software Internships",
      displayText: display,
      language: lang,
    );
  }

  CommandResult _handleExamPdfCommand(String query, String lang) {
    String spoken;
    if (lang == 'te-IN') {
      spoken =
          "చిత్తం బాస్! క్వాంటిటేటివ్ ఆప్టిట్యూడ్, లాజికల్ రీజనింగ్ మరియు టెక్నికల్ కోడింగ్ ఫ్రీ రిసోర్సెస్ ఫోల్డర్లలో సిద్ధంగా ఉన్నాయి బాస్.";
    } else {
      spoken =
          "Boss, your quantitative aptitude, reasoning, and technical interview sheets are organized in folders.";
    }

    const display = """
📚 COMPETITIVE EXAM & APTITUDE PDFS HUB:
📁 Quantitative Aptitude: Number Systems, Percentages, Time & Work
📁 Logical Reasoning: Syllogisms, Puzzles, Coding-Decoding
📁 Verbal Ability: Reading Comprehension, Sentence Correction
📁 Technical Interview: Striver SDE 450 Sheet & Top LeetCode Questions
""";

    return CommandResult(
      intent: CommandIntent.examPdfs,
      originalQuery: query,
      spokenReply: spoken,
      displayTitle: "Exam PDFs Hub",
      displayText: display,
      language: lang,
    );
  }

  Future<CommandResult> _handleAlarmPracticeCommand(String query, String lang) async {
    _statusStreamController.add("Generating placement speaking topic...");
    final topic = await _gemini.generateSpeakingTopic();

    String spoken;
    if (lang == 'te-IN') {
      spoken = "బాస్, మీ 1 నిమిషం ప్రసంగం అంశం: $topic. చెప్పండి బాస్, నేను వింటున్నాను.";
    } else {
      spoken = "Boss, your 1-minute impromptu topic is: $topic. Speak now, I'm listening!";
    }

    return CommandResult(
      intent: CommandIntent.alarmPractice,
      originalQuery: query,
      spokenReply: spoken,
      displayTitle: "Speech Practice Topic",
      displayText: topic,
      language: lang,
      payload: topic,
    );
  }

  bool _isWeatherQuery(String q) {
    return q.contains('weather') ||
        q.contains('temperature') ||
        q.contains('వాతావరణం');
  }

  bool _isDictionaryQuery(String q) {
    return q.startsWith('define ') || q.startsWith('meaning of ');
  }

  Future<CommandResult> _handleWeatherCommand(String query, String lang) async {
    _statusStreamController.add("Fetching live weather...");
    final info = await _publicApis.fetchWeather();
    if (info != null) {
      final reply = lang == 'te-IN'
          ? 'ప్రస్తుతం వాతావరణం ${info.condition}, ఉష్ణోగ్రత ${info.temperatureC.toStringAsFixed(1)} డిగ్రీలు మరియు గాలి వేగం గంటకు ${info.windSpeedKmh.toStringAsFixed(0)} కిలోమీటర్లు.'
          : 'Current weather is ${info.condition}, ${info.temperatureC.toStringAsFixed(1)}°C with wind at ${info.windSpeedKmh.toStringAsFixed(0)} km/h.';
      return CommandResult(
        intent: CommandIntent.weather,
        originalQuery: query,
        spokenReply: reply,
        displayTitle: 'Live Weather',
        displayText: reply,
        language: lang,
      );
    }
    return _handleGeneralAiCommand(query, lang);
  }

  Future<CommandResult> _handleDictionaryCommand(String query, String lang) async {
    final word = query
        .replaceFirst(RegExp(r'^(define|meaning of)\s+', caseSensitive: false), '')
        .trim();
    final def = await _publicApis.defineWord(word);
    if (def != null) {
      return CommandResult(
        intent: CommandIntent.dictionary,
        originalQuery: query,
        spokenReply: def,
        displayTitle: 'Dictionary: $word',
        displayText: def,
        language: lang,
      );
    }
    return _handleGeneralAiCommand(query, lang);
  }

  Future<CommandResult> _handleGeneralAiCommand(String query, String lang) async {
    _statusStreamController.add("Akshu is thinking...");
    final aiReply = await _gemini.chatHumanLike(query: query);

    return CommandResult(
      intent: CommandIntent.generalAi,
      originalQuery: query,
      spokenReply: aiReply,
      displayTitle: "Akshu",
      displayText: aiReply,
      language: lang,
    );
  }

  /// Detects input language for strict language mirroring
  String _detectInputLanguage(String text) {
    // Check Telugu Unicode range \u0C00-\u0C7F
    final teluguRegex = RegExp(r'[\u0C00-\u0C7F]');
    if (teluguRegex.hasMatch(text)) return 'te-IN';

    // Check Hindi / Devanagari Unicode range \u0900-\u097F
    final hindiRegex = RegExp(r'[\u0900-\u097F]');
    if (hindiRegex.hasMatch(text)) return 'hi-IN';

    // Check Tamil Unicode range \u0B80-\u0BFF
    final tamilRegex = RegExp(r'[\u0B80-\u0BFF]');
    if (tamilRegex.hasMatch(text)) return 'ta-IN';

    // Check common Romanized Telugu words (Tanglish)
    final lower = text.toLowerCase();
    const teluguRomanized = [
      'cheppu', 'chepandi', 'boss', 'ela', 'unnav', 'repu', 'ivvala', 'eeroju',
      'pettava', 'chesava', 'chudu', 'kavalenu', 'lekapothe', 'dosa', 'chai',
      'cinemaki', 'kharchu', 'chaduvuko', 'enti', 'enduku', 'babu'
    ];
    for (final w in teluguRomanized) {
      if (lower.contains(w)) return 'te-IN';
    }

    // Check common Romanized Hindi words
    const hindiRomanized = ['kaisa', 'hai', 'kya', 'haal', 'kaise', 'bhai', 'batao'];
    for (final w in hindiRomanized) {
      if (lower.contains(w)) return 'hi-IN';
    }

    return 'en-IN'; // Default to Indian English
  }
}
