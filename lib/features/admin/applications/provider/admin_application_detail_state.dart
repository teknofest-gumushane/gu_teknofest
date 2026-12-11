import 'package:equatable/equatable.dart';
import 'package:tf_data/tf_data.dart';

/// Admin başvuru ayrıntı sayfasının durumu.
final class AdminApplicationDetailState extends Equatable {
  /// Ayrıntı durumunu oluşturur.
  const AdminApplicationDetailState({
    this.application,
    this.isDeleted = false,
    this.isLoading = false,
    this.isLoadError = false,
    this.isNotFound = false,
  });

  /// Bulunan başvuru kaydı; yoksa `null`.
  final JoinApplicationModel? application;

  /// Kayıt silinenler listesinden bulunduysa `true`.
  final bool isDeleted;

  /// Kayıt okunuyor mu.
  final bool isLoading;

  /// Okuma hata verdi mi.
  final bool isLoadError;

  /// Kayıt ne canlı ne silinmiş listede bulunamadıysa `true`.
  final bool isNotFound;

  /// Verilen alanları güncellenmiş yeni kopya döner.
  AdminApplicationDetailState copyWith({
    JoinApplicationModel? application,
    bool clearApplication = false,
    bool? isDeleted,
    bool? isLoading,
    bool? isLoadError,
    bool? isNotFound,
  }) => AdminApplicationDetailState(
    application: clearApplication ? null : (application ?? this.application),
    isDeleted: isDeleted ?? this.isDeleted,
    isLoading: isLoading ?? this.isLoading,
    isLoadError: isLoadError ?? this.isLoadError,
    isNotFound: isNotFound ?? this.isNotFound,
  );

  @override
  List<Object?> get props => [
    application,
    isDeleted,
    isLoading,
    isLoadError,
    isNotFound,
  ];
}
