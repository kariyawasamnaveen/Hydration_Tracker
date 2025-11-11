import 'dart:math' as Math;

import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../models/water_intake.dart';
import '../services/firebase_storage_service.dart';
import '../services/local_storage_service.dart';
import '../widgets/cup_size_button.dart';
import '../widgets/custom_amount_dialog.dart';
import '../utils/app_colors.dart';
import 'settings_screen.dart';
import 'stats_screen.dart';
import 'tips_screen.dart';  // NEW - Add this import

class HomeScreen extends StatefulWidget {
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with TickerProviderStateMixin {
  final FirebaseStorageService _storage = FirebaseStorageService();
  int _currentIntake = 0;
  int _dailyGoal = 2000;
  bool _isLoading = true;
  late AnimationController _waveController;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _waveController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    )..repeat();

    _loadData();
  }

  @override
  void dispose() {
    _waveController.dispose();
    super.dispose();
  }

  Future<void> _loadData() async {
    print('🔄 Loading data...');
    final intake = await _storage.getIntake();
    final goal = await _storage.getDailyGoal();
    final today = DateFormat('yyyy-MM-dd').format(DateTime.now());
    print('📅 Today: $today');

    setState(() {
      _dailyGoal = goal;
    });

    if (intake != null) {
      final savedDate = DateFormat('yyyy-MM-dd').format(intake.date);
      print('📅 Saved date: $savedDate');
      if (savedDate == today) {
        setState(() {
          _currentIntake = intake.amount;
          _isLoading = false;
        });
        print('✅ Loaded today\'s data: $_currentIntake ml');
        return;
      }
      print('ℹ️ Old data, resetting');
    }

    setState(() => _isLoading = false);
    print('✅ Ready with fresh data');
  }

  Future<void> _addCustomWater(int amount) async {
    print('💧 Adding ${amount}ml...');

    setState(() => _currentIntake += amount);
    await _storage.saveIntake(WaterIntake(
      date: DateTime.now(),
      amount: _currentIntake,
      dailyGoal: _dailyGoal,
    ));
    print('✅ Total: $_currentIntake ml');
  }

  void _showCustomInput() {
    showDialog(
      context: context,
      builder: (context) => CustomAmountDialog(
        onAdd: (amount) => _addCustomWater(amount),
      ),
    );
  }

  Future<void> _navigateToSettings() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => SettingsScreen()),
    );
    setState(() => _currentIndex = 0);  // Reset to home
    if (result == true) {
      _loadData();
    }
  }

  void _navigateToStats() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => StatsScreen()),
    ).then((_) {
      setState(() => _currentIndex = 0);  // Reset to home
    });
  }

  // NEW - Navigate to tips
  void _navigateToTips() {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => TipsScreen()),
    ).then((_) {
      setState(() => _currentIndex = 0);  // Reset to home
    });
  }

  double get _progress => (_currentIntake / _dailyGoal).clamp(0.0, 1.0);
  int get _remaining => (_dailyGoal - _currentIntake).clamp(0, _dailyGoal);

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
              child: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildProgressCard(),
                    SizedBox(height: 24),
                    _buildQuickSelect(),
                    SizedBox(height: 24),
                    _buildRecentEntries(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNav(),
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
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            'HydroTracker',
            style: TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          IconButton(
            onPressed: _navigateToSettings,
            icon: Icon(Icons.settings, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }

  Widget _buildProgressCard() {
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
          Text(
            'Daily Progress',
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          SizedBox(height: 20),
          Text(
            '${(_currentIntake / 1000).toStringAsFixed(1)} L / ${(_dailyGoal / 1000).toStringAsFixed(1)} L',
            style: TextStyle(
              fontSize: 28,
              fontWeight: FontWeight.bold,
              color: AppColors.primary,
            ),
          ),
          SizedBox(height: 20),
          _buildWaveProgress(),
          SizedBox(height: 16),
          Text(
            '👍 Good start! Stay consistent!',
            style: TextStyle(
              fontSize: 14,
              color: _progress >= 0.5 ? AppColors.success : AppColors.textSecondary,
            ),
          ),
          SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              _buildStatItem('Entries', '${_getEntryCount()}'),
              _buildStatItem('Remaining', '${_remaining} ml'),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildWaveProgress() {
    return SizedBox(
      height: 60,
      child: Stack(
        children: [
          AnimatedBuilder(
            animation: _waveController,
            builder: (context, child) {
              return CustomPaint(
                painter: WaveProgressHorizontalPainter(
                  progress: _progress,
                  wavePhase: _waveController.value,
                ),
                child: Container(),
              );
            },
          ),
          Center(
            child: Text(
              '${(_progress * 100).toInt()}%',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatItem(String label, String value) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 4),
        Text(
          label,
          style: TextStyle(
            fontSize: 12,
            color: AppColors.textSecondary,
          ),
        ),
      ],
    );
  }

  // UPDATED - More drink options
  Widget _buildQuickSelect() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Quick Select',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12),
        Row(
          children: [
            Expanded(child: _buildQuickButton(100, Icons.coffee, 'Coffee')),
            SizedBox(width: 10),
            Expanded(child: _buildQuickButton(250, Icons.local_cafe, 'Tea')),
            SizedBox(width: 10),
            Expanded(child: _buildQuickButton(500, Icons.local_drink, 'Water')),
          ],
        ),
        SizedBox(height: 10),
        Row(
          children: [
            Expanded(child: _buildQuickButton(200, Icons.no_drinks, 'Juice')),
            SizedBox(width: 10),
            Expanded(child: _buildQuickButton(200, Icons.local_cafe, 'Karak')),
            SizedBox(width: 10),
            Expanded(child: _buildQuickButton(150, Icons.coffee, 'Arabic Coffee')),
          ],
        ),
      ],
    );
  }

  Widget _buildQuickButton(int amount, IconData icon, String label) {
    return InkWell(
      onTap: () => _addCustomWater(amount),
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16),
        decoration: BoxDecoration(
          color: AppColors.primary.withValues(alpha: 0.1),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: AppColors.primary.withValues(alpha: 0.3)),
        ),
        child: Column(
          children: [
            Icon(icon, color: AppColors.primary, size: 28),
            SizedBox(height: 6),
            Text(
              label,
              style: TextStyle(
                fontSize: 11,
                color: AppColors.textSecondary,
              ),
              textAlign: TextAlign.center,
            ),
            SizedBox(height: 2),
            Text(
              '$amount ml',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                color: AppColors.textPrimary,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildRecentEntries() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Recent Entries',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12),
        Container(
          padding: EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: AppColors.shadow,
                blurRadius: 6,
                offset: Offset(0, 2),
              ),
            ],
          ),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: AppColors.primary.withValues(alpha: 0.1),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(Icons.local_drink, color: AppColors.primary, size: 28),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Latest Entry',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      DateFormat('HH:mm').format(DateTime.now()),
                      style: TextStyle(
                        fontSize: 12,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              FloatingActionButton(
                mini: true,
                backgroundColor: AppColors.primary,
                onPressed: _showCustomInput,
                child: Icon(Icons.edit, color: Colors.white, size: 20),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // UPDATED - 4 tabs with Tips
  Widget _buildBottomNav() {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: AppColors.shadow,
            blurRadius: 8,
            offset: Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: _currentIndex,
        onTap: (index) {
          setState(() => _currentIndex = index);
          if (index == 1) _navigateToStats();
          if (index == 2) _navigateToTips();  // NEW
          if (index == 3) _navigateToSettings();  // Changed from 2 to 3
        },
        backgroundColor: Colors.white,
        selectedItemColor: AppColors.primary,
        unselectedItemColor: AppColors.textLight,
        elevation: 0,
        type: BottomNavigationBarType.fixed,  // NEW - Fixed type for 4 items
        items: [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Home'),
          BottomNavigationBarItem(icon: Icon(Icons.bar_chart), label: 'History'),
          BottomNavigationBarItem(icon: Icon(Icons.lightbulb), label: 'Tips'),  // NEW
          BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Profile'),
        ],
      ),
    );
  }

  int _getEntryCount() {
    return (_currentIntake / 250).ceil();
  }
}

class WaveProgressHorizontalPainter extends CustomPainter {
  final double progress;
  final double wavePhase;

  WaveProgressHorizontalPainter({
    required this.progress,
    required this.wavePhase,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final waveWidth = size.width * progress;

    final bgPaint = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.3)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 4
      ..strokeCap = StrokeCap.butt;

    canvas.drawLine(
      Offset(0, size.height / 2),
      Offset(size.width, size.height / 2),
      bgPaint,
    );

    final wavePaint = Paint()
      ..color = AppColors.primary
      ..style = PaintingStyle.stroke
      ..strokeWidth = 6
      ..strokeCap = StrokeCap.butt;

    final wavePath = Path();

    if (progress > 0) {
      wavePath.moveTo(0, size.height / 2);

      for (double i = 0; i <= waveWidth; i += 1) {
        final normalizedPos = i / 80;
        final waveHeight = 12 * Math.sin(normalizedPos * 2 * Math.pi + wavePhase * 2 * Math.pi);
        wavePath.lineTo(i, size.height / 2 + waveHeight);
      }

      canvas.drawPath(wavePath, wavePaint);
    }
  }

  @override
  bool shouldRepaint(WaveProgressHorizontalPainter oldDelegate) {
    return oldDelegate.progress != progress || oldDelegate.wavePhase != wavePhase;
  }
}