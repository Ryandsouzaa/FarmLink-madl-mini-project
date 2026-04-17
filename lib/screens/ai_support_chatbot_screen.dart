import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_theme.dart';
import '../config/app_environment.dart';

class AISupportChatbotScreen extends StatefulWidget {
  const AISupportChatbotScreen({super.key});

  @override
  State<AISupportChatbotScreen> createState() => _AISupportChatbotScreenState();
}

class _AISupportChatbotScreenState extends State<AISupportChatbotScreen> {
  final TextEditingController _msgController = TextEditingController();
  final List<Map<String, dynamic>> _messages = <Map<String, dynamic>>[];
  bool _isTyping = false;
  final ImagePicker _picker = ImagePicker();

  late GenerativeModel _model;
  ChatSession? _chatSession;

  @override
  void initState() {
    super.initState();
    _model = GenerativeModel(
      model: 'gemini-flash-latest', 
      apiKey: AppEnvironment.geminiApiKey,
      systemInstruction: Content.system('You are FarmLink Assistant, a helpful assistant. You must provide bilingual answers if the user asks. Keep responses concise.'),
    );
    _chatSession = _model.startChat();
    _messages.add({
      'role': 'model', 
      'text': 'Hello! I am your FarmLink AI Assistant. I can help answer questions in multiple languages or interpret photos of your crops. How can I help you today?'
    });
  }

  @override
  void dispose() {
    _msgController.dispose();
    super.dispose();
  }

  Future<void> _sendMessage({Uint8List? imageBytes}) async {
    final String text = _msgController.text.trim();
    if (text.isEmpty && imageBytes == null) return;

    _msgController.clear();
    
    setState(() {
      _messages.add({
        'role': 'user', 
        'text': text,
        'image': imageBytes,
      });
      _isTyping = true;
    });

    try {
      if (imageBytes != null) {
        // Send multimodal prompt
        final List<Part> parts = [
           if (text.isNotEmpty) TextPart(text) else TextPart('What is in this image?'),
           DataPart('image/jpeg', imageBytes)
        ];
        
        final GenerateContentResponse response = await _model.generateContent([
          Content.multi(parts)
        ]);

        if (response.text != null && mounted) {
           setState(() {
            _messages.add({'role': 'model', 'text': response.text});
          });
        }
      } else {
        // Text-only chat flow
         final GenerateContentResponse response = await _chatSession!.sendMessage(Content.text(text));
         if (response.text != null && mounted) {
           setState(() {
            _messages.add({'role': 'model', 'text': response.text});
          });
         }
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _messages.add({'role': 'model', 'text': 'Sorry, I am having trouble connecting right now. Ensure the Gemini Key is set.'});
        });
      }
    } finally {
      if (mounted) setState(() => _isTyping = false);
    }
  }

  Future<void> _pickImage() async {
    final XFile? file = await _picker.pickImage(source: ImageSource.gallery, imageQuality: 80);
    if (file != null) {
      final Uint8List bytes = await file.readAsBytes();
      _sendMessage(imageBytes: bytes);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('FarmLink AI Assistant'),
        backgroundColor: AppColors.white,
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: _messages.length,
              itemBuilder: (context, index) {
                final msg = _messages[index];
                final bool isUser = msg['role'] == 'user';
                
                return Align(
                  alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
                  child: Container(
                    margin: const EdgeInsets.only(bottom: 12),
                    padding: const EdgeInsets.all(12),
                    constraints: BoxConstraints(maxWidth: MediaQuery.of(context).size.width * 0.75),
                    decoration: BoxDecoration(
                      color: isUser ? AppColors.primary : const Color(0xFFF3F4F6),
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (msg['image'] != null)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: Image.memory(msg['image'], height: 150, fit: BoxFit.cover),
                            ),
                          ),
                        if (msg['text'] != null && msg['text'].toString().isNotEmpty)
                          Text(
                            msg['text'],
                            style: TextStyle(
                              color: isUser ? AppColors.white : AppColors.textDark,
                            ),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          if (_isTyping)
            const Padding(padding: EdgeInsets.all(8.0), child: CircularProgressIndicator()),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
            decoration: BoxDecoration(
              color: AppColors.white,
              border: Border(top: BorderSide(color: AppColors.inputBorder)),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.image, color: AppColors.primary),
                  onPressed: _isTyping ? null : _pickImage,
                ),
                Expanded(
                  child: TextField(
                    controller: _msgController,
                    decoration: InputDecoration(
                      hintText: 'Type your message...',
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
                      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
                    ),
                    onSubmitted: (_) => _sendMessage(),
                  ),
                ),
                IconButton(
                  icon: const Icon(Icons.send, color: AppColors.primary),
                  onPressed: _isTyping ? null : () => _sendMessage(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}