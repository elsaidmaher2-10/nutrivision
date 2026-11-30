import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:nutrivision/features/onboarding/presentation/viewmodels/onboarding_viewmodel.dart';

void main() {
  test('onboarding completion is stored only after completion', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final viewModel = OnboardingViewModel();

    expect(preferences.getBool('onboarding_completed'), isNull);

    expect(await viewModel.completeOnboarding(), isTrue);
    expect(preferences.getBool('onboarding_completed'), isTrue);

    viewModel.dispose();
  });
}
