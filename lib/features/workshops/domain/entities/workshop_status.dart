/// Estado operacional de un taller.
enum WorkshopStatus {
  active,
  inactive,
  suspended;

  static WorkshopStatus fromString(String value) => switch (value) {
        'active' => WorkshopStatus.active,
        'inactive' => WorkshopStatus.inactive,
        'suspended' => WorkshopStatus.suspended,
        _ => WorkshopStatus.inactive,
      };

  String get label => switch (this) {
        WorkshopStatus.active => 'Activo',
        WorkshopStatus.inactive => 'Inactivo',
        WorkshopStatus.suspended => 'Suspendido',
      };
}
