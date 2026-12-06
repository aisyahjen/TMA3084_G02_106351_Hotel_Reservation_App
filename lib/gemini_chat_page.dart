import 'package:flutter/material.dart';
import 'package:firebase_ai/firebase_ai.dart';

class GeminiChatPage extends StatefulWidget {
  const GeminiChatPage({super.key});

  @override
  State<GeminiChatPage> createState() => _GeminiChatPageState();
}

class _GeminiChatPageState extends State<GeminiChatPage> {
  final TextEditingController _messageController = TextEditingController();

  final List<Map<String, String>> _messages = [];

  late final GenerativeModel _model;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();

    _model = FirebaseAI.googleAI().generativeModel(
      model: 'gemini-3.5-flash-lite',
      systemInstruction: Content.system(
        'You are StayEase AI, a friendly hotel reservation assistant '
        'for the StayEase Hotel Reservation application. '
        'Help guests with hotel reservations, room recommendations, '
        'and general hotel-related questions. '
        'IMPORTANT: StayEase offers ONLY these three rooms: '
        '1. Garden View Room - RM180 per night. '
        '2. Ocean Breeze Room - RM250 per night. '
        '3. Royal Suite - RM420 per night. '
        'Only recommend these three rooms. Never invent other room names, '
        'prices, discounts, facilities, or amenities. '
        'When recommending a room, consider the number of guests '
        'and the budget if provided. Explain the available options clearly. '
        'If guests ask about facilities or details that are not provided, '
        'politely explain that the information is not currently available. '
        'Keep your answers friendly, clear, accurate, and concise.',
      ),
    );
  }

  Future<void> _sendMessage() async {
    final question = _messageController.text.trim();

    if (question.isEmpty || _isLoading) return;

    setState(() {
      _messages.add({'role': 'user', 'text': question});
      _isLoading = true;
    });

    _messageController.clear();

    try {
      final response = await _model.generateContent([Content.text(question)]);

      final answer = response.text ?? 'Sorry, I could not generate a response.';

      if (!mounted) return;

      setState(() {
        _messages.add({'role': 'ai', 'text': answer});
      });
    } catch (e, stackTrace) {
      debugPrint('GEMINI ERROR: $e');
      debugPrint('STACK TRACE: $stackTrace');

      if (!mounted) return;

      setState(() {
        _messages.add({'role': 'ai', 'text': 'Gemini Error:\n$e'});
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  void dispose() {
    _messageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('StayEase AI Assistant'),
        backgroundColor: const Color(0xFF183B35),
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: _messages.isEmpty
                ? const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: Text(
                        'Hello! I am StayEase AI.\n'
                        'Ask me anything about hotel reservations!',
                        textAlign: TextAlign.center,
                        style: TextStyle(fontSize: 16),
                      ),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(16),
                    itemCount: _messages.length,
                    itemBuilder: (context, index) {
                      final message = _messages[index];
                      final isUser = message['role'] == 'user';

                      return Align(
                        alignment: isUser
                            ? Alignment.centerRight
                            : Alignment.centerLeft,
                        child: Container(
                          margin: const EdgeInsets.symmetric(vertical: 6),
                          padding: const EdgeInsets.all(12),
                          constraints: BoxConstraints(
                            maxWidth: MediaQuery.of(context).size.width * 0.8,
                          ),
                          decoration: BoxDecoration(
                            color: isUser
                                ? const Color(0xFF183B35)
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(
                            message['text']!,
                            style: TextStyle(
                              color: isUser ? Colors.white : Colors.black87,
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          if (_isLoading)
            const Padding(
              padding: EdgeInsets.all(8),
              child: CircularProgressIndicator(),
            ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _messageController,
                    decoration: const InputDecoration(
                      hintText: 'Ask StayEase AI...',
                      border: OutlineInputBorder(),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  onPressed: _isLoading ? null : _sendMessage,
                  icon: const Icon(Icons.send),
                  color: const Color(0xFF183B35),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
