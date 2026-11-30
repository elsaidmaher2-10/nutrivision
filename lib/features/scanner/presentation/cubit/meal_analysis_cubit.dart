import 'package:equatable/equatable.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/services/meal_image_analyzer.dart';
import '../../domain/models/meal_analysis.dart';

enum MealAnalysisStatus { idle, analyzing, success, error }

class MealAnalysisState extends Equatable {
  const MealAnalysisState({
    required this.analysis,
    this.status = MealAnalysisStatus.idle,
    this.error,
  });

  final MealAnalysis analysis;
  final MealAnalysisStatus status;
  final String? error;

  bool get isAnalyzing => status == MealAnalysisStatus.analyzing;

  MealAnalysisState copyWith({
    MealAnalysis? analysis,
    MealAnalysisStatus? status,
    String? error,
    bool clearError = false,
  }) => MealAnalysisState(
    analysis: analysis ?? this.analysis,
    status: status ?? this.status,
    error: clearError ? null : error ?? this.error,
  );

  @override
  List<Object?> get props => [analysis, status, error];
}

class MealAnalysisCubit extends Cubit<MealAnalysisState> {
  MealAnalysisCubit(this._analyzer, {required MealAnalysis initial})
    : super(MealAnalysisState(analysis: initial));

  final MealImageAnalyzer _analyzer;

  Future<void> analyzePhoto(
    List<int> bytes, {
    String mimeType = 'image/jpeg',
  }) async {
    if (state.isAnalyzing) return;
    if (!_analyzer.isConfigured) {
      emit(
        state.copyWith(
          status: MealAnalysisStatus.error,
          error:
              'خدمة التحليل غير مهيأة. أضف مفتاح Gemini إلى إعدادات التطبيق.',
        ),
      );
      return;
    }

    emit(
      state.copyWith(status: MealAnalysisStatus.analyzing, clearError: true),
    );
    try {
      final result = await _analyzer.analyzeImage(bytes, mimeType: mimeType);
      if (isClosed) return;
      emit(
        MealAnalysisState(analysis: result, status: MealAnalysisStatus.success),
      );
    } catch (error) {
      if (isClosed) return;
      emit(
        state.copyWith(
          status: MealAnalysisStatus.error,
          error: _errorMessage(error),
        ),
      );
    }
  }

  static String _errorMessage(Object error) {
    if (error is StateError) {
      return error.message.toString().replaceFirst('Bad state: ', '');
    }
    if (error is ArgumentError) {
      return error.message?.toString() ?? 'صورة غير صالحة.';
    }
    return 'تعذّر تحليل الصورة. تأكد من الاتصال بالإنترنت وحاول مجدداً.';
  }
}
