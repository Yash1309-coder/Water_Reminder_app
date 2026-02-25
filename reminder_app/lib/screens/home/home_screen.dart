import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:percent_indicator/circular_percent_indicator.dart';
import 'package:intl/intl.dart';
import '../../../core/app_colors.dart';
import '../../../models/water_log.dart';
import '../../../providers/hydration_provider.dart';
import '../reminders/reminders_screen.dart';

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<HydrationProvider>(
      builder: (context, provider, _) {
        final progress = provider.todayProgress;
        final percentage = provider.todayPercentage;
        final total = provider.todayTotal;
        final goal = provider.profile.dailyGoalMl;
        final recentLogs = provider.todayLogs.take(5).toList();

        return Scaffold(
          backgroundColor: Colors.transparent,
          body: SafeArea(
            bottom: false,
            child: SingleChildScrollView(
              padding: const EdgeInsets.only(bottom: 100),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // ── Glass Header ──
                  _buildHeader(context, provider),

                  Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 20),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 8),
                        // ── Greeting ──
                        Center(
                          child: Text(
                            "Let's drink some water!",
                            style: TextStyle(
                              fontSize: 22,
                              fontWeight: FontWeight.w700,
                              color: AppColors.textPrimaryLight,
                            ),
                          ),
                        ),
                        const SizedBox(height: 20),

                        // ── Circular Progress ──
                        _buildProgressRing(progress, percentage, total, goal),
                        const SizedBox(height: 24),

                        // ── Motivation Card ──
                        _buildMotivationCard(provider, percentage),
                        const SizedBox(height: 24),

                        // ── Quick Add ──
                        const Text(
                          'Quick Add',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.w700,
                            color: AppColors.textPrimaryLight,
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            _quickAddButton(
                              context,
                              provider,
                              100,
                              Icons.local_cafe,
                            ),
                            const SizedBox(width: 12),
                            _quickAddButton(
                              context,
                              provider,
                              200,
                              Icons.water_drop,
                            ),
                            const SizedBox(width: 12),
                            _quickAddButton(
                              context,
                              provider,
                              300,
                              Icons.local_drink,
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),

                        // Custom
                        GestureDetector(
                          onTap: () =>
                              _showCustomAmountDialog(context, provider),
                          child: Container(
                            width: double.infinity,
                            padding: const EdgeInsets.symmetric(vertical: 16),
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              border: Border.all(
                                color: AppColors.textMutedLight.withValues(
                                  alpha: 0.3,
                                ),
                              ),
                            ),
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.add_circle_outline,
                                  color: AppColors.textMutedLight,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  'Custom Amount',
                                  style: TextStyle(
                                    fontSize: 15,
                                    color: AppColors.textMutedLight,
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                        const SizedBox(height: 24),

                        // ── Today's Logs ──
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              "Today's Logs",
                              style: TextStyle(
                                fontSize: 18,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textPrimaryLight,
                              ),
                            ),
                            if (recentLogs.isNotEmpty)
                              Text(
                                'View All',
                                style: TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                  color: AppColors.primary,
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (recentLogs.isEmpty)
                          GlassContainer(
                            padding: const EdgeInsets.all(32),
                            child: Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.water_drop_outlined,
                                    size: 40,
                                    color: AppColors.textMutedLight,
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    'No intake logged yet today',
                                    style: TextStyle(
                                      color: AppColors.textMutedLight,
                                      fontSize: 14,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          )
                        else
                          ...recentLogs.map((log) => _logTile(log)),
                        const SizedBox(height: 20),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader(BuildContext context, HydrationProvider provider) {
    return ClipRRect(
      borderRadius: const BorderRadius.vertical(bottom: Radius.circular(20)),
      child: BackdropFilter(
        filter: ImageFilter.blur(sigmaX: 12, sigmaY: 12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.65),
            border: Border(
              bottom: BorderSide(color: Colors.white.withValues(alpha: 0.4)),
            ),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  // Profile avatar
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      gradient: const LinearGradient(
                        colors: [AppColors.primaryLight, AppColors.primary],
                      ),
                      border: Border.all(color: Colors.white, width: 2),
                      boxShadow: [
                        BoxShadow(
                          color: AppColors.primary.withValues(alpha: 0.2),
                          blurRadius: 8,
                        ),
                      ],
                    ),
                    child: const Center(
                      child: Icon(Icons.person, color: Colors.white, size: 22),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'HydroSmart',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimaryLight,
                        ),
                      ),
                      Text(
                        'Good ${_getGreeting()}, ${provider.profile.name}',
                        style: const TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                          color: AppColors.textSecondaryLight,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              GestureDetector(
                onTap: () => Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const RemindersScreen()),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: BackdropFilter(
                    filter: ImageFilter.blur(sigmaX: 8, sigmaY: 8),
                    child: Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.5),
                        shape: BoxShape.circle,
                      ),
                      child: const Icon(
                        Icons.settings,
                        color: AppColors.textSecondaryLight,
                        size: 22,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildProgressRing(
    double progress,
    int percentage,
    int total,
    int goal,
  ) {
    return Center(
      child: Stack(
        alignment: Alignment.center,
        children: [
          // Main progress ring
          CircularPercentIndicator(
            radius: 120,
            lineWidth: 16,
            percent: progress,
            animation: true,
            animationDuration: 800,
            circularStrokeCap: CircularStrokeCap.round,
            progressColor: AppColors.primary,
            backgroundColor: const Color(0xFFDBEAFE),
            center: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Icon(
                  Icons.water_drop,
                  color: AppColors.primary,
                  size: 36,
                ),
                const SizedBox(height: 4),
                Text(
                  '$total',
                  style: const TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.w900,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
                Text(
                  '/ ${_formatMl(goal)} ml',
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFDBEAFE),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    '$percentage% Goal',
                    style: const TextStyle(
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      color: AppColors.primary,
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Mascot
          Positioned(right: 8, top: 20, child: _buildMascot()),
        ],
      ),
    );
  }

  Widget _buildMascot() {
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(seconds: 3),
      builder: (context, value, child) {
        return Transform.translate(
          offset: Offset(0, 6 * (0.5 - (value * 2 - 1).abs() / 2)),
          child: child,
        );
      },
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.1),
                  blurRadius: 6,
                ),
              ],
            ),
            child: const Text(
              'Hydrate to\ndominate!',
              textAlign: TextAlign.center,
              style: TextStyle(
                fontSize: 9,
                fontWeight: FontWeight.w700,
                color: AppColors.textPrimaryLight,
              ),
            ),
          ),
          const SizedBox(height: 4),
          Container(
            width: 48,
            height: 48,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: const Color(0xFF60A5FA),
              border: Border.all(color: Colors.white, width: 3),
              boxShadow: [
                BoxShadow(
                  color: Colors.blue.withValues(alpha: 0.3),
                  blurRadius: 10,
                ),
              ],
            ),
            child: const Stack(
              children: [
                // Eyes
                Positioned(
                  top: 14,
                  left: 10,
                  child: CircleAvatar(radius: 3, backgroundColor: Colors.black),
                ),
                Positioned(
                  top: 14,
                  right: 10,
                  child: CircleAvatar(radius: 3, backgroundColor: Colors.black),
                ),
                // Cheeks
                Positioned(
                  bottom: 10,
                  left: 8,
                  child: CircleAvatar(
                    radius: 4,
                    backgroundColor: Color(0xFFF9A8D4),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMotivationCard(HydrationProvider provider, int percentage) {
    return GlassContainer(
      padding: const EdgeInsets.all(16),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: provider.goalAchieved
                  ? AppColors.success.withValues(alpha: 0.15)
                  : AppColors.primary.withValues(alpha: 0.15),
              shape: BoxShape.circle,
            ),
            child: Icon(
              provider.goalAchieved ? Icons.thumb_up : Icons.emoji_emotions,
              color: provider.goalAchieved
                  ? AppColors.success
                  : AppColors.primary,
              size: 22,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  provider.goalAchieved
                      ? 'Goal Achieved! 🎉'
                      : percentage >= 50
                      ? 'Great job!'
                      : 'Keep going!',
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimaryLight,
                  ),
                ),
                Text(
                  provider.goalAchieved
                      ? "You've reached your daily goal!"
                      : "You're on track to hit your goal.",
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textSecondaryLight,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _quickAddButton(
    BuildContext context,
    HydrationProvider provider,
    int amount,
    IconData icon,
  ) {
    return Expanded(
      child: GestureDetector(
        onTap: () => provider.quickAdd(amount, type: 'water'),
        child: GlassContainer(
          padding: const EdgeInsets.symmetric(vertical: 18),
          borderRadius: 16,
          child: Column(
            children: [
              Container(
                padding: const EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: const Color(0xFFDBEAFE),
                  shape: BoxShape.circle,
                ),
                child: Icon(icon, color: AppColors.primary, size: 22),
              ),
              const SizedBox(height: 8),
              Text(
                '${amount}ml',
                style: const TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textPrimaryLight,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _logTile(WaterLog log) {
    final timeStr = DateFormat('hh:mm a').format(log.timestamp);
    final icon = _getIconForType(log.type);
    final color = _getColorForType(log.type);

    return Container(
      margin: const EdgeInsets.only(bottom: 8),
      child: GlassContainer(
        padding: const EdgeInsets.all(14),
        borderRadius: 14,
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.1),
                shape: BoxShape.circle,
              ),
              child: Icon(icon, color: color, size: 20),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    log.name,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimaryLight,
                    ),
                  ),
                  Text(
                    timeStr,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondaryLight,
                    ),
                  ),
                ],
              ),
            ),
            Text(
              '+ ${log.amountMl} ml',
              style: const TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.w700,
                color: AppColors.primary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  IconData _getIconForType(String type) {
    switch (type) {
      case 'coffee':
        return Icons.coffee;
      case 'tea':
        return Icons.emoji_food_beverage;
      case 'juice':
        return Icons.local_bar;
      default:
        return Icons.water_drop;
    }
  }

  Color _getColorForType(String type) {
    switch (type) {
      case 'coffee':
        return Colors.brown;
      case 'tea':
        return Colors.green;
      case 'juice':
        return Colors.orange;
      default:
        return AppColors.primary;
    }
  }

  String _formatMl(int ml) {
    if (ml >= 1000) {
      return '${ml ~/ 1000},${(ml % 1000).toString().padLeft(3, '0')}';
    }
    return ml.toString();
  }

  String _getGreeting() {
    final hour = DateTime.now().hour;
    if (hour < 12) return 'Morning';
    if (hour < 17) return 'Afternoon';
    return 'Evening';
  }

  Future<void> _showCustomAmountDialog(
    BuildContext context,
    HydrationProvider provider,
  ) async {
    int customAmount = 250;
    String selectedType = 'water';

    await showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setDialogState) => AlertDialog(
          backgroundColor: Colors.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          title: const Text(
            'Custom Amount',
            style: TextStyle(
              color: AppColors.textPrimaryLight,
              fontWeight: FontWeight.w700,
            ),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                '$customAmount ml',
                style: const TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.w800,
                  color: AppColors.primary,
                ),
              ),
              Slider(
                value: customAmount.toDouble(),
                min: 50,
                max: 1000,
                divisions: 19,
                onChanged: (v) =>
                    setDialogState(() => customAmount = v.round()),
              ),
              const SizedBox(height: 16),
              const Text(
                'Beverage Type',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondaryLight,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(height: 10),
              Wrap(
                spacing: 8,
                children: ['water', 'coffee', 'tea', 'juice'].map((type) {
                  final isSelected = selectedType == type;
                  return ChoiceChip(
                    label: Text(
                      type[0].toUpperCase() + type.substring(1),
                      style: TextStyle(
                        color: isSelected
                            ? Colors.white
                            : AppColors.textSecondaryLight,
                        fontSize: 13,
                      ),
                    ),
                    selected: isSelected,
                    selectedColor: AppColors.primary,
                    backgroundColor: const Color(0xFFF1F5F9),
                    side: BorderSide.none,
                    onSelected: (_) =>
                        setDialogState(() => selectedType = type),
                  );
                }).toList(),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                provider.quickAdd(customAmount, type: selectedType);
                Navigator.pop(ctx);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primary,
                minimumSize: const Size(100, 44),
              ),
              child: const Text('Add'),
            ),
          ],
        ),
      ),
    );
  }
}
