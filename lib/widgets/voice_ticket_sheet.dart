import 'dart:convert';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:speech_to_text/speech_recognition_result.dart';

import '../config/app_environment.dart';
import '../services/firestore_schema.dart';
import '../services/firestore_service_utils.dart';
import '../services/voice_service.dart';
import '../theme/app_theme.dart';

class VoiceTicketCreationSheet extends StatefulWidget {
  const VoiceTicketCreationSheet({super.key});

  @override
  State<VoiceTicketCreationSheet> createState() => _VoiceTicketCreationSheetState();
}

class _VoiceTicketCreationSheetState extends State<VoiceTicketCreationSheet> {
  final VoiceService _voiceService = VoiceService();
  
  String _selectedLocale = 'en_US'; // 'en_US', 'hi_IN', 'mr_IN', 'te_IN'
  String _botMessage = '';
  String _userMessage = '';
  bool _isProcessing = false;
  bool _isListening = false;
  
  final List<Map<String, String>> _conversationHistory = [];

  @override
  void initState() {
    super.initState();
    _initVoice();
  }

  Future<void> _initVoice() async {
    await _voiceService.initSpeech();
    _startBotTurn("Welcome. What issue are you facing with your crops or account today?");
  }

  @override
  void dispose() {
    _voiceService.stopListening();
    _voiceService.stopSpeaking();
    super.dispose();
  }

  Future<void> _startBotTurn(String textToSpeak) async {
    setState(() {
      _botMessage = textToSpeak;
      _userMessage = '';
      _isProcessing = false;
      _isListening = false;
    });

    _conversationHistory.add({'sender': 'assistant', 'text': textToSpeak});

    // Translate/Speak depending on locale mapping. For MVP we'll just speak the string.
    // In a real app, the first prompt should be localized.
    String localeCode = _selectedLocale.split('_').first; // 'en', 'hi', etc.
    
    // Stop any ongoing actions
    await _voiceService.stopListening();
    await _voiceService.speak(textToSpeak, localeCode);

    // After speaking, automatically start listening for the user
    // Give a small delay to let TTS finish (flutter_tts has an onComplete callback but for simplicity we use a delay or let user tap mic)
    // Actually, auto-listening can be tricky if TTS is still speaking. Let's let the user tap the mic to reply.
  }

  Future<void> _toggleListening() async {
    if (_isListening) {
      await _voiceService.stopListening();
      setState(() => _isListening = false);
      _processUserResponse();
    } else {
      await _voiceService.stopSpeaking(); // Stop bot if still talking
      setState(() {
        _isListening = true;
        _userMessage = '';
      });
      final started = await _voiceService.startListening(
        localeId: _selectedLocale,
        onResult: (String text) {
          setState(() {
            _userMessage = text;
          });
        },
      );
      if (!started) {
        setState(() => _isListening = false);
      }
    }
  }

  Future<void> _processUserResponse() async {
    if (_userMessage.trim().isEmpty) return;

    setState(() {
      _isProcessing = true;
    });

    _conversationHistory.add({'sender': 'user', 'text': _userMessage});

    final String apiKey = AppEnvironment.geminiApiKey;
    if (apiKey.isEmpty) {
      setState(() => _isProcessing = false);
      _showSnack('Gemini API key is missing.');
      return;
    }

    try {
      final GenerativeModel model = GenerativeModel(
        model: 'gemini-flash-latest',
        apiKey: apiKey,
      );

      final String conversation = _conversationHistory
          .map((payload) => '${payload['sender']}: ${payload['text']}')
          .join('\n');

      final String prompt = '''
You are FarmLink's voice support AI agent for farmers.
FarmLink is an app for farmers. 
Your goal is to collect exactly 4 pieces of information to create a support ticket:
1. Title (brief summary)
2. Description (details)
3. Category (must be one of: General, Orders, Payments, Account, Technical)
4. Priority (must be one of: Low, Medium, High, Urgent)

The conversation is entirely voice-based. 
Rule 1: Ask ONE question at a time.
Rule 2: Keep your responses EXTREMELY short (1-2 sentences max).
Rule 3: Reply in the same language the user is speaking.

Once you have gathered ALL 4 fields, you MUST NOT reply with normal text. Instead, output ONLY a valid JSON object matching exactly this structure:
{
  "ticket_ready": true,
  "title": "<Gathered Title>",
  "description": "<Gathered Description>",
  "category": "<Gathered Category>",
  "priority": "<Gathered Priority>"
}

CRITICAL: The "title" and "description" in the JSON MUST be written in the native script of the language the user is speaking (e.g., use Devanagari script for Hindi or Marathi, Telugu script for Telugu). DO NOT use English letters or Roman transliteration for these fields unless the user is speaking English. The category and priority must remain exactly as the English options provided above.

Do not wrap it in markdown code blocks, just raw JSON.

Conversation so far:
$conversation

Assistant response:
''';

      final GenerateContentResponse response = await model.generateContent([Content.text(prompt)]);
      final String replyText = response.text?.trim() ?? '';

      if (replyText.startsWith('{') && replyText.contains('ticket_ready')) {
        // Parse JSON and create ticket
        try {
          final Map<String, dynamic> data = jsonDecode(replyText);
          await _createTicket(
            title: data['title'] ?? 'Voice Ticket',
            description: data['description'] ?? '',
            category: data['category'] ?? 'General',
            priority: data['priority'] ?? 'Medium',
          );
        } catch (e) {
           _startBotTurn("I got confused while creating the ticket. Could you repeat the last detail?");
        }
      } else {
        // Just a normal conversational reply
        _startBotTurn(replyText);
      }

    } catch (e) {
      setState(() => _isProcessing = false);
      _showSnack('Error processing response.');
    }
  }

  Future<void> _createTicket({
    required String title,
    required String description,
    required String category,
    required String priority,
  }) async {
    setState(() => _isProcessing = true);
    try {
      await FirebaseFirestore.instance
          .collection(FirestoreSchema.farmerSupportTickets)
          .add(<String, dynamic>{
        FirestoreFields.uid: FirestoreServiceUtils.currentUid,
        'title': title,
        'description': description,
        'category': category,
        'priority': priority,
        'status': 'Open',
        'createdAtLabel': FirestoreServiceUtils.dateLabelFrom(DateTime.now()),
        FirestoreFields.createdAt: FieldValue.serverTimestamp(),
      });
      
      await _voiceService.speak("Your ticket has been created successfully.", _selectedLocale.split('_').first);
      
      if (!mounted) return;
      Navigator.pop(context);
      _showSnack('Ticket created successfully.');
    } catch (_) {
      setState(() => _isProcessing = false);
      _showSnack('Unable to create ticket.');
    }
  }

  void _showSnack(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(context).padding.bottom + 20),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Voice Assistant',
                style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: AppColors.textDark),
              ),
              DropdownButtonHideUnderline(
                child: DropdownButton<String>(
                  value: _selectedLocale,
                  icon: const Icon(Icons.language, size: 18, color: AppColors.primary),
                  style: const TextStyle(fontSize: 14, color: AppColors.textDark, fontWeight: FontWeight.w600),
                  onChanged: (String? newValue) {
                    if (newValue != null) {
                      setState(() => _selectedLocale = newValue);
                    }
                  },
                  items: const <DropdownMenuItem<String>>[
                    DropdownMenuItem(value: 'en_US', child: Text('EN')),
                    DropdownMenuItem(value: 'hi_IN', child: Text('HI')),
                    DropdownMenuItem(value: 'mr_IN', child: Text('MR')),
                    DropdownMenuItem(value: 'te_IN', child: Text('TE')),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          
          // Bot Message
          Container(
            padding: const EdgeInsets.all(16),
            width: double.infinity,
            decoration: BoxDecoration(
              color: const Color(0xFFF3F4F6),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              _isProcessing ? "Thinking..." : _botMessage,
              style: const TextStyle(fontSize: 16, color: AppColors.textDark, height: 1.4),
              textAlign: TextAlign.center,
            ),
          ),
          
          const SizedBox(height: 24),

          // User Message
          if (_userMessage.isNotEmpty)
             Text(
              '"$_userMessage"',
              style: const TextStyle(fontSize: 15, color: AppColors.textGrey, fontStyle: FontStyle.italic),
              textAlign: TextAlign.center,
            ),
          
          const SizedBox(height: 32),

          // Mic Button
          GestureDetector(
            onTap: _isProcessing ? null : _toggleListening,
            child: AnimatedContainer(
              duration: const Duration(milliseconds: 300),
              width: _isListening ? 80 : 64,
              height: _isListening ? 80 : 64,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: _isProcessing 
                  ? AppColors.cardBorder 
                  : (_isListening ? Colors.redAccent : AppColors.primary),
                boxShadow: _isListening 
                  ? [BoxShadow(color: Colors.redAccent.withOpacity(0.4), blurRadius: 20, spreadRadius: 10)]
                  : [],
              ),
              child: Icon(
                _isListening ? Icons.stop : Icons.mic,
                color: Colors.white,
                size: 32,
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            _isProcessing 
                ? "Processing..." 
                : (_isListening ? "Tap to stop" : "Tap to speak"),
            style: const TextStyle(color: AppColors.textGrey, fontSize: 13),
          )
        ],
      ),
    );
  }
}
