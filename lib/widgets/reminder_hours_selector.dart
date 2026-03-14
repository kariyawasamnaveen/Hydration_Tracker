import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class ReminderHoursSelector extends StatefulWidget {
  final List<int> selectedHours;
  final Function(List<int>) onChanged;

  const ReminderHoursSelector({
    required this.selectedHours,
    required this.onChanged,
  });

  @override
  State<ReminderHoursSelector> createState() => _ReminderHoursSelectorState();
}

class _ReminderHoursSelectorState extends State<ReminderHoursSelector> {
  late List<int> _hours;

  @override
  void initState() {
    super.initState();
    _hours = List.from(widget.selectedHours);
  }

  void _toggleHour(int hour) {
    setState(() {
      if (_hours.contains(hour)) {
        _hours.remove(hour);
      } else {
        _hours.add(hour);
      }
      _hours.sort();
      widget.onChanged(_hours);
    });
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Icon(Icons.schedule, color: AppColors.primary, size: 20),
              ),
              SizedBox(width: 12),
              Text(
                'Reminder Times',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 10,
            children: List.generate(24, (index) {
              final hour = index;
              final isSelected = _hours.contains(hour);
              return GestureDetector(
                onTap: () => _toggleHour(hour),
                child: Container(
                  width: 50,
                  height: 50,
                  decoration: BoxDecoration(
                    color: isSelected
                        ? AppColors.primary
                        : AppColors.primary.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: isSelected
                          ? AppColors.primary
                          : AppColors.textLight,
                      width: 2,
                    ),
                  ),
                  child: Center(
                    child: Text(
                      '$hour:00',
                      style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.bold,
                        color: isSelected
                            ? Colors.white
                            : AppColors.textPrimary,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              );
            }),
          ),
          SizedBox(height: 12),
          Text(
            'Selected: ${_hours.isEmpty ? 'None' : _hours.map((h) => '$h:00').join(', ')}',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontStyle: FontStyle.italic,
            ),
          ),
        ],
      ),
    );
  }
}