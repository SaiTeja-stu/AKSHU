import '../theme/akshu_theme.dart';
import 'package:flutter/material.dart';
import '../widgets/bento_card.dart';
import '../services/speech_service.dart';
import '../services/gemini_service.dart';

class ExamPdfsScreen extends StatefulWidget {
  const ExamPdfsScreen({super.key});

  @override
  State<ExamPdfsScreen> createState() => _ExamPdfsScreenState();
}

class _ExamPdfsScreenState extends State<ExamPdfsScreen> {
  final GeminiService _gemini = GeminiService();
  final TextEditingController _topicController = TextEditingController();
  bool _isSearching = false;

  final Map<String, List<Map<String, String>>> _folders = {
    "Aptitude": [
      {
        "title": "Quantitative Aptitude Master Guide",
        "topic": "Percentages, Profit & Loss, Time & Distance",
        "size": "4.2 MB",
        "source": "Free Placement Resource",
      },
      {
        "title": "Logical Reasoning & Puzzles Sheet",
        "topic": "Blood Relations, Syllogisms, Coding-Decoding",
        "size": "3.8 MB",
        "source": "Campus Placement Drive",
      },
      {
        "title": "Verbal Ability & Grammar Notes",
        "topic": "Sentence Correction, Reading Comprehension",
        "size": "2.5 MB",
        "source": "TCS/Infosys Aptitude Pattern",
      },
    ],
    "Technical SDE": [
      {
        "title": "Striver SDE 450 Sheet (Placement Ready)",
        "topic": "Arrays, LinkedLists, Binary Trees, Graphs, DP",
        "size": "8.1 MB",
        "source": "DSA CheatSheet",
      },
      {
        "title": "Top 100 LeetCode Questions with Solutions",
        "topic": "Two Pointers, Sliding Window, Backtracking",
        "size": "6.4 MB",
        "source": "Software Engineering Prep",
      },
      {
        "title": "Java & OOPs Interview Complete Notes",
        "topic": "Polymorphism, Multithreading, JVM Architecture",
        "size": "5.0 MB",
        "source": "Core Engineering Hub",
      },
    ],
    "CS Fundamentals": [
      {
        "title": "DBMS & SQL Placement Handbook",
        "topic": "Normalization, Indexing, ACID Properties, Joins",
        "size": "3.1 MB",
        "source": "Campus Notes",
      },
      {
        "title": "Operating Systems & Concurrency",
        "topic": "Process Scheduling, Deadlocks, Memory Management",
        "size": "4.5 MB",
        "source": "GATE / Campus SDE",
      },
      {
        "title": "Computer Networks Quick Revision",
        "topic": "OSI Model, TCP/IP, DNS, HTTP/HTTPS",
        "size": "2.9 MB",
        "source": "Engineering Hub",
      },
    ],
  };

  String _selectedCategory = "Aptitude";

  void _searchNewResources() async {
    final topic = _topicController.text.trim();
    if (topic.isEmpty) return;

    setState(() => _isSearching = true);
    final prompt = """
A B.Tech 3rd year engineering student wants free exam preparation and study material for: "$topic".
Generate 3 structured free PDF / resource titles with short sub-topic breakdowns and key formulas/notes to review.
Keep format plain text with bullet points.
""";

    final res = await _gemini.generateText(prompt: prompt);

    setState(() {
      _isSearching = false;
      _folders[_selectedCategory]?.insert(0, {
        "title": "$topic - AI Placement Notes",
        "topic": res.split("\n").take(2).join(" "),
        "size": "Generated",
        "source": "Gemini AI Free Curated Hub",
      });
    });

    if (mounted) {
      SpeechService().speak(
        "చిత్తం సార్! $topic కోసం కావాల్సిన నోట్స్ మరియు రిసోర్సెస్ సిద్ధం చేసాను.",
        forcedLanguage: 'te-IN',
      );
      _topicController.clear();
      showDialog(
        context: context,
        builder: (_) => AlertDialog(
          backgroundColor: const Color(0xFF1B1E2E),
          title: Text("$topic Notes Ready", style: TextStyle(color: AkshuColors.textPrimary)),
          content: SingleChildScrollView(
            child: Text(res, style: TextStyle(color: AkshuColors.textSecondary, height: 1.4)),
          ),
          actions: [
            TextButton(
              child: Text("Save in Folder", style: TextStyle(color: AkshuColors.secondary)),
              onPressed: () => Navigator.pop(context),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final list = _folders[_selectedCategory] ?? [];

    return Scaffold(
      backgroundColor: AkshuColors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        title: Text(
          "Competitive Exam PDFs Hub",
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: AkshuColors.textPrimary),
        ),
        actions: [
          IconButton(
            icon: Icon(Icons.volume_up, color: AkshuColors.secondary),
            onPressed: () {
              SpeechService().speak(
                "సార్, మీ ఆప్టిట్యూడ్ మరియు టెక్నికల్ కోడింగ్ ఫ్రీ మెటీరియల్స్ ఫోల్డర్లలో సిద్ధంగా ఉన్నాయి. ఏ టాపిక్ నోట్స్ కావాలన్నా అడగండి.",
                forcedLanguage: 'te-IN',
              );
            },
          ),
        ],
      ),
      body: Column(
        children: [
          // AI Resource Gatherer Input
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 12),
              decoration: BoxDecoration(
                color: const Color(0xFF1B1E2E),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: const Color(0xFF282C40)),
              ),
              child: Row(
                children: [
                  Icon(Icons.auto_awesome, color: AkshuColors.primary),
                  const SizedBox(width: 10),
                  Expanded(
                    child: TextField(
                      controller: _topicController,
                      style: TextStyle(color: AkshuColors.textPrimary),
                      decoration: InputDecoration(
                        hintText: "Ask Akshu: Gather PDFs for topic (e.g. DP, Puzzles)...",
                        hintStyle: TextStyle(color: AkshuColors.textMuted, fontSize: 13),
                        border: InputBorder.none,
                      ),
                    ),
                  ),
                  _isSearching
                      ? const SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2, color: AkshuColors.secondary),
                        )
                      : IconButton(
                          icon: Icon(Icons.search, color: AkshuColors.secondary),
                          onPressed: _searchNewResources,
                        ),
                ],
              ),
            ),
          ),

          // Folder Tabs
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: _folders.keys.map((cat) {
                final isSelected = _selectedCategory == cat;
                return Padding(
                  padding: EdgeInsets.only(right: 8.0),
                  child: ChoiceChip(
                    label: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.folder_open,
                          size: 16,
                          color: isSelected ? Colors.white : AkshuColors.textMuted,
                        ),
                        const SizedBox(width: 6),
                        Text(cat),
                      ],
                    ),
                    selected: isSelected,
                    selectedColor: AkshuColors.primary,
                    backgroundColor: const Color(0xFF161928),
                    labelStyle: TextStyle(
                      color: isSelected ? Colors.white : AkshuColors.textMuted,
                      fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                    ),
                    onSelected: (val) {
                      if (val) setState(() => _selectedCategory = cat);
                    },
                  ),
                );
              }).toList(),
            ),
          ),

          // PDF List in current folder
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.all(16),
              itemCount: list.length,
              itemBuilder: (context, idx) {
                final pdf = list[idx];
                return Padding(
                  padding: EdgeInsets.only(bottom: 12.0),
                  child: BentoCard(
                    glowColor: AkshuColors.secondary,
                    child: Row(
                      children: [
                        Container(
                          padding: EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.redAccent.withOpacity(0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Icon(Icons.picture_as_pdf, color: Colors.redAccent, size: 28),
                        ),
                        const SizedBox(width: 14),
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                pdf['title']!,
                                style: TextStyle(
                                  color: AkshuColors.textPrimary,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                ),
                              ),
                              const SizedBox(height: 3),
                              Text(
                                pdf['topic']!,
                                style: TextStyle(color: AkshuColors.textMuted, fontSize: 12),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                              const SizedBox(height: 4),
                              Row(
                                children: [
                                  Text(
                                    pdf['size']!,
                                    style: TextStyle(color: AkshuColors.secondary, fontSize: 11),
                                  ),
                                  const SizedBox(width: 8),
                                  Text("•", style: TextStyle(color: AkshuColors.textMuted)),
                                  const SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      pdf['source']!,
                                      style: TextStyle(color: AkshuColors.textMuted, fontSize: 11),
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                        IconButton(
                          icon: Icon(Icons.download_for_offline, color: AkshuColors.secondary),
                          onPressed: () {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text("Downloaded '${pdf['title']}' to $_selectedCategory folder!"),
                                backgroundColor: AkshuColors.secondary,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

