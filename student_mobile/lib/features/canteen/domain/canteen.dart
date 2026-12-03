import '../../../shared/models/availability.dart';

/// Canteen view returned by GET /api/canteens. `isOpen` and `orderingEnabled`
/// are computed by the backend clock — never from the device clock.
class Canteen {
  const Canteen({
    required this.id,
    required this.campusId,
    required this.name,
    required this.isActive,
    required this.opensAt,
    required this.closesAt,
    required this.isOpen,
    required this.orderingEnabled,
    required this.foodAvailability,
    required this.availableItemCount,
    this.location,
    this.estimatedPrepMinutes,
    this.imageUrl,
  });

  final int id;
  final int campusId;
  final String name;
  final String? location;
  final bool isActive;
  final String opensAt;
  final String closesAt;
  final bool isOpen;
  final bool orderingEnabled;
  final String foodAvailability;
  final int availableItemCount;
  final int? estimatedPrepMinutes;
  final String? imageUrl;

  String get hours => '$opensAt – $closesAt';

  Availability get availability => foodAvailability == 'available'
      ? Availability.available
      : Availability.unavailable;

  bool get canOrder => orderingEnabled && availableItemCount > 0;

  factory Canteen.fromJson(Map<String, dynamic> json) {
    return Canteen(
      id: (json['id'] as num).toInt(),
      campusId: (json['campus_id'] as num).toInt(),
      name: (json['name'] as String?) ?? '',
      location: json['location'] as String?,
      isActive: json['is_active'] as bool? ?? true,
      opensAt: (json['opens_at'] as String?) ?? '--:--',
      closesAt: (json['closes_at'] as String?) ?? '--:--',
      isOpen: json['is_open'] as bool? ?? false,
      orderingEnabled: json['ordering_enabled'] as bool? ?? false,
      foodAvailability: (json['food_availability'] as String?) ?? 'unavailable',
      availableItemCount: (json['available_item_count'] as num?)?.toInt() ?? 0,
      estimatedPrepMinutes:
          (json['estimated_prep_minutes'] as num?)?.toInt(),
      imageUrl: json['image_url'] as String?,
    );
  }
}
