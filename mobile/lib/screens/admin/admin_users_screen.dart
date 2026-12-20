
import 'package:flutter/material.dart';

import '../../services/api_service.dart';
import '../../theme/app_colors.dart';

class AdminUsersScreen extends StatefulWidget {
  final String selectedLanguage;

  const AdminUsersScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<AdminUsersScreen> createState() => _AdminUsersScreenState();
}

class _AdminUsersScreenState extends State<AdminUsersScreen> {
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> users = [];
  final Set<int> _updatingIds = {};

  bool isLoading = true;
  String? errorMessage;

  String selectedFilter = 'all';
  String searchQuery = '';

  int currentPage = 1;
  int lastPage = 1;
  int totalUsers = 0;

  bool get isArabic => widget.selectedLanguage == 'العربية';
  bool get isEnglish => widget.selectedLanguage == 'English';

  TextDirection get textDirection =>
      isArabic ? TextDirection.rtl : TextDirection.ltr;

  String get fontFamily => isArabic ? 'Cairo' : 'Inter';

  String tr(String fr, String en, String ar) {
    if (isArabic) return ar;
    if (isEnglish) return en;
    return fr;
  }

  @override
  void initState() {
    super.initState();
    loadUsers();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Map<String, dynamic> asMap(dynamic value) {
    if (value is Map<String, dynamic>) return value;
    if (value is Map) {
      return value.map(
        (key, value) => MapEntry(key.toString(), value),
      );
    }
    return {};
  }

  List<dynamic> asList(dynamic value) {
    if (value is List) return value;
    return [];
  }

  String userName(Map<String, dynamic> user) {
    final firstName = (user['prenom'] ?? '').toString().trim();
    final lastName = (user['nom'] ?? '').toString().trim();
    final fullName = '$firstName $lastName'.trim();

    if (fullName.isNotEmpty) return fullName;

    return (user['name'] ??
            user['email'] ??
            tr('Utilisateur', 'User', 'مستخدم'))
        .toString();
  }

  String roleLabel(String role) {
    switch (role) {
      case 'volunteer':
        return tr('Bénévole', 'Volunteer', 'متطوع');
      case 'association':
        return tr('Association', 'Association', 'جمعية');
      case 'admin':
        return tr('Administrateur', 'Administrator', 'مدير');
      default:
        return role.isEmpty ? '-' : role;
    }
  }

  Color roleColor(String role) {
    switch (role) {
      case 'volunteer':
        return AppColors.primary;
      case 'association':
        return AppColors.accent;
      case 'admin':
        return AppColors.darkGreen;
      default:
        return AppColors.secondaryText;
    }
  }

  IconData roleIcon(String role) {
    switch (role) {
      case 'association':
        return Icons.groups_outlined;
      case 'admin':
        return Icons.admin_panel_settings_outlined;
      default:
        return Icons.person_outline;
    }
  }

  bool isActive(Map<String, dynamic> user) {
    final value = user['is_active'];
    return value == true || value == 1 || value == '1';
  }

  String statusLabel(bool active) {
    return active
        ? tr('Actif', 'Active', 'نشط')
        : tr('Désactivé', 'Disabled', 'معطل');
  }

  String languageLabel(dynamic language) {
    switch (language.toString().toLowerCase()) {
      case 'fr':
        return 'Français';
      case 'en':
        return 'English';
      case 'ar':
        return 'العربية';
      default:
        return language?.toString() ?? '-';
    }
  }

  Future<void> loadUsers({int? page}) async {
    if (page != null) {
      currentPage = page;
    }

    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final response = await ApiService.get(
      'admin/users?page=$currentPage',
    );

    if (!mounted) return;

    if (response['success'] == true) {
      final data = asMap(response['data']);
      final paginator = asMap(data['users']);

      final rawUsers = asList(
        paginator['data'] ?? data['users'],
      );

      setState(() {
        users = rawUsers.map((item) => asMap(item)).toList();

        currentPage = int.tryParse(
              '${paginator['current_page'] ?? currentPage}',
            ) ??
            currentPage;

        lastPage = int.tryParse(
              '${paginator['last_page'] ?? 1}',
            ) ??
            1;

        totalUsers = int.tryParse(
              '${paginator['total'] ?? users.length}',
            ) ??
            users.length;

        if (lastPage < 1) lastPage = 1;
        if (currentPage > lastPage) currentPage = lastPage;

        isLoading = false;
      });
    } else {
      setState(() {
        isLoading = false;
        errorMessage = response['message']?.toString() ??
            tr(
              'Impossible de charger les utilisateurs.',
              'Unable to load users.',
              'تعذر تحميل المستخدمين.',
            );
      });
    }
  }

  List<Map<String, dynamic>> get filteredUsers {
    return users.where((user) {
      final role = (user['role'] ?? '').toString();
      final active = isActive(user);

      bool matchesFilter = true;

      switch (selectedFilter) {
        case 'volunteer':
          matchesFilter = role == 'volunteer';
          break;
        case 'association':
          matchesFilter = role == 'association';
          break;
        case 'active':
          matchesFilter = active;
          break;
        case 'disabled':
          matchesFilter = !active;
          break;
        default:
          matchesFilter = true;
      }

      final query = searchQuery.toLowerCase().trim();

      final name = userName(user).toLowerCase();
      final email = (user['email'] ?? '').toString().toLowerCase();
      final phone = (user['telephone'] ?? '').toString().toLowerCase();

      final matchesSearch = query.isEmpty ||
          name.contains(query) ||
          email.contains(query) ||
          phone.contains(query);

      return matchesFilter && matchesSearch;
    }).toList();
  }

  void showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(message),
          backgroundColor:
              isError ? AppColors.error : AppColors.primary,
          behavior: SnackBarBehavior.floating,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      );
  }

  Future<void> showUserDetails(int userId) async {
    final response = await ApiService.get('admin/users/$userId');

    if (!mounted) return;

    if (response['success'] != true) {
      showMessage(
        response['message']?.toString() ??
            tr(
              'Impossible de charger les détails.',
              'Unable to load details.',
              'تعذر تحميل التفاصيل.',
            ),
        isError: true,
      );
      return;
    }

    final data = asMap(response['data']);
    final user = asMap(data['user']);

    if (user.isEmpty) {
      showMessage(
        tr(
          'Les informations utilisateur sont indisponibles.',
          'User information is unavailable.',
          'معلومات المستخدم غير متوفرة.',
        ),
        isError: true,
      );
      return;
    }

    if (!mounted) return;

    await showDialog<void>(
      context: context,
      builder: (dialogContext) {
        final active = isActive(user);
        final role = (user['role'] ?? '').toString();

        return Theme(
          data: Theme.of(context).copyWith(
            textTheme: Theme.of(context).textTheme.apply(
                  fontFamily: fontFamily,
                ),
            primaryTextTheme:
                Theme.of(context).primaryTextTheme.apply(
                      fontFamily: fontFamily,
                    ),
          ),
          child: Directionality(
            textDirection: textDirection,
            child: Dialog(
              backgroundColor: AppColors.card,
              insetPadding: const EdgeInsets.symmetric(horizontal: 22),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: SingleChildScrollView(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Align(
                        alignment: AlignmentDirectional.topEnd,
                        child: IconButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          icon: const Icon(Icons.close),
                          color: AppColors.secondaryText,
                        ),
                      ),
                      CircleAvatar(
                        radius: 38,
                        backgroundColor:
                            roleColor(role).withValues(alpha: 0.12),
                        child: Icon(
                          roleIcon(role),
                          color: roleColor(role),
                          size: 36,
                        ),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        userName(user),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 9),
                      _statusBadge(active),
                      const SizedBox(height: 22),
                      _detail(
                        tr('Nom complet', 'Full name', 'الاسم الكامل'),
                        userName(user),
                        Icons.person_outline,
                      ),
                      _detail(
                        tr('Email', 'Email', 'البريد الإلكتروني'),
                        (user['email'] ?? '-').toString(),
                        Icons.email_outlined,
                      ),
                      _detail(
                        tr('Téléphone', 'Phone', 'الهاتف'),
                        (user['telephone'] ?? '-').toString(),
                        Icons.phone_outlined,
                      ),
                      _detail(
                        tr('Rôle', 'Role', 'الدور'),
                        roleLabel(role),
                        Icons.badge_outlined,
                      ),
                      _detail(
                        tr('Langue', 'Language', 'اللغة'),
                        languageLabel(user['langue']),
                        Icons.language_outlined,
                      ),
                      _detail(
                        tr('Statut', 'Status', 'الحالة'),
                        statusLabel(active),
                        Icons.verified_user_outlined,
                      ),
                      _detail(
                        tr('Date de création', 'Created at', 'تاريخ الإنشاء'),
                        (user['created_at'] ?? '-').toString(),
                        Icons.calendar_today_outlined,
                      ),
                      const SizedBox(height: 12),
                      SizedBox(
                        width: double.infinity,
                        child: OutlinedButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          style: OutlinedButton.styleFrom(
                            foregroundColor: AppColors.primary,
                            side: const BorderSide(
                              color: AppColors.primary,
                            ),
                            padding: const EdgeInsets.symmetric(vertical: 13),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(13),
                            ),
                          ),
                          child: Text(
                            tr('Fermer', 'Close', 'إغلاق'),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _statusBadge(bool active) {
    final color = active ? AppColors.primary : AppColors.error;

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            active ? Icons.check_circle : Icons.block,
            color: color,
            size: 14,
          ),
          const SizedBox(width: 6),
          Text(
            statusLabel(active),
            style: TextStyle(
              color: color,
              fontSize: 11,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  Widget _detail(String label, String value, IconData icon) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 10),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(13),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            color: AppColors.primary,
            size: 19,
          ),
          const SizedBox(width: 11),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 4),
                SelectableText(
                  value,
                  style: const TextStyle(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.w600,
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Future<void> toggleUserStatus(Map<String, dynamic> user) async {
    final userId = int.tryParse('${user['id']}');

    if (userId == null || _updatingIds.contains(userId)) return;

    if ((user['role'] ?? '').toString() == 'admin') {
      showMessage(
        tr(
          'Le compte administrateur ne peut pas être désactivé.',
          'The administrator account cannot be disabled.',
          'لا يمكن تعطيل حساب المدير.',
        ),
        isError: true,
      );
      return;
    }

    final currentlyActive = isActive(user);

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return Directionality(
          textDirection: textDirection,
          child: AlertDialog(
            backgroundColor: AppColors.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              currentlyActive
                  ? tr(
                      'Désactiver le compte ?',
                      'Disable account?',
                      'تعطيل الحساب؟',
                    )
                  : tr(
                      'Activer le compte ?',
                      'Activate account?',
                      'تفعيل الحساب؟',
                    ),
              style: const TextStyle(
                color: AppColors.darkGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: Text(
              currentlyActive
                  ? tr(
                      'Voulez-vous vraiment désactiver ce compte ?',
                      'Are you sure you want to disable this account?',
                      'هل تريد حقاً تعطيل هذا الحساب؟',
                    )
                  : tr(
                      'Voulez-vous vraiment activer ce compte ?',
                      'Are you sure you want to activate this account?',
                      'هل تريد حقاً تفعيل هذا الحساب؟',
                    ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext, false),
                child: Text(
                  tr('Annuler', 'Cancel', 'إلغاء'),
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                  ),
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: currentlyActive
                      ? AppColors.error
                      : AppColors.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                onPressed: () => Navigator.pop(dialogContext, true),
                child: Text(
                  currentlyActive
                      ? tr('Désactiver', 'Disable', 'تعطيل')
                      : tr('Activer', 'Activate', 'تفعيل'),
                ),
              ),
            ],
          ),
        );
      },
    );

    if (confirmed != true || !mounted) return;

    setState(() {
      _updatingIds.add(userId);
    });

    final response = await ApiService.put(
      'admin/users/$userId/toggle-status',
      {},
    );

    if (!mounted) return;

    setState(() {
      _updatingIds.remove(userId);
    });

    if (response['success'] == true) {
      final data = asMap(response['data']);
      final newStatus = data['is_active'];

      setState(() {
        final index = users.indexWhere(
          (item) => int.tryParse('${item['id']}') == userId,
        );

        if (index != -1) {
          users[index]['is_active'] = newStatus ?? !currentlyActive;
        }
      });

      showMessage(
        response['message']?.toString() ??
            (currentlyActive
                ? tr(
                    'Compte désactivé avec succès.',
                    'Account disabled successfully.',
                    'تم تعطيل الحساب بنجاح.',
                  )
                : tr(
                    'Compte activé avec succès.',
                    'Account activated successfully.',
                    'تم تفعيل الحساب بنجاح.',
                  )),
      );
    } else {
      showMessage(
        response['message']?.toString() ??
            tr(
              'Une erreur est survenue.',
              'An error occurred.',
              'حدث خطأ.',
            ),
        isError: true,
      );
    }
  }

  Widget _statCard(
    String title,
    int value,
    IconData icon,
    Color color,
  ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(17),
          border: Border.all(
            color: color.withValues(alpha: 0.16),
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: 0.025),
              blurRadius: 10,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.11),
                borderRadius: BorderRadius.circular(11),
              ),
              child: Icon(icon, color: color, size: 19),
            ),
            const SizedBox(height: 12),
            Text(
              '$value',
              style: const TextStyle(
                color: AppColors.darkGreen,
                fontSize: 21,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _filterChip(String value, String label) {
    final selected = selectedFilter == value;

    return Padding(
      padding: const EdgeInsetsDirectional.only(end: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        onSelected: (_) {
          setState(() {
            selectedFilter = value;
          });
        },
        selectedColor: AppColors.primary.withValues(alpha: 0.13),
        backgroundColor: AppColors.card,
        labelStyle: TextStyle(
          color: selected ? AppColors.primary : AppColors.secondaryText,
          fontWeight: selected ? FontWeight.bold : FontWeight.w500,
          fontSize: 12,
        ),
        side: BorderSide(
          color: selected
              ? AppColors.primary.withValues(alpha: 0.6)
              : Colors.grey.withValues(alpha: 0.16),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
        showCheckmark: false,
      ),
    );
  }

  Widget _userCard(Map<String, dynamic> user) {
    final role = (user['role'] ?? '').toString();
    final active = isActive(user);
    final userId = int.tryParse('${user['id']}');
    final isUpdating =
        userId != null && _updatingIds.contains(userId);

    final color = roleColor(role);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.10),
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: color.withValues(alpha: 0.12),
                child: Icon(
                  roleIcon(role),
                  color: color,
                  size: 23,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      userName(user),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.darkGreen,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      (user['email'] ?? '-').toString(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 7),
              _statusBadge(active),
            ],
          ),
          const SizedBox(height: 14),
          Divider(
            height: 1,
            color: Colors.grey.withValues(alpha: 0.12),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  roleLabel(role),
                  style: TextStyle(
                    color: color,
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const Spacer(),
              TextButton.icon(
                onPressed: userId == null
                    ? null
                    : () => showUserDetails(userId),
                icon: const Icon(
                  Icons.visibility_outlined,
                  size: 17,
                ),
                label: Text(
                  tr('Détails', 'Details', 'التفاصيل'),
                  style: const TextStyle(fontSize: 12),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  padding: const EdgeInsets.symmetric(horizontal: 8),
                ),
              ),
              if (role != 'admin') ...[
                const SizedBox(width: 3),
                isUpdating
                    ? const SizedBox(
                        width: 22,
                        height: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2,
                          color: AppColors.primary,
                        ),
                      )
                    : IconButton(
                        tooltip: active
                            ? tr('Désactiver', 'Disable', 'تعطيل')
                            : tr('Activer', 'Activate', 'تفعيل'),
                        visualDensity: VisualDensity.compact,
                        onPressed: () => toggleUserStatus(user),
                        icon: Icon(
                          active
                              ? Icons.block_outlined
                              : Icons.check_circle_outline,
                          color: active
                              ? AppColors.error
                              : AppColors.primary,
                          size: 21,
                        ),
                      ),
              ],
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildPagination() {
    if (lastPage <= 1) return const SizedBox.shrink();

    return Container(
      margin: const EdgeInsets.only(top: 8, bottom: 20),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: currentPage > 1
                ? () => loadUsers(page: currentPage - 1)
                : null,
            icon: Icon(
              isArabic ? Icons.chevron_right : Icons.chevron_left,
            ),
            color: AppColors.primary,
          ),
          Text(
            '${tr('Page', 'Page', 'الصفحة')} $currentPage / $lastPage',
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
          IconButton(
            onPressed: currentPage < lastPage
                ? () => loadUsers(page: currentPage + 1)
                : null,
            icon: Icon(
              isArabic ? Icons.chevron_left : Icons.chevron_right,
            ),
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(20, 22, 20, 25),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            AppColors.primary,
            AppColors.darkGreen,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(25),
          bottomRight: Radius.circular(25),
        ),
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(15),
            ),
            child: const Icon(
              Icons.manage_accounts_outlined,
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
                  tr(
                    'Gestion des utilisateurs',
                    'User management',
                    'إدارة المستخدمين',
                  ),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  tr(
                    'Gérez les comptes et les accès.',
                    'Manage accounts and access.',
                    'إدارة الحسابات والصلاحيات.',
                  ),
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.82),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            onPressed: isLoading
                ? null
                : () => loadUsers(page: currentPage),
            tooltip: tr('Actualiser', 'Refresh', 'تحديث'),
            icon: const Icon(
              Icons.refresh_rounded,
              color: Colors.white,
              size: 23,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSearchField() {
    return Container(
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.025),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            searchQuery = value;
          });
        },
        style: const TextStyle(
          color: AppColors.darkGreen,
          fontSize: 13,
        ),
        decoration: InputDecoration(
          hintText: tr(
            'Rechercher un utilisateur...',
            'Search for a user...',
            'البحث عن مستخدم...',
          ),
          hintStyle: const TextStyle(
            color: AppColors.secondaryText,
            fontSize: 12,
          ),
          prefixIcon: const Icon(
            Icons.search,
            color: AppColors.primary,
          ),
          suffixIcon: searchQuery.isNotEmpty
              ? IconButton(
                  onPressed: () {
                    _searchController.clear();
                    setState(() {
                      searchQuery = '';
                    });
                  },
                  icon: const Icon(Icons.close),
                )
              : null,
          filled: true,
          fillColor: Colors.transparent,
          contentPadding: const EdgeInsets.symmetric(vertical: 15),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 38),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(19),
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.08),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.people_outline,
              size: 36,
              color: AppColors.primary,
            ),
          ),
          const SizedBox(height: 13),
          Text(
            tr(
              'Aucun utilisateur trouvé.',
              'No users found.',
              'لم يتم العثور على مستخدمين.',
            ),
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontWeight: FontWeight.w500,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildErrorState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 100),
        const Icon(
          Icons.error_outline,
          size: 50,
          color: AppColors.error,
        ),
        const SizedBox(height: 15),
        Center(
          child: Text(
            errorMessage!,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.secondaryText,
            ),
          ),
        ),
        const SizedBox(height: 15),
        Center(
          child: ElevatedButton.icon(
            onPressed: () => loadUsers(page: currentPage),
            icon: const Icon(Icons.refresh),
            label: Text(
              tr('Réessayer', 'Retry', 'إعادة المحاولة'),
            ),
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleUsers = filteredUsers;

    final activeCount = users.where(isActive).length;
    final disabledCount = users.length - activeCount;

    final volunteerCount = users
        .where((user) => user['role'] == 'volunteer')
        .length;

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
        textDirection: textDirection,
        child: Scaffold(
          backgroundColor: AppColors.background,
          body: SafeArea(
            child: RefreshIndicator(
              color: AppColors.primary,
              onRefresh: () => loadUsers(page: currentPage),
              child: isLoading && users.isEmpty
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : errorMessage != null && users.isEmpty
                      ? _buildErrorState()
                      : ListView(
                          physics: const AlwaysScrollableScrollPhysics(),
                          padding: EdgeInsets.zero,
                          children: [
                            _buildHeader(),
                            Padding(
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                20,
                                16,
                                16,
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          tr(
                                            'Vue d’ensemble',
                                            'Overview',
                                            'نظرة عامة',
                                          ),
                                          style: const TextStyle(
                                            color: AppColors.darkGreen,
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                      ),
                                      Text(
                                        '$totalUsers ${tr('utilisateurs', 'users', 'مستخدم')}',
                                        style: const TextStyle(
                                          color: AppColors.secondaryText,
                                          fontSize: 11,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 13),
                                  Row(
                                    children: [
                                      _statCard(
                                        tr('Actifs', 'Active', 'نشطون'),
                                        activeCount,
                                        Icons.check_circle_outline,
                                        AppColors.primary,
                                      ),
                                      const SizedBox(width: 9),
                                      _statCard(
                                        tr('Désactivés', 'Disabled', 'معطلون'),
                                        disabledCount,
                                        Icons.block_outlined,
                                        AppColors.error,
                                      ),
                                      const SizedBox(width: 9),
                                      _statCard(
                                        tr('Bénévoles', 'Volunteers', 'متطوعون'),
                                        volunteerCount,
                                        Icons.volunteer_activism_outlined,
                                        AppColors.accent,
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 10),
                                  Text(
                                    tr(
                                      'Statistiques de la page actuelle',
                                      'Statistics for the current page',
                                      'إحصائيات الصفحة الحالية',
                                    ),
                                    style: const TextStyle(
                                      color: AppColors.secondaryText,
                                      fontSize: 10,
                                    ),
                                  ),
                                  const SizedBox(height: 23),
                                  Text(
                                    tr(
                                      'Rechercher',
                                      'Search',
                                      'بحث',
                                    ),
                                    style: const TextStyle(
                                      color: AppColors.darkGreen,
                                      fontSize: 15,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  _buildSearchField(),
                                  const SizedBox(height: 20),
                                  Text(
                                    tr(
                                      'Filtrer par',
                                      'Filter by',
                                      'تصفية حسب',
                                    ),
                                    style: const TextStyle(
                                      color: AppColors.darkGreen,
                                      fontSize: 14,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const SizedBox(height: 10),
                                  SingleChildScrollView(
                                    scrollDirection: Axis.horizontal,
                                    child: Row(
                                      children: [
                                        _filterChip(
                                          'all',
                                          tr('Tous', 'All', 'الكل'),
                                        ),
                                        _filterChip(
                                          'volunteer',
                                          tr(
                                            'Bénévoles',
                                            'Volunteers',
                                            'المتطوعون',
                                          ),
                                        ),
                                        _filterChip(
                                          'association',
                                          tr(
                                            'Associations',
                                            'Associations',
                                            'الجمعيات',
                                          ),
                                        ),
                                        _filterChip(
                                          'active',
                                          tr(
                                            'Actifs',
                                            'Active',
                                            'النشطون',
                                          ),
                                        ),
                                        _filterChip(
                                          'disabled',
                                          tr(
                                            'Désactivés',
                                            'Disabled',
                                            'المعطلون',
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  const SizedBox(height: 22),
                                  if (isLoading)
                                    const Padding(
                                      padding: EdgeInsets.only(bottom: 12),
                                      child: LinearProgressIndicator(
                                        color: AppColors.primary,
                                        minHeight: 2,
                                      ),
                                    ),
                                  if (errorMessage != null)
                                    Padding(
                                      padding: const EdgeInsets.only(
                                        bottom: 12,
                                      ),
                                      child: Text(
                                        errorMessage!,
                                        style: const TextStyle(
                                          color: AppColors.error,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  Row(
                                    children: [
                                      Expanded(
                                        child: Text(
                                          tr(
                                            'Liste des utilisateurs',
                                            'Users list',
                                            'قائمة المستخدمين',
                                          ),
                                          style: const TextStyle(
                                            color: AppColors.darkGreen,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 16,
                                          ),
                                        ),
                                      ),
                                      Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 11,
                                          vertical: 5,
                                        ),
                                        decoration: BoxDecoration(
                                          color: AppColors.primary.withValues(
                                            alpha: 0.10,
                                          ),
                                          borderRadius:
                                              BorderRadius.circular(20),
                                        ),
                                        child: Text(
                                          '${visibleUsers.length}',
                                          style: const TextStyle(
                                            color: AppColors.primary,
                                            fontWeight: FontWeight.bold,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 13),
                                  if (visibleUsers.isEmpty)
                                    _buildEmptyState()
                                  else
                                    ...visibleUsers.map(_userCard),
                                  _buildPagination(),
                                ],
                              ),
                            ),
                          ],
                        ),
            ),
          ),
        ),
      ),
    );
  }
}
