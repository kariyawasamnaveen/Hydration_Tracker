import 'package:flutter/material.dart';
import '../utils/app_colors.dart';

class TipsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Column(
          children: [
            _buildAppBar(context),
            Expanded(
              child: ListView(
                padding: EdgeInsets.all(20),
                children: [
                  _buildHeaderCard(),
                  SizedBox(height: 20),
                  _buildTipsSection(),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(BuildContext context) {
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
          IconButton(  // ADD THIS
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.arrow_back, color: AppColors.textPrimary),
            padding: EdgeInsets.zero,
            constraints: BoxConstraints(),
          ),
          SizedBox(width: 16),  // ADD THIS
          Icon(Icons.lightbulb, color: AppColors.primary, size: 28),
          SizedBox(width: 12),
          Text(
            'Hydration Tips',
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

  Widget _buildHeaderCard() {
    return Container(
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [AppColors.primary, AppColors.primaryDark],
        ),
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.primary.withValues(alpha: 0.3),
            blurRadius: 12,
            offset: Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          Icon(Icons.water_drop, color: Colors.white, size: 48),
          SizedBox(height: 16),
          Text(
            'Stay Hydrated, Stay Healthy!',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
            textAlign: TextAlign.center,
          ),
          SizedBox(height: 8),
          Text(
            'Follow these tips to maintain optimal hydration',
            style: TextStyle(
              fontSize: 14,
              color: Colors.white.withValues(alpha: 0.9),
            ),
            textAlign: TextAlign.center,
          ),
        ],
      ),
    );
  }

  Widget _buildTipsSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Essential Tips',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        SizedBox(height: 12),
        _buildTipCard(
          Icons.schedule,
          'Drink Water Regularly',
          'Drink water throughout the day, not just when you\'re thirsty. Set hourly reminders to build a habit.',
          AppColors.primary,
        ),
        SizedBox(height: 12),
        _buildTipCard(
          Icons.wb_sunny,
          'Morning Hydration',
          'Start your day with a glass of water to rehydrate after sleep and boost metabolism.',
          Color(0xFFFF9800),
        ),
        SizedBox(height: 12),
        _buildTipCard(
          Icons.fitness_center,
          'Exercise & Water',
          'Drink extra water before, during, and after exercise. Add 400-600ml per hour of activity.',
          Color(0xFFE91E63),
        ),
        SizedBox(height: 12),
        _buildTipCard(
          Icons.restaurant,
          'Meals & Hydration',
          'Drink water 30 minutes before meals to aid digestion. Avoid excessive water during meals.',
          Color(0xFF9C27B0),
        ),
        SizedBox(height: 12),
        _buildTipCard(
          Icons.local_fire_department,
          'Hot Weather',
          'Increase water intake during hot weather or when indoors with heating. Monitor urine color.',
          Color(0xFFFF5722),
        ),
        SizedBox(height: 12),
        _buildTipCard(
          Icons.nights_stay,
          'Evening Routine',
          'Reduce water intake 2 hours before bed to avoid sleep disruption, but stay hydrated during day.',
          Color(0xFF3F51B5),
        ),
        SizedBox(height: 12),
        _buildTipCard(
          Icons.warning,
          'Signs of Dehydration',
          'Watch for: dark urine, dry mouth, fatigue, dizziness, headache. Drink water immediately if noticed.',
          AppColors.error,
        ),
        SizedBox(height: 12),
        _buildTipCard(
          Icons.check_circle,
          'Optimal Hydration Signs',
          'Light yellow urine, good energy levels, healthy skin, regular bathroom visits (4-7 times/day).',
          AppColors.success,
        ),
        SizedBox(height: 20),
        _buildImportantNote(),
      ],
    );
  }

  Widget _buildTipCard(IconData icon, String title, String description, Color color) {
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
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 24),
          ),
          SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textPrimary,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  description,
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildImportantNote() {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.primary.withValues(alpha: 0.1),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.primary, width: 2),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.info, color: AppColors.primary, size: 24),
          SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Important Note',
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                    color: AppColors.primary,
                  ),
                ),
                SizedBox(height: 6),
                Text(
                  'Individual water needs vary based on age, weight, activity level, climate, and health conditions. Consult a healthcare provider for personalized advice.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}