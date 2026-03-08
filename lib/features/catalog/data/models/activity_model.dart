import 'package:sysworks_talleres/features/catalog/domain/entities/activity.dart';

class ActivityModel extends Activity {
  const ActivityModel({
    required super.id,
    required super.code,
    required super.name,
    super.description,
    super.unitPrice,
    super.isActive,
  });

  factory ActivityModel.fromJson(Map<String, dynamic> json) => ActivityModel(
        id: json['id'] as int,
        code: json['code'] as String? ?? '',
        name: json['name'] as String,
        description: json['description'] as String?,
        unitPrice: (json['unit_price'] as num?)?.toDouble() ?? 0.0,
        isActive: json['is_active'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'description': description,
        'unit_price': unitPrice,
        'is_active': isActive,
      };
}
