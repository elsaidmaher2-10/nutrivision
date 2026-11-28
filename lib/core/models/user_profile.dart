import 'package:equatable/equatable.dart';

class UserProfile extends Equatable {
  const UserProfile({
    required this.uid,
    required this.name,
    required this.email,
    this.age,
    this.weightKg,
    this.heightCm,
    this.dailyCalorieGoal = 2000,
    this.gender = 0,
    this.activityLevel = 1,
    this.goal = 1,
    this.photoUrl,
  });

  final String uid;
  final String name;
  final String email;
  final int? age;
  final double? weightKg;
  final double? heightCm;
  final int dailyCalorieGoal;
  final int gender;
  final int activityLevel;
  final int goal;
  final String? photoUrl;

  factory UserProfile.fromMap(String uid, Map<String, dynamic> map) =>
      UserProfile(
        uid: uid,
        name: map['name'] as String? ?? '',
        email: map['email'] as String? ?? '',
        age: map['age'] as int?,
        weightKg: (map['weightKg'] as num?)?.toDouble(),
        heightCm: (map['heightCm'] as num?)?.toDouble(),
        dailyCalorieGoal: map['dailyCalorieGoal'] as int? ?? 2000,
        gender: map['gender'] as int? ?? 0,
        activityLevel: map['activityLevel'] as int? ?? 1,
        goal: map['goal'] as int? ?? 1,
        photoUrl: map['photoUrl'] as String?,
      );

  Map<String, dynamic> toMap() => {
        'name': name,
        'email': email,
        'age': age,
        'weightKg': weightKg,
        'heightCm': heightCm,
        'dailyCalorieGoal': dailyCalorieGoal,
        'gender': gender,
        'activityLevel': activityLevel,
        'goal': goal,
        'photoUrl': photoUrl,
      };

  @override
  List<Object?> get props =>
      [
        uid,
        name,
        email,
        age,
        weightKg,
        heightCm,
        dailyCalorieGoal,
        gender,
        activityLevel,
        goal,
        photoUrl,
      ];
}
