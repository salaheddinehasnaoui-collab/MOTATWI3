import 'package:flutter_test/flutter_test.dart';
import 'package:mobile/models/activity_model.dart';
import 'package:mobile/models/application_model.dart';
import 'package:mobile/models/favorite_model.dart';
import 'package:mobile/models/skill_model.dart';
import 'package:mobile/models/user_model.dart';
import 'package:mobile/models/volunteer_profile_model.dart';
import 'package:mobile/services/api_service.dart';

void main() {
  test('ActivityModel resolves Laravel public storage image paths', () {
    final activity = ActivityModel.fromJson({
      'id': 12,
      'titre': 'Cleanup',
      'image': 'activities/photo.jpg',
    });

    final expectedUrl = Uri.parse(ApiService.baseUrl)
        .replace(path: '/storage/activities/photo.jpg')
        .toString();

    expect(activity.image, 'activities/photo.jpg');
    expect(activity.imageUrl, expectedUrl);
  });

  test('ActivityModel prefers image_url and preserves absolute image URLs', () {
    const url = 'https://cdn.example.test/storage/activities/photo.jpg';
    final activity = ActivityModel.fromJson({
      'id': 13,
      'titre': 'Cleanup',
      'image': 'activities/old.jpg',
      'image_url': url,
    });

    expect(activity.image, url);
    expect(activity.imageUrl, url);
  });

  test('UserModel reads Laravel first and last name keys', () {
    final user = UserModel.fromJson({
      'first_name': 'Amal',
      'last_name': 'Idrissi',
      'email': 'amal@example.test',
    });

    expect(user.fullName, 'Amal Idrissi');
  });

  test('ApplicationModel reads status and application date aliases', () {
    final application = ApplicationModel.fromJson({
      'status': 'accepted',
      'date_candidature': '2026-12-23T12:00:00Z',
      'activity': {'titre': 'Community cleanup'},
    });

    expect(application.isAccepted, isTrue);
    expect(application.createdAt, DateTime.parse('2026-12-23T12:00:00Z'));
    expect(application.activity?.titre, 'Community cleanup');
  });

  test('VolunteerProfileModel accepts the existing ville response key', () {
    final profile = VolunteerProfileModel.fromJson({
      'ville': {'nom_fr': 'Rabat'},
    });

    expect(profile.city?['nom_fr'], 'Rabat');
  });

  test('SkillModel maps localized names and pivot proficiency', () {
    final skill = SkillModel.fromJson({
      'id': '4',
      'name': 'First aid',
      'en': 'First aid',
      'pivot': {'niveau': 'advanced'},
    });

    expect(skill.id, 4);
    expect(skill.localizedName('English'), 'First aid');
    expect(skill.niveau, 'advanced');
  });

  test('FavoriteModel parses nested and direct localized activities', () {
    final nested = FavoriteModel.fromJson({
      'activity_id': 9,
      'activity': {
        'id': 9,
        'titre': 'Cleanup',
        'titre_ar': 'تنظيف',
        'description_fr': 'Action locale',
      },
    });
    final direct = FavoriteModel.fromJson({
      'id': 10,
      'titre_en': 'Tree planting',
    });

    expect(nested.activity?.localizedTitle('العربية'), 'تنظيف');
    expect(nested.activity?.localizedDescription('Français'), 'Action locale');
    expect(direct.activity?.localizedTitle('English'), 'Tree planting');
    expect(direct.activityId, 10);
  });
}
