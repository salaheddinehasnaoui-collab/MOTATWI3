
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

    final response = await ApiService.get('conversations');

    if (!mounted) return;

    if (response['success'] == true) {
      conversations = extractList(response['data'], 'conversations');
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

    setState(() => isLoading = false);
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
        backgroundColor:
        isError ? AppColors.error : AppColors.primary,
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
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
          fontFamily: widget.selectedLanguage == 'العربية' ? 'Cairo' : 'Inter',
        ),
        primaryTextTheme: Theme.of(context).primaryTextTheme.apply(
          fontFamily: widget.selectedLanguage == 'العربية' ? 'Cairo' : 'Inter',
        ),
      ),
      child: Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          foregroundColor: Colors.white,
          title: Text(
            tr('Messages', 'Messages', 'الرسائل'),
            style: const TextStyle(
              color: Colors.white,
              fontWeight: FontWeight.bold,
            ),
          ),
          backgroundColor: AppColors.primary,
          elevation: 0,
          actions: [
            IconButton(
              onPressed: loadConversations,
              icon: const Icon(Icons.refresh),
              tooltip: tr('Actualiser', 'Refresh', 'تحديث'),
            ),
          ],
        ),
        body: isLoading
            ? const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
        )
            : RefreshIndicator(
          onRefresh: loadConversations,
          color: AppColors.primary,
          child: conversations.isEmpty
              ? ListView(
            children: [
              const SizedBox(height: 130),
              const Icon(
                Icons.chat_bubble_outline,
                size: 65,
                color: AppColors.secondaryText,
              ),
              const SizedBox(height: 16),
              Center(
                child: Text(
                  tr(
                    'Aucune conversation pour le moment.',
                    'No conversations yet.',
                    'لا توجد محادثات حالياً.',
                  ),
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 15,
                  ),
                ),
              ),
            ],
          )
              : ListView.separated(
            padding: const EdgeInsets.all(16),
            itemCount: conversations.length,
            separatorBuilder: (_, __) =>
            const SizedBox(height: 10),
            itemBuilder: (context, index) {
              final conversation = conversations[index];

              return Card(
                color: Colors.white,
                elevation: 1,
                margin: EdgeInsets.zero,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 8,
                  ),
                  onTap: () =>
                      openConversation(conversation),
                  leading: const CircleAvatar(
                    radius: 25,
                    backgroundColor: Color(0xFFE5F1EA),
                    child: Icon(
                      Icons.person_outline,
                      color: AppColors.primary,
                      size: 27,
                    ),
                  ),
                  title: Text(
                    participantName(conversation),
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.darkGreen,
                    ),
                  ),
                  subtitle: Padding(
                    padding: const EdgeInsets.only(top: 5),
                    child: Text(
                      lastMessage(conversation),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 13,
                      ),
                    ),
                  ),
                  trailing: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        conversationDate(conversation),
                        style: const TextStyle(
                          color: AppColors.secondaryText,
                          fontSize: 11,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Icon(
                        isArabic
                            ? Icons.chevron_left
                            : Icons.chevron_right,
                        color: AppColors.secondaryText,
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ),
    );
  }
}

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
  final TextEditingController messageController =
  TextEditingController();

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
        user['id']?.toString() ??
            data['id']?.toString() ??
            '',
      );
    }

    setState(() => isLoading = false);

    await markAsRead();
    scrollToBottom();
  }

  Future<void> markAsRead() async {
    await ApiService.put(
      'conversations/${widget.conversation['id']}/read',
      {},
    );
  }

  Future<void> sendMessage() async {
    final content = messageController.text.trim();

    if (content.isEmpty || isSending) return;

    setState(() => isSending = true);

    final response = await ApiService.post(
      'conversations/${widget.conversation['id']}/messages',
      {
        'contenu': content,
      },
    );

    if (!mounted) return;

    setState(() => isSending = false);

    if (response['success'] == true) {
      messageController.clear();
      await loadMessages();
    } else {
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
        backgroundColor:
        isError ? AppColors.error : AppColors.primary,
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
          maxWidth: MediaQuery.of(context).size.width * 0.75,
        ),
        margin: const EdgeInsets.symmetric(vertical: 5),
        padding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 10,
        ),
        decoration: BoxDecoration(
          color: mine ? AppColors.primary : Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: const Radius.circular(16),
            topRight: const Radius.circular(16),
            bottomLeft: Radius.circular(mine ? 16 : 3),
            bottomRight: Radius.circular(mine ? 3 : 16),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              content,
              style: TextStyle(
                color: mine ? Colors.white : AppColors.darkGreen,
                fontSize: 14,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              messageTime(message),
              style: TextStyle(
                color: mine
                    ? Colors.white70
                    : AppColors.secondaryText,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Theme(
      data: Theme.of(context).copyWith(
        textTheme: Theme.of(context).textTheme.apply(
          fontFamily: widget.selectedLanguage == 'العربية' ? 'Cairo' : 'Inter',
        ),
        primaryTextTheme: Theme.of(context).primaryTextTheme.apply(
          fontFamily: widget.selectedLanguage == 'العربية' ? 'Cairo' : 'Inter',
        ),
      ),
      child: Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: AppBar(
          foregroundColor: Colors.white,
          backgroundColor: Colors.white,
          elevation: 1,
          title: Row(
            children: [
              const CircleAvatar(
                backgroundColor: Color(0xFFE5F1EA),
                child: Icon(
                  Icons.person_outline,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  conversationName,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
          actions: [
            IconButton(
              onPressed: loadMessages,
              icon: const Icon(Icons.refresh),
              tooltip: tr('Actualiser', 'Refresh', 'تحديث'),
            ),
          ],
        ),
        body: Column(
          children: [
            Expanded(
              child: isLoading
                  ? const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              )
                  : messages.isEmpty
                  ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.chat_bubble_outline,
                      size: 55,
                      color: AppColors.secondaryText,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      tr(
                        'Aucun message pour le moment.',
                        'No messages yet.',
                        'لا توجد رسائل حالياً.',
                      ),
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              )
                  : ListView.builder(
                controller: scrollController,
                padding: const EdgeInsets.all(16),
                itemCount: messages.length,
                itemBuilder: (context, index) {
                  return buildMessageBubble(messages[index]);
                },
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              color: Colors.white,
              child: SafeArea(
                top: false,
                child: Row(
                  children: [
                    Expanded(
                      child: TextField(
                        controller: messageController,
                        minLines: 1,
                        maxLines: 4,
                        textCapitalization:
                        TextCapitalization.sentences,
                        decoration: InputDecoration(
                          hintText: tr(
                            'Écrire un message...',
                            'Write a message...',
                            'اكتب رسالة...',
                          ),
                          filled: true,
                          fillColor: AppColors.background,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 12,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(25),
                            borderSide: BorderSide.none,
                          ),
                        ),
                        onSubmitted: (_) => sendMessage(),
                      ),
                    ),
                    const SizedBox(width: 8),
                    CircleAvatar(
                      backgroundColor: AppColors.primary,
                      child: IconButton(
                        onPressed: isSending ? null : sendMessage,
                        icon: isSending
                            ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                            : const Icon(
                          Icons.send,
                          color: Colors.white,
                          size: 19,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
    );
  }
}
