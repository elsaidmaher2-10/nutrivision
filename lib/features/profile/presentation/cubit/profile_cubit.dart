import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/models/user_profile.dart';
import '../../../../core/services/user_session_service.dart';
import '../../domain/repositories/profile_repository.dart';
import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  ProfileCubit(this._repo, this._session) : super(const ProfileInitial());

  final ProfileRepository _repo;
  final UserSessionService _session;

  Future<void> loadProfile() async {
    emit(const ProfileLoading());
    final uid = _session.userId ?? 'guest';
    final result = await _repo.getProfile(uid);
    result.fold(
      (failure) => emit(ProfileFailure(failure.message)),
      (profile) {
        final name = profile.name.trim();
        final email = profile.email.trim();
        emit(
          ProfileLoaded(
            UserProfile(
              uid: profile.uid,
              name: name.isEmpty ? _session.displayName ?? '' : profile.name,
              email: email.isEmpty ? _session.userEmail ?? '' : profile.email,
              age: profile.age,
              weightKg: profile.weightKg,
              heightCm: profile.heightCm,
              dailyCalorieGoal: profile.dailyCalorieGoal,
              gender: profile.gender,
              activityLevel: profile.activityLevel,
              goal: profile.goal,
              photoUrl: profile.photoUrl,
            ),
          ),
        );
      },
    );
  }

  Future<void> saveProfile({
    required double weight,
    required double height,
    required int age,
    int? gender,
    int? activityLevel,
    int? goal,
    int? dailyCalorieGoal,
  }) async {
    final existing = state is ProfileLoaded
        ? (state as ProfileLoaded).profile
        : null;
    emit(const ProfileUpdating());
    final uid = _session.userId ?? 'guest';
    final existingName = existing?.name;
    final existingEmail = existing?.email;
    final profile = UserProfile(
      uid: uid,
      name: existingName == null || existingName.trim().isEmpty
          ? _session.displayName ?? ''
          : existingName,
      email: existingEmail == null || existingEmail.trim().isEmpty
          ? _session.userEmail ?? ''
          : existingEmail,
      weightKg: weight,
      heightCm: height,
      age: age,
      dailyCalorieGoal: dailyCalorieGoal ?? existing?.dailyCalorieGoal ?? 2000,
      gender: gender ?? existing?.gender ?? 0,
      activityLevel: activityLevel ?? existing?.activityLevel ?? 1,
      goal: goal ?? existing?.goal ?? 1,
      photoUrl: existing?.photoUrl,
    );
    final result = await _repo.saveProfile(profile);
    result.fold(
      (failure) => emit(ProfileFailure(failure.message)),
      (_) => emit(const ProfileUpdateSuccess('تم تحديث خطتك بنجاح!')),
    );
  }
}
