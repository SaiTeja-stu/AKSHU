import '../theme/akshu_theme.dart';
import 'package:flutter/material.dart';
import '../models/chat_message.dart';
import '../services/gemini_service.dart';
import '../services/speech_service.dart';

class AiChatScreen extends StatefulWidget {
  const AiChatScreen({super.key});

  @override
  State<AiChatScreen> createState() => _AiChatScreenState();
}

class _AiChatScreenState extends State<AiChatScreen> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final GeminiService _geminiService = GeminiService();
  final SpeechService _speechService = SpeechService();

  final List<ChatMessage> _messages = [
    ChatMessage(
      id: 'welcome',
      sender: 'ai',
      text: "Namaste! I am Akshu, your personal AI assistant. "
          "Ask me anything, practice speaking, manage your schedule, or give commands in Telugu or English!",
      timestamp: DateTime.now(),
    ),
  ];

  bool _isTyping = false;

  @override
  void initState() {
    super.initState();
    _speechService.initSpeech();
  }

  void _sendMessage([String? voiceText]) async {
    final text = voiceText ?? _controller.text.trim();
    if (text.isEmpty) return;

    final userMsg = ChatMessage(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      sender: 'user',
      text: text,
      timestamp: DateTime.now(),
    );

    setState(() {
      _messages.add(userMsg);
      _isTyping = true;
    });

    _controller.clear();
    _scrollToBottom();

    // System instruction to act like Bixby/Gemini for a college student
    const systemPrompt = """
You are Akshu, a versatile, smart, and friendly personal AI assistant (like Gemini and Bixby combined).
The user is a B.Tech 3rd year engineering student preparing for campus placements, technical interviews, and personal growth.
- If the user talks to you in Telugu (or uses Telugu script/Telugu transliteration like "ela unnav"), respond primarily in helpful, friendly Telugu script with English clarity.
- If the user talks in English, respond in clear, energetic English.
- Be concise, direct, helpful, and motivating.
""";

    final aiReply = await _geminiService.generateText(
      prompt: text,
      systemInstruction: systemPrompt,
    );

    final aiMsg = ChatMessage(
      id: (DateTime.now().millisecondsSinceEpoch + 1).toString(),
      sender: 'ai',
      text: aiReply,
      timestamp: DateTime.now(),
    );

    if (mounted) {
      setState(() {
        _messages.add(aiMsg);
        _isTyping = false;
      });
      _scrollToBottom();

      // Read AI reply aloud
      await _speechService.speak(aiReply);
    }
  }

  void _listenVoice() async {
    if (_speechService.isListening) {
      await _speechService.stopListening();
      setState(() {});
    } else {
      await _speechService.startListening(
        onResult: (text) {
          _controller.text = text;
          setState(() {});
        },
      );
      setState(() {});
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AkshuColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Row(
          children: [
            CircleAvatar(
              radius: 16,
              backgroundColor: AkshuColors.primary,
              child: Icon(Icons.auto_awesome, color: AkshuColors.textPrimary, size: 18),
            ),
            SizedBox(width: 10),
            Text(
              "Akshu Assistant",
              style: TextStyle(fontWeight: FontWeight.bold, color: AkshuColors.textPrimary),
            ),
          ],
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                return Align(
                  alignment: msg.isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: EdgeInsets.only(bottom: 12),
                    constraints: BoxConstraints(
                      maxWidth: MediaQuery.of(context).size.width * 0.8,
                    ),
                    padding: EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: msg.isUser
                          ? AkshuColors.primary
                          : const Color(0xFF1E2337),
                      borderRadius: BorderRadius.only(
                        topLeft: const Radius.circular(16),
                        topRight: const Radius.circular(16),
                        bottomLeft: Radius.circular(msg.isUser ? 16 : 4),
                        bottomRight: Radius.circular(msg.isUser ? 4 : 16),
                      ),
                      border: msg.isUser
                          ? null
                          : Border.all(color: const Color(0xFF282C40)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          msg.text,
                          style: TextStyle(
                            color: AkshuColors.textPrimary,
                            fontSize: 15,
                            height: 1.4,
                          ),
                        ),
                        if (!msg.isUser) ...[
                          const SizedBox(height: 6),
                          Align(
                            alignment: Alignment.centerRight,
                            child: InkWell(
                              child: Icon(
                                Icons.volume_up,
                                color: AkshuColors.secondary,
                                size: 18,
                              ),
                              onTap: () => _speechService.speak(msg.text),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isTyping)
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Text(
                  "Akshu is thinking...",
                  style: TextStyle(color: AkshuColors.secondary, fontSize: 12),
                ),
              ),
            ),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 12, vertical: 10),
            color: const Color(0xFF161928),
            child: SafeArea(
              child: Row(
                children: [
                  IconButton(
                    icon: Icon(
                      _speechService.isListening ? Icons.mic : Icons.mic_none,
                      color: _speechService.isListening
                          ? Colors.redAccent
                          : AkshuColors.secondary,
                    ),
                    onPressed: _listenVoice,
                  ),
                  Expanded(
                    child: TextField(
                      controller: _controller,
                      style: TextStyle(color: AkshuColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: "Ask anything or talk in Telugu/English...",
                        hintStyle: TextStyle(color: AkshuColors.textMuted, fontSize: 14),
                        border: InputBorder.none,
                      ),
                      onSubmitted: (_) => _sendMessage(),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.send, color: AkshuColors.primary),
                    onPressed: () => _sendMessage(),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

