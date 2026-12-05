import '../theme/akshu_theme.dart';
import 'package:flutter/material.dart';
import '../services/expense_service.dart';
import '../services/gemini_service.dart';
import '../services/speech_service.dart';
import '../models/expense_item.dart';

class ExpenseScreen extends StatefulWidget {
  const ExpenseScreen({super.key});

  @override
  State<ExpenseScreen> createState() => _ExpenseScreenState();
}

class _ExpenseScreenState extends State<ExpenseScreen> {
  final ExpenseService _expenseService = ExpenseService();
  final GeminiService _geminiService = GeminiService();
  final SpeechService _speechService = SpeechService();
  final TextEditingController _textController = TextEditingController();

  List<ExpenseItem> _todayExpenses = [];
  double _todayTotal = 0.0;
  bool _isLoading = true;
  bool _isProcessing = false;

  @override
  void initState() {
    super.initState();
    _loadExpenses();
  }

  Future<void> _loadExpenses() async {
    final list = await _expenseService.getTodayExpenses();
    final total = await _expenseService.getTodayTotal();
    if (mounted) {
      setState(() {
        _todayExpenses = list;
        _todayTotal = total;
        _isLoading = false;
      });
    }
  }

  Future<void> _processExpenseInput(String text) async {
    if (text.trim().isEmpty) return;

    setState(() => _isProcessing = true);
    final items = await _geminiService.parseExpenses(text);

    for (final item in items) {
      await _expenseService.addExpense(item);
    }

    _textController.clear();
    await _loadExpenses();

    if (mounted) {
      setState(() => _isProcessing = false);
      final count = items.length;
      final msg = count > 0
          ? "Logged $count expense${count > 1 ? 's' : ''} successfully!"
          : "Could not detect amount. Try saying 'Spent 50 on snacks'";
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(msg), backgroundColor: AkshuColors.primary),
      );
    }
  }

  void _recordVoiceExpense() async {
    await _speechService.initSpeech();
    if (_speechService.isListening) {
      await _speechService.stopListening();
      setState(() {});
    } else {
      await _speechService.startListening(
        onResult: (words) {
          _textController.text = words;
          setState(() {});
        },
      );
      setState(() {});
    }
  }

  Color _getCategoryColor(String cat) {
    switch (cat.toLowerCase()) {
      case 'food':
        return Colors.orangeAccent;
      case 'travel':
        return Colors.blueAccent;
      case 'college':
        return Colors.purpleAccent;
      case 'entertainment':
        return Colors.pinkAccent;
      case 'shopping':
        return Colors.greenAccent;
      default:
        return AkshuColors.secondary;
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
          "AI Expense Tracker",
          style: TextStyle(fontWeight: FontWeight.bold, color: AkshuColors.textPrimary),
        ),
      ),
      body: _isLoading
          ? Center(child: CircularProgressIndicator(color: AkshuColors.primary))
          : Column(
              children: [
                // Daily Spend Summary Card
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      gradient: const LinearGradient(
                        colors: [AkshuColors.primary, Color(0xFFa29bfe)],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          "TODAY'S TOTAL SPEND",
                          style: TextStyle(
                            color: AkshuColors.textSecondary,
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 1.1,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          "₹ ${_todayTotal.toStringAsFixed(2)}",
                          style: TextStyle(
                            color: AkshuColors.textPrimary,
                            fontSize: 32,
                            fontWeight: FontWeight.w900,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // Natural Language Input Box
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 8.0),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 14, vertical: 6),
                    decoration: BoxDecoration(
                      color: const Color(0xFF1B1E2E),
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: const Color(0xFF333852)),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: TextField(
                            controller: _textController,
                            style: TextStyle(color: AkshuColors.textPrimary),
                            decoration: InputDecoration(
                              hintText: "Say or type: 'spent 60 on chai, 150 on petrol'",
                              hintStyle: TextStyle(color: AkshuColors.textMuted, fontSize: 13),
                              border: InputBorder.none,
                            ),
                            onSubmitted: _processExpenseInput,
                          ),
                        ),
                        IconButton(
                          icon: Icon(
                            _speechService.isListening ? Icons.mic : Icons.mic_none,
                            color: _speechService.isListening
                                ? Colors.redAccent
                                : AkshuColors.secondary,
                          ),
                          onPressed: _recordVoiceExpense,
                        ),
                        IconButton(
                          icon: _isProcessing
                              ? const SizedBox(
                                  width: 20,
                                  height: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: AkshuColors.primary,
                                  ),
                                )
                              : Icon(Icons.send, color: AkshuColors.primary),
                          onPressed: () => _processExpenseInput(_textController.text),
                        ),
                      ],
                    ),
                  ),
                ),

                // Expense List Header
                Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20.0, vertical: 12.0),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: Text(
                      "TODAY'S TRANSACTIONS",
                      style: TextStyle(
                        color: AkshuColors.textMuted,
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1.1,
                      ),
                    ),
                  ),
                ),

                // Transactions List
                Expanded(
                  child: _todayExpenses.isEmpty
                      ? Center(
                          child: Text(
                            "No expenses logged today!\nSpeak or type above to add.",
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AkshuColors.textMuted, fontSize: 14),
                          ),
                        )
                      : ListView.builder(
                          padding: EdgeInsets.symmetric(horizontal: 20),
                          itemCount: _todayExpenses.length,
                          itemBuilder: (context, index) {
                            final item = _todayExpenses[index];
                            final color = _getCategoryColor(item.category);
                            return Dismissible(
                              key: Key(item.id.toString()),
                              direction: DismissDirection.endToStart,
                              background: Container(
                                alignment: Alignment.centerRight,
                                padding: EdgeInsets.only(right: 20),
                                decoration: BoxDecoration(
                                  color: Colors.redAccent,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Icon(Icons.delete, color: AkshuColors.textPrimary),
                              ),
                              onDismissed: (_) async {
                                if (item.id != null) {
                                  await _expenseService.deleteExpense(item.id!);
                                  _loadExpenses();
                                }
                              },
                              child: Container(
                                margin: EdgeInsets.only(bottom: 10),
                                padding: EdgeInsets.all(14),
                                decoration: BoxDecoration(
                                  color: const Color(0xFF161928),
                                  borderRadius: BorderRadius.circular(14),
                                  border: Border.all(color: const Color(0xFF282C40)),
                                ),
                                child: Row(
                                  children: [
                                    Container(
                                      padding: EdgeInsets.all(10),
                                      decoration: BoxDecoration(
                                        color: color.withOpacity(0.15),
                                        borderRadius: BorderRadius.circular(10),
                                      ),
                                      child: Icon(Icons.receipt_long, color: color, size: 20),
                                    ),
                                    const SizedBox(width: 14),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            item.title,
                                            style: TextStyle(
                                              color: AkshuColors.textPrimary,
                                              fontWeight: FontWeight.bold,
                                              fontSize: 15,
                                            ),
                                          ),
                                          const SizedBox(height: 2),
                                          Text(
                                            item.category,
                                            style: TextStyle(color: color, fontSize: 12),
                                          ),
                                        ],
                                      ),
                                    ),
                                    Text(
                                      "₹ ${item.amount.toStringAsFixed(2)}",
                                      style: TextStyle(
                                        color: AkshuColors.textPrimary,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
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

