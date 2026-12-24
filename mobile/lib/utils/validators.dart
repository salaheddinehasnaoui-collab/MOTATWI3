class AppValidators {
  AppValidators._();

  static String? required(String? value, {String? message}) {
    if (value == null || value.trim().isEmpty) {
      return message ?? 'Ce champ est obligatoire';
    }

    return null;
  }

  static String? email(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Email obligatoire';
    }

    final emailRegex = RegExp(
      r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value.trim())) {
      return 'Adresse email invalide';
    }

    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Mot de passe obligatoire';
    }

    if (value.length < 8) {
      return 'Le mot de passe doit contenir au moins 8 caractères';
    }

    return null;
  }

  static String? confirmPassword(
    String? value,
    String originalPassword,
  ) {
    if (value == null || value.isEmpty) {
      return 'Confirmation obligatoire';
    }

    if (value != originalPassword) {
      return 'Les mots de passe ne correspondent pas';
    }

    return null;
  }

  static String? phone(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Téléphone obligatoire';
    }

    final cleaned = value.replaceAll(RegExp(r'[\s\-+]'), '');

    if (!RegExp(r'^[0-9]{9,15}$').hasMatch(cleaned)) {
      return 'Numéro de téléphone invalide';
    }

    return null;
  }

  static String? minLength(
    String? value,
    int length, {
    String? message,
  }) {
    if (value == null || value.trim().length < length) {
      return message ?? 'Minimum $length caractères';
    }

    return null;
  }

  static String? maxLength(
    String? value,
    int length, {
    String? message,
  }) {
    if (value != null && value.length > length) {
      return message ?? 'Maximum $length caractères';
    }

    return null;
  }

  static String? positiveNumber(String? value) {
    if (value == null || value.trim().isEmpty) {
      return 'Ce champ est obligatoire';
    }

    final number = num.tryParse(value);

    if (number == null || number <= 0) {
      return 'Veuillez entrer un nombre positif';
    }

    return null;
  }

  static String? requiredSelection<T>(T? value) {
    if (value == null) {
      return 'Veuillez sélectionner une option';
    }

    return null;
  }
}