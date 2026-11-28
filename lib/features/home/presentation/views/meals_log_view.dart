import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/router/route_names.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/widgets/nutri_app_bar.dart';
import '../../../../../core/widgets/nutri_bottom_nav.dart';
import '../widgets/meals_log_day_summary.dart';
import '../widgets/meal_section_card.dart';

class MealsLogView extends StatelessWidget {
  const MealsLogView({super.key});

  void _onTab(BuildContext context, int i) {
    switch (i) {
      case 0:
        context.go(RouteNames.home);
      case 1:
        break;
      case 2:
        context.push(RouteNames.scanner);
      case 3:
        context.go(RouteNames.discover);
      case 4:
        context.go(RouteNames.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: NutriAppBar(
        title: 'سجل الوجبات اليومي',
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded),
          onPressed: () {
            if (context.canPop()) {
              context.pop();
            } else {
              context.go(RouteNames.home);
            }
          },
        ),
      ),
      body: const SafeArea(
        child: SingleChildScrollView(
          padding: EdgeInsets.symmetric(horizontal: 20, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              MealsLogDaySummary(),
              SizedBox(height: 16),
              MealSectionCard(
                title: 'الفطور',
                calories: 380,
                icon: Icons.breakfast_dining_rounded,
                items: [
                  '2 بيضة مسلوقة (155 سعرة)',
                  'نصف رغيف بلدي (150 سعرة)',
                  'جبنة قريش بزيت زيتون (75 سعرة)',
                ],
              ),
              SizedBox(height: 12),
              MealSectionCard(
                title: 'الغداء',
                calories: 720,
                icon: Icons.lunch_dining_rounded,
                items: [
                  'صدر دجاج مشوي (280 سعرة)',
                  'أرز بسمتي أبيض (240 سعرة)',
                  'سلطة خضراء بليمون (80 سعرة)',
                ],
              ),
              SizedBox(height: 12),
              MealSectionCard(
                title: 'العشاء',
                calories: 320,
                icon: Icons.dinner_dining_rounded,
                items: [
                  'علبة تونة مصفاة (180 سعرة)',
                  'طبق سلطة مشكلة (90 سعرة)',
                  'تفاحة متوسطة (50 سعرة)',
                ],
              ),
            ],
          ),
        ),
      ),
      bottomNavigationBar: NutriBottomNav(
        currentIndex: 1,
        onTap: (i) => _onTab(context, i),
      ),
    );
  }
}
