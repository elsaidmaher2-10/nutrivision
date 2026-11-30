import 'package:get_it/get_it.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_storage/firebase_storage.dart';
import '../services/auth_service.dart';
import '../services/firestore_service.dart';
import '../services/storage_service.dart';
import '../services/user_session_service.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/presentation/cubit/login_cubit.dart';
import '../../features/auth/presentation/cubit/register_cubit.dart';
import '../../features/auth/presentation/cubit/forgot_password_cubit.dart';
import '../../features/home/presentation/cubit/home_cubit.dart';
import '../../features/nutrition/domain/repositories/nutrition_repository.dart';
import '../../features/nutrition/data/repositories/nutrition_repository_impl.dart';
import '../../features/profile/domain/repositories/profile_repository.dart';
import '../../features/profile/data/repositories/profile_repository_impl.dart';
import '../../features/profile/presentation/cubit/profile_cubit.dart';
import '../../features/ai_assistant/data/providers/gemini_provider.dart';
import '../../features/ai_assistant/data/tools/assistant_tools.dart';
import '../../features/ai_assistant/data/repositories/ai_assistant_repository_impl.dart';
import '../../features/ai_assistant/domain/repositories/ai_assistant_repository.dart';
import '../../features/ai_assistant/presentation/cubit/ai_assistant_cubit.dart';
import '../../features/scanner/data/services/meal_image_analyzer.dart';

final GetIt getIt = GetIt.instance;

Future<void> setupLocator() async {
  FirebaseAuth? auth;
  FirebaseFirestore? firestore;
  FirebaseStorage? storage;
  try {
    if (Firebase.apps.isNotEmpty) {
      auth = FirebaseAuth.instance;
      firestore = FirebaseFirestore.instance;
      storage = FirebaseStorage.instance;
    }
  } catch (_) {}

  getIt.registerLazySingleton<AuthService>(() => AuthService(auth));
  getIt.registerLazySingleton<FirestoreService>(
    () => FirestoreService(firestore),
  );
  getIt.registerLazySingleton<StorageService>(() => StorageService(storage));
  getIt.registerLazySingleton<UserSessionService>(
    () => UserSessionService(auth),
  );

  getIt.registerLazySingleton<AuthRepository>(
    () => AuthRepositoryImpl(getIt<AuthService>()),
  );
  getIt.registerLazySingleton<NutritionRepository>(
    () => NutritionRepositoryImpl(getIt<FirestoreService>()),
  );
  getIt.registerLazySingleton<ProfileRepository>(
    () => ProfileRepositoryImpl(getIt<FirestoreService>()),
  );

  getIt.registerFactory<LoginCubit>(() => LoginCubit(getIt<AuthRepository>()));
  getIt.registerFactory<RegisterCubit>(
    () => RegisterCubit(getIt<AuthRepository>()),
  );
  getIt.registerFactory<ForgotPasswordCubit>(
    () => ForgotPasswordCubit(getIt<AuthRepository>()),
  );
  getIt.registerFactory<HomeCubit>(
    () => HomeCubit(getIt<NutritionRepository>(), getIt<UserSessionService>()),
  );
  getIt.registerFactory<ProfileCubit>(
    () => ProfileCubit(getIt<ProfileRepository>(), getIt<UserSessionService>()),
  );
  getIt.registerFactory<GeminiProvider>(() => GeminiProvider());
  getIt.registerFactory<AssistantTools>(
    () => AssistantTools(
      getIt<UserSessionService>(),
      getIt<ProfileRepository>(),
      getIt<NutritionRepository>(),
    ),
  );
  getIt.registerFactory<AiAssistantRepository>(
    () => AiAssistantRepositoryImpl(
      getIt<GeminiProvider>(),
      getIt<AssistantTools>(),
    ),
  );
  getIt.registerFactory<AiAssistantCubit>(
    () => AiAssistantCubit(getIt<AiAssistantRepository>()),
  );
  getIt.registerLazySingleton<MealImageAnalyzer>(() => MealImageAnalyzer());
}
