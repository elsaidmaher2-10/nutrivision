import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/app_colors.dart';
import '../../../../core/di/injection_container.dart';
import '../../../../core/models/meal_entry.dart';
import '../../../../core/widgets/nutri_app_bar.dart';
import '../../domain/models/ai_assistant_message.dart';
import '../cubit/ai_assistant_cubit.dart';
import '../cubit/ai_assistant_state.dart';

class AiAssistantView extends StatelessWidget {
  const AiAssistantView({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => getIt<AiAssistantCubit>(),
      child: const _AiAssistantChat(),
    );
  }
}

class _AiAssistantChat extends StatefulWidget {
  const _AiAssistantChat();

  @override
  State<_AiAssistantChat> createState() => _AiAssistantChatState();
}

class _AiAssistantChatState extends State<_AiAssistantChat> {
  final _messageController = TextEditingController();
  final _scrollController = ScrollController();

  @override
  void dispose() {
    _messageController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _send(AiAssistantCubit cubit) {
    if (cubit.state.isBusy) return;
    final text = _messageController.text.trim();
    if (text.isEmpty) return;
    _messageController.clear();
    cubit.sendMessage(text);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: NutriAppBar(
        title: 'مساعد التغذية الذكي',
        leading: IconButton(
          onPressed: () => context.pop(),
          icon: const Icon(Icons.arrow_back_ios_new_rounded),
        ),
      ),
      body: SafeArea(
        child: BlocConsumer<AiAssistantCubit, AiAssistantState>(
          listener: (context, state) {
            WidgetsBinding.instance.addPostFrameCallback((_) {
              if (_scrollController.hasClients) {
                _scrollController.animateTo(
                  _scrollController.position.maxScrollExtent,
                  duration: const Duration(milliseconds: 220),
                  curve: Curves.easeOut,
                );
              }
            });
          },
          builder: (context, state) {
            final cubit = context.read<AiAssistantCubit>();
            return Column(
              children: [
                if (state.unavailableReason != null)
                  _InfoBanner(message: state.unavailableReason!),
                if (state.errorMessage != null)
                  _ErrorBanner(message: state.errorMessage!),
                Expanded(
                  child:
                      state.messages.isEmpty &&
                          state.pendingMeal == null &&
                          state.unavailableReason == null
                      ? _EmptyConversation(
                          onSuggestion: (text) {
                            _messageController.text = text;
                            _send(cubit);
                          },
                        )
                      : ListView.builder(
                          controller: _scrollController,
                          padding: const EdgeInsets.all(16),
                          itemCount:
                              state.messages.length +
                              (state.pendingMeal == null ? 0 : 1) +
                              (state.isBusy ? 1 : 0),
                          itemBuilder: (context, index) {
                            if (index < state.messages.length) {
                              return _MessageBubble(
                                message: state.messages[index],
                              );
                            }
                            if (state.pendingMeal != null &&
                                index == state.messages.length) {
                              return _MealProposalCard(
                                meal: state.pendingMeal!,
                                enabled: !state.isBusy,
                                onConfirm: cubit.confirmMeal,
                                onCancel: cubit.cancelMeal,
                              );
                            }
                            return const Padding(
                              padding: EdgeInsets.symmetric(vertical: 12),
                              child: Align(
                                alignment: AlignmentDirectional.centerStart,
                                child: CircularProgressIndicator(
                                  color: AppColors.primary,
                                  strokeWidth: 2,
                                ),
                              ),
                            );
                          },
                        ),
                ),
                _MessageComposer(
                  controller: _messageController,
                  enabled:
                      state.unavailableReason == null &&
                      !state.isBusy &&
                      state.pendingMeal == null,
                  onSend: () => _send(cubit),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

class _EmptyConversation extends StatelessWidget {
  const _EmptyConversation({required this.onSuggestion});

  final ValueChanged<String> onSuggestion;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const CircleAvatar(
              radius: 34,
              backgroundColor: AppColors.softMint,
              child: Icon(
                Icons.auto_awesome_rounded,
                size: 32,
                color: AppColors.primary,
              ),
            ),
            const SizedBox(height: 16),
            const Text(
              'مرحباً! كيف أساعدك في رحلتك الغذائية؟',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 17, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 8),
            const Text(
              'يمكنني الإجابة عن خطتك ووجباتك المسجلة، واقتراح بدائل أو تجهيز وجبة للمراجعة.',
              textAlign: TextAlign.center,
              style: TextStyle(color: AppColors.textSecondary, height: 1.6),
            ),
            const SizedBox(height: 18),
            Wrap(
              alignment: WrapAlignment.center,
              spacing: 8,
              runSpacing: 8,
              children: [
                _SuggestionChip(
                  text: 'ما هدفي اليومي من السعرات؟',
                  onTap: onSuggestion,
                ),
                _SuggestionChip(text: 'ماذا سجلت اليوم؟', onTap: onSuggestion),
                _SuggestionChip(
                  text: 'اقترح بديلاً صحياً لوجبتي',
                  onTap: onSuggestion,
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _SuggestionChip extends StatelessWidget {
  const _SuggestionChip({required this.text, required this.onTap});

  final String text;
  final ValueChanged<String> onTap;

  @override
  Widget build(BuildContext context) => ActionChip(
    label: Text(text),
    onPressed: () => onTap(text),
    labelStyle: const TextStyle(
      fontFamily: 'Cairo',
      color: AppColors.deepGreen,
    ),
    backgroundColor: AppColors.softMint,
    side: BorderSide.none,
  );
}

class _MessageBubble extends StatelessWidget {
  const _MessageBubble({required this.message});

  final AiAssistantMessage message;

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: message.isUser
          ? AlignmentDirectional.centerStart
          : AlignmentDirectional.centerEnd,
      child: Container(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
        ),
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
        decoration: BoxDecoration(
          color: message.isUser ? AppColors.softMint : AppColors.surfaceWhite,
          borderRadius: BorderRadius.circular(18),
          boxShadow: const [
            BoxShadow(
              color: Color(0x0A000000),
              blurRadius: 8,
              offset: Offset(0, 2),
            ),
          ],
        ),
        child: Text(
          message.text,
          style: const TextStyle(height: 1.6, fontSize: 14),
        ),
      ),
    );
  }
}

class _MealProposalCard extends StatelessWidget {
  const _MealProposalCard({
    required this.meal,
    required this.enabled,
    required this.onConfirm,
    required this.onCancel,
  });

  final MealEntry meal;
  final bool enabled;
  final VoidCallback onConfirm;
  final VoidCallback onCancel;

  @override
  Widget build(BuildContext context) {
    final mealType = switch (meal.mealType) {
      MealType.breakfast => 'فطور',
      MealType.lunch => 'غداء',
      MealType.dinner => 'عشاء',
      MealType.snack => 'وجبة خفيفة',
    };
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      color: AppColors.surfaceWhite,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Row(
              children: [
                Icon(Icons.restaurant_menu, color: AppColors.primary),
                SizedBox(width: 8),
                Expanded(
                  child: Text(
                    'مراجعة تسجيل الوجبة',
                    style: TextStyle(fontWeight: FontWeight.w800),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            Text(
              '${meal.name} • $mealType',
              style: const TextStyle(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 6),
            Text(
              '${meal.calories} سعرة • بروتين ${meal.proteinG.toStringAsFixed(1)} غ • '
              'كربوهيدرات ${meal.carbsG.toStringAsFixed(1)} غ • '
              'دهون ${meal.fatG.toStringAsFixed(1)} غ',
            ),
            const SizedBox(height: 8),
            const Text(
              'راجع القيم قبل التأكيد؛ قد تكون تقديرية. لن تُحفظ الوجبة دون موافقتك.',
              style: TextStyle(
                color: AppColors.textSecondary,
                fontSize: 12,
                height: 1.5,
              ),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: enabled ? onConfirm : null,
              icon: const Icon(Icons.check_rounded),
              label: const Text('تأكيد وحفظ الوجبة'),
              style: FilledButton.styleFrom(backgroundColor: AppColors.primary),
            ),
            TextButton(
              onPressed: enabled ? onCancel : null,
              child: const Text('إلغاء، لا تحفظ'),
            ),
          ],
        ),
      ),
    );
  }
}

class _MessageComposer extends StatelessWidget {
  const _MessageComposer({
    required this.controller,
    required this.enabled,
    required this.onSend,
  });

  final TextEditingController controller;
  final bool enabled;
  final VoidCallback onSend;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 12),
      decoration: const BoxDecoration(
        color: AppColors.surfaceWhite,
        border: Border(top: BorderSide(color: AppColors.border)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: enabled,
              minLines: 1,
              maxLines: 4,
              textInputAction: TextInputAction.send,
              onSubmitted: enabled ? (_) => onSend() : null,
              decoration: InputDecoration(
                hintText: 'اكتب سؤالك هنا...',
                filled: true,
                fillColor: AppColors.background,
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(18),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton.filled(
            onPressed: enabled ? onSend : null,
            style: IconButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: Colors.white,
            ),
            icon: const Icon(Icons.send_rounded),
          ),
        ],
      ),
    );
  }
}

class _InfoBanner extends StatelessWidget {
  const _InfoBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => _Banner(
    message: message,
    color: AppColors.softMint,
    icon: Icons.info_outline,
  );
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => _Banner(
    message: message,
    color: AppColors.errorContainer,
    icon: Icons.error_outline,
  );
}

class _Banner extends StatelessWidget {
  const _Banner({
    required this.message,
    required this.color,
    required this.icon,
  });

  final String message;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
    width: double.infinity,
    margin: const EdgeInsets.fromLTRB(16, 8, 16, 0),
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: color,
      borderRadius: BorderRadius.circular(12),
    ),
    child: Row(
      children: [
        Icon(icon, size: 20),
        const SizedBox(width: 8),
        Expanded(child: Text(message, style: const TextStyle(height: 1.5))),
      ],
    ),
  );
}
