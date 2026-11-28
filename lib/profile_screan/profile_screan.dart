import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../app/router/route_names.dart';
import '../core/di/injection_container.dart';
import '../core/widgets/nutri_bottom_nav.dart';
import '../features/profile/presentation/cubit/profile_cubit.dart';
import '../features/profile/presentation/cubit/profile_state.dart';

const Color green = Color(0xFF087C54);
const Color lightGreen = Color(0xFFE5F6EE);
const Color bg = Color(0xFFF5F9F5);

class NutritionScreen extends StatefulWidget {
  const NutritionScreen({super.key});

  @override
  State<NutritionScreen> createState() => _NutritionScreenState();
}

class _NutritionScreenState extends State<NutritionScreen> {
  int gender = 0;
  int? age;
  double? weight;
  double? height;
  String name = '';
  String email = '';

  int activity = 1;
  int goal = 1;

  bool saved = false;

  final List<String> activities = [
    'نشاط قليل جداً',
    'نشاط خفيف إلى متوسط',
    'نشاط متوسط',
  ];

  final List<String> activityDescriptions = [
    'عمل مكتبي وقلة الحركة اليومية',
    'مشي يومي أو تمارين خفيفة 1-3 أيام',
    'تمارين رياضية 3-5 أيام أسبوعياً',
  ];

  final List<IconData> activityIcons = [
    Icons.weekend_outlined,
    Icons.directions_walk,
    Icons.fitness_center,
  ];

  final List<String> goals = [
    'فقدان الوزن (تنشيف)',
    'الحفاظ على الوزن',
    'زيادة الكتلة العضلية',
  ];

  final List<IconData> goalIcons = [
    Icons.monitor_weight_outlined,
    Icons.balance,
    Icons.fitness_center,
  ];

  double get bmr {
    final currentWeight = weight;
    final currentHeight = height;
    final currentAge = age;
    if (currentWeight == null || currentHeight == null || currentAge == null) {
      return 0;
    }

    double result =
        (10 * currentWeight) + (6.25 * currentHeight) - (5 * currentAge);

    return gender == 0 ? result + 5 : result - 161;
  }

  double get dailyCalories {
    if (weight == null || height == null || age == null) return 0;

    double multiplier = [1.2, 1.375, 1.55][activity];

    double calories = bmr * multiplier;

    if (goal == 0) {
      calories -= 400;
    } else if (goal == 2) {
      calories += 300;
    }

    return calories.clamp(1200, 5000);
  }

  int get protein =>
      weight == null ? 0 : (weight! * (goal == 2 ? 2 : 1.8)).round();

  int get fats => dailyCalories == 0 ? 0 : (dailyCalories * 0.25 / 9).round();

  int get carbs => dailyCalories == 0
      ? 0
      : ((dailyCalories - (protein * 4) - (fats * 9)) / 4).round();

  void editValue(String title, double current, Function(double) update) {
    final controller = TextEditingController(text: current.toStringAsFixed(0));

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('تعديل $title'),
        content: TextField(
          controller: controller,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: InputDecoration(
            hintText: 'أدخل $title',
            border: const OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('إلغاء'),
          ),
          ElevatedButton(
            onPressed: () {
              final value = double.tryParse(controller.text);
              if (value != null && value > 0) {
                update(value);
                setState(() => saved = false);
              }
              Navigator.pop(context);
            },
            child: const Text('حفظ'),
          ),
        ],
      ),
    );
  }

  Widget sectionTitle(String title, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 12),
      child: Row(
        children: [
          Icon(icon, color: green, size: 19),
          const SizedBox(width: 7),
          Text(
            title,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 14,
              color: Color(0xFF263C32),
            ),
          ),
        ],
      ),
    );
  }

  Widget genderButton(String title, int index, IconData icon) {
    bool selected = gender == index;

    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() {
          gender = index;
          saved = false;
        }),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 250),
          padding: const EdgeInsets.all(13),
          decoration: BoxDecoration(
            color: selected ? green : Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: selected ? green : Colors.grey.shade200),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(
                icon,
                size: 17,
                color: selected ? Colors.white : Colors.grey,
              ),
              const SizedBox(width: 6),
              Text(
                title,
                style: TextStyle(
                  color: selected ? Colors.white : Colors.black87,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget statCard(String title, String value, String unit, VoidCallback onTap) {
    return Expanded(
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: Colors.grey.shade100),
          ),
          child: Column(
            children: [
              Text(
                title,
                style: const TextStyle(fontSize: 11, color: Colors.grey),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Text(
                    value,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: green,
                    ),
                  ),
                  const SizedBox(width: 4),
                  Text(
                    unit,
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              const Text(
                'اضغط للتعديل',
                style: TextStyle(fontSize: 9, color: Colors.grey),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget optionCard(
    int index,
    List<String> titles,
    List<String> descriptions,
    List<IconData> icons,
    int selected,
    Function(int) onSelect,
  ) {
    bool isSelected = selected == index;

    return GestureDetector(
      onTap: () => onSelect(index),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(11),
        decoration: BoxDecoration(
          color: isSelected ? lightGreen : Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isSelected ? green : Colors.grey.shade200,
            width: isSelected ? 1.2 : 0.8,
          ),
        ),
        child: Row(
          children: [
            Icon(
              isSelected ? Icons.check_circle : Icons.circle_outlined,
              color: isSelected ? green : Colors.grey.shade300,
              size: 20,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titles[index],
                    style: TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.bold,
                      color: isSelected ? green : Colors.black87,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    descriptions[index],
                    style: const TextStyle(fontSize: 10, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: isSelected ? green : const Color(0xFFF2F4F2),
                borderRadius: BorderRadius.circular(9),
              ),
              child: Icon(
                icons[index],
                color: isSelected ? Colors.white : Colors.grey,
                size: 18,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget macroCard(String title, int value, String unit, IconData icon) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.symmetric(horizontal: 3),
        padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 3),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          children: [
            Icon(icon, color: Colors.white, size: 18),
            const SizedBox(height: 7),
            Text(
              '$value $unit',
              style: const TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.bold,
                fontSize: 13,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              title,
              style: const TextStyle(color: Colors.white70, fontSize: 10),
            ),
          ],
        ),
      ),
    );
  }

  Widget foodCard(String name, String emoji, String description) {
    return Expanded(
      child: Container(
        margin: const EdgeInsets.only(left: 5),
        height: 125,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          color: const Color(0xFFE5EDE4),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Column(
            children: [
              Expanded(
                child: Container(
                  width: double.infinity,
                  color: const Color(0xFFE6E9D9),
                  child: Center(
                    child: Text(emoji, style: const TextStyle(fontSize: 43)),
                  ),
                ),
              ),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(7),
                color: green,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    Text(
                      description,
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 9,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<ProfileCubit>()..loadProfile(),
      child: BlocConsumer<ProfileCubit, ProfileState>(
        listener: (context, state) {
          if (state is ProfileLoaded) {
            setState(() {
              name = state.profile.name;
              email = state.profile.email;
              age = state.profile.age;
              weight = state.profile.weightKg;
              height = state.profile.heightCm;
              gender = state.profile.gender;
              activity = state.profile.activityLevel
                  .clamp(0, activities.length - 1)
                  .toInt();
              goal = state.profile.goal.clamp(0, goals.length - 1).toInt();
            });
          } else if (state is ProfileUpdateSuccess) {
            setState(() => saved = true);
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(content: Text(state.message), backgroundColor: green),
            );
            context.read<ProfileCubit>().loadProfile();
          } else if (state is ProfileFailure) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(state.message),
                backgroundColor: Colors.red,
              ),
            );
          }
        },
        builder: (context, profileState) => Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: bg,
            bottomNavigationBar: NutriBottomNav(
              currentIndex: 4,
              onTap: (i) {
                switch (i) {
                  case 0:
                    context.go(RouteNames.home);
                  case 1:
                    context.go(RouteNames.mealsLog);
                  case 2:
                    context.push(RouteNames.scanner);
                  case 3:
                    context.go(RouteNames.discover);
                  case 4:
                    break;
                }
              },
            ),
            body: SafeArea(
              child: Column(
                children: [
                  // Header
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 13,
                    ),
                    color: Colors.white,
                    child: Row(
                      children: [
                        const Icon(Icons.eco, color: green, size: 23),
                        const SizedBox(width: 8),
                        const Text(
                          'NutriVision',
                          style: TextStyle(
                            color: green,
                            fontWeight: FontWeight.bold,
                            fontSize: 18,
                          ),
                        ),
                        const Spacer(),
                        const Text(
                          'خطتك الصحية تبدأ هنا',
                          style: TextStyle(color: Colors.grey, fontSize: 10),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.arrow_forward_ios, size: 13),
                      ],
                    ),
                  ),

                  Expanded(
                    child: SingleChildScrollView(
                      padding: const EdgeInsets.all(13),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // Welcome
                          Container(
                            padding: const EdgeInsets.all(13),
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              children: [
                                const Icon(Icons.auto_awesome, color: green),
                                const SizedBox(width: 10),
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        name.isEmpty
                                            ? 'بيانات ملفك الشخصي'
                                            : 'أهلاً، $name',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 12,
                                        ),
                                      ),
                                      const SizedBox(height: 4),
                                      Text(
                                        email.isEmpty
                                            ? 'خصص خطتك الغذائية حسب جسمك ونشاطك'
                                            : email,
                                        style: const TextStyle(
                                          color: Colors.grey,
                                          fontSize: 10,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                const Icon(Icons.check_circle, color: green),
                              ],
                            ),
                          ),

                          const SizedBox(height: 12),

                          // Progress
                          Row(
                            children: [
                              const Text(
                                'التقدم في إعداد خطتك',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              const Spacer(),
                              Text(
                                '75%',
                                style: TextStyle(
                                  color: green,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 7),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(20),
                            child: const LinearProgressIndicator(
                              value: 0.75,
                              minHeight: 7,
                              backgroundColor: Color(0xFFDCE9DF),
                              color: green,
                            ),
                          ),

                          // Personal information
                          sectionTitle(
                            'البيانات الشخصية',
                            Icons.person_outline,
                          ),

                          const Text(
                            'الجنس',
                            style: TextStyle(fontSize: 11, color: Colors.grey),
                          ),
                          const SizedBox(height: 8),

                          Row(
                            children: [
                              genderButton('ذكر', 0, Icons.male),
                              const SizedBox(width: 10),
                              genderButton('أنثى', 1, Icons.female),
                            ],
                          ),

                          const SizedBox(height: 12),

                          Row(
                            children: [
                              statCard(
                                'الوزن الحالي',
                                weight?.toStringAsFixed(0) ?? '—',
                                'كجم',
                                () => editValue('الوزن', weight ?? 0, (v) {
                                  setState(() {
                                    weight = v;
                                    saved = false;
                                  });
                                }),
                              ),
                              const SizedBox(width: 8),
                              statCard(
                                'العمر',
                                age?.toString() ?? '—',
                                'سنة',
                                () => editValue(
                                  'العمر',
                                  (age ?? 0).toDouble(),
                                  (v) {
                                    setState(() {
                                      age = v.round();
                                      saved = false;
                                    });
                                  },
                                ),
                              ),
                              const SizedBox(width: 8),
                              statCard(
                                'الطول',
                                height?.toStringAsFixed(0) ?? '—',
                                'سم',
                                () => editValue('الطول', height ?? 0, (v) {
                                  setState(() {
                                    height = v;
                                    saved = false;
                                  });
                                }),
                              ),
                            ],
                          ),

                          // Activity
                          sectionTitle(
                            'ما هو مستوى نشاطك اليومي؟',
                            Icons.directions_run,
                          ),

                          ...List.generate(
                            activities.length,
                            (index) => optionCard(
                              index,
                              activities,
                              activityDescriptions,
                              activityIcons,
                              activity,
                              (value) => setState(() {
                                activity = value;
                                saved = false;
                              }),
                            ),
                          ),

                          // Goal
                          sectionTitle(
                            'ما هو هدفك الغذائي؟',
                            Icons.flag_outlined,
                          ),

                          ...List.generate(
                            goals.length,
                            (index) => optionCard(
                              index,
                              goals,
                              [
                                'تقليل السعرات الحرارية لإنقاص الوزن',
                                'الحفاظ على وزنك وصحتك الحالية',
                                'زيادة السعرات لدعم بناء العضلات',
                              ],
                              goalIcons,
                              goal,
                              (value) => setState(() {
                                goal = value;
                                saved = false;
                              }),
                            ),
                          ),

                          // Calories result
                          const SizedBox(height: 12),

                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(16),
                            decoration: BoxDecoration(
                              gradient: const LinearGradient(
                                colors: [Color(0xFF087C54), Color(0xFF075D45)],
                              ),
                              borderRadius: BorderRadius.circular(13),
                            ),
                            child: Column(
                              children: [
                                Row(
                                  children: [
                                    const Icon(
                                      Icons.auto_awesome,
                                      color: Colors.white,
                                      size: 18,
                                    ),
                                    const SizedBox(width: 7),
                                    const Expanded(
                                      child: Text(
                                        'احتياجك اليومي من السعرات',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 12,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                    Icon(
                                      Icons.local_fire_department,
                                      color: Colors.orange.shade200,
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 17),

                                Text(
                                  dailyCalories == 0
                                      ? '—'
                                      : dailyCalories.round().toString(),
                                  style: const TextStyle(
                                    fontSize: 35,
                                    color: Colors.white,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),

                                const Text(
                                  'سعرة حرارية / يومياً',
                                  style: TextStyle(
                                    fontSize: 11,
                                    color: Colors.white70,
                                  ),
                                ),

                                const SizedBox(height: 15),

                                // Macros progress
                                if (dailyCalories > 0)
                                  Row(
                                    children: [
                                      Expanded(
                                        flex: protein,
                                        child: Container(
                                          height: 7,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFFFD166),
                                            borderRadius:
                                                BorderRadius.horizontal(
                                                  right: Radius.circular(10),
                                                ),
                                          ),
                                        ),
                                      ),
                                      Expanded(
                                        flex: fats,
                                        child: Container(
                                          height: 7,
                                          color: const Color(0xFF81C7E8),
                                        ),
                                      ),
                                      Expanded(
                                        flex: carbs,
                                        child: Container(
                                          height: 7,
                                          decoration: const BoxDecoration(
                                            color: Color(0xFFB5E5C5),
                                            borderRadius:
                                                BorderRadius.horizontal(
                                                  left: Radius.circular(10),
                                                ),
                                          ),
                                        ),
                                      ),
                                    ],
                                  )
                                else
                                  const Text(
                                    'أدخل الوزن والطول والعمر لحساب احتياجك',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 11,
                                    ),
                                  ),

                                const SizedBox(height: 15),

                                Row(
                                  children: [
                                    macroCard(
                                      'بروتين',
                                      protein,
                                      'جم',
                                      Icons.egg_alt,
                                    ),
                                    macroCard(
                                      'دهون',
                                      fats,
                                      'جم',
                                      Icons.water_drop,
                                    ),
                                    macroCard(
                                      'كربوهيدرات',
                                      carbs,
                                      'جم',
                                      Icons.grain,
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),

                          // Food recommendations
                          sectionTitle(
                            'وجبات مقترحة لك',
                            Icons.restaurant_menu,
                          ),

                          Row(
                            children: [
                              foodCard('وجبة صحية', '🥗', 'سلطة ودجاج مشوي'),
                              foodCard('وجبة متوازنة', '🍲', 'أرز وخضروات'),
                            ],
                          ),

                          const SizedBox(height: 18),

                          // Save button
                          SizedBox(
                            width: double.infinity,
                            height: 49,
                            child: ElevatedButton.icon(
                              onPressed:
                                  profileState is ProfileUpdating ||
                                      weight == null ||
                                      height == null ||
                                      age == null
                                  ? null
                                  : () => context
                                        .read<ProfileCubit>()
                                        .saveProfile(
                                          weight: weight!,
                                          height: height!,
                                          age: age!,
                                          gender: gender,
                                          activityLevel: activity,
                                          goal: goal,
                                          dailyCalorieGoal: dailyCalories
                                              .round(),
                                        ),
                              icon: Icon(
                                profileState is ProfileUpdating
                                    ? Icons.hourglass_top
                                    : saved
                                    ? Icons.check_circle
                                    : Icons.save,
                                color: Colors.white,
                              ),
                              label: Text(
                                profileState is ProfileUpdating
                                    ? 'جارٍ حفظ بياناتك...'
                                    : saved
                                    ? 'تم حفظ خطتك الغذائية'
                                    : 'حفظ ومتابعة الخطة الغذائية',
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: green,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(11),
                                ),
                              ),
                            ),
                          ),

                          const SizedBox(height: 12),

                          const Center(
                            child: Text(
                              'صحتك تبدأ بخطوة صغيرة كل يوم 💚',
                              style: TextStyle(
                                color: Colors.grey,
                                fontSize: 10,
                              ),
                            ),
                          ),

                          const SizedBox(height: 15),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
