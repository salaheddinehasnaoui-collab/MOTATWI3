
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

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

class _VolunteerMessagesScreenState
    extends State<VolunteerMessagesScreen> {
  bool isLoading = true;
  String? errorMessage;

  List<dynamic> conversations = [];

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

  Future<void> loadConversations() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final response = await ApiService.get('conversations');

    if (!mounted) return;

    if (response['success'] == true) {
      final data = response['data'];
      List<dynamic> result = [];

      if (data is Map && data['conversations'] is Map) {
        final paginator = data['conversations'];

        if (paginator['data'] is List) {
          result = paginator['data'];
        }
      } else if (data is Map && data['conversations'] is List) {
        result = data['conversations'];
      }

      setState(() {
        conversations = result;
        isLoading = false;
      });
    } else {
      setState(() {
        errorMessage = response['message'] ??
            tr(
              'Impossible de charger les conversations.',
              'Unable to load conversations.',
              'تعذر تحميل المحادثات.',
            );
        isLoading = false;
      });
    }
  }

  Map<String, dynamic> getOtherParticipant(dynamic conversation) {
    if (conversation is! Map) return {};

    final participants = conversation['participants'];

    if (participants is! List) return {};

    for (final participant in participants) {
      if (participant is! Map) continue;

      final user = participant['user'];

      if (user is! Map) continue;

      if (user['role'] != 'volunteer') {
        return Map<String, dynamic>.from(user);
      }
    }

    if (participants.isNotEmpty && participants.first is Map) {
      final firstUser = participants.first['user'];

      if (firstUser is Map) {
        return Map<String, dynamic>.from(firstUser);
      }
    }

    return {};
  }

  String getFullName(Map<String, dynamic> user) {
    final prenom = user['prenom']?.toString() ?? '';
    final nom = user['nom']?.toString() ?? '';

    final fullName = '$prenom $nom'.trim();

    return fullName.isEmpty
        ? tr('Utilisateur', 'User', 'مستخدم')
        : fullName;
  }

  String getLastMessage(dynamic conversation) {
    if (conversation is! Map) {
      return tr('Aucun message', 'No messages', 'لا توجد رسائل');
    }

    final messages = conversation['messages'];

    if (messages is List && messages.isNotEmpty) {
      final lastMessage = messages.first;

      if (lastMessage is Map) {
        return lastMessage['contenu']?.toString() ??
            tr('Aucun message', 'No messages', 'لا توجد رسائل');
      }
    }

    return tr('Aucun message', 'No messages', 'لا توجد رسائل');
  }

  String formatDate(dynamic value) {
    if (value == null) return '';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');

      return '$day/$month/${date.year}';
    } catch (_) {
      return '';
    }
  }

  Future<void> openConversation(
      Map<String, dynamic> conversation,
      Map<String, dynamic> user,
      ) async {
    final conversationId = conversation['id'];

    if (conversationId == null) return;

    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => VolunteerChatScreen(
          conversationId: conversationId,
          contactName: getFullName(user),
          selectedLanguage: widget.selectedLanguage,
        ),
      ),
    );

    if (mounted) {
      loadConversations();
    }
  }

  Widget buildConversationCard(dynamic item) {
    if (item is! Map) return const SizedBox.shrink();

    final conversation = Map<String, dynamic>.from(item);
    final user = getOtherParticipant(conversation);

    final name = getFullName(user);
    final lastMessage = getLastMessage(conversation);

    final messages = conversation['messages'];
    dynamic lastMessageDate;

    if (messages is List && messages.isNotEmpty) {
      final message = messages.first;
      if (message is Map) {
        lastMessageDate = message['created_at'];
      }
    }

    return Card(
      color: AppColors.card,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 12),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(15),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(15),
        onTap: () => openConversation(conversation, user),
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor:
                AppColors.primary.withValues(alpha: 0.12),
                child: Text(
                  name.isNotEmpty ? name[0].toUpperCase() : '?',
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                    fontSize: 18,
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
                      style: const TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      lastMessage,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 13,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                children: [
                  if (lastMessageDate != null)
                    Text(
                      formatDate(lastMessageDate),
                      style: const TextStyle(
                        fontSize: 10,
                        color: AppColors.secondaryText,
                      ),
                    ),
                  const SizedBox(height: 8),
                  const Icon(
                    Icons.arrow_forward_ios,
                    size: 15,
                    color: AppColors.secondaryText,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 130),
        const Icon(
          Icons.chat_bubble_outline,
          size: 65,
          color: AppColors.secondaryText,
        ),
        const SizedBox(height: 18),
        Center(
          child: Text(
            tr(
              'Aucune conversation pour le moment.',
              'No conversations yet.',
              'لا توجد محادثات حاليا.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 15,
              color: AppColors.secondaryText,
            ),
          ),
        ),
      ],
    );
  }

  Widget buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 130),
        const Icon(
          Icons.cloud_off,
          size: 55,
          color: AppColors.secondaryText,
        ),
        const SizedBox(height: 16),
        Center(
          child: Text(
            errorMessage ??
                tr(
                  'Une erreur est survenue.',
                  'An error occurred.',
                  'حدث خطأ.',
                ),
            textAlign: TextAlign.center,
          ),
        ),
        const SizedBox(height: 16),
        Center(
          child: ElevatedButton.icon(
            onPressed: loadConversations,
            icon: const Icon(Icons.refresh),
            label: Text(
              tr('Réessayer', 'Try again', 'إعادة المحاولة'),
            ),
          ),
        ),
      ],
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
        body: isLoading
            ? const Center(
          child: CircularProgressIndicator(
            color: AppColors.primary,
          ),
        )
            : RefreshIndicator(
          onRefresh: loadConversations,
          color: AppColors.primary,
          child: errorMessage != null
              ? buildErrorState()
              : conversations.isEmpty
              ? buildEmptyState()
              : ListView(
            physics:
            const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      tr(
                        'Mes conversations',
                        'My conversations',
                        'محادثاتي',
                      ),
                      style: const TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: AppColors.darkGreen,
                      ),
                    ),
                  ),
                  Text(
                    '${conversations.length}',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              ...conversations.map(buildConversationCard),
            ],
          ),
        ),
      ),
    ),
    );
  }
}

// --------------------------------------------------
// CHAT SCREEN
// --------------------------------------------------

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
  State<VolunteerChatScreen> createState() =>
      _VolunteerChatScreenState();
}

class _VolunteerChatScreenState extends State<VolunteerChatScreen> {
  final TextEditingController messageController =
  TextEditingController();

  final ScrollController scrollController = ScrollController();

  List<dynamic> messages = [];

  bool isLoading = true;
  bool isSending = false;
  bool isLoadingProfile = true;

  String? errorMessage;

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
    initializeChat();
  }

  @override
  void dispose() {
    messageController.dispose();
    scrollController.dispose();
    super.dispose();
  }

  Future<void> initializeChat() async {
    await loadCurrentUser();

    if (!mounted) return;

    await loadMessages();
  }

  // Récupérer l'ID du compte connecté depuis Laravel.
  Future<void> loadCurrentUser() async {
    final response = await ApiService.get('profile');

    if (!mounted) return;

    if (response['success'] == true) {
      final data = response['data'];

      dynamic user;

      if (data is Map) {
        user = data['user'] ?? data['data'] ?? data;
      }

      if (user is Map && user['id'] != null) {
        final parsedId = int.tryParse(user['id'].toString());

        setState(() {
          currentUserId = parsedId;
          isLoadingProfile = false;
        });

        return;
      }
    }

    setState(() {
      isLoadingProfile = false;
    });

    showMessage(
      tr(
        'Impossible de récupérer votre profil. Les messages ne peuvent pas être identifiés correctement.',
        'Unable to retrieve your profile. Messages cannot be identified correctly.',
        'تعذر استرجاع ملفك الشخصي. لا يمكن تحديد الرسائل بشكل صحيح.',
      ),
    );
  }

  Future<void> loadMessages() async {
    if (!mounted) return;

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final id = widget.conversationId;

    final response = await ApiService.get(
      'conversations/$id/messages',
    );

    if (!mounted) return;

    if (response['success'] == true) {
      final data = response['data'];
      List<dynamic> result = [];

      if (data is Map && data['messages'] is Map) {
        final paginator = data['messages'];

        if (paginator['data'] is List) {
          result = paginator['data'];
        }
      } else if (data is Map && data['messages'] is List) {
        result = data['messages'];
      }

      setState(() {
        messages = result;
        isLoading = false;
      });

      await markAsRead();
      scrollToBottom();
    } else {
      setState(() {
        errorMessage = response['message'] ??
            tr(
              'Impossible de charger les messages.',
              'Unable to load messages.',
              'تعذر تحميل الرسائل.',
            );
        isLoading = false;
      });
    }
  }

  Future<void> markAsRead() async {
    final id = widget.conversationId;

    await ApiService.put(
      'conversations/$id/read',
      {},
    );
  }

  Future<void> sendMessage() async {
    final contenu = messageController.text.trim();

    if (contenu.isEmpty || isSending) return;

    setState(() {
      isSending = true;
    });

    final id = widget.conversationId;

    final response = await ApiService.post(
      'conversations/$id/messages',
      {
        'contenu': contenu,
      },
    );

    if (!mounted) return;

    if (response['success'] == true) {
      messageController.clear();
      await loadMessages();
    } else {
      showMessage(
        response['message'] ??
            tr(
              'Impossible d’envoyer le message.',
              'Unable to send the message.',
              'تعذر إرسال الرسالة.',
            ),
      );
    }

    if (mounted) {
      setState(() {
        isSending = false;
      });
    }
  }

  void scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !scrollController.hasClients) return;

      scrollController.animateTo(
        scrollController.position.maxScrollExtent,
        duration: const Duration(milliseconds: 300),
        curve: Curves.easeOut,
      );
    });
  }

  void showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  String formatTime(dynamic value) {
    if (value == null) return '';

    try {
      final date = DateTime.parse(value.toString()).toLocal();

      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');

      return '$hour:$minute';
    } catch (_) {
      return '';
    }
  }

  // Comparer sender_id avec l'ID du compte connecté.
  bool isMyMessage(dynamic message) {
    if (message is! Map) return false;

    final senderId = message['sender_id'];

    if (senderId == null || currentUserId == null) {
      return false;
    }

    return senderId.toString() == currentUserId.toString();
  }

  Widget buildMessageBubble(dynamic item) {
    if (item is! Map) return const SizedBox.shrink();

    final message = Map<String, dynamic>.from(item);
    final contenu = message['contenu']?.toString() ?? '';

    final sender = message['sender'];
    final mine = isMyMessage(message);

    return Align(
      alignment: mine
          ? Alignment.centerRight
          : Alignment.centerLeft,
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
            topLeft: const Radius.circular(15),
            topRight: const Radius.circular(15),
            bottomLeft: Radius.circular(mine ? 15 : 3),
            bottomRight: Radius.circular(mine ? 3 : 15),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.04),
              blurRadius: 4,
              offset: const Offset(0, 2),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            if (!mine && sender is Map)
              Padding(
                padding: const EdgeInsets.only(bottom: 4),
                child: Text(
                  '${sender['prenom'] ?? ''} ${sender['nom'] ?? ''}'
                      .trim(),
                  style: const TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
              ),
            Text(
              contenu,
              style: TextStyle(
                fontSize: 14,
                color: mine ? Colors.white : Colors.black87,
              ),
            ),
            const SizedBox(height: 5),
            Text(
              formatTime(message['created_at']),
              style: TextStyle(
                fontSize: 10,
                color: mine ? Colors.white70 : Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildMessagesList() {
    if (messages.isEmpty) {
      return ListView(
        controller: scrollController,
        physics: const AlwaysScrollableScrollPhysics(),
        children: [
          const SizedBox(height: 180),
          const Icon(
            Icons.chat_bubble_outline,
            size: 55,
            color: AppColors.secondaryText,
          ),
          const SizedBox(height: 12),
          Center(
            child: Text(
              tr(
                'Aucun message. Envoyez le premier message !',
                'No messages. Send the first message!',
                'لا توجد رسائل. أرسل أول رسالة!',
              ),
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: AppColors.secondaryText,
              ),
            ),
          ),
        ],
      );
    }

    return ListView.builder(
      controller: scrollController,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(16),
      itemCount: messages.length,
      itemBuilder: (context, index) {
        return buildMessageBubble(messages[index]);
      },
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
          elevation: 0,
          scrolledUnderElevation: 0,
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          title: Text(
            widget.contactName,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 17,
            ),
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
              child: isLoading || isLoadingProfile
                  ? const Center(
                child: CircularProgressIndicator(
                  color: AppColors.primary,
                ),
              )
                  : errorMessage != null
                  ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(
                        Icons.cloud_off,
                        size: 45,
                        color: AppColors.secondaryText,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        errorMessage!,
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 12),
                      ElevatedButton(
                        onPressed: loadMessages,
                        child: Text(
                          tr(
                            'Réessayer',
                            'Try again',
                            'إعادة المحاولة',
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              )
                  : RefreshIndicator(
                onRefresh: loadMessages,
                color: AppColors.primary,
                child: buildMessagesList(),
              ),
            ),
            Container(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
              decoration: const BoxDecoration(
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black12,
                    blurRadius: 5,
                    offset: Offset(0, -2),
                  ),
                ],
              ),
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
                          contentPadding:
                          const EdgeInsets.symmetric(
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
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                            : const Icon(
                          Icons.send,
                          color: Colors.white,
                          size: 20,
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
