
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

  bool isActive(Map<String, dynamic> user) {
    final value = user['is_active'];

    if (value == true || value == 1 || value == '1') return true;
    return false;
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
          fontFamily: widget.selectedLanguage == 'العربية' ? 'Cairo' : 'Inter',
        ),
        primaryTextTheme: Theme.of(context).primaryTextTheme.apply(
          fontFamily: widget.selectedLanguage == 'العربية' ? 'Cairo' : 'Inter',
        ),
      ),
      child: Directionality(
          textDirection: textDirection,
          child: AlertDialog(
            backgroundColor: AppColors.card,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
            ),
            title: Text(
              tr(
                'Détails utilisateur',
                'User details',
                'تفاصيل المستخدم',
              ),
              style: const TextStyle(
                color: AppColors.darkGreen,
                fontWeight: FontWeight.bold,
              ),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: CircleAvatar(
                      radius: 34,
                      backgroundColor:
                      AppColors.primary.withValues(alpha: 0.10),
                      child: const Icon(
                        Icons.person,
                        size: 34,
                        color: AppColors.primary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 18),
                  _detail(
                    tr('Nom complet', 'Full name', 'الاسم الكامل'),
                    userName(user),
                  ),
                  _detail(
                    'Email',
                    (user['email'] ?? '-').toString(),
                  ),
                  _detail(
                    tr('Téléphone', 'Phone', 'الهاتف'),
                    (user['telephone'] ?? '-').toString(),
                  ),
                  _detail(
                    tr('Rôle', 'Role', 'الدور'),
                    roleLabel(role),
                  ),
                  _detail(
                    tr('Langue', 'Language', 'اللغة'),
                    languageLabel(user['langue']),
                  ),
                  _detail(
                    tr('Statut', 'Status', 'الحالة'),
                    statusLabel(active),
                  ),
                  _detail(
                    tr('Date de création', 'Created at', 'تاريخ الإنشاء'),
                    (user['created_at'] ?? '-').toString(),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(dialogContext),
                child: Text(
                  tr('Fermer', 'Close', 'إغلاق'),
                  style: const TextStyle(
                    color: AppColors.primary,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
        ),
    );
      },
    );
  }

  Widget _detail(String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 12,
            ),
          ),
          const SizedBox(height: 4),
          SelectableText(
            value,
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.w600,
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
          users[index]['is_active'] =
              newStatus ?? !currentlyActive;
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
        padding: const EdgeInsets.all(13),
        decoration: BoxDecoration(
          color: AppColors.card,
          borderRadius: BorderRadius.circular(15),
          border: Border.all(
            color: color.withValues(alpha: 0.15),
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, color: color, size: 22),
            const SizedBox(height: 10),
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
                fontSize: 11,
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
        selectedColor: AppColors.primary.withValues(alpha: 0.14),
        backgroundColor: AppColors.card,
        labelStyle: TextStyle(
          color: selected
              ? AppColors.primary
              : AppColors.secondaryText,
          fontWeight: selected ? FontWeight.bold : FontWeight.normal,
          fontSize: 12,
        ),
        side: BorderSide(
          color: selected
              ? AppColors.primary
              : Colors.grey.withValues(alpha: 0.2),
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
        ),
      ),
    );
  }

  Widget _userCard(Map<String, dynamic> user) {
    final role = (user['role'] ?? '').toString();
    final active = isActive(user);
    final userId = int.tryParse('${user['id']}');
    final isUpdating =
        userId != null && _updatingIds.contains(userId);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: AppColors.card,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(
          color: Colors.grey.withValues(alpha: 0.12),
        ),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor:
                roleColor(role).withValues(alpha: 0.12),
                child: Icon(
                  role == 'association'
                      ? Icons.groups_outlined
                      : role == 'admin'
                      ? Icons.admin_panel_settings_outlined
                      : Icons.person_outline,
                  color: roleColor(role),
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
                    const SizedBox(height: 4),
                    Text(
                      (user['email'] ?? '-').toString(),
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
              const SizedBox(width: 6),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 9,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: (active ? AppColors.primary : AppColors.error)
                      .withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  statusLabel(active),
                  style: TextStyle(
                    color: active ? AppColors.primary : AppColors.error,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 5,
                ),
                decoration: BoxDecoration(
                  color: roleColor(role).withValues(alpha: 0.10),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  roleLabel(role),
                  style: TextStyle(
                    color: roleColor(role),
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
                icon: const Icon(Icons.visibility_outlined, size: 17),
                label: Text(
                  tr('Détails', 'Details', 'التفاصيل'),
                ),
                style: TextButton.styleFrom(
                  foregroundColor: AppColors.primary,
                ),
              ),
              if (role != 'admin') ...[
                const SizedBox(width: 4),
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
                      ? tr(
                    'Désactiver',
                    'Disable',
                    'تعطيل',
                  )
                      : tr(
                    'Activer',
                    'Activate',
                    'تفعيل',
                  ),
                  onPressed: () => toggleUserStatus(user),
                  icon: Icon(
                    active
                        ? Icons.block_outlined
                        : Icons.check_circle_outline,
                    color: active
                        ? AppColors.error
                        : AppColors.primary,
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

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 15),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          IconButton(
            onPressed: currentPage > 1
                ? () => loadUsers(page: currentPage - 1)
                : null,
            icon: const Icon(Icons.chevron_left),
            color: AppColors.primary,
          ),
          Text(
            '$currentPage / $lastPage',
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          IconButton(
            onPressed: currentPage < lastPage
                ? () => loadUsers(page: currentPage + 1)
                : null,
            icon: const Icon(Icons.chevron_right),
            color: AppColors.primary,
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final visibleUsers = filteredUsers;

    final activeCount =
        users.where((user) => isActive(user)).length;
    final disabledCount = users.length - activeCount;

    final volunteerCount = users
        .where((user) => user['role'] == 'volunteer')
        .length;

    return Directionality(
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
                ? ListView(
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
            )
                : ListView(
              physics: const AlwaysScrollableScrollPhysics(),
              padding: const EdgeInsets.all(16),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        tr(
                          'Gestion des utilisateurs',
                          'User management',
                          'إدارة المستخدمين',
                        ),
                        style: const TextStyle(
                          color: AppColors.darkGreen,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    IconButton(
                      onPressed: isLoading
                          ? null
                          : () => loadUsers(page: currentPage),
                      icon: const Icon(
                        Icons.refresh,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 5),
                Text(
                  tr(
                    '$totalUsers utilisateurs au total',
                    '$totalUsers users in total',
                    '$totalUsers مستخدم إجمالاً',
                  ),
                  style: const TextStyle(
                    color: AppColors.secondaryText,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 18),

                Row(
                  children: [
                    _statCard(
                      tr('Actifs', 'Active', 'نشط'),
                      activeCount,
                      Icons.check_circle_outline,
                      AppColors.primary,
                    ),
                    const SizedBox(width: 10),
                    _statCard(
                      tr('Désactivés', 'Disabled', 'معطل'),
                      disabledCount,
                      Icons.block_outlined,
                      AppColors.error,
                    ),
                    const SizedBox(width: 10),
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
                const SizedBox(height: 20),

                TextField(
                  controller: _searchController,
                  onChanged: (value) {
                    setState(() {
                      searchQuery = value;
                    });
                  },
                  decoration: InputDecoration(
                    hintText: tr(
                      'Rechercher un utilisateur...',
                      'Search for a user...',
                      'البحث عن مستخدم...',
                    ),
                    prefixIcon: const Icon(
                      Icons.search,
                      color: AppColors.secondaryText,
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
                    fillColor: AppColors.card,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(14),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 14),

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
                        tr('Bénévoles', 'Volunteers', 'المتطوعون'),
                      ),
                      _filterChip(
                        'association',
                        tr('Associations', 'Associations', 'الجمعيات'),
                      ),
                      _filterChip(
                        'active',
                        tr('Actifs', 'Active', 'النشطون'),
                      ),
                      _filterChip(
                        'disabled',
                        tr('Désactivés', 'Disabled', 'المعطلون'),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                if (isLoading)
                  const LinearProgressIndicator(
                    color: AppColors.primary,
                  ),

                if (errorMessage != null)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 12),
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
                    Text(
                      '${visibleUsers.length}',
                      style: const TextStyle(
                        color: AppColors.secondaryText,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),

                if (visibleUsers.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      vertical: 35,
                    ),
                    child: Column(
                      children: [
                        const Icon(
                          Icons.people_outline,
                          size: 48,
                          color: AppColors.secondaryText,
                        ),
                        const SizedBox(height: 10),
                        Text(
                          tr(
                            'Aucun utilisateur trouvé.',
                            'No users found.',
                            'لم يتم العثور على مستخدمين.',
                          ),
                          style: const TextStyle(
                            color: AppColors.secondaryText,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...visibleUsers.map(_userCard),

                _buildPagination(),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
