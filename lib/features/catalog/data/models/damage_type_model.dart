import 'package:sysworks_talleres/features/catalog/domain/entities/damage_type.dart';

class DamageTypeModel extends DamageType {
  const DamageTypeModel({
    required super.id,
    required super.code,
    required super.name,
    super.description,
    super.isActive,
  });

  factory DamageTypeModel.fromJson(Map<String, dynamic> json) => DamageTypeModel(
        id: json['id'] as int,
        code: json['code'] as String? ?? '',
        name: json['name'] as String,
        description: json['description'] as String?,
        isActive: json['is_active'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'code': code,
        'name': name,
        'description': description,
        'is_active': isActive,
      };
}
