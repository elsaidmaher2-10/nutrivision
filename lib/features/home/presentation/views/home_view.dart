import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../../app/router/route_names.dart';
import '../../../../../core/constants/app_colors.dart';
import '../../../../../core/di/injection_container.dart';
import '../../../../../core/widgets/nutri_bottom_nav.dart';
import '../cubit/home_cubit.dart';
import '../cubit/home_state.dart';
import '../widgets/home_app_bar.dart';
import '../widgets/home_content.dart';

class HomeView extends StatefulWidget {
  const HomeView({super.key});
  @override
  State<HomeView> createState() => _HomeViewState();
}

class _HomeViewState extends State<HomeView> {
  void _onTab(int i) {
    switch (i) {
      case 0:
        break;
      case 1:
        context.go(RouteNames.mealsLog);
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
    return BlocProvider(
      create: (_) => getIt<HomeCubit>()..loadTodayMeals(),
      child: Scaffold(
        backgroundColor: AppColors.background,
        appBar: const HomeAppBar(),
        body: SafeArea(
          child: BlocBuilder<HomeCubit, HomeState>(
            builder: (_, state) => HomeContent(state: state),
          ),
        ),
        bottomNavigationBar: NutriBottomNav(currentIndex: 0, onTap: _onTab),
      ),
    );
  }
}
