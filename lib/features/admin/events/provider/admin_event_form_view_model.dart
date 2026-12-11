import 'package:gu_teknofest/core/di/project_dependency_mixin.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_event_form_state.dart';
import 'package:gu_teknofest/product/extension/date_time_x.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:gu_teknofest/product/mixin/form_validation_mixin.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:tf_data/tf_data.dart';

part 'admin_event_form_view_model.g.dart';

@riverpod
final class AdminEventFormViewModel extends _$AdminEventFormViewModel
    with ProjectDependencyMixin, FormValidationMixin<AdminEventField> {
  @override
  AdminEventFormState build() => const AdminEventFormState();

  Future<void> load(String id) async {
    if (state.isLoading) return;
    state = state.copyWith(
      isLoading: true,
      isLoadError: false,
      isNotFound: false,
    );
    final result = await eventRepository.fetchEvents();
    if (!ref.mounted) return;
    switch (result) {
      case FirebaseFailure():
        state = state.copyWith(isLoading: false, isLoadError: true);
      case FirebaseSuccess(:final data):
        final matches = data.where((event) => event.id == id);
        state = matches.isEmpty
            ? state.copyWith(isLoading: false, isNotFound: true)
            : state.copyWith(isLoading: false, original: matches.first);
    }
  }

  Future<void> save({
    required String name,
    required String description,
    required DateTime? date,
    required int? hour,
    required int? minute,
    required String location,
    required String place,
  }) async {
    if (state.isSaving) return;
    final errors = validateFields({
      AdminEventField.name: () => lengthError(
        name,
        min: Limits.nameMinLength,
        max: Limits.shortTextMaxLength,
      ),
      AdminEventField.description: () =>
          lengthError(description, min: 0, max: Limits.longTextMaxLength),
      AdminEventField.date: () => date == null ? FormFieldError.required : null,
      AdminEventField.time: () =>
          hour == null || minute == null ? FormFieldError.required : null,
      AdminEventField.location: () =>
          lengthError(location, min: 0, max: Limits.shortTextMaxLength),
      AdminEventField.place: () =>
          lengthError(place, min: 0, max: Limits.shortTextMaxLength),
    });
    if (errors.isNotEmpty) {
      state = state.copyWith(errors: Map.unmodifiable(errors), isError: false);
      return;
    }
    final selectedDate = date!;
    final eventTime = TfDateTimeX.istanbulToUtc(
      selectedDate.year,
      selectedDate.month,
      selectedDate.day,
      hour!,
      minute!,
    );
    state = state.copyWith(errors: const {}, isSaving: true, isError: false);
    final original = state.original;
    final item =
        original?.copyWith(
          name: name.trim(),
          description: description.trim(),
          eventTime: eventTime,
          location: location.trim(),
          place: place.trim(),
        ) ??
        EventModel(
          name: name.trim(),
          description: description.trim(),
          eventTime: eventTime,
          location: location.trim(),
          place: place.trim(),
        );
    final result = await eventRepository.saveEvent(item);
    if (!ref.mounted) return;
    state = switch (result) {
      FirebaseSuccess(:final data) => state.copyWith(
        isSaving: false,
        isError: false,
        saved: data,
      ),
      FirebaseFailure() => state.copyWith(isSaving: false, isError: true),
    };
  }

  void clearError(AdminEventField field) {
    if (!state.errors.containsKey(field)) return;
    final next = Map<AdminEventField, FormFieldError>.of(state.errors)
      ..remove(field);
    state = state.copyWith(errors: Map.unmodifiable(next));
  }
}
