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
