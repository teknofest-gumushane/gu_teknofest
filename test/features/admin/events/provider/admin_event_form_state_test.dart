import 'package:flutter_test/flutter_test.dart';
import 'package:gu_teknofest/features/admin/events/provider/admin_event_form_state.dart';

void main() {
  test('copyWith formun bütün alanlarını günceller', () {
    final state = const AdminEventFormState().copyWith(
      isLoading: true,
      isLoadError: true,
      isNotFound: true,
      errors: const {},
      isSaving: true,
      isError: true,
    );
    expect(state.isLoading, isTrue);
    expect(state.isLoadError, isTrue);
    expect(state.isNotFound, isTrue);
    expect(state.isSaving, isTrue);
    expect(state.isError, isTrue);
  });
}
