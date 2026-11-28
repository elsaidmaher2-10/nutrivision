import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/core/models/user_profile.dart';

void main() {
  test('round-trips profile fields through the Firestore map', () {
    const profile = UserProfile(
      uid: 'user-1',
      name: 'سارة أحمد',
      email: 'sara@example.com',
      age: 28,
      weightKg: 74,
      heightCm: 175,
      dailyCalorieGoal: 1850,
      gender: 1,
      activityLevel: 2,
      goal: 0,
      photoUrl: 'https://example.com/avatar.png',
    );

    expect(UserProfile.fromMap(profile.uid, profile.toMap()), profile);
  });
}
