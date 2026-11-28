import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:nutrivision/core/models/meal_entry.dart';
import 'package:nutrivision/core/models/user_profile.dart';
import 'package:nutrivision/features/home/presentation/cubit/home_state.dart';
import 'package:nutrivision/features/home/presentation/widgets/home_content.dart';

void main() {
  testWidgets('renders the Arabic home summary and meal data', (tester) async {
    final meal = MealEntry(
      id: 'meal-1',
      userId: 'user-1',
      name: 'شوفان بالحليب',
      calories: 420,
      mealType: MealType.breakfast,
      loggedAt: DateTime(2026, 11, 28, 8),
      proteinG: 16,
      carbsG: 62,
      fatG: 11,
    );

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: HomeContent(
            state: HomeLoaded(
              meals: [meal],
              consumedCalories: 420,
              targetCalories: 2000,
              proteinG: 16,
              carbsG: 62,
              fatG: 11,
            ),
            userProfile: const UserProfile(
              uid: 'user-1',
              name: 'سارة أحمد',
              email: 'sara@example.com',
              dailyCalorieGoal: 1850,
            ),
          ),
        ),
      ),
    );

    expect(find.text('أهلاً، سارة أحمد 👋'), findsOneWidget);
    expect(find.text('420 / 1850 سعرة'), findsOneWidget);
    expect(find.text('شوفان بالحليب'), findsOneWidget);
    expect(find.text('فطور • 08:00 ص'), findsOneWidget);
  });
}
