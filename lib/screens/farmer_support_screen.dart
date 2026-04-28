import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import 'package:flutter/material.dart';
import 'package:google_generative_ai/google_generative_ai.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';
import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:url_launcher/url_launcher.dart';

import '../config/app_environment.dart';
import '../models/farmer_support.dart';
import '../services/farmer_support_service_factory.dart';
import '../services/firestore_schema.dart';
import '../services/firestore_service_utils.dart';
import '../state/farmer_support_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/voice_ticket_sheet.dart';

class FarmerSupportScreen extends StatefulWidget {
  const FarmerSupportScreen({super.key});

  static const String routeName = '/farmer-support';

  @override
  State<FarmerSupportScreen> createState() => _FarmerSupportScreenState();
}

class _FarmerSupportScreenState extends State<FarmerSupportScreen>
    with SingleTickerProviderStateMixin {
  late final FarmerSupportController _controller;
  late final TabController _tabController;
  late final TextEditingController _chatController;
  late final TextEditingController _ticketTitleController;
  late final TextEditingController _ticketDescriptionController;
  late final stt.SpeechToText _speech;

  final ImagePicker _imagePicker = ImagePicker();
  final ScrollController _chatScrollController = ScrollController();

  String _selectedLocale = 'en_US'; // 'en_US', 'hi_IN', 'mr_IN', 'te_IN'

  bool _isListening = false;
  bool _isSendingChat = false;
  bool _isCreatingTicket = false;
  Uint8List? _chatAttachmentBytes;
  String? _chatAttachmentName;

  static const String _supportPhone = '9321638187';
  static const String _supportEmail = 'ryandsouza268@gmail.com';

  @override
  void initState() {
    super.initState();
    _controller = FarmerSupportController(
      supportService: buildFarmerSupportService(),
    );
    _tabController = TabController(length: 3, vsync: this);
    _chatController = TextEditingController();
    _ticketTitleController = TextEditingController();
    _ticketDescriptionController = TextEditingController();
    _speech = stt.SpeechToText();
    _controller.loadSupportData();
    _initializeSpeech();
  }

  @override
  void dispose() {
    _controller.dispose();
    _tabController.dispose();
    _chatController.dispose();
    _ticketTitleController.dispose();
    _ticketDescriptionController.dispose();
    _chatScrollController.dispose();
    super.dispose();
  }

  Future<void> _initializeSpeech() async {
    try {
      await _speech.initialize();
    } catch (_) {
      // Voice remains optional.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        elevation: 0,
        titleSpacing: 0,
        backgroundColor: AppColors.white,
        surfaceTintColor: Colors.transparent,
        leading: IconButton(
          onPressed: () => Navigator.pop(context),
          icon: const Icon(Icons.arrow_back, color: AppColors.textDark),
        ),
        title: const Text(
          'Help Center',
          style: TextStyle(
            color: AppColors.textDark,
            fontWeight: FontWeight.w700,
            fontSize: 20,
          ),
        ),
        actions: <Widget>[
          IconButton(
            onPressed: () {
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(content: Text('Search is available inside guides.')),
              );
            },
            icon: const Icon(Icons.search, color: AppColors.textDark),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: AppColors.primary,
          labelColor: AppColors.primary,
          unselectedLabelColor: AppColors.textGrey,
          dividerColor: AppColors.inputBorder,
          tabs: const <Widget>[
            Tab(text: 'Help'),
            Tab(text: 'Chat'),
            Tab(text: 'Tickets'),
          ],
        ),
      ),
      body: Container(
        decoration: appBackground,
        child: SafeArea(
          top: false,
          child: AnimatedBuilder(
            animation: _controller,
            builder: (BuildContext context, Widget? child) {
              final FarmerSupportData? data = _controller.supportData;

              return TabBarView(
                controller: _tabController,
                children: <Widget>[
                  _buildHelpTab(data),
                  _buildChatTab(),
                  _buildTicketsTab(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Widget _buildHelpTab(FarmerSupportData? data) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (_controller.isLoading && data == null)
            const _SupportStatusCard(
              title: 'Loading help center...',
              message: 'Please wait while we fetch support options.',
              showLoader: true,
            )
          else if (_controller.errorMessage != null && data == null)
            _SupportStatusCard(
              title: 'Unable to load support',
              message: _controller.errorMessage!,
              actionLabel: 'Retry',
              onAction: _controller.loadSupportData,
            )
          else if (data != null) ...<Widget>[
            Text(
              data.heading,
              style: const TextStyle(
                fontSize: 30,
                fontWeight: FontWeight.w800,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              data.subheading,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textGrey,
                height: 1.3,
              ),
            ),
            const SizedBox(height: 14),
            ...data.options.map((FarmerHelpOption option) {
              final bool loading = _controller.isActionInFlight(
                'help:${option.type.name}',
              );
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: _HelpOptionCard(
                  icon: _optionIcon(option.type),
                  iconBackground: _optionBackground(option.type),
                  title: option.title,
                  description: option.description,
                  actionLabel: option.actionLabel,
                  actionColor: _optionActionColor(option.type),
                  loading: loading,
                  onTap: () => _runHelpOption(option.type),
                ),
              );
            }),
            const SizedBox(height: 12),
            const Text(
              'FAQs & Guides',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textGrey,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 8),
            ..._faqEntries.map(
              (Map<String, String> faq) => Padding(
                padding: const EdgeInsets.only(bottom: 8),
                child: _FaqCard(
                  question: faq['question'] ?? '',
                  answer: faq['answer'] ?? '',
                  onTap: () => _showFaqDetail(
                    faq['question'] ?? '',
                    faq['answer'] ?? '',
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            const Text(
              'Quick Actions',
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: AppColors.textGrey,
                letterSpacing: 0.4,
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: <Widget>[
                Expanded(
                  child: _QuickActionButton(
                    icon: Icons.call,
                    label: 'Call',
                    loading: false,
                    onTap: _callSupport,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: _QuickActionButton(
                    icon: Icons.email,
                    label: 'Email',
                    loading: false,
                    onTap: _emailSupport,
                  ),
                ),
              ],
            ),
          ] else
            const _SupportStatusCard(
              title: 'No support content',
              message: 'Support options are currently unavailable.',
            ),
        ],
      ),
    );
  }

  Widget _buildChatTab() {
    final String uid = FirestoreServiceUtils.currentUid;

    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {
        return SizedBox(
          height: constraints.maxHeight.floorToDouble(),
          child: Column(
            children: <Widget>[
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: Text(
                        'Gemini Support Chat',
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textDark,
                        ),
                      ),
                    ),
                    TextButton(
                      onPressed: () => _tabController.animateTo(2),
                      child: const Text('Create Ticket'),
                    ),
                  ],
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Row(
                  children: [
                    const Expanded(
                      child: _SupportStatusCard(
                        title: 'Multilingual help',
                        message: 'Ask in English, Hindi, or your preferred language. You can also attach voice or an image.',
                      ),
                    ),
                    const SizedBox(width: 8),
                    Container(
                      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      decoration: BoxDecoration(
                        color: AppColors.white,
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(color: AppColors.inputBorder),
                      ),
                      child: DropdownButtonHideUnderline(
                        child: DropdownButton<String>(
                          value: _selectedLocale,
                          icon: const Padding(
                            padding: EdgeInsets.only(left: 4),
                            child: Icon(Icons.language, size: 18, color: AppColors.primary),
                          ),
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
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: FirebaseFirestore.instance
                      .collection(FirestoreSchema.chatHistory)
                      .where(FirestoreFields.uid, isEqualTo: uid)
                      .snapshots(),
                  builder: (
                    BuildContext context,
                    AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
                  ) {
                    if (snapshot.hasError) {
                      return Center(
                        child: Text(
                          'Unable to load chat history.',
                          style: const TextStyle(color: AppColors.textGrey),
                        ),
                      );
                    }

                    List<QueryDocumentSnapshot<Map<String, dynamic>>> docs =
                        snapshot.data?.docs ?? <QueryDocumentSnapshot<Map<String, dynamic>>>[];

                    if (snapshot.connectionState == ConnectionState.waiting && docs.isEmpty) {
                      return const Center(child: CircularProgressIndicator());
                    }

                    docs.sort((a, b) {
                      final tsA = a.data()[FirestoreFields.createdAt] as Timestamp?;
                      final tsB = b.data()[FirestoreFields.createdAt] as Timestamp?;
                      if (tsA == null && tsB == null) return 0;
                      if (tsA == null) return -1;
                      if (tsB == null) return 1;
                      return tsA.compareTo(tsB);
                    });

                    if (docs.isEmpty) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.symmetric(horizontal: 28),
                          child: Text(
                            'Start a chat with Gemini support. Attach voice or an image if needed.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: AppColors.textGrey),
                          ),
                        ),
                      );
                    }

                    return ListView.separated(
                      controller: _chatScrollController,
                      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                      itemBuilder: (BuildContext context, int index) {
                        final Map<String, dynamic> data = docs[index].data();
                        final bool isUser =
                            FirestoreServiceUtils.asString(data['sender']) == 'user';
                        return _ChatBubble(
                          isUser: isUser,
                          message: FirestoreServiceUtils.asString(data['text']) ?? '',
                          attachmentUrl:
                              FirestoreServiceUtils.asString(data['attachmentUrl']),
                          timeLabel:
                              FirestoreServiceUtils.asString(data['timeLabel']) ?? '',
                        );
                      },
                      separatorBuilder: (_, __) => const SizedBox(height: 8),
                      itemCount: docs.length,
                    );
                  },
                ),
              ),
              if (_chatAttachmentBytes != null)
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
                  child: _AttachmentPreview(
                    bytes: _chatAttachmentBytes!,
                    label: _chatAttachmentName ?? 'Selected image',
                    onRemove: _clearChatAttachment,
                  ),
                ),
              SafeArea(
                top: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                  child: _ChatComposer(
                    controller: _chatController,
                    isSending: _isSendingChat,
                    isListening: _isListening,
                    onSend: _sendChatMessage,
                    onMicTap: _toggleVoiceInput,
                    onAttachTap: _pickChatImage,
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildTicketsTab() {
    final String uid = FirestoreServiceUtils.currentUid;

    return Column(
      children: <Widget>[
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
          child: Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  'My Tickets',
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              ElevatedButton.icon(
                onPressed: _showCreateTicketSheet,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Create Ticket'),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: _SupportStatusCard(
            title: 'Need a human?',
            message:
                'Create a ticket for payment, app, order, or account issues. Tickets are saved and tracked in Firestore.',
          ),
        ),
        const SizedBox(height: 10),
        Expanded(
          child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: FirebaseFirestore.instance
                .collection(FirestoreSchema.farmerSupportTickets)
                .where(FirestoreFields.uid, isEqualTo: uid)
                .snapshots(),
            builder: (
              BuildContext context,
              AsyncSnapshot<QuerySnapshot<Map<String, dynamic>>> snapshot,
            ) {
              if (snapshot.hasError) {
                return Center(
                  child: Text(
                    'Unable to load tickets.',
                    style: const TextStyle(color: AppColors.textGrey),
                  ),
                );
              }

              List<QueryDocumentSnapshot<Map<String, dynamic>>> docs =
                  snapshot.data?.docs ?? <QueryDocumentSnapshot<Map<String, dynamic>>>[];

              if (snapshot.connectionState == ConnectionState.waiting && docs.isEmpty) {
                return const Center(child: CircularProgressIndicator());
              }

              docs.sort((a, b) {
                final tsA = a.data()[FirestoreFields.createdAt] as Timestamp?;
                final tsB = b.data()[FirestoreFields.createdAt] as Timestamp?;
                if (tsA == null && tsB == null) return 0;
                if (tsB == null) return -1;
                if (tsA == null) return 1;
                return tsB.compareTo(tsA);
              });

              if (docs.isEmpty) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 28),
                    child: Text(
                      'No tickets yet. Create one if you need direct support.',
                      textAlign: TextAlign.center,
                      style: TextStyle(color: AppColors.textGrey),
                    ),
                  ),
                );
              }

              return ListView.separated(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                itemBuilder: (BuildContext context, int index) {
                  final Map<String, dynamic> data = docs[index].data();
                  return _TicketCard(
                    title: FirestoreServiceUtils.asString(data['title']) ?? 'Untitled ticket',
                    category: FirestoreServiceUtils.asString(data['category']) ?? 'General',
                    priority: FirestoreServiceUtils.asString(data['priority']) ?? 'Medium',
                    status: FirestoreServiceUtils.asString(data['status']) ?? 'Open',
                    description:
                        FirestoreServiceUtils.asString(data['description']) ?? '',
                    createdAt:
                        FirestoreServiceUtils.asString(data['createdAtLabel']) ??
                        FirestoreServiceUtils.asString(data['createdAt']) ??
                        'Recently',
                  );
                },
                separatorBuilder: (_, __) => const SizedBox(height: 10),
                itemCount: docs.length,
              );
            },
          ),
        ),
      ],
    );
  }

  Future<void> _runHelpOption(FarmerHelpOptionType type) async {
    if (type == FarmerHelpOptionType.faqsGuides) {
      _tabController.animateTo(0);
    }

    if (type == FarmerHelpOptionType.chatSupport) {
      _tabController.animateTo(1);
    }

    if (type == FarmerHelpOptionType.reportIssue) {
      await _showCreateTicketSheet();
    }

    final String? message = await _controller.runHelpOption(type);

    if (!mounted) {
      return;
    }

    if (message != null) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    _showSnack('Unable to complete this action. Please try again.');
  }

  Future<void> _callSupport() async {
    final Uri uri = Uri(scheme: 'tel', path: _supportPhone);
    final bool launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!mounted) {
      return;
    }

    if (!launched) {
      _showSnack('Could not open phone app.');
      return;
    }

    await _controller.runQuickAction(FarmerQuickActionType.contactSupport);
  }

  Future<void> _emailSupport() async {
    final Uri uri = Uri(
      scheme: 'mailto',
      path: _supportEmail,
      queryParameters: <String, String>{
        'subject': 'FarmLink Support Request',
      },
    );
    final bool launched = await launchUrl(uri, mode: LaunchMode.externalApplication);

    if (!mounted) {
      return;
    }

    if (!launched) {
      _showSnack('Could not open email app.');
      return;
    }

    await _controller.runQuickAction(FarmerQuickActionType.emailSupport);
  }

  Future<void> _pickChatImage() async {
    final XFile? image = await _imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 88,
    );

    if (!mounted || image == null) {
      return;
    }

    final Uint8List bytes = await image.readAsBytes();
    setState(() {
      _chatAttachmentBytes = bytes;
      _chatAttachmentName = image.name;
    });
  }

  Future<void> _toggleVoiceInput() async {
    if (_isListening) {
      await _speech.stop();
      if (!mounted) {
        return;
      }
      setState(() => _isListening = false);
      return;
    }

    final bool available = await _speech.initialize();
    if (!available) {
      _showSnack('Voice input is not available on this device.');
      return;
    }

    if (!mounted) {
      return;
    }

    setState(() => _isListening = true);
    await _speech.listen(
      localeId: 'en_US',
      listenMode: stt.ListenMode.confirmation,
      onResult: (dynamic result) {
        if (!mounted) {
          return;
        }
        setState(() {
          _chatController.text = result.recognizedWords as String? ?? '';
          _chatController.selection = TextSelection.fromPosition(
            TextPosition(offset: _chatController.text.length),
          );
          if (result.finalResult == true) {
            _isListening = false;
          }
        });
      },
    );
  }

  Future<void> _sendChatMessage() async {
    final String message = _chatController.text.trim();
    final Uint8List? attachmentBytes = _chatAttachmentBytes;

    if (message.isEmpty && attachmentBytes == null) {
      return;
    }

    final String uid = FirestoreServiceUtils.currentUid;
    final CollectionReference<Map<String, dynamic>> collection = FirebaseFirestore.instance
        .collection(FirestoreSchema.chatHistory);

    setState(() => _isSendingChat = true);

    try {
      final String? attachmentUrl = attachmentBytes == null
          ? null
          : await _uploadChatImage(uid, attachmentBytes);

      await collection.add(<String, dynamic>{
        FirestoreFields.uid: uid,
        'kind': 'chat',
        'sender': 'user',
        'text': message,
        'attachmentUrl': attachmentUrl,
        'timeLabel': FirestoreServiceUtils.dateLabelFrom(DateTime.now()),
        FirestoreFields.createdAt: FieldValue.serverTimestamp(),
      });

      final List<_ChatMessagePayload> history = await _loadRecentChatHistory();
      final String assistantReply = await _generateGeminiReply(
        message: message,
        attachmentBytes: attachmentBytes,
        history: history,
      );

      await collection.add(<String, dynamic>{
        FirestoreFields.uid: uid,
        'kind': 'chat',
        'sender': 'assistant',
        'text': assistantReply,
        'attachmentUrl': null,
        'timeLabel': FirestoreServiceUtils.dateLabelFrom(DateTime.now()),
        FirestoreFields.createdAt: FieldValue.serverTimestamp(),
      });

      if (!mounted) {
        return;
      }

      setState(() {
        _chatController.clear();
        _chatAttachmentBytes = null;
        _chatAttachmentName = null;
      });
    } catch (_) {
      if (mounted) {
        _showSnack('Unable to send support message.');
      }
    } finally {
      if (mounted) {
        setState(() => _isSendingChat = false);
      }
    }
  }

  Future<void> _showCreateTicketSheet() async {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Text(
                'How would you like to create a ticket?',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 20),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFD1FAE5),
                  child: Icon(Icons.mic, color: AppColors.primary),
                ),
                title: const Text('Voice Assistant', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Speak naturally to our AI to lodge your issue.'),
                onTap: () {
                  Navigator.pop(context);
                  _showVoiceCreateTicketSheet();
                },
              ),
              const Divider(),
              ListTile(
                leading: const CircleAvatar(
                  backgroundColor: Color(0xFFDBEAFE),
                  child: Icon(Icons.edit_document, color: Color(0xFF2563EB)),
                ),
                title: const Text('Manual Form', style: TextStyle(fontWeight: FontWeight.bold)),
                subtitle: const Text('Fill out a traditional form.'),
                onTap: () {
                  Navigator.pop(context);
                  _showManualCreateTicketSheet();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Future<void> _showVoiceCreateTicketSheet() async {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext context) {
        return const VoiceTicketCreationSheet();
      },
    );
  }

  Future<void> _showManualCreateTicketSheet() async {
    final TextEditingController titleController = TextEditingController();
    final TextEditingController descriptionController = TextEditingController();
    String category = 'General';
    String priority = 'Medium';

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (BuildContext sheetContext) {
        return StatefulBuilder(
          builder: (BuildContext context, void Function(VoidCallback fn) setSheetState) {
            return Padding(
              padding: EdgeInsets.only(
                bottom: MediaQuery.of(context).viewInsets.bottom,
              ),
              child: Container(
                decoration: const BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                ),
                padding: const EdgeInsets.fromLTRB(16, 14, 16, 16),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    const Center(
                      child: SizedBox(
                        width: 42,
                        child: Divider(thickness: 3),
                      ),
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'Create Ticket',
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Log your issue so the support team can follow up.',
                      style: TextStyle(fontSize: 13, color: AppColors.textGrey),
                    ),
                    const SizedBox(height: 14),
                    TextField(
                      controller: titleController,
                      decoration: const InputDecoration(
                        labelText: 'Title',
                        hintText: 'Payment not reflecting',
                      ),
                    ),
                    const SizedBox(height: 10),
                    TextField(
                      controller: descriptionController,
                      maxLines: 4,
                      decoration: const InputDecoration(
                        labelText: 'Description',
                        hintText: 'Explain what happened and any order number.',
                      ),
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: <Widget>[
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: category,
                            decoration: const InputDecoration(labelText: 'Category'),
                            items: const <DropdownMenuItem<String>>[
                              DropdownMenuItem(value: 'General', child: Text('General')),
                              DropdownMenuItem(value: 'Orders', child: Text('Orders')),
                              DropdownMenuItem(value: 'Payments', child: Text('Payments')),
                              DropdownMenuItem(value: 'Account', child: Text('Account')),
                              DropdownMenuItem(value: 'Technical', child: Text('Technical')),
                            ],
                            onChanged: (String? value) {
                              if (value == null) {
                                return;
                              }
                              setSheetState(() => category = value);
                            },
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            value: priority,
                            decoration: const InputDecoration(labelText: 'Priority'),
                            items: const <DropdownMenuItem<String>>[
                              DropdownMenuItem(value: 'Low', child: Text('Low')),
                              DropdownMenuItem(value: 'Medium', child: Text('Medium')),
                              DropdownMenuItem(value: 'High', child: Text('High')),
                              DropdownMenuItem(value: 'Urgent', child: Text('Urgent')),
                            ],
                            onChanged: (String? value) {
                              if (value == null) {
                                return;
                              }
                              setSheetState(() => priority = value);
                            },
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 16),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton(
                        onPressed: _isCreatingTicket
                            ? null
                            : () async {
                                final String title = titleController.text.trim();
                                final String description =
                                    descriptionController.text.trim();
                                if (title.isEmpty || description.isEmpty) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Please fill title and description.'),
                                    ),
                                  );
                                  return;
                                }

                                setState(() => _isCreatingTicket = true);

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

                                  if (!mounted) {
                                    return;
                                  }

                                  Navigator.pop(context);
                                  _tabController.animateTo(2);
                                  _showSnack('Ticket created successfully.');
                                } catch (_) {
                                  if (mounted) {
                                    _showSnack('Unable to create ticket.');
                                  }
                                } finally {
                                  if (mounted) {
                                    setState(() => _isCreatingTicket = false);
                                  }
                                }
                              },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primary,
                          foregroundColor: AppColors.white,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: Text(_isCreatingTicket ? 'Creating...' : 'Create Ticket'),
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    titleController.dispose();
    descriptionController.dispose();
  }

  Future<List<_ChatMessagePayload>> _loadRecentChatHistory() async {
    final QuerySnapshot<Map<String, dynamic>> snapshot = await FirebaseFirestore
        .instance
        .collection(FirestoreSchema.chatHistory)
        .where(FirestoreFields.uid, isEqualTo: FirestoreServiceUtils.currentUid)
        .get();
        
    final List<QueryDocumentSnapshot<Map<String, dynamic>>> fetchedDocs = snapshot.docs;
    fetchedDocs.sort((a, b) {
      final tsA = a.data()[FirestoreFields.createdAt] as Timestamp?;
      final tsB = b.data()[FirestoreFields.createdAt] as Timestamp?;
      if (tsA == null && tsB == null) return 0;
      if (tsB == null) return -1;
      if (tsA == null) return 1;
      return tsB.compareTo(tsA);
    });

    final docs = fetchedDocs.take(10).toList();

    return docs
        .map((QueryDocumentSnapshot<Map<String, dynamic>> doc) {
          final Map<String, dynamic> data = doc.data();
          return _ChatMessagePayload(
            sender: FirestoreServiceUtils.asString(data['sender']) ?? 'assistant',
            text: FirestoreServiceUtils.asString(data['text']) ?? '',
          );
        })
        .toList(growable: false)
        .reversed
        .toList(growable: false);
  }

  Future<String> _generateGeminiReply({
    required String message,
    required Uint8List? attachmentBytes,
    required List<_ChatMessagePayload> history,
  }) async {
    final String apiKey = AppEnvironment.geminiApiKey;
    if (apiKey.isEmpty) {
      return 'Support is available. Please add a Gemini API key to enable live responses.';
    }

    final GenerativeModel model = GenerativeModel(
      model: 'gemini-1.5-flash',
      apiKey: apiKey,
    );

    final String conversation = history
        .map((payload) => '${payload.sender}: ${payload.text}')
        .join('\n');

    final String prompt = '''
You are FarmLink's multilingual support assistant for farmers.
Reply in the same language as the farmer.
Be concise, practical, and empathetic.
Help with orders, listings, payments, wallet, analytics, and app usage.
If the user asks for a ticket-worthy issue, recommend creating a ticket.

Conversation so far:
$conversation

Farmer message:
$message
''';

    final Content content = attachmentBytes == null
        ? Content.text(prompt)
        : Content.multi(<Part>[
            TextPart(prompt),
            DataPart('image/jpeg', attachmentBytes),
          ]);

    final GenerateContentResponse response = await model.generateContent(
      <Content>[content],
    );

    return response.text?.trim().isNotEmpty == true
        ? response.text!.trim()
        : 'I could not generate a response right now. Please try again.';
  }

  Future<String?> _uploadChatImage(String uid, Uint8List bytes) async {
    final String cloudName = 'dwliqvb4o';
    final String uploadPreset = 'ryan1234';
    final Uri url = Uri.parse('https://api.cloudinary.com/v1_1/$cloudName/image/upload');

    final http.MultipartRequest request = http.MultipartRequest('POST', url)
      ..fields['upload_preset'] = uploadPreset
      ..files.add(
        http.MultipartFile.fromBytes('file', bytes, filename: 'support_chat.jpg'),
      );

    final http.StreamedResponse response = await request.send();
    if (response.statusCode == 200) {
      final String responseData = await response.stream.bytesToString();
      final Map<String, dynamic> jsonResponse = jsonDecode(responseData) as Map<String, dynamic>;
      return jsonResponse['secure_url'] as String;
    } else {
      throw Exception('Failed to upload image to Cloudinary');
    }
  }

  void _clearChatAttachment() {
    setState(() {
      _chatAttachmentBytes = null;
      _chatAttachmentName = null;
    });
  }

  void _showFaqDetail(String question, String answer) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      builder: (BuildContext context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 16, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              const Center(
                child: SizedBox(width: 40, child: Divider(thickness: 3)),
              ),
              const SizedBox(height: 10),
              Text(
                question,
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textDark,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                answer,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.35,
                  color: AppColors.textGrey,
                ),
              ),
              const SizedBox(height: 10),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                  ),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  void _showSnack(String message) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  IconData _optionIcon(FarmerHelpOptionType type) {
    switch (type) {
      case FarmerHelpOptionType.faqsGuides:
        return Icons.menu_book_rounded;
      case FarmerHelpOptionType.chatSupport:
        return Icons.support_agent;
      case FarmerHelpOptionType.reportIssue:
        return Icons.warning_amber_rounded;
    }
  }

  Color _optionBackground(FarmerHelpOptionType type) {
    switch (type) {
      case FarmerHelpOptionType.faqsGuides:
        return const Color(0xFFDBEAFE);
      case FarmerHelpOptionType.chatSupport:
        return const Color(0xFFD1FAE5);
      case FarmerHelpOptionType.reportIssue:
        return const Color(0xFFFEE2E2);
    }
  }

  Color _optionActionColor(FarmerHelpOptionType type) {
    switch (type) {
      case FarmerHelpOptionType.faqsGuides:
        return const Color(0xFF2563EB);
      case FarmerHelpOptionType.chatSupport:
        return AppColors.primary;
      case FarmerHelpOptionType.reportIssue:
        return const Color(0xFFDC2626);
    }
  }

  static const List<Map<String, String>> _faqEntries = <Map<String, String>>[
    <String, String>{
      'question': 'How do I update my listings?',
      'answer': 'Open My Products, tap any listing, and edit price, quantity, image, or availability. Changes sync to Firestore when Firebase is active.',
    },
    <String, String>{
      'question': 'Why is my wallet pending amount not changing?',
      'answer': 'Pending updates when your orders move from pending to processing/shipped. If it stays zero, ensure the orders collection is linked to your farmer account.',
    },
    <String, String>{
      'question': 'Can I get help in my language?',
      'answer': 'Yes. The Gemini chat replies in the same language you use, and voice input can be used to speak naturally.',
    },
    <String, String>{
      'question': 'How do I create a support ticket?',
      'answer': 'Go to Tickets and tap Create Ticket. Add title, description, category, and priority, then submit to save it in Firestore.',
    },
  ];
}

class _ChatMessagePayload {
  const _ChatMessagePayload({required this.sender, required this.text});

  final String sender;
  final String text;
}

class _SupportStatusCard extends StatelessWidget {
  const _SupportStatusCard({
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
    this.showLoader = false,
  });

  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;
  final bool showLoader;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          if (showLoader) ...<Widget>[
            const SizedBox(
              width: 18,
              height: 18,
              child: CircularProgressIndicator(strokeWidth: 2),
            ),
            const SizedBox(height: 8),
          ],
          Text(
            title,
            style: const TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: AppColors.textDark,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            message,
            style: const TextStyle(fontSize: 13, color: AppColors.textGrey),
          ),
          if (actionLabel != null && onAction != null) ...<Widget>[
            const SizedBox(height: 8),
            TextButton(onPressed: onAction, child: Text(actionLabel!)),
          ],
        ],
      ),
    );
  }
}

class _HelpOptionCard extends StatelessWidget {
  const _HelpOptionCard({
    required this.icon,
    required this.iconBackground,
    required this.title,
    required this.description,
    required this.actionLabel,
    required this.actionColor,
    required this.loading,
    required this.onTap,
  });

  final IconData icon;
  final Color iconBackground;
  final String title;
  final String description;
  final String actionLabel;
  final Color actionColor;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: loading ? null : onTap,
      borderRadius: BorderRadius.circular(14),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(color: AppColors.inputBorder),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: iconBackground,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: actionColor, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  Row(
                    children: <Widget>[
                      Expanded(
                        child: Text(
                          title,
                          style: const TextStyle(
                            fontSize: 15,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textDark,
                          ),
                        ),
                      ),
                      if (loading)
                        const SizedBox(
                          width: 14,
                          height: 14,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(
                    description,
                    style: const TextStyle(
                      fontSize: 13,
                      height: 1.3,
                      color: AppColors.textGrey,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    actionLabel,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: actionColor,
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

class _QuickActionButton extends StatelessWidget {
  const _QuickActionButton({
    required this.icon,
    required this.label,
    required this.loading,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final bool loading;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      onPressed: loading ? null : onTap,
      icon: loading
          ? const SizedBox(
              width: 14,
              height: 14,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(icon, size: 18),
      label: Text(label),
      style: OutlinedButton.styleFrom(
        foregroundColor: AppColors.textDark,
        side: const BorderSide(color: AppColors.inputBorder),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

class _ChatBubble extends StatelessWidget {
  const _ChatBubble({
    required this.isUser,
    required this.message,
    required this.timeLabel,
    this.attachmentUrl,
  });

  final bool isUser;
  final String message;
  final String timeLabel;
  final String? attachmentUrl;

  @override
  Widget build(BuildContext context) {
    final Color background = isUser ? const Color(0xFFDCFCE7) : AppColors.white;
    final CrossAxisAlignment alignment = isUser
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;

    return Align(
      alignment: isUser ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 320),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: background,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(isUser ? 16 : 4),
            bottomRight: Radius.circular(isUser ? 4 : 16),
          ),
          boxShadow: <BoxShadow>[
            BoxShadow(
              color: Colors.black.withOpacity(0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: alignment,
          children: <Widget>[
            if (message.isNotEmpty)
              Text(
                message,
                style: const TextStyle(
                  fontSize: 14,
                  height: 1.35,
                  color: AppColors.textDark,
                ),
              ),
            if (attachmentUrl != null && attachmentUrl!.isNotEmpty) ...<Widget>[
              const SizedBox(height: 8),
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: Image.network(
                  attachmentUrl!,
                  width: 180,
                  height: 120,
                  fit: BoxFit.cover,
                ),
              ),
            ],
            if (timeLabel.isNotEmpty) ...<Widget>[
              const SizedBox(height: 6),
              Text(
                timeLabel,
                style: const TextStyle(fontSize: 11, color: AppColors.textGrey),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _AttachmentPreview extends StatelessWidget {
  const _AttachmentPreview({
    required this.bytes,
    required this.label,
    required this.onRemove,
  });

  final Uint8List bytes;
  final String label;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.inputBorder),
      ),
      child: Row(
        children: <Widget>[
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: Image.memory(bytes, width: 44, height: 44, fit: BoxFit.cover),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w500,
                color: AppColors.textDark,
              ),
            ),
          ),
          TextButton(onPressed: onRemove, child: const Text('Remove')),
        ],
      ),
    );
  }
}

class _ChatComposer extends StatelessWidget {
  const _ChatComposer({
    required this.controller,
    required this.isSending,
    required this.isListening,
    required this.onSend,
    required this.onMicTap,
    required this.onAttachTap,
  });

  final TextEditingController controller;
  final bool isSending;
  final bool isListening;
  final VoidCallback onSend;
  final VoidCallback onMicTap;
  final VoidCallback onAttachTap;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.inputBorder),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(0.04),
            blurRadius: 10,
            offset: const Offset(0, -2),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: <Widget>[
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: IconButton(
              onPressed: onAttachTap,
              icon: const Icon(Icons.image_outlined, color: AppColors.textDark),
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(8),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: IconButton(
              onPressed: onMicTap,
              icon: Icon(
                isListening ? Icons.mic : Icons.mic_none,
                color: isListening ? AppColors.primary : AppColors.textDark,
              ),
              constraints: const BoxConstraints(),
              padding: const EdgeInsets.all(8),
            ),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.only(left: 6, bottom: 2, right: 6),
              child: TextField(
                controller: controller,
                minLines: 1,
                maxLines: 4,
                style: const TextStyle(fontSize: 14),
                decoration: const InputDecoration(
                  hintText: 'Type your message...',
                  hintStyle: TextStyle(color: AppColors.textGrey, fontSize: 14),
                  border: InputBorder.none,
                  isDense: true,
                  contentPadding: EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(bottom: 2),
            child: SizedBox(
              height: 38,
              width: 38,
              child: ElevatedButton(
                onPressed: isSending ? null : onSend,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primary,
                  foregroundColor: AppColors.white,
                  padding: EdgeInsets.zero,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(19),
                  ),
                ),
                child: isSending
                    ? const SizedBox(
                        width: 16,
                        height: 16,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.white),
                      )
                    : const Icon(Icons.send_rounded, size: 18),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _TicketCard extends StatelessWidget {
  const _TicketCard({
    required this.title,
    required this.category,
    required this.priority,
    required this.status,
    required this.description,
    required this.createdAt,
  });

  final String title;
  final String category;
  final String priority;
  final String status;
  final String description;
  final String createdAt;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.inputBorder),
        boxShadow: <BoxShadow>[
          BoxShadow(
            color: Colors.black.withOpacity(0.02),
            blurRadius: 8,
            offset: const Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              Expanded(
                child: Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textDark,
                  ),
                ),
              ),
              _Badge(label: status, color: const Color(0xFFDBEAFE), textColor: const Color(0xFF2563EB)),
            ],
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: <Widget>[
              _Badge(label: category, color: const Color(0xFFF1F5F9), textColor: AppColors.textDark),
              _Badge(label: priority, color: const Color(0xFFFEF3C7), textColor: const Color(0xFFB45309)),
              _Badge(label: createdAt, color: const Color(0xFFF8FAFC), textColor: AppColors.textGrey),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            description,
            style: const TextStyle(
              fontSize: 13,
              height: 1.35,
              color: AppColors.textGrey,
            ),
          ),
        ],
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({required this.label, required this.color, required this.textColor});

  final String label;
  final Color color;
  final Color textColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.w600,
          color: textColor,
        ),
      ),
    );
  }
}

class _FaqCard extends StatelessWidget {
  const _FaqCard({
    required this.question,
    required this.answer,
    required this.onTap,
  });

  final String question;
  final String answer;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.inputBorder),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Text(
              question,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w700,
                color: AppColors.textDark,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              answer,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                fontSize: 13,
                color: AppColors.textGrey,
                height: 1.25,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

