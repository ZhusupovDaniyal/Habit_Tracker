import 'package:flutter/material.dart';

class WeeklyProgressWidget extends StatelessWidget {
  const WeeklyProgressWidget({
    required this.weeklyProgress,
    super.key,
    this.size = 24.0,
    this.completedColor = Colors.green,
    this.incompleteColor = Colors.grey,
    this.showLabels = false,
  });
  final List<bool> weeklyProgress;
  final double size;
  final Color completedColor;
  final Color incompleteColor;
  final bool showLabels;

  @override
  Widget build(BuildContext context) {
    assert(
      weeklyProgress.length == 7,
      'Weekly progress must have exactly 7 days',
    );

    final weekDayLabels = ['Пн', 'Вт', 'Ср', 'Чт', 'Пт', 'Сб', 'Вс'];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (showLabels) ...[
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children:
                weekDayLabels
                    .map(
                      (label) => SizedBox(
                        width: size,
                        child: Text(
                          label,
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(fontSize: 10, color: Colors.grey[600]),
                        ),
                      ),
                    )
                    .toList(),
          ),
          const SizedBox(height: 4),
        ],
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceEvenly,
          children: List.generate(7, (index) {
            final isCompleted = weeklyProgress[index];
            return AnimatedContainer(
              duration: const Duration(milliseconds: 200),
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color:
                    isCompleted
                        ? completedColor
                        : incompleteColor.withOpacity(0.3),
                border: Border.all(
                  color: isCompleted ? completedColor : incompleteColor,
                  width: 1.5,
                ),
              ),
              child:
                  isCompleted
                      ? Icon(Icons.check, size: size * 0.6, color: Colors.white)
                      : null,
            );
          }),
        ),
      ],
    );
  }
}

class WeeklyProgressCard extends StatelessWidget {
  const WeeklyProgressCard({
    required this.weeklyProgress,
    required this.title,
    super.key,
    this.subtitle,
    this.onTap,
  });
  final List<bool> weeklyProgress;
  final String title;
  final String? subtitle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final completedDays = weeklyProgress.where((day) => day).length;
    final completionRate = (completedDays / 7 * 100).round();

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: Theme.of(context).textTheme.titleMedium
                              ?.copyWith(fontWeight: FontWeight.w600),
                        ),
                        if (subtitle != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            subtitle!,
                            style: Theme.of(context).textTheme.bodySmall
                                ?.copyWith(color: Colors.grey[600]),
                          ),
                        ],
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        '$completedDays/7',
                        style: Theme.of(context).textTheme.titleSmall?.copyWith(
                          fontWeight: FontWeight.bold,
                          color: completedDays == 7 ? Colors.green : null,
                        ),
                      ),
                      Text(
                        '$completionRate%',
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 12),
              WeeklyProgressWidget(
                weeklyProgress: weeklyProgress,
                size: 28,
                completedColor: completedDays == 7 ? Colors.green : Colors.blue,
                showLabels: true,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class CompactWeeklyProgress extends StatelessWidget {
  const CompactWeeklyProgress({
    required this.weeklyProgress,
    super.key,
    this.size = 16.0,
  });
  final List<bool> weeklyProgress;
  final double size;

  @override
  Widget build(BuildContext context) {
    return WeeklyProgressWidget(
      weeklyProgress: weeklyProgress,
      size: size,
      completedColor: Theme.of(context).primaryColor,
    );
  }
}

class WeeklyProgressIndicator extends StatelessWidget {
  const WeeklyProgressIndicator({
    required this.weeklyProgress,
    super.key,
    this.showPercentage = true,
  });
  final List<bool> weeklyProgress;
  final bool showPercentage;

  @override
  Widget build(BuildContext context) {
    final completedDays = weeklyProgress.where((day) => day).length;
    final completionRate = completedDays / 7;

    return Row(
      children: [
        Expanded(
          child: LinearProgressIndicator(
            value: completionRate,
            backgroundColor: Colors.grey[300],
            valueColor: AlwaysStoppedAnimation<Color>(
              completedDays == 7
                  ? Colors.green
                  : Theme.of(context).primaryColor,
            ),
          ),
        ),
        if (showPercentage) ...[
          const SizedBox(width: 8),
          Text(
            '${(completionRate * 100).round()}%',
            style: Theme.of(
              context,
            ).textTheme.bodySmall?.copyWith(fontWeight: FontWeight.w500),
          ),
        ],
      ],
    );
  }
}
