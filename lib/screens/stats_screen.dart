// lib/screens/stats_screen.dart
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../services/firebase_storage_service.dart';
import '../models/water_intake.dart';
import '../utils/app_colors.dart';

class StatsScreen extends StatefulWidget {
  @override
  State<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends State<StatsScreen> {
  final FirebaseStorageService _storage = FirebaseStorageService();
  List<WaterIntake> _weeklyData = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadWeeklyData();

    // NEW - Auto-refresh every 2 seconds
    Future.delayed(Duration(seconds: 2), () {
      if (mounted) _loadWeeklyData();
    });
  }

  Future<void> _loadWeeklyData() async {
    final data = await _storage.getWeeklyData();
    setState(() {
      _weeklyData = data;
      _isLoading = false;
    });
    print('✅ Weekly data loaded: ${_weeklyData.length} days');
  }

  int get _averageIntake {
    if (_weeklyData.isEmpty) return 0;
    final total = _weeklyData.fold(0, (sum, item) => sum + item.amount);
    return (total / _weeklyData.length).round();
  }

  int get _streak {
    int streak = 0;
    for (var i = _weeklyData.length - 1; i >= 0; i--) {
      if (_weeklyData[i].amount >= _weeklyData[i].dailyGoal) {
        streak++;
      } else {
        break;
      }
    }
    return streak;
  }

  WaterIntake? get _bestDay {
    if (_weeklyData.isEmpty) return null;
    return _weeklyData.reduce((a, b) => a.amount > b.amount ? a : b);
  }

  int get _totalWeekIntake {
    if (_weeklyData.isEmpty) return 0;
    return _weeklyData.fold(0, (sum, item) => sum + item.amount);
  }

  int get _daysCompleted {
    if (_weeklyData.isEmpty) return 0;
    return _weeklyData.where((item) => item.amount >= item.dailyGoal).length;
  }

  double get _weeklyCompletionRate {
    if (_weeklyData.isEmpty) return 0.0;
    return (_daysCompleted / 7) * 100;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        backgroundColor: AppColors.background,
        body: Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        ),
      );
    }

    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(),
            Expanded(
              child: RefreshIndicator(
                color: AppColors.primary,
                onRefresh: _loadWeeklyData,
                child: ListView(
                  padding: EdgeInsets.all(20),
                  children: [
                    _buildWeeklySummaryCard(),
                    SizedBox(height: 16),
                    _buildStatsCards(),
                    SizedBox(height: 16),
                    _buildBarChart(),
                    SizedBox(height: 16),
                    _buildBestDayCard(),
                    SizedBox(height: 16),
                    _buildWeeklyInsights(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 20, vertical: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 4,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          IconButton(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(),
          ),
          SizedBox(width: 16),
          Text(
            'Weekly Statistics',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklySummaryCard() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.calendar_today, color: AppColors.primary, size: 20),
              SizedBox(width: 8),
              Text(
                'Last 7 Days',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          Text(
            '${(_totalWeekIntake / 1000).toStringAsFixed(1)} L',
            style: TextStyle(
              fontSize: 48,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          Text(
            'Total Water Consumed',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 20),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            decoration: BoxDecoration(
              color: _weeklyCompletionRate >= 80
                  ? AppColors.success.withValues(alpha: 0.1)
                  : AppColors.warning.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(20),
            ),
            child: Text(
              '${_weeklyCompletionRate.toInt()}% Weekly Completion',
              style: TextStyle(
                fontSize: 14,
                fontWeight: FontWeight.bold,
                color: _weeklyCompletionRate >= 80
                    ? AppColors.success
                    : AppColors.warning,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatsCards() {
    return Row(
      children: [
        Expanded(
          child: _buildStatCard(
            'Average',
            '$_averageIntake ml',
            Icons.show_chart,
            AppColors.primary,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Streak',
            '$_streak days',
            Icons.local_fire_department,
            AppColors.warning,
          ),
        ),
        SizedBox(width: 12),
        Expanded(
          child: _buildStatCard(
            'Completed',
            '$_daysCompleted/7',
            Icons.check_circle,
            AppColors.success,
          ),
        ),
      ],
    );
  }

  Widget _buildStatCard(String title, String value, IconData icon, Color color) {
    return Container(
      padding: EdgeInsets.all(16),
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
        children: [
          Icon(icon, color: color, size: 28),
          SizedBox(height: 8),
          Text(
            value,
            style: TextStyle(
              color: AppColors.textPrimary,
              fontSize: 16,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 4),
          Text(
            title,
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 12,
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildBarChart() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                'Daily Breakdown',
                style: TextStyle(
                  color: AppColors.textPrimary,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              Container(
                padding: EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '7 Days',
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: AppColors.primary,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 20),
          SizedBox(
            height: 200,
            child: _weeklyData.isEmpty
                ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.water_drop_outlined, size: 48, color: AppColors.textLight),
                  SizedBox(height: 8),
                  Text(
                    'No data available',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                ],
              ),
            )
                : Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: _weeklyData.map((intake) {
                return _buildBar(intake);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBar(WaterIntake intake) {
    final percentage = (intake.amount / intake.dailyGoal).clamp(0.0, 1.0);
    final height = 150 * percentage;
    final dayName = DateFormat('EEE').format(intake.date);
    final isToday = DateFormat('yyyy-MM-dd').format(intake.date) ==
        DateFormat('yyyy-MM-dd').format(DateTime.now());

    return Expanded(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.end,
        children: [
          Text(
            '${intake.amount}',
            style: TextStyle(
              color: AppColors.textSecondary,
              fontSize: 10,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 5),
          Container(
            width: 32,
            height: height < 10 ? 10 : height,
            decoration: BoxDecoration(
              color: percentage >= 1.0
                  ? AppColors.success
                  : percentage >= 0.5
                  ? AppColors.primary
                  : AppColors.warning,
              borderRadius: BorderRadius.circular(8),
              boxShadow: [
                BoxShadow(
                  color: (percentage >= 1.0
                      ? AppColors.success
                      : percentage >= 0.5
                      ? AppColors.primary
                      : AppColors.warning)
                      .withValues(alpha: 0.3),
                  blurRadius: 4,
                  offset: Offset(0, 2),
                ),
              ],
            ),
          ),
          SizedBox(height: 8),
          Text(
            dayName,
            style: TextStyle(
              color: isToday ? AppColors.primary : AppColors.textSecondary,
              fontSize: 11,
              fontWeight: isToday ? FontWeight.bold : FontWeight.normal,
            ),
          ),
          if (isToday)
            Container(
              margin: EdgeInsets.only(top: 2),
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: AppColors.primary,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }

  Widget _buildBestDayCard() {
    if (_bestDay == null) return SizedBox();

    final dayName = DateFormat('EEEE, MMM d').format(_bestDay!.date);
    final percentage = (_bestDay!.amount / _bestDay!.dailyGoal * 100).toInt();

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.success, Color(0xFF66BB6A)],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.success.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.2),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Icon(Icons.emoji_events, color: Colors.white, size: 40),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Best Day 🏆',
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.9),
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                SizedBox(height: 4),
                Text(
                  dayName,
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                SizedBox(height: 8),
                Row(
                  children: [
                    Text(
                      '${(_bestDay!.amount / 1000).toStringAsFixed(1)} L',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(width: 12),
                    Container(
                      padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                      decoration: BoxDecoration(
                        color: Colors.white.withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        '$percentage%',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildWeeklyInsights() {
    final totalDays = _weeklyData.length;
    final avgPercentage = totalDays > 0
        ? (_weeklyData.fold(0.0, (sum, item) => sum + (item.amount / item.dailyGoal)) /
        totalDays *
        100)
        .toInt()
        : 0;

    String motivationMessage;
    IconData motivationIcon;
    Color motivationColor;

    if (_weeklyCompletionRate >= 80) {
      motivationMessage = 'Excellent! Keep up the great work! 🎉';
      motivationIcon = Icons.celebration;
      motivationColor = AppColors.success;
    } else if (_weeklyCompletionRate >= 50) {
      motivationMessage = 'Good progress! Stay consistent! 💪';
      motivationIcon = Icons.trending_up;
      motivationColor = AppColors.primary;
    } else {
      motivationMessage = 'Let\'s improve together! You can do it! 💧';
      motivationIcon = Icons.water_drop;
      motivationColor = AppColors.warning;
    }

    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(motivationIcon, color: motivationColor, size: 24),
              SizedBox(width: 8),
              Text(
                'Weekly Insights',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
          SizedBox(height: 16),
          Text(
            motivationMessage,
            style: TextStyle(
              fontSize: 15,
              fontWeight: FontWeight.w600,
              color: motivationColor,
            ),
          ),
          SizedBox(height: 16),
          _buildInsightRow(
            Icons.water_drop,
            'Total Consumed',
            '${(_totalWeekIntake / 1000).toStringAsFixed(1)} L',
          ),
          SizedBox(height: 12),
          _buildInsightRow(
            Icons.trending_up,
            'Daily Average',
            '${(_averageIntake / 1000).toStringAsFixed(1)} L',
          ),
          SizedBox(height: 12),
          _buildInsightRow(
            Icons.percent,
            'Avg. Completion',
            '$avgPercentage%',
          ),
          SizedBox(height: 12),
          _buildInsightRow(
            Icons.local_fire_department,
            'Current Streak',
            '$_streak ${_streak == 1 ? 'day' : 'days'}',
          ),
        ],
      ),
    );
  }

  Widget _buildInsightRow(IconData icon, String label, String value) {
    return Row(
      children: [
        Container(
          padding: EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: AppColors.primary.withValues(alpha: 0.1),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Icon(icon, color: AppColors.primary, size: 20),
        ),
        SizedBox(width: 12),
        Expanded(
          child: Text(
            label,
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textSecondary,
            ),
          ),
        ),
        Text(
          value,
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
      ],
    );
  }
}