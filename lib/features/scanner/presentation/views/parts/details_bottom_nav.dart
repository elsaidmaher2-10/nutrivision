part of '../meal_analysis_details_view.dart';

class _DetailsBottomNav extends StatelessWidget {
  const _DetailsBottomNav({required this.currentIndex});

  final int currentIndex;

  static const List<_NavEntry> _entries = [
    _NavEntry(Icons.home_rounded, 'الرئيسية', RouteNames.home),
    _NavEntry(Icons.restaurant_menu_rounded, 'سجل الطعام', RouteNames.mealsLog),
    _NavEntry(Icons.explore_outlined, 'اكتشف', RouteNames.discover),
    _NavEntry(Icons.account_circle_outlined, 'حسابي', RouteNames.profile),
  ];

  void _onTap(BuildContext context, int index) {
    if (index == currentIndex) return;
    context.go(_entries[index].route);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surfaceWhite,
        boxShadow: [
          BoxShadow(
            color: Color(0x0F000000),
            blurRadius: 20,
            offset: Offset(0, -4),
          ),
        ],
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              for (var i = 0; i < _entries.length; i++)
                NutriNavBarItem(
                  icon: _entries[i].icon,
                  label: _entries[i].label,
                  isSelected: currentIndex == i,
                  onTap: () => _onTap(context, i),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavEntry {
  const _NavEntry(this.icon, this.label, this.route);
  final IconData icon;
  final String label;
  final String route;
}
