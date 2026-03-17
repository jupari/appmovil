import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:uuid/uuid.dart';

import 'package:sysworks_talleres/core/services/evidence_service.dart';
import 'package:sysworks_talleres/core/sync/sync_manager.dart';
import 'package:sysworks_talleres/features/catalog/domain/usecases/get_damage_types_usecase.dart';
import 'package:sysworks_talleres/features/damage_registration/domain/entities/damage_submission.dart';
import 'package:sysworks_talleres/features/damage_registration/presentation/bloc/damage_registration_event.dart';
import 'package:sysworks_talleres/features/damage_registration/presentation/bloc/damage_registration_state.dart';

class DamageRegistrationBloc
    extends Bloc<DamageRegistrationEvent, DamageRegistrationState> {
  final GetDamageTypesUseCase _getDamageTypes;
  final EvidenceService _evidenceService;
  final SyncManager _syncManager;

  static const _uuid = Uuid();

  DamageRegistrationBloc({
    required GetDamageTypesUseCase getDamageTypes,
    required EvidenceService evidenceService,
    required SyncManager syncManager,
  })  : _getDamageTypes = getDamageTypes,
        _evidenceService = evidenceService,
        _syncManager = syncManager,
        super(const DamageRegistrationInitial()) {
    on<LoadDamageTypesEvent>(_onLoad);
    on<TakePhotoEvent>(_onTakePhoto);
    on<RemovePhotoEvent>(_onRemovePhoto);
    on<SubmitDamageEvent>(_onSubmit);
  }

  Future<void> _onLoad(
    LoadDamageTypesEvent event,
    Emitter<DamageRegistrationState> emit,
  ) async {
    emit(const DamageRegistrationLoading());

    final result = await _getDamageTypes();

    result.fold(
      (failure) => emit(DamageRegistrationError(
        'No se pudieron cargar los tipos de daño: ${failure.message}',
      )),
      (types) => emit(DamageRegistrationReady(
        workshopId: event.workshopId,
        orderId: event.orderId,
        damageTypes: types,
      )),
    );
  }

  Future<void> _onTakePhoto(
    TakePhotoEvent event,
    Emitter<DamageRegistrationState> emit,
  ) async {
    if (state is! DamageRegistrationReady) return;
    final ready = state as DamageRegistrationReady;

    emit(ready.copyWith(isCapturingPhoto: true));

    final path = await _evidenceService.capturePhoto(
      fromGallery: event.fromGallery,
    );

    // Eliminar foto anterior si existe y se capturó una nueva
    if (path != null && ready.localImagePath != null) {
      await _evidenceService.deleteEvidence(ready.localImagePath!);
    }

    emit(ready.copyWith(
      localImagePath: path,
      isCapturingPhoto: false,
    ));
  }

  Future<void> _onRemovePhoto(
    RemovePhotoEvent event,
    Emitter<DamageRegistrationState> emit,
  ) async {
    if (state is! DamageRegistrationReady) return;
    final ready = state as DamageRegistrationReady;

    if (ready.localImagePath != null) {
      await _evidenceService.deleteEvidence(ready.localImagePath!);
    }

    emit(ready.copyWith(clearImage: true));
  }

  Future<void> _onSubmit(
    SubmitDamageEvent event,
    Emitter<DamageRegistrationState> emit,
  ) async {
    if (state is! DamageRegistrationReady) return;
    final ready = state as DamageRegistrationReady;

    emit(ready.copyWith(isSubmitting: true));

    try {
      final submission = DamageSubmission(
        workshopId: ready.workshopId,
        orderId: ready.orderId,
        damageTypeId: event.damageTypeId,
        quantity: event.quantity,
        notes: event.notes,
        localImagePath: ready.localImagePath,
        registeredAt: DateTime.now(),
      );

      await _syncManager.enqueue(
        entityType: 'damaged_garment',
        entityLocalId: _uuid.v4(),
        action: 'create',
        payload: submission.toJson(),
      );

      final result = await _syncManager.processQueue();

      if (result.deviceRevoked) {
        emit(DamageRegistrationDeviceRevoked(workshopId: ready.workshopId));
        return;
      }

      if (result.deviceNotEnrolled) {
        emit(DamageRegistrationEnrollmentRequired(workshopId: ready.workshopId));
        return;
      }

      emit(DamageRegistrationSuccess(
        wasOffline: result.wasOffline || result.allFailed,
      ));
    } catch (e) {
      emit(DamageRegistrationError('Error al guardar el reporte: $e'));
    }
  }
}
