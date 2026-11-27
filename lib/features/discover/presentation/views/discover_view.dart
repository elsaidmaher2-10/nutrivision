import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_colors.dart';
import '../widgets/discover_app_bar.dart';
import '../widgets/discover_bottom_nav.dart';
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
  final int _tab = 2; // "اكتشف" is index 2 (الرئيسية=0, سجل الطعام=1, اكتشف=2, حسابي=3)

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
        break;
      case 3:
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
      bottomNavigationBar: DiscoverBottomNav(currentIndex: _tab, onTap: _onTab),
    );
  }
}
