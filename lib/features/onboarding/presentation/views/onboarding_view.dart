import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/router/route_names.dart';
import '../../../../../core/constants/app_colors.dart';
import '../viewmodels/onboarding_viewmodel.dart';
import '../widgets/onboarding_indicator.dart';
import '../widgets/onboarding_navigation.dart';
import '../widgets/onboarding_page_view.dart';

class OnboardingView extends StatefulWidget {
  const OnboardingView({super.key});

  @override
  State<OnboardingView> createState() => _OnboardingViewState();
}

class _OnboardingViewState extends State<OnboardingView> {
  final _vm = OnboardingViewModel();
  var _isCompleting = false;

  @override
  void initState() {
    super.initState();
    _vm.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _vm.dispose();
    super.dispose();
  }

  Future<void> _completeOnboarding() async {
    if (_isCompleting) return;
    setState(() => _isCompleting = true);
    final completed = await _vm.completeOnboarding();
    if (!mounted) return;
    if (completed) {
      context.go(RouteNames.welcome);
      return;
    }
    setState(() => _isCompleting = false);
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('تعذر حفظ الإعدادات. حاول مرة أخرى.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: PageView.builder(
                controller: _vm.pageController,
                itemCount: _vm.pages.length,
                onPageChanged: _vm.onPageChanged,
                itemBuilder: (_, i) => OnboardingPageView(pageData: _vm.pages[i]),
              ),
            ),
            OnboardingIndicator(currentPage: _vm.currentPage, totalPages: _vm.pages.length),
            OnboardingNavigation(
              isLastPage: _vm.isLastPage,
              onNext: _isCompleting ? () {} : () {
                if (_vm.isLastPage) {
                  _completeOnboarding();
                } else {
                  _vm.nextPage();
                }
              },
              onSkip: _isCompleting ? () {} : _completeOnboarding,
            ),
          ],
        ),
      ),
    );
  }
}
