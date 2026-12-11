import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_event_form_state.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:gu_teknofest/product/image/image_batch_entry.dart';
import 'package:tf_data/tf_data.dart';

final _original = EventModel(
  id: 'e1',
  name: 'Eski etkinlik',
  eventTime: DateTime.utc(2026, 12, 1, 15),
);
final _saved = EventModel(
  id: 'e1',
  name: 'Güncel etkinlik',
  eventTime: DateTime.utc(2026, 12, 2, 15),
);
const _images = [EventImageModel(path: 'events/e1/a.jpg', title: 'Sahne')];
const _uploads = [ImageBatchEntry(name: 'a.jpg')];

void main() {
  test('varsayılan durum boştur', () {
    const state = AdminEventFormState();
    expect(state.original, isNull);
    expect(state.isLoading, isFalse);
    expect(state.isLoadError, isFalse);
    expect(state.isNotFound, isFalse);
    expect(state.errors, isEmpty);
    expect(state.isSaving, isFalse);
    expect(state.isError, isFalse);
    expect(state.saved, isNull);
    expect(state.draftId, isEmpty);
    expect(state.images, isEmpty);
    expect(state.uploads, isEmpty);
    expect(state.isUploading, isFalse);
  });

  test('copyWith formun bütün alanlarını günceller', () {
    final state = const AdminEventFormState().copyWith(
      original: _original,
      isLoading: true,
      isLoadError: true,
      isNotFound: true,
      errors: const {AdminEventField.name: FormFieldError.required},
      isSaving: true,
      isError: true,
      saved: _saved,
      draftId: 'e1',
      images: _images,
      uploads: _uploads,
      isUploading: true,
    );
    expect(state.original, _original);
    expect(state.isLoading, isTrue);
    expect(state.isLoadError, isTrue);
    expect(state.isNotFound, isTrue);
    expect(state.errors, const {
      AdminEventField.name: FormFieldError.required,
    });
    expect(state.isSaving, isTrue);
    expect(state.isError, isTrue);
    expect(state.saved, _saved);
    expect(state.draftId, 'e1');
    expect(state.images, _images);
    expect(state.uploads, _uploads);
    expect(state.isUploading, isTrue);
    expect(state.copyWith(), state);
  });

  test('eşitlik on iki alanın tamamına bakar', () {
    final base = AdminEventFormState(original: _original);
    expect(base, AdminEventFormState(original: _original));
    expect(base.props, hasLength(12));
    expect(base, isNot(const AdminEventFormState()));
    expect(base, isNot(base.copyWith(isLoading: true)));
    expect(base, isNot(base.copyWith(isLoadError: true)));
    expect(base, isNot(base.copyWith(isNotFound: true)));
    expect(
      base,
      isNot(
        base.copyWith(
          errors: const {AdminEventField.date: FormFieldError.required},
        ),
      ),
    );
    expect(base, isNot(base.copyWith(isSaving: true)));
    expect(base, isNot(base.copyWith(isError: true)));
    expect(base, isNot(base.copyWith(saved: _saved)));
    expect(base, isNot(base.copyWith(draftId: 'e1')));
    expect(base, isNot(base.copyWith(images: _images)));
    expect(base, isNot(base.copyWith(uploads: _uploads)));
    expect(base, isNot(base.copyWith(isUploading: true)));
  });
}
