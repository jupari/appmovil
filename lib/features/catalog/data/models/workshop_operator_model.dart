import 'package:sysworks_talleres/features/catalog/domain/entities/workshop_operator.dart';

class WorkshopOperatorModel extends WorkshopOperator {
  const WorkshopOperatorModel({
    required super.id,
    required super.name,
    super.code,
    super.isActive,
  });

  factory WorkshopOperatorModel.fromJson(Map<String, dynamic> json) =>
      WorkshopOperatorModel(
        id: json['id'] as int,
        name: json['name'] as String,
        code: json['code'] as String?,
        isActive: json['is_active'] as bool? ?? true,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'code': code,
        'is_active': isActive,
      };
}
