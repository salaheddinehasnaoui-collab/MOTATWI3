import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../models/activity_model.dart';
import '../../models/activity_image_selection.dart';
import '../../models/category_model.dart';
import '../../models/city_model.dart';
import '../../services/api_service.dart';
import '../../theme/app_colors.dart';
import '../../widgets/common/app_dropdown.dart';
import '../../widgets/association/association_activity_card.dart';

class AssociationActivitiesScreen extends StatefulWidget {
  final String selectedLanguage;

  const AssociationActivitiesScreen({
    super.key,
    this.selectedLanguage = 'Français',
  });

  @override
  State<AssociationActivitiesScreen> createState() =>
      _AssociationActivitiesScreenState();
}

class _AssociationActivitiesScreenState
    extends State<AssociationActivitiesScreen> {
  bool isLoading = true;
  bool isSaving = false;

  List<ActivityModel> activities = [];
  List<CategoryModel> categories = [];
  List<CityModel> cities = [];

  final ImagePicker imagePicker = ImagePicker();

  bool get isArabic => widget.selectedLanguage == 'العربية';

  String tr(String fr, String en, String ar) {
    switch (widget.selectedLanguage) {
      case 'English':
        return en;
      case 'العربية':
        return ar;
      default:
        return fr;
    }
  }

  @override
  void initState() {
    super.initState();
    loadData();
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

  List<ActivityModel> extractActivities(dynamic response) {
    final data = asMap(response);
    dynamic value = data['activities'];

    if (value is Map) {
      value = value['data'];
    }

    // بعض استجابات API ترجع القائمة مباشرة داخل data.
    if (value is! List && data['data'] is List) {
      value = data['data'];
    }

    if (value is! List) return [];

    return value
        .whereType<Map>()
        .map((item) => ActivityModel.fromJson(Map<String, dynamic>.from(item)))
        .toList();
  }

  Future<void> loadData() async {
    if (mounted) {
      setState(() => isLoading = true);
    }

    try {
      final results = await Future.wait([
        ApiService.get('association/activities'),
        ApiService.get('categories'),
        ApiService.get('cities'),
      ]);

      if (!mounted) return;

      if (results[0]['success'] == true) {
        activities = extractActivities(results[0]['data']);
      }

      if (results[1]['success'] == true) {
        categories = extractList(
          results[1]['data'],
          'categories',
        ).map(CategoryModel.fromJson).toList();
      }

      if (results[2]['success'] == true) {
        cities = extractList(
          results[2]['data'],
          'cities',
        ).map(CityModel.fromJson).toList();
      }
    } catch (e) {
      debugPrint('Association activities error: $e');

      if (mounted) {
        showMessage(
          tr(
            'Impossible de charger les données.',
            'Unable to load data.',
            'تعذر تحميل البيانات.',
          ),
          isError: true,
        );
      }
    }

    if (!mounted) return;
    setState(() => isLoading = false);
  }

  String categoryName(CategoryModel category) {
    final name = category.localizedName(widget.selectedLanguage);
    return name.isNotEmpty
        ? name
        : tr('Sans catégorie', 'No category', 'بدون فئة');
  }

  String cityName(CityModel city) {
    final name = city.localizedName(widget.selectedLanguage);
    return name.isNotEmpty
        ? name
        : tr('Ville inconnue', 'Unknown city', 'مدينة غير معروفة');
  }

  String statusLabel(String status) {
    switch (status) {
      case 'published':
        return tr('Publié', 'Published', 'منشور');
      case 'draft':
        return tr('Brouillon', 'Draft', 'مسودة');
      case 'full':
        return tr('Complet', 'Full', 'مكتمل العدد');
      case 'completed':
        return tr('Terminé', 'Completed', 'منتهٍ');
      case 'cancelled':
        return tr('Annulé', 'Cancelled', 'ملغى');
      default:
        return status;
    }
  }

  String formatDate(DateTime? date) {
    if (date == null) {
      return tr('Non définie', 'Not set', 'غير محدد');
    }

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  String dateText(DateTime? date) {
    if (date == null) {
      return tr('Choisir une date', 'Choose a date', 'اختر التاريخ');
    }

    return '${date.day.toString().padLeft(2, '0')}/'
        '${date.month.toString().padLeft(2, '0')}/${date.year} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}';
  }

  String apiDate(DateTime date) {
    return '${date.year}-'
        '${date.month.toString().padLeft(2, '0')}-'
        '${date.day.toString().padLeft(2, '0')} '
        '${date.hour.toString().padLeft(2, '0')}:'
        '${date.minute.toString().padLeft(2, '0')}:00';
  }

  Future<XFile?> pickActivityImage() async {
    if (kIsWeb) {
      return imagePicker.pickImage(source: ImageSource.gallery);
    }

    return imagePicker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 75,
      maxWidth: 1400,
      maxHeight: 1400,
    );
  }

  Widget imagePlaceholder() {
    return Container(
      width: double.infinity,
      height: 190,
      color: const Color(0xFFE4F3EA),
      child: Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.volunteer_activism_outlined,
              size: 58,
              color: AppColors.primary.withAlpha(160),
            ),
            const SizedBox(height: 8),
            const Text(
              'MOTATWI3',
              style: TextStyle(
                color: AppColors.primary,
                fontWeight: FontWeight.bold,
                fontSize: 15,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget imagePickerSection({
    required ActivityImageSelection? selectedImage,
    required String? currentImageUrl,
    required VoidCallback onPick,
    required VoidCallback onRemove,
    required bool isPicking,
  }) {
    Widget preview;

    if (selectedImage != null) {
      if (kIsWeb) {
        preview = Image.memory(
          selectedImage.webBytes!,
          width: double.infinity,
          height: 170,
          fit: BoxFit.cover,
          cacheWidth: 1400,
          cacheHeight: 1400,
          errorBuilder: (_, _, _) => imagePlaceholder(),
        );
      } else {
        preview = Image.file(
          File(selectedImage.file.path),
          width: double.infinity,
          height: 170,
          fit: BoxFit.cover,
          cacheWidth: 1400,
          cacheHeight: 1400,
          errorBuilder: (_, _, _) => imagePlaceholder(),
        );
      }
    } else if (currentImageUrl != null) {
      preview = Image.network(
        currentImageUrl,
        width: double.infinity,
        height: 170,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => imagePlaceholder(),
      );
    } else {
      preview = Container(
        height: 170,
        width: double.infinity,
        color: const Color(0xFFE4F3EA),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              Icons.add_photo_alternate_outlined,
              size: 48,
              color: AppColors.primary.withAlpha(180),
            ),
            const SizedBox(height: 8),
            Text(
              tr(
                'Aucune image sélectionnée',
                'No image selected',
                'لم يتم اختيار صورة',
              ),
              style: const TextStyle(
                color: AppColors.secondaryText,
                fontSize: 13,
              ),
            ),
          ],
        ),
      );
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: Text(
            tr('Photo de l’activité', 'Activity photo', 'صورة النشاط'),
            style: const TextStyle(
              fontWeight: FontWeight.w600,
              color: AppColors.darkGreen,
              fontSize: 14,
            ),
          ),
        ),
        const SizedBox(height: 9),
        ClipRRect(
          borderRadius: BorderRadius.circular(14),
          child: SizedBox(height: 170, width: double.infinity, child: preview),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isPicking ? null : onPick,
                icon: isPicking
                    ? const SizedBox(
                        width: 18,
                        height: 18,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Icon(Icons.photo_library_outlined),
                label: Text(
                  tr('Choisir une photo', 'Choose photo', 'اختيار صورة'),
                ),
                style: OutlinedButton.styleFrom(
                  foregroundColor: AppColors.primary,
                  side: const BorderSide(color: AppColors.primary),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(11),
                  ),
                  padding: const EdgeInsets.symmetric(vertical: 12),
                ),
              ),
            ),
            if (selectedImage != null && !isPicking) ...[
              const SizedBox(width: 8),
              IconButton(
                onPressed: onRemove,
                tooltip: tr('Supprimer', 'Remove', 'حذف'),
                icon: const Icon(Icons.delete_outline, color: AppColors.error),
              ),
            ],
          ],
        ),
        Text(
          tr(
            'Formats acceptés : JPG, PNG, WEBP. Taille maximale : 2 Mo.',
            'Accepted formats: JPG, PNG, WEBP. Maximum size: 2 MB.',
            'الصيغ المقبولة: JPG و PNG و WEBP. الحجم الأقصى: 2 ميغابايت.',
          ),
          style: const TextStyle(color: AppColors.secondaryText, fontSize: 11),
        ),
      ],
    );
  }

  Future<DateTime?> chooseDateTime(
    BuildContext dialogContext,
    DateTime? initial,
  ) async {
    final now = DateTime.now();

    final pickedDate = await showDatePicker(
      context: dialogContext,
      initialDate: initial ?? now,
      firstDate: DateTime(now.year, now.month, now.day),
      lastDate: DateTime(now.year + 5),
      helpText: tr('Choisir une date', 'Choose a date', 'اختر التاريخ'),
      cancelText: tr('Annuler', 'Cancel', 'إلغاء'),
      confirmText: tr('Confirmer', 'Confirm', 'تأكيد'),
    );

    if (pickedDate == null) return null;
    if (!dialogContext.mounted) return null;

    final pickedTime = await showTimePicker(
      context: dialogContext,
      initialTime: initial != null
          ? TimeOfDay.fromDateTime(initial)
          : TimeOfDay.now(),
      helpText: tr('Choisir une heure', 'Choose a time', 'اختر الوقت'),
      cancelText: tr('Annuler', 'Cancel', 'إلغاء'),
      confirmText: tr('Confirmer', 'Confirm', 'تأكيد'),
    );

    if (pickedTime == null) return null;

    return DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );
  }

  Future<void> showActivityDialog({ActivityModel? activity}) async {
    final isEditing = activity != null;

    int? selectedCategoryId = activity?.categoryId;
    int? selectedCityId = activity?.cityId;

    DateTime? startDate = activity?.dateDebut;
    DateTime? endDate = activity?.dateFin;
    DateTime? deadlineDate = activity?.dateLimite;

    ActivityImageSelection? selectedImage;

    final formKey = GlobalKey<FormState>();

    await showDialog(
      context: context,
      barrierDismissible: !isSaving,
      builder: (dialogContext) => _ActivityDialogControllerOwner(
        title: activity?.titre ?? '',
        description: activity?.description ?? '',
        address: activity?.adresse ?? '',
        places: activity?.nombrePlaces.toString() ?? '',
        builder:
            (
              context,
              titleController,
              descriptionController,
              addressController,
              placesController,
            ) {
              bool dialogSaving = false;
              bool isPickingImage = false;

              return StatefulBuilder(
                builder: (context, dialogSetState) {
                  Widget dateField({
                    required String label,
                    required DateTime? value,
                    required Future<void> Function() onTap,
                  }) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 14),
                      child: InkWell(
                        onTap: dialogSaving ? null : onTap,
                        borderRadius: BorderRadius.circular(12),
                        child: InputDecorator(
                          decoration: InputDecoration(
                            labelText: label,
                            prefixIcon: const Icon(Icons.calendar_month),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          child: Text(dateText(value)),
                        ),
                      ),
                    );
                  }

                  return Theme(
                    data: Theme.of(context).copyWith(
                      textTheme: Theme.of(context).textTheme
                          .apply(fontFamily: isArabic ? 'Cairo' : 'Inter'),
                      primaryTextTheme: Theme.of(context).primaryTextTheme
                          .apply(fontFamily: isArabic ? 'Cairo' : 'Inter'),
                    ),
                    child: Directionality(
                      textDirection: isArabic
                          ? TextDirection.rtl
                          : TextDirection.ltr,
                      child: AlertDialog(
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(20),
                        ),
                        title: Text(
                          isEditing
                              ? tr(
                                  'Modifier l’activité',
                                  'Edit activity',
                                  'تعديل النشاط',
                                )
                              : tr(
                                  'Ajouter une activité',
                                  'Add activity',
                                  'إضافة نشاط',
                                ),
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: AppColors.darkGreen,
                          ),
                        ),
                        content: SizedBox(
                          width: 500,
                          child: SingleChildScrollView(
                            child: Form(
                              key: formKey,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  TextFormField(
                                    controller: titleController,
                                    decoration: InputDecoration(
                                      labelText: tr(
                                        'Titre',
                                        'Title',
                                        'العنوان',
                                      ),
                                      prefixIcon: const Icon(Icons.title),
                                      border: const OutlineInputBorder(),
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return tr(
                                          'Le titre est obligatoire',
                                          'Title is required',
                                          'العنوان مطلوب',
                                        );
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: descriptionController,
                                    maxLines: 3,
                                    decoration: InputDecoration(
                                      labelText: tr(
                                        'Description',
                                        'Description',
                                        'الوصف',
                                      ),
                                      prefixIcon: const Icon(
                                        Icons.description_outlined,
                                      ),
                                      border: const OutlineInputBorder(),
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return tr(
                                          'La description est obligatoire',
                                          'Description is required',
                                          'الوصف مطلوب',
                                        );
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  imagePickerSection(
                                    selectedImage: selectedImage,
                                    currentImageUrl: activity?.imageUrl,
                                    isPicking: isPickingImage,
                                    onPick: () async {
                                      if (isPickingImage || dialogSaving) {
                                        return;
                                      }
                                      dialogSetState(
                                        () => isPickingImage = true,
                                      );
                                      try {
                                        final image = await pickActivityImage();
                                        if (image == null ||
                                            !dialogContext.mounted) {
                                          return;
                                        }

                                        final selection =
                                            await ActivityImageSelection.fromXFile(
                                              image,
                                            );
                                        if (!dialogContext.mounted) return;
                                        dialogSetState(
                                          () => selectedImage = selection,
                                        );
                                      } on ActivityImageSelectionException catch (
                                        error
                                      ) {
                                        if (!dialogContext.mounted) return;
                                        final message = switch (error.reason) {
                                          ActivityImageSelectionError
                                              .unsupportedFormat =>
                                            tr(
                                              'Format non pris en charge. Choisissez JPG, PNG ou WEBP.',
                                              'Unsupported format. Choose JPG, PNG, or WEBP.',
                                              'صيغة غير مدعومة. اختر JPG أو PNG أو WEBP.',
                                            ),
                                          ActivityImageSelectionError.empty =>
                                            tr(
                                              'Le fichier sélectionné est vide.',
                                              'The selected file is empty.',
                                              'الملف المحدد فارغ.',
                                            ),
                                          ActivityImageSelectionError
                                              .tooLarge =>
                                            tr(
                                              'La taille maximale de l’image est de 2 Mo.',
                                              'The maximum image size is 2 MB.',
                                              'الحد الأقصى لحجم الصورة هو 2 ميغابايت.',
                                            ),
                                        };
                                        showMessage(message, isError: true);
                                      } catch (error) {
                                        debugPrint(
                                          'Activity image selection error: $error',
                                        );
                                        if (dialogContext.mounted) {
                                          showMessage(
                                            tr(
                                              'Impossible de sélectionner cette image.',
                                              'Unable to select this image.',
                                              'تعذر اختيار هذه الصورة.',
                                            ),
                                            isError: true,
                                          );
                                        }
                                      } finally {
                                        if (dialogContext.mounted) {
                                          dialogSetState(
                                            () => isPickingImage = false,
                                          );
                                        }
                                      }
                                    },
                                    onRemove: () {
                                      dialogSetState(() {
                                        selectedImage = null;
                                      });
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  AppDropdown<int>(
                                    label: tr('Catégorie', 'Category', 'الفئة'),
                                    value:
                                        categories.any(
                                          (category) =>
                                              category.id == selectedCategoryId,
                                        )
                                        ? selectedCategoryId
                                        : null,
                                    items: categories
                                        .where(
                                          (category) => category.id != null,
                                        )
                                        .map((category) {
                                          return DropdownMenuItem<int>(
                                            value: category.id,
                                            child: Text(
                                              categoryName(category),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          );
                                        })
                                        .toList(),
                                    onChanged: (int? value) {
                                      dialogSetState(() {
                                        selectedCategoryId = value;
                                      });
                                    },
                                    validator: (value) {
                                      if (value == null) {
                                        return tr(
                                          'Choisissez une catégorie',
                                          'Choose a category',
                                          'اختر الفئة',
                                        );
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  AppDropdown<int>(
                                    label: tr('Ville', 'City', 'المدينة'),
                                    value:
                                        cities.any(
                                          (city) => city.id == selectedCityId,
                                        )
                                        ? selectedCityId
                                        : null,
                                    items: cities
                                        .where((city) => city.id != null)
                                        .map((city) {
                                          return DropdownMenuItem<int>(
                                            value: city.id,
                                            child: Text(
                                              cityName(city),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          );
                                        })
                                        .toList(),
                                    onChanged: (int? value) {
                                      dialogSetState(() {
                                        selectedCityId = value;
                                      });
                                    },
                                    validator: (value) {
                                      if (value == null) {
                                        return tr(
                                          'Choisissez une ville',
                                          'Choose a city',
                                          'اختر المدينة',
                                        );
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: addressController,
                                    decoration: InputDecoration(
                                      labelText: tr(
                                        'Adresse',
                                        'Address',
                                        'العنوان',
                                      ),
                                      prefixIcon: const Icon(
                                        Icons.place_outlined,
                                      ),
                                      border: const OutlineInputBorder(),
                                    ),
                                    validator: (value) {
                                      if (value == null ||
                                          value.trim().isEmpty) {
                                        return tr(
                                          'L’adresse est obligatoire',
                                          'Address is required',
                                          'العنوان مطلوب',
                                        );
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: placesController,
                                    keyboardType: TextInputType.number,
                                    decoration: InputDecoration(
                                      labelText: tr(
                                        'Nombre de places',
                                        'Number of places',
                                        'عدد المقاعد',
                                      ),
                                      prefixIcon: const Icon(
                                        Icons.people_outline,
                                      ),
                                      border: const OutlineInputBorder(),
                                    ),
                                    validator: (value) {
                                      final number = int.tryParse(value ?? '');
                                      if (number == null || number < 1) {
                                        return tr(
                                          'Entrez un nombre valide',
                                          'Enter a valid number',
                                          'أدخل رقماً صحيحاً',
                                        );
                                      }
                                      return null;
                                    },
                                  ),
                                  const SizedBox(height: 16),
                                  dateField(
                                    label: tr(
                                      'Date de début',
                                      'Start date',
                                      'تاريخ البداية',
                                    ),
                                    value: startDate,
                                    onTap: () async {
                                      final result = await chooseDateTime(
                                        dialogContext,
                                        startDate,
                                      );
                                      if (result != null) {
                                        dialogSetState(
                                          () => startDate = result,
                                        );
                                      }
                                    },
                                  ),
                                  dateField(
                                    label: tr(
                                      'Date de fin',
                                      'End date',
                                      'تاريخ النهاية',
                                    ),
                                    value: endDate,
                                    onTap: () async {
                                      final result = await chooseDateTime(
                                        dialogContext,
                                        endDate,
                                      );
                                      if (result != null) {
                                        dialogSetState(() => endDate = result);
                                      }
                                    },
                                  ),
                                  dateField(
                                    label: tr(
                                      'Dernier délai d’inscription',
                                      'Registration deadline',
                                      'آخر أجل للتسجيل',
                                    ),
                                    value: deadlineDate,
                                    onTap: () async {
                                      final result = await chooseDateTime(
                                        dialogContext,
                                        deadlineDate,
                                      );
                                      if (result != null) {
                                        dialogSetState(
                                          () => deadlineDate = result,
                                        );
                                      }
                                    },
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        actions: [
                          TextButton(
                            onPressed: dialogSaving || isPickingImage
                                ? null
                                : () => Navigator.pop(dialogContext),
                            child: Text(tr('Annuler', 'Cancel', 'إلغاء')),
                          ),
                          ElevatedButton(
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.primary,
                              foregroundColor: Colors.white,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            onPressed: dialogSaving
                                ? null
                                : () async {
                                    if (!formKey.currentState!.validate()) {
                                      return;
                                    }

                                    if (startDate == null ||
                                        endDate == null ||
                                        deadlineDate == null) {
                                      showMessage(
                                        tr(
                                          'Veuillez choisir les trois dates.',
                                          'Please choose all three dates.',
                                          'يرجى اختيار التواريخ الثلاثة.',
                                        ),
                                        isError: true,
                                      );
                                      return;
                                    }

                                    if (!endDate!.isAfter(startDate!)) {
                                      showMessage(
                                        tr(
                                          'La date de fin doit être après la date de début.',
                                          'End date must be after the start date.',
                                          'يجب أن يكون تاريخ النهاية بعد تاريخ البداية.',
                                        ),
                                        isError: true,
                                      );
                                      return;
                                    }

                                    if (!deadlineDate!.isBefore(startDate!)) {
                                      showMessage(
                                        tr(
                                          'Le délai d’inscription doit être avant le début.',
                                          'Registration deadline must be before the start.',
                                          'يجب أن يكون آخر أجل للتسجيل قبل تاريخ البداية.',
                                        ),
                                        isError: true,
                                      );
                                      return;
                                    }

                                    if (!deadlineDate!.isAfter(
                                      DateTime.now(),
                                    )) {
                                      showMessage(
                                        tr(
                                          'Le délai d’inscription doit être dans le futur.',
                                          'Registration deadline must be in the future.',
                                          'يجب أن يكون آخر أجل للتسجيل في المستقبل.',
                                        ),
                                        isError: true,
                                      );
                                      return;
                                    }

                                    final body = {
                                      'titre': titleController.text.trim(),
                                      'description': descriptionController.text
                                          .trim(),
                                      'category_id': selectedCategoryId,
                                      'city_id': selectedCityId,
                                      'adresse': addressController.text.trim(),
                                      'nombre_places': int.parse(
                                        placesController.text.trim(),
                                      ),
                                      'date_debut': apiDate(startDate!),
                                      'date_fin': apiDate(endDate!),
                                      'date_limite': apiDate(deadlineDate!),
                                    };

                                    dialogSetState(() => dialogSaving = true);

                                    if (mounted) {
                                      setState(() => isSaving = true);
                                    }

                                    try {
                                      final endpoint = isEditing
                                          ? 'association/activities/${activity.id}'
                                          : 'association/activities';

                                      final response = selectedImage != null
                                          ? await ApiService.uploadFile(
                                              endpoint,
                                              body,
                                              selectedImage!,
                                              fileField: 'image',
                                              method: isEditing
                                                  ? 'PUT'
                                                  : 'POST',
                                            )
                                          : isEditing
                                          ? await ApiService.put(endpoint, body)
                                          : await ApiService.post(
                                              endpoint,
                                              body,
                                            );

                                      if (!mounted) return;

                                      if (dialogContext.mounted) {
                                        dialogSetState(
                                          () => dialogSaving = false,
                                        );
                                      }
                                      setState(() => isSaving = false);

                                      if (response['success'] == true) {
                                        if (dialogContext.mounted) {
                                          Navigator.pop(dialogContext);
                                        }

                                        showMessage(
                                          isEditing
                                              ? tr(
                                                  'Activité modifiée avec succès.',
                                                  'Activity updated successfully.',
                                                  'تم تعديل النشاط بنجاح.',
                                                )
                                              : tr(
                                                  'Activité ajoutée avec succès.',
                                                  'Activity added successfully.',
                                                  'تمت إضافة النشاط بنجاح.',
                                                ),
                                        );

                                        await loadData();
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
                                    } catch (e) {
                                      debugPrint('Save activity error: $e');

                                      if (!mounted) return;

                                      dialogSetState(
                                        () => dialogSaving = false,
                                      );
                                      setState(() => isSaving = false);

                                      showMessage(
                                        tr(
                                          'Erreur de connexion au serveur.',
                                          'Server connection error.',
                                          'خطأ في الاتصال بالخادم.',
                                        ),
                                        isError: true,
                                      );
                                    }
                                  },
                            child: dialogSaving
                                ? const SizedBox(
                                    width: 18,
                                    height: 18,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: Colors.white,
                                    ),
                                  )
                                : Text(
                                    isEditing
                                        ? tr('Modifier', 'Update', 'تعديل')
                                        : tr('Ajouter', 'Add', 'إضافة'),
                                  ),
                          ),
                        ],
                      ),
                    ),
                  );
                },
              );
            },
      ),
    );
  }

  Future<void> cancelActivity(ActivityModel activity) async {
    if (activity.id == null) return;

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Directionality(
        textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            tr('Annuler l’activité ?', 'Cancel activity?', 'إلغاء النشاط؟'),
          ),
          content: Text(
            tr(
              'Cette action va changer le statut de l’activité en « Annulé ».',
              'This will change the activity status to "Cancelled".',
              'سيؤدي هذا الإجراء إلى تغيير حالة النشاط إلى "ملغى".',
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: Text(tr('Retour', 'Back', 'رجوع')),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.error,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: Text(
                tr('Annuler l’activité', 'Cancel activity', 'إلغاء النشاط'),
              ),
            ),
          ],
        ),
      ),
    );

    if (confirmed != true) return;

    try {
      final response = await ApiService.delete(
        'association/activities/${activity.id}',
      );

      if (!mounted) return;

      if (response['success'] == true) {
        showMessage(
          tr(
            'Activité annulée avec succès.',
            'Activity cancelled successfully.',
            'تم إلغاء النشاط بنجاح.',
          ),
        );
        await loadData();
      } else {
        showMessage(
          response['message']?.toString() ??
              tr(
                'Impossible d’annuler cette activité.',
                'Unable to cancel this activity.',
                'تعذر إلغاء هذا النشاط.',
              ),
          isError: true,
        );
      }
    } catch (e) {
      if (!mounted) return;

      showMessage(
        tr(
          'Erreur de connexion au serveur.',
          'Server connection error.',
          'خطأ في الاتصال بالخادم.',
        ),
        isError: true,
      );
    }
  }

  void showMessage(String message, {bool isError = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? AppColors.error : AppColors.primary,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }

  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 22, 22, 27),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF18563D), Color(0xFF237A57)],
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(26),
          bottomRight: Radius.circular(26),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  tr('Mes activités', 'My activities', 'أنشطتي'),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  tr(
                    'Gérez et suivez toutes vos activités.',
                    'Manage and track all your activities.',
                    'قم بإدارة وتتبع جميع أنشطتك.',
                  ),
                  style: TextStyle(
                    color: Colors.white.withAlpha(220),
                    fontSize: 13,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Material(
            color: Colors.white.withAlpha(30),
            borderRadius: BorderRadius.circular(14),
            child: InkWell(
              onTap: isLoading ? null : loadData,
              borderRadius: BorderRadius.circular(14),
              child: const SizedBox(
                width: 46,
                height: 46,
                child: Icon(
                  Icons.refresh_rounded,
                  color: Colors.white,
                  size: 24,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildActivityCard(ActivityModel activity) {
    final status = activity.statut;
    final categoryText = activity.localizedCategoryName(
      widget.selectedLanguage,
    );
    final cityText = activity.localizedCityName(widget.selectedLanguage);

    final category = categoryText.isNotEmpty
        ? categoryText
        : tr('Sans catégorie', 'No category', 'بدون فئة');

    final city = cityText.isNotEmpty
        ? cityText
        : tr('Ville inconnue', 'Unknown city', 'مدينة غير معروفة');

    return AssociationActivityCard(
      activity: activity,
      language: widget.selectedLanguage,
      title: activity.titre.isNotEmpty
          ? activity.titre
          : tr('Sans titre', 'Untitled', 'بدون عنوان'),
      categoryName: category,
      locationText: '$city · ${activity.adresse ?? ''}',
      startDateText:
          '${tr('Début', 'Start', 'البداية')} : ${formatDate(activity.dateDebut)}',
      endDateText:
          '${tr('Fin', 'End', 'النهاية')} : ${formatDate(activity.dateFin)}',
      applicationsText: tr('Candidatures', 'Applications', 'الترشيحات'),
      placesText: tr('Places', 'Places', 'المقاعد'),
      statusLabel: statusLabel(status),
      editLabel: tr('Modifier', 'Edit', 'تعديل'),
      cancelLabel: tr('Annuler l’activité', 'Cancel activity', 'إلغاء النشاط'),
      onEdit: () => showActivityDialog(activity: activity),
      onCancel: status != 'cancelled' && status != 'completed'
          ? () => cancelActivity(activity)
          : null,
    );
  }

  Widget buildEmptyState() {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      children: [
        const SizedBox(height: 90),
        Container(
          width: 100,
          height: 100,
          margin: const EdgeInsets.symmetric(horizontal: 130),
          decoration: BoxDecoration(
            color: AppColors.primary.withAlpha(15),
            shape: BoxShape.circle,
          ),
          child: const Icon(
            Icons.event_busy_outlined,
            size: 48,
            color: AppColors.primary,
          ),
        ),
        const SizedBox(height: 20),
        Center(
          child: Text(
            tr(
              'Aucune activité pour le moment.',
              'No activities yet.',
              'لا توجد أنشطة حالياً.',
            ),
            style: const TextStyle(
              color: AppColors.darkGreen,
              fontSize: 15,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
        const SizedBox(height: 8),
        Center(
          child: Text(
            tr(
              'Ajoutez votre première activité pour commencer.',
              'Add your first activity to get started.',
              'أضف نشاطك الأول للبدء.',
            ),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: AppColors.secondaryText,
              fontSize: 13,
            ),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: AppColors.background,
        body: Column(
          children: [
            buildHeader(),
            Expanded(
              child: isLoading
                  ? const Center(
                      child: CircularProgressIndicator(
                        color: AppColors.primary,
                      ),
                    )
                  : RefreshIndicator(
                      onRefresh: loadData,
                      color: AppColors.primary,
                      child: activities.isEmpty
                          ? buildEmptyState()
                          : ListView.builder(
                              physics: const AlwaysScrollableScrollPhysics(),
                              padding: const EdgeInsets.fromLTRB(
                                16,
                                20,
                                16,
                                100,
                              ),
                              itemCount: activities.length,
                              itemBuilder: (context, index) {
                                return buildActivityCard(activities[index]);
                              },
                            ),
                    ),
            ),
          ],
        ),
        floatingActionButton: FloatingActionButton.extended(
          onPressed: () {
            if (categories.isEmpty || cities.isEmpty) {
              showMessage(
                tr(
                  'Impossible de charger les catégories ou les villes.',
                  'Unable to load categories or cities.',
                  'تعذر تحميل الفئات أو المدن.',
                ),
                isError: true,
              );
              return;
            }

            showActivityDialog();
          },
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 4,
          icon: const Icon(Icons.add),
          label: Text(
            tr('Ajouter une activité', 'Add activity', 'إضافة نشاط'),
            style: const TextStyle(fontWeight: FontWeight.w600),
          ),
        ),
      ),
    );
  }
}

class _ActivityDialogControllerOwner extends StatefulWidget {
  final String title;
  final String description;
  final String address;
  final String places;
  final Widget Function(
    BuildContext context,
    TextEditingController titleController,
    TextEditingController descriptionController,
    TextEditingController addressController,
    TextEditingController placesController,
  )
  builder;

  const _ActivityDialogControllerOwner({
    required this.title,
    required this.description,
    required this.address,
    required this.places,
    required this.builder,
  });

  @override
  State<_ActivityDialogControllerOwner> createState() =>
      _ActivityDialogControllerOwnerState();
}

class _ActivityDialogControllerOwnerState
    extends State<_ActivityDialogControllerOwner> {
  late final TextEditingController titleController;
  late final TextEditingController descriptionController;
  late final TextEditingController addressController;
  late final TextEditingController placesController;

  @override
  void initState() {
    super.initState();
    titleController = TextEditingController(text: widget.title);
    descriptionController = TextEditingController(text: widget.description);
    addressController = TextEditingController(text: widget.address);
    placesController = TextEditingController(text: widget.places);
  }

  @override
  Widget build(BuildContext context) {
    return widget.builder(
      context,
      titleController,
      descriptionController,
      addressController,
      placesController,
    );
  }

  @override
  void dispose() {
    titleController.dispose();
    descriptionController.dispose();
    addressController.dispose();
    placesController.dispose();
    super.dispose();
  }
}
