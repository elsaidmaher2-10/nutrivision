import 'package:dartz/dartz.dart';

import '../../../../core/models/meal_entry.dart';
import '../../../../core/models/user_profile.dart';
import '../../../../core/services/user_session_service.dart';
import '../../../nutrition/domain/repositories/nutrition_repository.dart';
import '../../../profile/domain/repositories/profile_repository.dart';

class AssistantTools {
  AssistantTools(this._session, this._profiles, this._nutrition);

  final UserSessionService _session;
  final ProfileRepository _profiles;
  final NutritionRepository _nutrition;

  String _authenticatedUserId() {
    final userId = _session.userId;
    if (userId == null || userId.trim().isEmpty) {
      throw StateError('سجّل الدخول أولاً لاستخدام بياناتك الغذائية.');
    }
    return userId;
  }

  String? get currentUserIdOrNull {
    final userId = _session.userId;
    return userId == null || userId.trim().isEmpty ? null : userId;
  }

  Future<Map<String, dynamic>> getUserProfile() async {
    final userId = _authenticatedUserId();
    final result = await _profiles.getProfile(userId);
    _ensureSameUser(userId);
    return result.fold((failure) => {'error': failure.message}, (profile) {
      if (_isMissingProfile(profile)) {
        return {'error': 'لا يوجد ملف غذائي محفوظ لهذا الحساب.'};
      }
      return {
        'age': profile.age,
        'weightKg': profile.weightKg,
        'heightCm': profile.heightCm,
        'genderCode': profile.gender,
        'activityLevel': _activityLabel(profile.activityLevel),
        'nutritionGoal': _goalLabel(profile.goal),
        'dailyCalorieGoal': profile.dailyCalorieGoal,
      };
    });
  }

  Future<Map<String, dynamic>> getTodayMeals() async {
    final userId = _authenticatedUserId();
    final result = await _nutrition.getMealsForDate(userId, DateTime.now());
    _ensureSameUser(userId);
    return result.fold(
      (failure) => {'error': failure.message},
      (meals) => {
        'date': _dateString(DateTime.now()),
        'meals': meals.map(_mealToMap).toList(),
        if (meals.isEmpty) 'message': 'لا توجد وجبات مسجلة لهذا اليوم.',
      },
    );
  }

  Future<Map<String, dynamic>> getHealthyAlternatives(
    Map<String, dynamic> arguments,
  ) async {
    final userId = _authenticatedUserId();
    final mealName = arguments['meal_name'];
    if (mealName is! String ||
        mealName.trim().isEmpty ||
        mealName.length > 120) {
      return {'error': 'meal_name مطلوب ويجب ألا يتجاوز 120 حرفاً.'};
    }

    final nutrition = <String, num>{};
    for (final field in const ['calories', 'protein_g', 'carbs_g', 'fat_g']) {
      final value = arguments[field];
      if (value == null) continue;
      if (value is! num || !value.isFinite || value < 0 || value > 5000) {
        return {'error': '$field يجب أن يكون رقماً بين 0 و5000.'};
      }
      nutrition[field] = value;
    }

    final profile = await getUserProfile();
    _ensureSameUser(userId);
    return {
      'mealName': mealName.trim(),
      if (nutrition.isNotEmpty) 'availableNutrition': nutrition,
      'profile': profile,
      'verifiedAlternativeNutritionAvailable': false,
      'instruction':
          'اقترح بدائل وصفية تراعي الهدف الغذائي. لا تخترع أرقاماً غذائية أو '
          'تقدمها كحقائق مؤكدة؛ اطلب بيانات موثوقة عند الحاجة.',
    };
  }

  Future<Either<String, MealEntry>> prepareMeal(
    Map<String, dynamic> arguments,
  ) async {
    final userId = _authenticatedUserId();
    final name = arguments['meal_name'];
    if (name is! String || name.trim().isEmpty || name.trim().length > 120) {
      return const Left('اسم الوجبة مطلوب ويجب ألا يتجاوز 120 حرفاً.');
    }

    final calories = _boundedNumber(arguments['calories'], 1, 5000);
    final protein = _boundedNumber(arguments['protein_g'], 0, 500);
    final carbs = _boundedNumber(arguments['carbs_g'], 0, 1000);
    final fat = _boundedNumber(arguments['fat_g'], 0, 500);
    if (calories == null || protein == null || carbs == null || fat == null) {
      return const Left(
        'تحقق من السعرات والبروتين والكربوهيدرات والدهون؛ '
        'يجب أن تكون جميعها أرقاماً ضمن الحدود المسموحة.',
      );
    }

    final typeName = arguments['meal_type'];
    MealType? mealType;
    for (final type in MealType.values) {
      if (type.name == typeName) {
        mealType = type;
        break;
      }
    }
    if (mealType == null) {
      return const Left(
        'meal_type يجب أن يكون breakfast أو lunch أو dinner أو snack.',
      );
    }

    return Right(
      MealEntry(
        id: 'ai-${DateTime.now().microsecondsSinceEpoch}',
        userId: userId,
        name: name.trim(),
        calories: calories.round(),
        mealType: mealType,
        loggedAt: DateTime.now(),
        proteinG: protein,
        carbsG: carbs,
        fatG: fat,
      ),
    );
  }

  String currentUserId() => _authenticatedUserId();

  void _ensureSameUser(String userId) {
    if (_authenticatedUserId() != userId) {
      throw StateError('تغير الحساب الحالي؛ أعد فتح المحادثة.');
    }
  }

  Future<Either<String, Unit>> addMeal(MealEntry meal) async {
    if (_authenticatedUserId() != meal.userId) {
      return const Left('تغير الحساب الحالي؛ لم يتم تسجيل الوجبة.');
    }
    final result = await _nutrition.addMeal(meal);
    return result.fold(
      (failure) => Left(failure.message),
      (_) => const Right(unit),
    );
  }

  static double? _boundedNumber(dynamic value, double min, double max) {
    if (value is! num || !value.isFinite || value < min || value > max) {
      return null;
    }
    return value.toDouble();
  }

  static bool _isMissingProfile(UserProfile profile) =>
      profile.name.trim().isEmpty &&
      profile.email.trim().isEmpty &&
      profile.age == null &&
      profile.weightKg == null &&
      profile.heightCm == null;

  static String _activityLabel(int level) => switch (level) {
    0 => 'قليل الحركة',
    1 => 'متوسط النشاط',
    2 => 'نشط جداً',
    _ => 'غير معروف (رمز $level)',
  };

  static String _goalLabel(int goal) => switch (goal) {
    0 => 'خسارة الوزن',
    1 => 'المحافظة على الوزن',
    2 => 'زيادة الوزن أو العضلات',
    _ => 'غير معروف (رمز $goal)',
  };

  static Map<String, dynamic> _mealToMap(MealEntry meal) => {
    'name': meal.name,
    'calories': meal.calories,
    'mealType': meal.mealType.name,
    'proteinG': meal.proteinG,
    'carbsG': meal.carbsG,
    'fatG': meal.fatG,
    'loggedAt': meal.loggedAt.toIso8601String(),
  };

  static String _dateString(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';
}
