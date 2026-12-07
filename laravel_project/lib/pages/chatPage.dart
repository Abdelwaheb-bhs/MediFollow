import 'package:flutter/material.dart';
import 'package:laravel_project/api/chatService.dart';
import 'package:laravel_project/api/patientModel.dart';
import 'package:laravel_project/api/patientServices.dart';
import 'package:laravel_project/utils/app_theme.dart';
import 'package:laravel_project/widgets/app_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ChatMessage {
  final String text;
  final bool isUser;
  final bool isError;

  const ChatMessage({
    required this.text,
    required this.isUser,
    this.isError = false,
  });
}

class ChatPage extends StatefulWidget {
  final Patient? patient;

  const ChatPage({super.key, this.patient});

  @override
  State<ChatPage> createState() => _ChatPageState();
}

class _ChatPageState extends State<ChatPage> {
  final TextEditingController _controller = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final ChatService _chatService = ChatService();
  final Patientservice _patientService = Patientservice();

  final List<ChatMessage> _messages = [
    const ChatMessage(
      text:
          'Hello! I can help you find patient details and appointment history. Select a patient above or ask me to search by name.',
      isUser: false,
    ),
  ];

  List<Patient> _patients = [];
  Patient? _selectedPatient;
  String? _token;
  bool _sending = false;

  @override
  void initState() {
    super.initState();
    _selectedPatient = widget.patient;
    _loadSession();
  }

  @override
  void dispose() {
    _controller.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token') ?? '';

    try {
      final patients = await _patientService.fetchpatients();
      if (!mounted) return;
      setState(() {
        _patients = patients;
        if (_selectedPatient != null) {
          _selectedPatient = patients.firstWhere(
            (patient) => patient.id == _selectedPatient!.id,
            orElse: () => _selectedPatient!,
          );
        }
      });
    } catch (_) {
      // Patient suggestions are optional; chat still works without them.
    }
  }

  List<Map<String, dynamic>> get _history {
    final messages = _messages.where((message) => !message.isError).toList();
    final history = messages
        .take(messages.length - 1) // exclude the question being sent
        .skip(1) // skip the local greeting
        .map(
          (message) => {
            'role': message.isUser ? 'user' : 'assistant',
            'content': message.text,
          },
        )
        .toList();

    // The API accepts at most 20 history messages.
    return history.length > 20 ? history.sublist(history.length - 20) : history;
  }

  List<String> get _suggestions => _selectedPatient != null
      ? [
          'Summarize this patient',
          'Show their appointments',
          'What is their blood group?',
        ]
      : [
          'Find a patient by name',
          'Show upcoming appointments',
          'How can you help me?',
        ];

  Future<void> _send() async {
    final text = _controller.text.trim();
    if (text.isEmpty || _sending) return;

    setState(() {
      _messages.add(ChatMessage(text: text, isUser: true));
      _sending = true;
      _controller.clear();
    });
    _scrollDown();

    try {
      final reply = await _chatService.sendMessage(
        token: _token ?? '',
        message: text,
        history: _history,
        patientId: _selectedPatient?.id,
      );
      if (!mounted) return;
      setState(
        () => _messages.add(ChatMessage(text: reply, isUser: false)),
      );
    } catch (error) {
      if (!mounted) return;
      setState(
        () => _messages.add(
          ChatMessage(
            text: error.toString().replaceFirst(RegExp(r'^Exception:\s*'), ''),
            isUser: false,
            isError: true,
          ),
        ),
      );
    } finally {
      if (mounted) setState(() => _sending = false);
      _scrollDown();
    }
  }

  void _scrollDown() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return AppScaffold(
      title: 'AI assistant',
      subtitle: 'Answers grounded in your clinic records',
      maxWidth: 900,
      body: Column(
        children: [
          _patientSelector(),
          const SizedBox(height: 8),
          const Row(
            children: [
              Icon(Icons.lock_outline, size: 14, color: AppColors.muted),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'For staff support only. Verify medical decisions with the doctor.',
                  style: TextStyle(color: AppColors.muted, fontSize: 12),
                ),
              ),
            ],
          ),
          if (_messages.length == 1) ...[
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerLeft,
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: _suggestions
                      .map(
                        (suggestion) => Padding(
                          padding: const EdgeInsets.only(right: 8),
                          child: ActionChip(
                            avatar: const Icon(
                              Icons.auto_awesome_outlined,
                              size: 18,
                              color: AppColors.primary,
                            ),
                            label: Text(suggestion),
                            onPressed: () {
                              _controller.text = suggestion;
                              _send();
                            },
                          ),
                        ),
                      )
                      .toList(),
                ),
              ),
            ),
          ],
          const SizedBox(height: 8),
          Expanded(
            child: ListView.builder(
              controller: _scrollController,
              padding: const EdgeInsets.symmetric(vertical: 8),
              itemCount: _messages.length + (_sending ? 1 : 0),
              itemBuilder: (context, index) {
                if (index == _messages.length) return _loadingBubble();
                return _MessageBubble(message: _messages[index]);
              },
            ),
          ),
          _composer(),
        ],
      ),
    );
  }

  Widget _patientSelector() {
    return AppCard(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<Patient>(
          isExpanded: true,
          value: _selectedPatient,
          icon: const Icon(Icons.keyboard_arrow_down_rounded),
          hint: const Row(
            children: [
              Icon(Icons.person_search_outlined, color: AppColors.primary),
              SizedBox(width: 10),
              Text('Ask about all patients'),
            ],
          ),
          items: [
            const DropdownMenuItem<Patient>(
              value: null,
              child: Row(
                children: [
                  Icon(Icons.people_alt_outlined, color: AppColors.primary),
                  SizedBox(width: 10),
                  Text('Ask about all patients'),
                ],
              ),
            ),
            ..._patients.map(
              (patient) => DropdownMenuItem<Patient>(
                value: patient,
                child: Row(
                  children: [
                    InitialsAvatar(name: patient.fullName, size: 32),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        patient.fullName,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
          onChanged: (patient) => setState(() => _selectedPatient = patient),
        ),
      ),
    );
  }

  Widget _loadingBubble() {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          AppIconBox(
            icon: Icons.smart_toy_outlined,
            size: 36,
            iconSize: 20,
          ),
          SizedBox(width: 8),
          AppCard(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 10),
                Text('Thinking...'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _composer() {
    return Padding(
      padding: const EdgeInsets.only(top: 8, bottom: 12),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: _controller,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: (_) => _send(),
              decoration: InputDecoration(
                hintText: _selectedPatient != null
                    ? 'Ask about ${_selectedPatient!.fullName}...'
                    : 'Ask about your patients...',
                prefixIcon: const Icon(Icons.chat_bubble_outline_rounded),
              ),
            ),
          ),
          const SizedBox(width: 10),
          IconButton.filled(
            tooltip: 'Send message',
            onPressed: _sending ? null : _send,
            iconSize: 24,
            style: IconButton.styleFrom(
              minimumSize: const Size(52, 52),
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.send_rounded),
          ),
        ],
      ),
    );
  }
}

class _MessageBubble extends StatelessWidget {
  final ChatMessage message;

  const _MessageBubble({required this.message});

  @override
  Widget build(BuildContext context) {
    final isUser = message.isUser;
    final backgroundColor = message.isError
        ? AppColors.dangerSoft
        : isUser
            ? AppColors.primary
            : AppColors.surface;
    final textColor = isUser ? Colors.white : AppColors.foreground;

    final bubble = Container(
      constraints: const BoxConstraints(maxWidth: 620),
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.only(
          topLeft: const Radius.circular(18),
          topRight: const Radius.circular(18),
          bottomLeft: Radius.circular(isUser ? 18 : 4),
          bottomRight: Radius.circular(isUser ? 4 : 18),
        ),
        border: isUser ? null : Border.all(color: AppColors.border),
      ),
      child: SelectableText(
        message.text,
        style: TextStyle(color: textColor, height: 1.45, fontSize: 15),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        mainAxisAlignment:
            isUser ? MainAxisAlignment.end : MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (!isUser) ...[
            AppIconBox(
              icon: message.isError
                  ? Icons.error_outline_rounded
                  : Icons.smart_toy_outlined,
              color: message.isError ? AppColors.danger : AppColors.primary,
              size: 36,
              iconSize: 20,
            ),
            const SizedBox(width: 8),
          ],
          Flexible(child: bubble),
        ],
      ),
    );
  }
}
