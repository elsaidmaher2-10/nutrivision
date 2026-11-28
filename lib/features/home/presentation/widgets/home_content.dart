import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:nutrivision/app/router/route_names.dart';
import 'package:nutrivision/core/constants/app_colors.dart';
import 'package:nutrivision/core/models/meal_entry.dart';
import 'package:nutrivision/core/models/user_profile.dart';

import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';

class HomeContent extends StatelessWidget {
  const HomeContent({
    required this.state,
    this.userProfile,
    super.key,
  });

  final HomeState state;
  final UserProfile? userProfile;

  static const _softGreen = Color(0xFFE3F1EB);
  static const _carbColor = Color(0xFFD9822B);
  static const _fatColor = Color(0xFF3B6E8C);

  double _ratio(num current, num target) =>
      target <= 0 ? 0 : (current / target).clamp(0.0, 1.0).toDouble();

  String _mealTypeLabel(MealType type) => switch (type) {
        MealType.breakfast => 'فطور',
        MealType.lunch => 'غداء',
        MealType.dinner => 'عشاء',
        MealType.snack => 'سناك',
      };

  IconData _mealIcon(MealType type) => switch (type) {
        MealType.breakfast => Icons.free_breakfast_outlined,
        MealType.lunch => Icons.restaurant_outlined,
        MealType.dinner => Icons.nightlight_outlined,
        MealType.snack => Icons.eco_outlined,
      };

  String _timeLabel(DateTime dateTime) {
    final hour = dateTime.hour % 12 == 0 ? 12 : dateTime.hour % 12;
    final period = dateTime.hour < 12 ? 'ص' : 'م';
    return '${hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')} $period';
  }

  Future<void> _showSheet(BuildContext context, Widget child) =>
      showModalBottomSheet<void>(
        context: context,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
        ),
        builder: (_) => Directionality(
          textDirection: TextDirection.rtl,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: child,
          ),
        ),
      );

  void _showNotifications(BuildContext context) {
    _showSheet(
      context,
      const Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'الإشعارات',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          SizedBox(height: 12),
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: Icon(Icons.water_drop_outlined, color: AppColors.primary),
            title: Text('تذكير شرب الماء'),
            subtitle: Text('اشرب كوب ماء قبل وجبتك القادمة'),
          ),
        ],
      ),
    );
  }

  Future<void> _showMealDetails(BuildContext context, MealEntry meal) =>
      _showSheet(
        context,
        Builder(
          builder: (sheetContext) => Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(_mealIcon(meal.mealType), color: AppColors.primary),
                  const SizedBox(width: 8),
                  Text(
                    '${_mealTypeLabel(meal.mealType)} • ${_timeLabel(meal.loggedAt)}',
                    style: const TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Text(meal.name),
              const SizedBox(height: 10),
              Text(
                '${meal.calories} سعرة • بروتين ${meal.proteinG.toInt()}g • كارب ${meal.carbsG.toInt()}g • دهون ${meal.fatG.toInt()}g',
                style: const TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final error = await context
                        .read<HomeCubit>()
                        .deleteMeal(meal);
                    if (!context.mounted) return;
                    if (error == null) {
                      Navigator.pop(sheetContext);
                    } else {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(error)),
                      );
                    }
                  },
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  label: const Text(
                    'حذف الوجبة',
                    style: TextStyle(color: Colors.red),
                  ),
                ),
              ),
            ],
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final loaded = state is HomeLoaded ? state as HomeLoaded : null;
    final meals = loaded?.meals ?? const <MealEntry>[];
    final totalCal = loaded?.consumedCalories ?? 1420;
    final totalProtein = loaded?.proteinG ?? 85.0;
    final totalCarbs = loaded?.carbsG ?? 160.0;
    final totalFat = loaded?.fatG ?? 45.0;
    final targetCalories =
        userProfile?.dailyCalorieGoal ?? loaded?.targetCalories ?? 2000;
    final storedName = userProfile?.name.trim();
    final photoUrl = userProfile?.photoUrl?.trim();
    final userName = storedName == null || storedName.isEmpty
        ? 'مستخدم'
        : storedName;
    final remaining = (targetCalories - totalCal).clamp(0, targetCalories);
    final calorieRatio = _ratio(totalCal, targetCalories);
    final macros = <(String, double, double, Color)>[
      ('بروتين', totalProtein, 120, AppColors.primary),
      ('كارب', totalCarbs, 210, _carbColor),
      ('دهون', totalFat, 65, _fatColor),
    ];

    return ListView(
      padding: const EdgeInsets.fromLTRB(16, 14, 16, 24),
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'أهلاً، $userName 👋',
                    style: const TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text(
                    'تابع وجباتك وسعراتك اليومية بسهولة',
                    style: TextStyle(color: Colors.black54, fontSize: 13),
                  ),
                ],
              ),
            ),
            IconButton(
              onPressed: () => _showNotifications(context),
              icon: const Icon(Icons.notifications_none_rounded),
            ),
            InkWell(
              borderRadius: BorderRadius.circular(20),
              onTap: () => context.go(RouteNames.profile),
              child: CircleAvatar(
                radius: 19,
                backgroundColor: _softGreen,
                backgroundImage: photoUrl == null || photoUrl.isEmpty
                    ? null
                    : NetworkImage(photoUrl),
                child: photoUrl == null || photoUrl.isEmpty
                    ? const Icon(
                        Icons.person_outline,
                        color: AppColors.primary,
                      )
                    : null,
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.primary,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Row(
            children: [
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.18),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const Icon(
                  Icons.camera_alt_outlined,
                  color: Colors.white,
                ),
              ),
              const SizedBox(width: 12),
              const Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'صوّر وجبتك الآن',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      'تحليل سريع للسعرات والقيم الغذائية',
                      style: TextStyle(color: Colors.white70, fontSize: 12.5),
                    ),
                  ],
                ),
              ),
              FilledButton(
                style: FilledButton.styleFrom(
                  backgroundColor: Colors.white,
                  foregroundColor: AppColors.primary,
                ),
                onPressed: () => context.push(RouteNames.scanner),
                child: const Text('فتح الكاميرا'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'سعرات اليوم',
                        style: TextStyle(color: Colors.black54),
                      ),
                      Text(
                        '$totalCal / $targetCalories سعرة',
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      Text(
                        'المتبقي: $remaining سعرة',
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: 12.5,
                        ),
                      ),
                    ],
                  ),
                  SizedBox(
                    width: 68,
                    height: 68,
                    child: Stack(
                      alignment: Alignment.center,
                      children: [
                        CircularProgressIndicator(
                          value: calorieRatio,
                          strokeWidth: 6.5,
                          backgroundColor: _softGreen,
                          color: AppColors.primary,
                        ),
                        Text(
                          '${(calorieRatio * 100).round()}%',
                          style: const TextStyle(
                            fontSize: 12,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              for (final macro in macros) ...[
                Row(
                  children: [
                    SizedBox(
                      width: 58,
                      child: Text(
                        macro.$1,
                        style: const TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    Expanded(
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: LinearProgressIndicator(
                          minHeight: 7,
                          value: _ratio(macro.$2, macro.$3),
                          backgroundColor: Colors.grey.shade200,
                          color: macro.$4,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Text(
                      '${macro.$2.toInt()}/${macro.$3.toInt()}g',
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
                if (macro.$1 != 'دهون') const SizedBox(height: 10),
              ],
            ],
          ),
        ),
        const SizedBox(height: 18),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'وجبات اليوم',
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
            ),
            TextButton(
              onPressed: () => context.push(RouteNames.mealsLog),
              child: const Text(
                'عرض السجل',
                style: TextStyle(color: AppColors.primary),
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        for (final meal in meals)
          Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            color: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: ListTile(
              onTap: () => _showMealDetails(context, meal),
              leading: CircleAvatar(
                backgroundColor: _softGreen,
                child: Icon(_mealIcon(meal.mealType), color: AppColors.primary),
              ),
              title: Text(
                '${_mealTypeLabel(meal.mealType)} • ${_timeLabel(meal.loggedAt)}',
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
              subtitle: Text(
                meal.name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '${meal.calories} كالوري',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.primary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.more_vert),
                    onPressed: () => _showMealDetails(context, meal),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
