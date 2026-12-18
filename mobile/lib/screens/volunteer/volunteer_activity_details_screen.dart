
import 'package:flutter/material.dart';
import '../../theme/app_colors.dart';
import '../../services/api_service.dart';

class VolunteerActivityDetailsScreen extends StatefulWidget {
  final int activityId;
  final Map<String, dynamic>? initialActivity;

  const VolunteerActivityDetailsScreen({
    super.key,
    required this.activityId,
    this.initialActivity,
  });

  @override
  State<VolunteerActivityDetailsScreen> createState() =>
      _VolunteerActivityDetailsScreenState();
}

class _VolunteerActivityDetailsScreenState
    extends State<VolunteerActivityDetailsScreen> {
  Map<String, dynamic>? activity;
  bool isLoading = true;
  bool isApplying = false;
  String? errorMessage;

  @override
  void initState() {
    super.initState();
    activity = widget.initialActivity;
    loadDetails();
  }

  Future<void> loadDetails() async {
    setState(() {
      isLoading = true;
      errorMessage = null;
    });

    final result =
    await ApiService.get('activities/${widget.activityId}');

    if (!mounted) return;

    if (result['success'] == true) {
      final data = result['data'];

      if (data is Map && data['activity'] is Map) {
        setState(() {
          activity = Map<String, dynamic>.from(data['activity']);
          isLoading = false;
        });
      } else {
        setState(() {
          isLoading = false;
          errorMessage = 'Réponse invalide du serveur.';
        });
      }
    } else {
      setState(() {
        isLoading = false;
        errorMessage =
            result['message'] ?? 'Impossible de charger les détails.';
      });
    }
  }

  String getText(dynamic value, [String fallback = 'Non précisé']) {
    if (value == null || value.toString().trim().isEmpty) {
      return fallback;
    }
    return value.toString();
  }

  String getRelatedName(dynamic value) {
    if (value is! Map) return 'Non précisé';

    return getText(
      value['nom_fr'] ??
          value['name'] ??
          value['nom'] ??
          value['titre'],
    );
  }

  String formatDate(dynamic value) {
    if (value == null) return 'Non précisée';

    try {
      final date = DateTime.parse(value.toString());

      const months = [
        'Janvier',
        'Février',
        'Mars',
        'Avril',
        'Mai',
        'Juin',
        'Juillet',
        'Août',
        'Septembre',
        'Octobre',
        'Novembre',
        'Décembre',
      ];

      return '${date.day} ${months[date.month - 1]} ${date.year}';
    } catch (_) {
      return value.toString();
    }
  }

  void showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(message)),
    );
  }

  Future<void> applyForActivity() async {
    final messageController = TextEditingController();

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: const Text('Postuler à cette activité'),
          content: TextField(
            controller: messageController,
            maxLines: 4,
            maxLength: 2000,
            decoration: const InputDecoration(
              hintText: 'Votre message (facultatif)',
              border: OutlineInputBorder(),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, false),
              child: const Text('Annuler'),
            ),
            ElevatedButton(
              onPressed: () =>
                  Navigator.pop(dialogContext, true),
              child: const Text('Confirmer'),
            ),
          ],
        );
      },
    );

    if (confirmed != true || !mounted) {
      messageController.dispose();
      return;
    }

    setState(() => isApplying = true);

    final result = await ApiService.post(
      'activities/${widget.activityId}/apply',
      {
        'message': messageController.text.trim(),
      },
    );

    messageController.dispose();

    if (!mounted) return;

    setState(() => isApplying = false);

    if (result['success'] == true) {
      final data = result['data'];

      showMessage(
        data is Map
            ? getText(data['message'], 'Candidature envoyée avec succès.')
            : 'Candidature envoyée avec succès.',
      );
    } else {
      showMessage(
        result['message'] ?? 'Impossible d’envoyer votre candidature.',
      );
    }
  }

  Widget buildInfoRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: AppColors.primary, size: 21),
          const SizedBox(width: 12),
          Expanded(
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
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.w600,
                    fontSize: 14,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSection(String title, Widget child) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 17,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),
          const SizedBox(height: 12),
          child,
        ],
      ),
    );
  }

  Widget buildDetails() {
    final data = activity!;

    final association = data['association'];
    final category = getRelatedName(data['category']);
    final city = getRelatedName(data['city']);

    final totalPlaces =
        int.tryParse(data['nombre_places'].toString()) ?? 0;

    final remainingPlaces =
        int.tryParse(data['places_restantes'].toString()) ??
            totalPlaces;

    return RefreshIndicator(
      onRefresh: loadDetails,
      color: AppColors.primary,
      child: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Container(
            height: 155,
            decoration: BoxDecoration(
              color: AppColors.primary.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Center(
              child: Icon(
                Icons.volunteer_activism,
                size: 75,
                color: AppColors.primary,
              ),
            ),
          ),

          const SizedBox(height: 20),

          Text(
            getText(data['titre'], 'Activité sans titre'),
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: AppColors.darkGreen,
            ),
          ),

          const SizedBox(height: 10),

          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              Chip(
                avatar: const Icon(
                  Icons.category_outlined,
                  size: 17,
                  color: AppColors.primary,
                ),
                label: Text(category),
              ),
              Chip(
                avatar: const Icon(
                  Icons.location_on_outlined,
                  size: 17,
                  color: AppColors.primary,
                ),
                label: Text(city),
              ),
            ],
          ),

          const SizedBox(height: 16),

          buildSection(
            'Description',
            Text(
              getText(data['description']),
              style: const TextStyle(
                height: 1.6,
                color: AppColors.secondaryText,
                fontSize: 14,
              ),
            ),
          ),

          buildSection(
            'Informations',
            Column(
              children: [
                buildInfoRow(
                  Icons.calendar_today_outlined,
                  'Date de début',
                  formatDate(data['date_debut']),
                ),
                const Divider(),
                buildInfoRow(
                  Icons.event_available_outlined,
                  'Date de fin',
                  formatDate(data['date_fin']),
                ),
                const Divider(),
                buildInfoRow(
                  Icons.timer_outlined,
                  'Date limite de candidature',
                  formatDate(data['date_limite']),
                ),
                const Divider(),
                buildInfoRow(
                  Icons.location_on_outlined,
                  'Adresse',
                  getText(data['adresse']),
                ),
                const Divider(),
                buildInfoRow(
                  Icons.people_outline,
                  'Places disponibles',
                  '$remainingPlaces / $totalPlaces',
                ),
              ],
            ),
          ),

          buildSection(
            'Association organisatrice',
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  getRelatedName(association),
                  style: const TextStyle(
                    color: AppColors.darkGreen,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
                if (association is Map &&
                    association['description'] != null) ...[
                  const SizedBox(height: 8),
                  Text(
                    association['description'].toString(),
                    style: const TextStyle(
                      color: AppColors.secondaryText,
                      height: 1.5,
                    ),
                  ),
                ],
              ],
            ),
          ),

          const SizedBox(height: 10),

          SizedBox(
            width: double.infinity,
            height: 52,
            child: ElevatedButton.icon(
              onPressed: isApplying || remainingPlaces <= 0
                  ? null
                  : applyForActivity,
              icon: isApplying
                  ? const SizedBox(
                width: 19,
                height: 19,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: Colors.white,
                ),
              )
                  : const Icon(Icons.volunteer_activism),
              label: Text(
                isApplying
                    ? 'Envoi en cours...'
                    : remainingPlaces <= 0
                    ? 'Complet'
                    : 'Postuler',
              ),
            ),
          ),

          const SizedBox(height: 25),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
          elevation: 0,
          scrolledUnderElevation: 0,
          foregroundColor: Colors.white,
          backgroundColor: AppColors.primary,
        title: const Text(
          'Détails de l’activité',
          style: TextStyle(
            color: Colors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: loadDetails,
            icon: const Icon(
              Icons.refresh,
              color: Colors.white,
            ),
          ),
        ],
      ),
      body: isLoading
          ? const Center(
        child: CircularProgressIndicator(
          color: AppColors.primary,
        ),
      )
          : errorMessage != null
          ? Center(
        child: Padding(
          padding: const EdgeInsets.all(25),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.error_outline,
                size: 55,
                color: AppColors.secondaryText,
              ),
              const SizedBox(height: 15),
              Text(
                errorMessage!,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 15),
              ElevatedButton.icon(
                onPressed: loadDetails,
                icon: const Icon(Icons.refresh),
                label: const Text('Réessayer'),
              ),
            ],
          ),
        ),
      )
          : activity == null
          ? const Center(
        child: Text('Activité introuvable.'),
      )
          : buildDetails(),
    );
  }
}
