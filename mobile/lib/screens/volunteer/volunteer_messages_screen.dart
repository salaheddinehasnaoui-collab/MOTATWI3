
import 'package:flutter/material.dart';

import '../../services/api_service.dart';

const Color _profileGreen = Color(0xFF237A57);
const Color _darkGreen = Color(0xFF18563D);
const Color _lightGreen = Color(0xFFE8F4EC);
const Color _pageBackground = Color(0xFFF7F8F4);
const Color _greyText = Color(0xFF6B7280);

String _tr(String language, String fr, String en, String ar) {
  if (language == 'English') return en;
  if (language == 'العربية') return ar;
  return fr;
}

bool _isArabic(String language) => language == 'العربية';

Map<String, dynamic> _asMap(dynamic value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) return Map<String, dynamic>.from(value);
  return {};
}

List<dynamic> _extractList(dynamic response, String key) {
  if (response is List) return response;

  final map = _asMap(response);
  final data = map['data'];

  if (data is List) return data;

  final dataMap = _asMap(data);
  if (dataMap[key] is List) return dataMap[key];

  if (map[key] is List) return map[key];

  return [];
}

String _formatDate(dynamic value) {
  if (value == null || value.toString().isEmpty) return '';

  try {
    final date = DateTime.parse(value.toString()).toLocal();
    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
    }

    return '${date.day.toString().padLeft(2, '0')}/${date.month.toString().padLeft(2, '0')}';
  } catch (_) {
    return '';
  }
}

class VolunteerMessagesScreen extends StatefulWidget {
  final String selectedLanguage;

  const VolunteerMessagesScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<VolunteerMessagesScreen> createState() =>
      _VolunteerMessagesScreenState();
}

class _VolunteerMessagesScreenState extends State<VolunteerMessagesScreen> {
  List<dynamic> conversations = [];
  bool isLoading = true;
  String? errorMessage;

  bool get isArabic => _isArabic(widget.selectedLanguage);

  @override
  void initState() {
    super.initState();
    loadConversations();
  }

  Future<void> loadConversations() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final response = await ApiService.get('conversations');
      final result = _extractList(response, 'conversations');

      if (!mounted) return;

      setState(() {
        conversations = result;
        isLoading = false;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = _tr(
          widget.selectedLanguage,
          'Impossible de charger les messages.',
          'Unable to load messages.',
          'تعذر تحميل الرسائل.',
        );
      });
    }
  }

  Map<String, dynamic> _otherParticipant(dynamic conversation) {
    final map = _asMap(conversation);
    final users = map['users'];

    if (users is List) {
      for (final user in users) {
        final participant = _asMap(user);
        if (participant['role']?.toString() != 'volunteer') {
          return participant;
        }
      }

      if (users.isNotEmpty) return _asMap(users.first);
    }

    return _asMap(map['other_user'] ?? map['participant']);
  }

  Map<String, dynamic> _lastMessage(dynamic conversation) {
    final map = _asMap(conversation);
    final messages = map['messages'];

    if (messages is List && messages.isNotEmpty) {
      return _asMap(messages.first);
    }

    return _asMap(map['last_message']);
  }

  String _contactName(dynamic conversation) {
    final user = _otherParticipant(conversation);

    return user['name']?.toString() ??
        user['nom']?.toString() ??
        _tr(widget.selectedLanguage, 'Association', 'Association', 'جمعية');
  }

  String _contactInitial(dynamic conversation) {
    final name = _contactName(conversation).trim();
    return name.isNotEmpty ? name[0].toUpperCase() : 'A';
  }

  String _lastMessageText(dynamic conversation) {
    final message = _lastMessage(conversation);
    return message['contenu']?.toString() ??
        _tr(
          widget.selectedLanguage,
          'Aucun message',
          'No message',
          'لا توجد رسالة',
        );
  }

  int _unreadCount(dynamic conversation) {
    final map = _asMap(conversation);
    final value = map['unread_count'] ?? map['unread_messages_count'] ?? 0;
    return int.tryParse(value.toString()) ?? 0;
  }

  Future<void> openConversation(dynamic conversation) async {
    final map = _asMap(conversation);
    final id = map['id'];

    if (id == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VolunteerChatScreen(
          conversationId: id,
          contactName: _contactName(conversation),
          selectedLanguage: widget.selectedLanguage,
        ),
      ),
    );

    if (mounted) {
      loadConversations();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: _pageBackground,
        body: RefreshIndicator(
          color: _profileGreen,
          onRefresh: loadConversations,
          child: CustomScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(child: _buildHeader()),
              SliverToBoxAdapter(child: _buildContent()),
            ],
          ),
        ),
      ),
    );
  }

  // HEADER UNIFIÉ

  Widget _buildHeader() {
    final safeTop = MediaQuery.of(context).padding.top;

    return Container(
      width: double.infinity,
      padding: EdgeInsets.fromLTRB(
        22,
        safeTop + 16,
        22,
        27,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFF237A57),
            Color(0xFF18563D),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(24),
          bottomRight: Radius.circular(24),
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            right: -10,
            bottom: -24,
            child: Icon(
              Icons.forum_rounded,
              size: 105,
              color: Colors.white.withValues(alpha: 0.08),
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 11,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.16),
                      borderRadius: BorderRadius.circular(30),
                    ),
                    child: Text(
                      _tr(
                        widget.selectedLanguage,
                        'ESPACE BÉNÉVOLE',
                        'VOLUNTEER SPACE',
                        'فضاء المتطوع',
                      ),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                  const Spacer(),
                  Material(
                    color: Colors.white.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(13),
                    child: IconButton(
                      onPressed: isLoading ? null : loadConversations,
                      tooltip: _tr(
                        widget.selectedLanguage,
                        'Actualiser',
                        'Refresh',
                        'تحديث',
                      ),
                      icon: const Icon(
                        Icons.refresh_rounded,
                        color: Colors.white,
                        size: 23,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(
                _tr(
                  widget.selectedLanguage,
                  'Messages',
                  'Messages',
                  'الرسائل',
                ),
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                _tr(
                  widget.selectedLanguage,
                  'Communiquez avec les associations.',
                  'Communicate with associations.',
                  'تواصل مع الجمعيات.',
                ),
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.86),
                  fontSize: 12,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (isLoading) {
      return const Padding(
        padding: EdgeInsets.only(top: 100),
        child: Center(
          child: CircularProgressIndicator(color: _profileGreen),
        ),
      );
    }

    if (errorMessage != null) {
      return _buildMessageState(
        icon: Icons.wifi_off_rounded,
        title: _tr(
          widget.selectedLanguage,
          'Connexion impossible',
          'Connection problem',
          'مشكلة في الاتصال',
        ),
        subtitle: errorMessage!,
        showRetry: true,
      );
    }

    if (conversations.isEmpty) {
      return _buildMessageState(
        icon: Icons.mark_chat_unread_outlined,
        title: _tr(
          widget.selectedLanguage,
          'Aucun message pour le moment',
          'No messages yet',
          'لا توجد رسائل حاليا',
        ),
        subtitle: _tr(
          widget.selectedLanguage,
          'Vos conversations avec les associations apparaîtront ici.',
          'Your conversations with associations will appear here.',
          'ستظهر محادثاتك مع الجمعيات هنا.',
        ),
      );
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(18, 25, 18, 25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  _tr(
                    widget.selectedLanguage,
                    'Vos conversations',
                    'Your conversations',
                    'محادثاتك',
                  ),
                  style: const TextStyle(
                    color: _darkGreen,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 11,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: _lightGreen,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${conversations.length}',
                  style: const TextStyle(
                    color: _darkGreen,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 15),
          ...conversations.map(_buildConversationCard),
        ],
      ),
    );
  }

  Widget _buildConversationCard(dynamic conversation) {
    final name = _contactName(conversation);
    final message = _lastMessageText(conversation);
    final last = _lastMessage(conversation);
    final unread = _unreadCount(conversation);
    final date = _formatDate(last['created_at']);

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: BorderRadius.circular(20),
        child: InkWell(
          borderRadius: BorderRadius.circular(20),
          onTap: () => openConversation(conversation),
          child: Padding(
            padding: const EdgeInsets.all(15),
            child: Row(
              children: [
                Container(
                  width: 54,
                  height: 54,
                  decoration: BoxDecoration(
                    color: _lightGreen,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Center(
                    child: Text(
                      _contactInitial(conversation),
                      style: const TextStyle(
                        color: _darkGreen,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 13),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: _darkGreen,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 7),
                      Text(
                        message,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          color: unread > 0 ? _darkGreen : _greyText,
                          fontSize: 12,
                          fontWeight: unread > 0
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (date.isNotEmpty)
                      Text(
                        date,
                        style: const TextStyle(
                          color: _greyText,
                          fontSize: 10,
                        ),
                      ),
                    const SizedBox(height: 9),
                    if (unread > 0)
                      Container(
                        constraints: const BoxConstraints(
                          minWidth: 21,
                          minHeight: 21,
                        ),
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: const BoxDecoration(
                          color: _profileGreen,
                          shape: BoxShape.circle,
                        ),
                        child: Center(
                          child: Text(
                            unread.toString(),
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 10,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      )
                    else
                      const Icon(
                        Icons.arrow_forward_ios_rounded,
                        color: _greyText,
                        size: 14,
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildMessageState({
    required IconData icon,
    required String title,
    required String subtitle,
    bool showRetry = false,
  }) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(30, 85, 30, 50),
      child: Center(
        child: Column(
          children: [
            Container(
              width: 90,
              height: 90,
              decoration: const BoxDecoration(
                color: _lightGreen,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: _profileGreen, size: 40),
            ),
            const SizedBox(height: 22),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _darkGreen,
                fontSize: 17,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 9),
            Text(
              subtitle,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: _greyText,
                fontSize: 13,
                height: 1.6,
              ),
            ),
            if (showRetry) ...[
              const SizedBox(height: 22),
              ElevatedButton.icon(
                onPressed: loadConversations,
                style: ElevatedButton.styleFrom(
                  backgroundColor: _profileGreen,
                  foregroundColor: Colors.white,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(13),
                  ),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 12,
                  ),
                ),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(
                  _tr(
                    widget.selectedLanguage,
                    'Réessayer',
                    'Try again',
                    'إعادة المحاولة',
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

// CHAT SCREEN

class VolunteerChatScreen extends StatefulWidget {
  final dynamic conversationId;
  final String contactName;
  final String selectedLanguage;

  const VolunteerChatScreen({
    super.key,
    required this.conversationId,
    required this.contactName,
    this.selectedLanguage = 'Français',
  });

  @override
  State<VolunteerChatScreen> createState() => _VolunteerChatScreenState();
}

class _VolunteerChatScreenState extends State<VolunteerChatScreen> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  List<dynamic> messages = [];
  bool isLoading = true;
  bool isSending = false;
  String? errorMessage;
  dynamic currentUserId;

  bool get isArabic => _isArabic(widget.selectedLanguage);

  @override
  void initState() {
    super.initState();
    loadChat();
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> loadChat() async {
    if (mounted) {
      setState(() {
        isLoading = true;
        errorMessage = null;
      });
    }

    try {
      final results = await Future.wait([
        ApiService.get('profile'),
        ApiService.get(
          'conversations/${widget.conversationId}/messages',
        ),
      ]);

      final profile = _asMap(results[0]);
      final profileData = _asMap(profile['data']);
      final user = profileData.isNotEmpty ? profileData : profile;

      final userId = user['id'];
      final messageList = _extractList(results[1], 'messages');

      if (!mounted) return;

      setState(() {
        currentUserId = userId;
        messages = messageList;
        isLoading = false;
      });

      await markAsRead();
      _scrollToBottom();
    } catch (e) {
      if (!mounted) return;

      setState(() {
        isLoading = false;
        errorMessage = _tr(
          widget.selectedLanguage,
          'Impossible de charger la conversation.',
          'Unable to load conversation.',
          'تعذر تحميل المحادثة.',
        );
      });
    }
  }

  Future<void> markAsRead() async {
    try {
      await ApiService.put(
        'conversations/${widget.conversationId}/read',
        {},
      );
    } catch (_) {
      // Keep the conversation visible if marking as read fails.
    }
  }

  bool _isMine(dynamic message) {
    final map = _asMap(message);
    final senderId = map['sender_id'];

    if (currentUserId == null || senderId == null) return false;

    return senderId.toString() == currentUserId.toString();
  }

  String _messageContent(dynamic message) {
    final map = _asMap(message);
    return map['contenu']?.toString() ?? '';
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scrollController.hasClients) return;

      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  Future<void> sendMessage() async {
    final contenu = messageController.text.trim();

    if (contenu.isEmpty || isSending) return;

    setState(() => isSending = true);
    messageController.clear();

    try {
      await ApiService.post(
        'conversations/${widget.conversationId}/messages',
        {'contenu': contenu},
      );

      await loadChat();
    } catch (e) {
      if (!mounted) return;

      messageController.text = contenu;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            _tr(
              widget.selectedLanguage,
              'Impossible d’envoyer le message.',
              'Unable to send message.',
              'تعذر إرسال الرسالة.',
            ),
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) setState(() => isSending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: _pageBackground,
        appBar: _buildAppBar(),
        body: Column(
          children: [
            Expanded(child: _buildChatBody()),
            _buildComposer(),
          ],
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    return AppBar(
      backgroundColor: _darkGreen,
      foregroundColor: Colors.white,
      elevation: 0,
      titleSpacing: 0,
      title: Row(
        children: [
          Container(
            width: 39,
            height: 39,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Center(
              child: Text(
                widget.contactName.trim().isNotEmpty
                    ? widget.contactName.trim()[0].toUpperCase()
                    : 'A',
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 17,
                ),
              ),
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              widget.contactName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          onPressed: loadChat,
          icon: const Icon(Icons.refresh_rounded),
          tooltip: _tr(
            widget.selectedLanguage,
            'Actualiser',
            'Refresh',
            'تحديث',
          ),
        ),
      ],
    );
  }

  Widget _buildChatBody() {
    if (isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: _profileGreen),
      );
    }

    if (errorMessage != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                size: 48,
                color: _greyText,
              ),
              const SizedBox(height: 15),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: _greyText),
              ),
              const SizedBox(height: 15),
              TextButton(
                onPressed: loadChat,
                child: Text(
                  _tr(
                    widget.selectedLanguage,
                    'Réessayer',
                    'Try again',
                    'إعادة المحاولة',
                  ),
                  style: const TextStyle(color: _profileGreen),
                ),
              ),
            ],
          ),
        ),
      );
    }

    if (messages.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 80,
                height: 80,
                decoration: const BoxDecoration(
                  color: _lightGreen,
                  shape: BoxShape.circle,
                ),
                child: const Icon(
                  Icons.chat_bubble_outline_rounded,
                  color: _profileGreen,
                  size: 36,
                ),
              ),
              const SizedBox(height: 18),
              Text(
                _tr(
                  widget.selectedLanguage,
                  'Commencez la conversation',
                  'Start the conversation',
                  'ابدأ المحادثة',
                ),
                style: const TextStyle(
                  color: _darkGreen,
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 7),
              Text(
                _tr(
                  widget.selectedLanguage,
                  'Envoyez votre premier message.',
                  'Send your first message.',
                  'أرسل رسالتك الأولى.',
                ),
                style: const TextStyle(
                  color: _greyText,
                  fontSize: 12,
                ),
              ),
            ],
          ),
        ),
      );
    }

    return ListView.builder(
      controller: scrollController,
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 20),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        return _buildMessageBubble(messages[index]);
      },
    );
  }

  Widget _buildMessageBubble(dynamic message) {
    final mine = _isMine(message);
    final map = _asMap(message);
    final content = _messageContent(message);
    final date = _formatDate(map['created_at']);

    return Align(
      alignment: mine
          ? AlignmentDirectional.centerEnd
          : AlignmentDirectional.centerStart,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.78,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.fromLTRB(15, 12, 15, 9),
        decoration: BoxDecoration(
          color: mine ? _profileGreen : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(18),
            topRight: const Radius.circular(18),
            bottomLeft: Radius.circular(mine ? 18 : 4),
            bottomRight: Radius.circular(mine ? 4 : 18),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 7,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              content,
              style: TextStyle(
                color: mine ? Colors.white : _darkGreen,
                fontSize: 14,
                height: 1.5,
              ),
            ),
            if (date.isNotEmpty) ...[
              const SizedBox(height: 5),
              Text(
                date,
                style: TextStyle(
                  color: mine
                      ? Colors.white.withValues(alpha: 0.75)
                      : _greyText,
                  fontSize: 9,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildComposer() {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 12, 13, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.04),
            blurRadius: 12,
            offset: const Offset(0, -3),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Container(
                decoration: BoxDecoration(
                  color: _pageBackground,
                  borderRadius: BorderRadius.circular(22),
                  border: Border.all(color: const Color(0xFFE7EBE7)),
                ),
                child: TextField(
                  controller: messageController,
                  minLines: 1,
                  maxLines: 5,
                  textInputAction: TextInputAction.newline,
                  decoration: InputDecoration(
                    hintText: _tr(
                      widget.selectedLanguage,
                      'Écrire un message...',
                      'Write a message...',
                      'اكتب رسالة...',
                    ),
                    hintStyle: const TextStyle(
                      color: _greyText,
                      fontSize: 13,
                    ),
                    border: InputBorder.none,
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 13,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(width: 9),
            GestureDetector(
              onTap: isSending ? null : sendMessage,
              child: Container(
                width: 49,
                height: 49,
                decoration: BoxDecoration(
                  color: isSending ? _greyText : _profileGreen,
                  borderRadius: BorderRadius.circular(17),
                ),
                child: isSending
                    ? const Padding(
                        padding: EdgeInsets.all(14),
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth: 2,
                        ),
                      )
                    : const Icon(
                        Icons.send_rounded,
                        color: Colors.white,
                        size: 21,
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
