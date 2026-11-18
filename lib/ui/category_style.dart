import 'package:material_ui/material_ui.dart';

IconData categoryIcon(String category) => switch (category) {
      'nature' => Icons.park_outlined,
      'culture' => Icons.account_balance_outlined,
      'food' || 'meal' => Icons.restaurant_outlined,
      'cafe' => Icons.local_cafe_outlined,
      'shopping' => Icons.shopping_bag_outlined,
      'nightlife' => Icons.nightlife_outlined,
      'adventure' => Icons.hiking_outlined,
      'relax' => Icons.beach_access_outlined,
      'park' => Icons.nature_people_outlined,
      'study' => Icons.menu_book_outlined,
      'work' => Icons.work_outline,
      'exercise' => Icons.fitness_center_outlined,
      'entertainment' => Icons.tv_outlined,
      'health' => Icons.favorite_outline,
      'family' => Icons.family_restroom_outlined,
      'chore' => Icons.cleaning_services_outlined,
      'social' => Icons.groups_outlined,
      'personal' => Icons.person_outline,
      _ => Icons.event_outlined,
    };

/// Cặp màu nền cho ô minh hoạ của từng loại địa điểm.
(Color, Color) categoryGradient(String category) => switch (category) {
      'food' || 'meal' => (const Color(0xFFFF8A4C), const Color(0xFFE0435A)),
      'cafe' => (const Color(0xFFB07A4F), const Color(0xFF6B4430)),
      'shopping' => (const Color(0xFFF2A93B), const Color(0xFFD9622B)),
      'park' => (const Color(0xFF5CC38A), const Color(0xFF2E8A6B)),
      'nature' => (const Color(0xFF4FB48A), const Color(0xFF2B6F8F)),
      'culture' => (const Color(0xFFC0794F), const Color(0xFF7A3E4A)),
      'relax' => (const Color(0xFF4CB8E0), const Color(0xFF2F6FB8)),
      'nightlife' => (const Color(0xFF7C5CE0), const Color(0xFF3A2C7A)),
      'adventure' => (const Color(0xFF8CB04A), const Color(0xFF4F7A33)),
      _ => (const Color(0xFF7A8BB0), const Color(0xFF45507A)),
    };
