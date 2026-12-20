
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

class AssociationMessagesScreen extends StatefulWidget {
  final String selectedLanguage;

  const AssociationMessagesScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<AssociationMessagesScreen> createState() =>
      _AssociationMessagesScreenState();
}

class _AssociationMessagesScreenState
    extends State<AssociationMessagesScreen> {
  bool isLoading = true;
  List<Map<String, dynamic>> conversations = [];

  bool get isArabic => widget.selectedLanguage == 'العربية';
  bool get isEnglish => widget.selectedLanguage == 'English';

  String tr(String fr, String en, String ar) {
    if (isArabic) return ar;
    if (isEnglish) return en;
    return fr;
  }

  @override
  void initState() {
    super.initState();
    loadConversations();
  }

  Map<String, dynamic> asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return {};
  }

  List<Map<String, dynamic>> extractList(dynamic response, String key) {
    final data = asMap(response);
    final value = data[key];

    if (value is List) {
      return value.map((e) => asMap(e)).toList();
    }

    final pagination = asMap(value);
    final items = pagination['data'];

    if (items is List) {
      return items.map((e) => asMap(e)).toList();
    }

    return [];
  }

  Future<void> loadConversations() async {
    if (mounted) setState(() => isLoading = true);

    try {
      final response = await ApiService.get('conversations');

      if (!mounted) return;

      if (response['success'] == true) {
        setState(() {
          conversations = extractList(response['data'], 'conversations');
        });
      } else {
        showMessage(
          response['message']?.toString() ??
              tr(
                'Impossible de charger les conversations.',
                'Unable to load conversations.',
                'تعذر تحميل المحادثات.',
              ),
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;
      showMessage(
        tr(
          'Une erreur est survenue.',
          'Something went wrong.',
          'حدث خطأ.',
        ),
        isError: true,
      );
      debugPrint('Load conversations error: $e');
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  String participantName(Map<String, dynamic> conversation) {
    final participants = conversation['participants'];

    if (participants is List) {
      for (final item in participants) {
        final participant = asMap(item);
        final user = asMap(participant['user']);

        if (user.isNotEmpty) {
          final name = '${user['prenom'] ?? ''} ${user['nom'] ?? ''}'.trim();

          if (name.isNotEmpty) return name;
          if (user['name'] != null) return user['name'].toString();
        }
      }
    }

    final otherUser = asMap(conversation['other_user']);
    if (otherUser.isNotEmpty) {
      final name =
          '${otherUser['prenom'] ?? ''} ${otherUser['nom'] ?? ''}'.trim();

      if (name.isNotEmpty) return name;
      if (otherUser['name'] != null) {
        return otherUser['name'].toString();
      }
    }

    return conversation['nom']?.toString() ??
        tr('Conversation', 'Conversation', 'محادثة');
  }

  String lastMessage(Map<String, dynamic> conversation) {
    final message = asMap(conversation['last_message']);

    if (message.isNotEmpty) {
      return message['contenu']?.toString() ??
          message['message']?.toString() ??
          tr('Message', 'Message', 'رسالة');
    }

    return conversation['last_message_text']?.toString() ??
        tr(
          'Ouvrir la conversation',
          'Open conversation',
          'افتح المحادثة',
        );
  }

  String conversationDate(Map<String, dynamic> conversation) {
    final message = asMap(conversation['last_message']);

    final value = message['created_at'] ??
        conversation['updated_at'] ??
        conversation['created_at'];

    if (value == null) return '';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return '';

    final now = DateTime.now();

    if (date.year == now.year &&
        date.month == now.month &&
        date.day == now.day) {
      return '${date.hour.toString().padLeft(2, '0')}:'
          '${date.minute.toString().padLeft(2, '0')}';
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}';
  }

  void showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  void openConversation(Map<String, dynamic> conversation) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AssociationChatScreen(
          conversation: conversation,
          selectedLanguage: widget.selectedLanguage,
        ),
      ),
    ).then((_) {
      if (mounted) loadConversations();
    });
  }

  @override
  Widget build(BuildContext context) {
    final fontFamily = isArabic ? 'Cairo' : 'Inter';

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
              fontFamily: fontFamily,
            ),
        primaryTextTheme: Theme.of(context).primaryTextTheme.apply(
              fontFamily: fontFamily,
            ),
      ),
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : RefreshIndicator(
                        onRefresh: loadConversations,
                        color: AppColors.primary,
                        child: conversations.isEmpty
                            ? _buildEmptyState()
                            : ListView.separated(
                                padding: const EdgeInsets.fromLTRB(
                                  18,
                                  20,
                                  18,
                                  25,
                                ),
                                itemCount: conversations.length,
                                separatorBuilder: (_, __) =>
                                    const SizedBox(height: 12),
                                itemBuilder: (context, index) {
                                  return _buildConversationCard(
                                    conversations[index],
                                  );
                                },
                              ),
                      ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 48, 22, 25),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF237A57),
            Color(0xFF18563D),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(
              Icons.chat_bubble_outline_rounded,
              color: Colors.white,
              size: 27,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('Messages', 'Messages', 'الرسائل'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  tr(
                    'Communiquez avec les bénévoles.',
                    'Communicate with volunteers.',
                    'تواصل مع المتطوعين.',
                  ),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.85),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: isLoading ? null : loadConversations,
            tooltip: tr('Actualiser', 'Refresh', 'تحديث'),
            icon: const Icon(
              Icons.refresh_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 105),
        Container(
          width: 95,
          height: 95,
          margin: const EdgeInsets.symmetric(horizontal: 130),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.09),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.chat_bubble_outline_rounded,
            size: 43,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 22),
        Center(
          child: Text(
            tr(
              'Aucune conversation pour le moment.',
              'No conversations yet.',
              'لا توجد محادثات حالياً.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 15,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            tr(
              'Vos échanges avec les bénévoles apparaîtront ici.',
              'Your conversations with volunteers will appear here.',
              'ستظهر محادثاتك مع المتطوعين هنا.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildConversationCard(Map<String, dynamic> conversation) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: () => openConversation(conversation),
        borderRadius: BorderRadius.circular(17),
        child: Container(
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: const Color(0xFFE5EEE7)),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withValues(alpha: 0.025),
                blurRadius: 10,
                offset: const Offset(0, 3),
              ),
            ],
          ),
          child: Row(
            children: [
              Stack(
                children: [
                  CircleAvatar(
                    radius: 27,
                    backgroundColor: const Color(0xFFE4F3EA),
                    child: const Icon(
                      Icons.person_outline_rounded,
                      color: AppColors.primary,
                      size: 29,
                    ),
                  ),
                  Positioned(
                    bottom: 0,
                    right: 0,
                    child: Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        color: AppColors.primary,
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: Colors.white,
                          width: 2,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      participantName(conversation),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.darkGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 7),
                    Text(
                      lastMessage(conversation),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    conversationDate(conversation),
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      fontSize: 10,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Icon(
                    isArabic
                        ? Icons.chevron_left_rounded
                        : Icons.chevron_right_rounded,
                    color: AppColors.primary,
                    size: 21,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================
// ASSOCIATION CHAT SCREEN
// ============================================================

class AssociationChatScreen extends StatefulWidget {
  final Map<String, dynamic> conversation;
  final String selectedLanguage;

  const AssociationChatScreen({
    super.key,
    required this.conversation,
    this.selectedLanguage = 'Français',
  });

  @override
  State<AssociationChatScreen> createState() =>
      _AssociationChatScreenState();
}

class _AssociationChatScreenState extends State<AssociationChatScreen> {
  final TextEditingController messageController = TextEditingController();
  final ScrollController scrollController = ScrollController();

  bool isLoading = true;
  bool isSending = false;

  List<Map<String, dynamic>> messages = [];
  int? currentUserId;

  bool get isArabic => widget.selectedLanguage == 'العربية';
  bool get isEnglish => widget.selectedLanguage == 'English';

  String tr(String fr, String en, String ar) {
    if (isArabic) return ar;
    if (isEnglish) return en;
    return fr;
  }

  @override
  void initState() {
    super.initState();
    loadMessages();
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Map<String, dynamic> asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) return Map<String, dynamic>.from(value);
    return {};
  }

  List<Map<String, dynamic>> extractMessages(dynamic response) {
    final data = asMap(response);
    final value = data['messages'];

    if (value is List) {
      return value.map((e) => asMap(e)).toList();
    }

    final pagination = asMap(value);
    final items = pagination['data'];

    if (items is List) {
      return items.map((e) => asMap(e)).toList();
    }

    return [];
  }

  Future<void> loadMessages() async {
    if (mounted) setState(() => isLoading = true);

    try {
      final results = await Future.wait([
        ApiService.get(
          'conversations/${widget.conversation['id']}/messages',
        ),
        ApiService.get('profile'),
      ]);

      if (!mounted) return;

      if (results[0]['success'] == true) {
        messages = extractMessages(results[0]['data']);
      } else {
        showMessage(
          results[0]['message']?.toString() ??
              tr(
                'Impossible de charger les messages.',
                'Unable to load messages.',
                'تعذر تحميل الرسائل.',
              ),
          isError: true,
        );
      }

      if (results[1]['success'] == true) {
        final data = asMap(results[1]['data']);
        final user = asMap(data['user']);

        currentUserId = int.tryParse(
          user['id']?.toString() ?? data['id']?.toString() ?? '',
        );
      }

      setState(() => isLoading = false);

      await markAsRead();
      scrollToBottom();
    } catch (e) {
      if (!mounted) return;
      setState(() => isLoading = false);
      showMessage(
        tr(
          'Une erreur est survenue lors du chargement.',
          'An error occurred while loading.',
          'حدث خطأ أثناء التحميل.',
        ),
        isError: true,
      );
      debugPrint('Load messages error: $e');
    }
  }

  Future<void> markAsRead() async {
    try {
      await ApiService.put(
        'conversations/${widget.conversation['id']}/read',
        {},
      );
    } catch (e) {
      debugPrint('Mark as read error: $e');
    }
  }

  Future<void> sendMessage() async {
    final content = messageController.text.trim();

    if (content.isEmpty || isSending) return;

    setState(() => isSending = true);

    try {
      final response = await ApiService.post(
        'conversations/${widget.conversation['id']}/messages',
        {
          'contenu': content,
        },
      );

      if (!mounted) return;

      if (response['success'] == true) {
        messageController.clear();
        setState(() => isSending = false);
        await loadMessages();
      } else {
        setState(() => isSending = false);
        showMessage(
          response['message']?.toString() ??
              tr(
                'Impossible d’envoyer le message.',
                'Unable to send message.',
                'تعذر إرسال الرسالة.',
              ),
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;
      setState(() => isSending = false);
      showMessage(
        tr(
          'Erreur lors de l’envoi du message.',
          'Error sending message.',
          'حدث خطأ أثناء إرسال الرسالة.',
        ),
        isError: true,
      );
      debugPrint('Send message error: $e');
    }
  }

  bool isMyMessage(Map<String, dynamic> message) {
    final senderId = int.tryParse(
      message['sender_id']?.toString() ??
          asMap(message['sender'])['id']?.toString() ??
          '',
    );

    return currentUserId != null && senderId == currentUserId;
  }

  String messageTime(Map<String, dynamic> message) {
    final value = message['created_at'];

    if (value == null) return '';

    final date = DateTime.tryParse(value.toString());
    if (date == null) return '';

    return '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  String get conversationName {
    final participants = widget.conversation['participants'];

    if (participants is List) {
      for (final item in participants) {
        final participant = asMap(item);
        final user = asMap(participant['user']);

        if (user.isNotEmpty) {
          final name = '${user['prenom'] ?? ''} ${user['nom'] ?? ''}'.trim();

          if (name.isNotEmpty) return name;
          if (user['name'] != null) return user['name'].toString();
        }
      }
    }

    final otherUser = asMap(widget.conversation['other_user']);

    final name =
        '${otherUser['prenom'] ?? ''} ${otherUser['nom'] ?? ''}'.trim();

    if (name.isNotEmpty) return name;
    if (otherUser['name'] != null) {
      return otherUser['name'].toString();
    }

    return tr('Conversation', 'Conversation', 'محادثة');
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scrollController.hasClients) return;

      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    });
  }

  void showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  Widget buildMessageBubble(Map<String, dynamic> message) {
    final mine = isMyMessage(message);

    final content = message['contenu']?.toString() ??
        message['message']?.toString() ??
        '';

    return Align(
      alignment: mine ? Alignment.centerRight : Alignment.centerLeft,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.of(context).size.width * 0.76,
        ),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: mine ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(17),
            topRight: const Radius.circular(17),
            bottomLeft: Radius.circular(mine ? 17 : 4),
            bottomRight: Radius.circular(mine ? 4 : 17),
          ),
          border: mine
              ? null
              : Border.all(color: const Color(0xFFE5EEE7)),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 7,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              content,
              style: TextStyle(
                color: mine ? Colors.white : AppColors.darkGreen,
                fontSize: 14,
                height: 1.45,
              ),
            ),
            const SizedBox(height: 6),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  messageTime(message),
                  style: TextStyle(
                    color: mine
                        ? Colors.white70
                        : AppColors.secondaryText,
                    fontSize: 10,
                  ),
                ),
                if (mine) ...[
                  const SizedBox(width: 4),
                  const Icon(
                    Icons.done_all,
                    size: 13,
                    color: Colors.white70,
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final fontFamily = isArabic ? 'Cairo' : 'Inter';

    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
              fontFamily: fontFamily,
            ),
        primaryTextTheme: Theme.of(context).primaryTextTheme.apply(
              fontFamily: fontFamily,
            ),
      ),
      child: Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: Column(
            children: [
              _buildChatHeader(),
              Expanded(
                child: isLoading
                    ? const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      )
                    : messages.isEmpty
                        ? _buildEmptyMessages()
                        : ListView.builder(
                            controller: scrollController,
                            padding: const EdgeInsets.fromLTRB(
                              16,
                              18,
                              16,
                              18,
                            ),
                            itemCount: messages.length,
                            itemBuilder: (context, index) {
                              return buildMessageBubble(messages[index]);
                            },
                          ),
              ),
              _buildMessageInput(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildChatHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(12, 43, 15, 18),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            Color(0xFF237A57),
            Color(0xFF18563D),
          ],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(23),
          bottomRight: Radius.circular(23),
        ),
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(
              isArabic
                  ? Icons.arrow_forward_rounded
                  : Icons.arrow_back_rounded,
              color: Colors.white,
            ),
          ),
          CircleAvatar(
            radius: 23,
            backgroundColor: Colors.white.withValues(alpha: 0.17),
            child: const Icon(
              Icons.person_outline_rounded,
              color: Colors.white,
              size: 26,
            ),
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  conversationName,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 4),
                Row(
                  children: [
                    Container(
                      width: 7,
                      height: 7,
                      decoration: const BoxDecoration(
                        color: Color(0xFF8FE0A8),
                        shape: BoxShape.circle,
                      ),
                    ),
                    const SizedBox(width: 6),
                    Text(
                      tr(
                        'Conversation',
                        'Conversation',
                        'محادثة',
                      ),
                      style: TextStyle(
                        color: Colors.white.withValues(alpha: 0.82),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: isLoading ? null : loadMessages,
            tooltip: tr('Actualiser', 'Refresh', 'تحديث'),
            icon: const Icon(
              Icons.refresh_rounded,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyMessages() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 85,
              height: 85,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.09),
                shape: BoxShape.circle,
              ),
              child: const Icon(
                Icons.forum_outlined,
                color: AppColors.primary,
                size: 39,
              ),
            ),
            const SizedBox(height: 17),
            Text(
              tr(
                'Aucun message pour le moment.',
                'No messages yet.',
                'لا توجد رسائل حالياً.',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.darkGreen,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              tr(
                'Envoyez votre premier message.',
                'Send your first message.',
                'أرسل أول رسالة.',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildMessageInput() {
    return Container(
      padding: const EdgeInsets.fromLTRB(13, 11, 13, 12),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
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
              child: TextField(
                controller: messageController,
                minLines: 1,
                maxLines: 4,
                textCapitalization: TextCapitalization.sentences,
                decoration: InputDecoration(
                  hintText: tr(
                    'Écrire un message...',
                    'Write a message...',
                    'اكتب رسالة...',
                  ),
                  filled: true,
                  fillColor: AppColors.background,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 17,
                    vertical: 13,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: BorderSide.none,
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(24),
                    borderSide: const BorderSide(
                      color: AppColors.primary,
                      width: 1,
                    ),
                  ),
                ),
                onSubmitted: (_) => sendMessage(),
              ),
            ),
            const SizedBox(width: 9),
            SizedBox(
              width: 47,
              height: 47,
              child: ElevatedButton(
                onPressed: isSending ? null : sendMessage,
                style: ElevatedButton.styleFrom(
                  padding: EdgeInsets.zero,
                  backgroundColor: AppColors.primary,
                  foregroundColor: Colors.white,
                  elevation: 0,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(16),
                  ),
                ),
                child: isSending
                    ? const SizedBox(
                        width: 19,
                        height: 19,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: Colors.white,
                        ),
                      )
                    : const Icon(
                        Icons.send_rounded,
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
