import 'package:flutter/material.dart';

/// Nama ikon disimpan sebagai string di database supaya bisa dipakai lintas
/// platform dan tidak terikat pada versi Material Icons.
const List<String> categoryIconNames = [
  'restaurant',
  'local_cafe',
  'shopping_bag',
  'directions_car',
  'local_gas_station',
  'home',
  'receipt_long',
  'bolt',
  'water_drop',
  'wifi',
  'health_and_safety',
  'fitness_center',
  'school',
  'sports_esports',
  'movie',
  'music_note',
  'flight',
  'pets',
  'child_care',
  'work',
  'payments',
  'savings',
  'card_giftcard',
  'phone_iphone',
  'local_mall',
  'handyman',
  'celebration',
  'volunteer_activism',
  'more_horiz',
  'priority_high',
];

const List<String> categoryColorHexes = [
  '#EF6C4D',
  '#D9534F',
  '#F59E0B',
  '#EAB308',
  '#84CC16',
  '#16A34A',
  '#0E7C66',
  '#14B8A6',
  '#06B6D4',
  '#3B82F6',
  '#6366F1',
  '#8B5CF6',
  '#A855F7',
  '#EC4899',
  '#F43F5E',
  '#64748B',
  '#78716C',
  '#0EA5E9',
];

IconData iconForCategory(String? name) {
  switch (name) {
    case 'restaurant':
      return Icons.restaurant_rounded;
    case 'local_cafe':
      return Icons.local_cafe_rounded;
    case 'shopping_bag':
      return Icons.shopping_bag_rounded;
    case 'directions_car':
      return Icons.directions_car_rounded;
    case 'local_gas_station':
      return Icons.local_gas_station_rounded;
    case 'home':
      return Icons.home_rounded;
    case 'receipt_long':
      return Icons.receipt_long_rounded;
    case 'bolt':
      return Icons.bolt_rounded;
    case 'water_drop':
      return Icons.water_drop_rounded;
    case 'wifi':
      return Icons.wifi_rounded;
    case 'health_and_safety':
      return Icons.health_and_safety_rounded;
    case 'fitness_center':
      return Icons.fitness_center_rounded;
    case 'school':
      return Icons.school_rounded;
    case 'sports_esports':
      return Icons.sports_esports_rounded;
    case 'movie':
      return Icons.movie_rounded;
    case 'music_note':
      return Icons.music_note_rounded;
    case 'flight':
      return Icons.flight_rounded;
    case 'pets':
      return Icons.pets_rounded;
    case 'child_care':
      return Icons.child_care_rounded;
    case 'work':
      return Icons.work_rounded;
    case 'payments':
      return Icons.payments_rounded;
    case 'savings':
      return Icons.savings_rounded;
    case 'card_giftcard':
      return Icons.card_giftcard_rounded;
    case 'phone_iphone':
      return Icons.phone_iphone_rounded;
    case 'local_mall':
      return Icons.local_mall_rounded;
    case 'handyman':
      return Icons.handyman_rounded;
    case 'celebration':
      return Icons.celebration_rounded;
    case 'volunteer_activism':
      return Icons.volunteer_activism_rounded;
    case 'priority_high':
      return Icons.priority_high_rounded;
    case 'more_horiz':
    default:
      return Icons.more_horiz_rounded;
  }
}

Color colorFromHex(String? hex, {Color fallback = const Color(0xFF0E7C66)}) {
  if (hex == null) return fallback;
  var value = hex.replaceAll('#', '').trim();
  if (value.length == 6) value = 'FF$value';
  final parsed = int.tryParse(value, radix: 16);
  return parsed == null ? fallback : Color(parsed);
}

String hexFromColor(Color color) {
  final value = color.toARGB32() & 0xFFFFFF;
  return '#${value.toRadixString(16).padLeft(6, '0').toUpperCase()}';
}
