import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/widgets/nutri_bottom_nav.dart';
import '../widgets/discover_app_bar.dart';
import '../widgets/discover_search_bar.dart';
import '../widgets/discover_filter_chips.dart';
import '../widgets/healthy_alternatives_section.dart';
import '../widgets/ai_recipes_section.dart';

class DiscoverView extends StatefulWidget {
  const DiscoverView({super.key});

  @override
  State<DiscoverView> createState() => _DiscoverViewState();
}

class _DiscoverViewState extends State<DiscoverView> {
  int _selectedFilterIndex = 0;
  final int _tab = 3; // "اكتشف" is index 3 (الرئيسية=0, وجباتي=1, الماسح=2, اكتشف=3, حسابي=4)

  final _filters = const [
    'الكل',
    'مصري تقليدي',
    'صحي وسريع',
    'بروتين عالي',
    'قليل السعرات',
  ];

  void _onTab(int i) {
    switch (i) {
      case 0:
        context.go(RouteNames.home);
      case 1:
        context.go(RouteNames.mealsLog);
      case 2:
        context.push(RouteNames.scanner);
      case 3:
        break;
      case 4:
        context.go(RouteNames.profile);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: const DiscoverAppBar(),
      body: SingleChildScrollView(
        physics: const BouncingScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // ── Search bar
            const DiscoverSearchBar(),
            const SizedBox(height: 16),

            // ── Filter chips
            DiscoverFilterChips(
              filters: _filters,
              selectedIndex: _selectedFilterIndex,
              onSelected: (i) => setState(() => _selectedFilterIndex = i),
            ),
            const SizedBox(height: 24),

            // ── Section 1: Healthy Alternatives
            const HealthyAlternativesSection(),
            const SizedBox(height: 28),

            // ── Section 2: AI Generated Recipes
            const AiRecipesSection(),
            const SizedBox(height: 16),
          ],
        ),
      ),
      bottomNavigationBar: NutriBottomNav(currentIndex: _tab, onTap: _onTab),
    );
  }
}
