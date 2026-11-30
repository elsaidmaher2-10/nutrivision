import 'package:go_router/go_router.dart';
import 'route_names.dart';
import '../../features/home/presentation/views/home_view.dart';
import '../../features/home/presentation/views/meals_log_view.dart';
import '../../features/scanner/presentation/views/meal_scanner_view.dart';
import '../../features/scanner/presentation/views/meal_analysis_details_view.dart';
import '../../features/alternatives/presentation/views/alternatives_view.dart';
import '../../features/discover/domain/models/ai_recipe.dart';
import '../../features/discover/presentation/views/discover_view.dart';
import '../../features/discover/presentation/views/recipe_preparation_view.dart';
import '../../features/ai_assistant/presentation/views/ai_assistant_view.dart';
import '../../profile_screan/profile_screan.dart';

List<RouteBase> get mainRoutes => [
  GoRoute(path: RouteNames.home, builder: (context, state) => const HomeView()),
  GoRoute(
    path: RouteNames.scanner,
    builder: (context, state) => const MealScannerView(),
  ),
  GoRoute(
    path: RouteNames.mealDetails,
    builder: (context, state) {
      final extra = state.extra;
      if (extra is List<int>) {
        return MealAnalysisDetailsView(initialImageBytes: extra);
      }
      return MealAnalysisDetailsView(
        mealName: extra as String? ?? 'طبق كشري مصري',
      );
    },
  ),
  GoRoute(
    path: RouteNames.mealsLog,
    builder: (context, state) => const MealsLogView(),
  ),
  GoRoute(
    path: RouteNames.alternatives,
    builder: (context, state) => const AlternativesView(),
  ),
  GoRoute(
    path: RouteNames.profile,
    builder: (context, state) => const NutritionScreen(),
  ),
  GoRoute(
    path: RouteNames.profileSetup,
    builder: (context, state) => const NutritionScreen(),
  ),
  GoRoute(
    path: RouteNames.discover,
    builder: (context, state) => const DiscoverView(),
  ),
  GoRoute(
    path: RouteNames.recipePreparation,
    builder: (context, state) =>
        RecipePreparationView(recipe: state.extra as AiRecipe),
  ),
  GoRoute(
    path: RouteNames.aiAssistant,
    builder: (context, state) => const AiAssistantView(),
  ),
];
