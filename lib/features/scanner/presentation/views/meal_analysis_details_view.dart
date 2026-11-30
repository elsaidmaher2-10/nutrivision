import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../../../app/router/route_names.dart';
import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/widgets/nutri_button.dart';
import '../../../../core/widgets/nutri_card.dart';
import '../../../../core/widgets/nutri_nav_bar_item.dart';
import '../../../home/presentation/widgets/home_app_bar.dart';
import '../../data/services/meal_image_analyzer.dart';
import '../../domain/models/meal_analysis.dart';
import '../cubit/meal_analysis_cubit.dart';

part 'parts/analysis_allergy_card.dart';
part 'parts/analysis_bottom_actions.dart';
part 'parts/analysis_confidence_badge.dart';
part 'parts/analysis_health_card.dart';
part 'parts/analysis_hero_card.dart';
part 'parts/analysis_hero_helpers.dart';
part 'parts/analysis_macro_row.dart';
part 'parts/analysis_macros_card.dart';
part 'parts/analysis_micro_tile.dart';
part 'parts/analysis_micros_card.dart';
part 'parts/analysis_stat.dart';
part 'parts/analysis_suggestion_tile.dart';
part 'parts/analysis_suggestions_card.dart';
part 'parts/camera_analysis_card.dart';
part 'parts/camera_status.dart';
part 'parts/details_body.dart';
part 'parts/details_bottom_nav.dart';
part 'parts/details_content.dart';
part 'parts/details_title_row.dart';

class MealAnalysisDetailsView extends StatelessWidget {
  const MealAnalysisDetailsView({
    super.key,
    this.mealName = 'طبق كشري مصري متوسط',
    this.initialImageBytes,
  });

  final String mealName;
  final List<int>? initialImageBytes;

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) {
        final cubit = MealAnalysisCubit(
          getIt<MealImageAnalyzer>(),
          initial: MealAnalysisSamples.koshary(name: mealName),
        );
        final bytes = initialImageBytes;
        if (bytes != null && bytes.isNotEmpty) {
          cubit.analyzePhoto(bytes);
        }
        return cubit;
      },
      child: const _MealAnalysisDetailsBody(),
    );
  }
}
