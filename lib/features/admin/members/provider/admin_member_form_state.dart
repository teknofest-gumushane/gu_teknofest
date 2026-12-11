import 'package:equatable/equatable.dart';
import 'package:gu_teknofest/product/form/form_field_error.dart';
import 'package:tf_data/tf_data.dart';

enum AdminMemberField { name, title, description, displayOrder }

final class AdminMemberFormState extends Equatable {
  const AdminMemberFormState({
    this.original,
    this.suggestedOrder = 0,
    this.isLoading = false,
    this.isLoadError = false,
    this.isNotFound = false,
    this.errors = const {},
    this.isSaving = false,
    this.isError = false,
    this.saved,
  });

  final MemberModel? original;
  final int suggestedOrder;
  final bool isLoading;
  final bool isLoadError;
  final bool isNotFound;
  final Map<AdminMemberField, FormFieldError> errors;
  final bool isSaving;
  final bool isError;
  final MemberModel? saved;

  AdminMemberFormState copyWith({
    MemberModel? original,
    int? suggestedOrder,
    bool? isLoading,
    bool? isLoadError,
    bool? isNotFound,
    Map<AdminMemberField, FormFieldError>? errors,
    bool? isSaving,
    bool? isError,
    MemberModel? saved,
  }) => AdminMemberFormState(
    original: original ?? this.original,
    suggestedOrder: suggestedOrder ?? this.suggestedOrder,
    isLoading: isLoading ?? this.isLoading,
    isLoadError: isLoadError ?? this.isLoadError,
    isNotFound: isNotFound ?? this.isNotFound,
    errors: errors ?? this.errors,
    isSaving: isSaving ?? this.isSaving,
    isError: isError ?? this.isError,
    saved: saved ?? this.saved,
  );

  @override
  List<Object?> get props => [
    original,
    suggestedOrder,
    isLoading,
    isLoadError,
    isNotFound,
    errors,
    isSaving,
    isError,
    saved,
  ];
}
