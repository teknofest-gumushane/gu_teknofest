import 'package:equatable/equatable.dart';
import 'package:tf_data/tf_data.dart';

/// Ekibimiz bölümünün durumu.
final class TeamState extends Equatable {
  /// Ekip durumunu oluşturur.
  const TeamState({
    this.members = const [],
    this.isFetching = false,
    this.isError = false,
  });

  /// Gösterilecek aktif üyeler (`displayOrder` sırasıyla).
  final List<MemberModel> members;

  /// Veri okuma sürüyor mu.
  final bool isFetching;

  /// Son okuma hata mı döndü.
  final bool isError;

  @override
  List<Object?> get props => [members, isFetching, isError];

  /// Verilen alanları değişmiş kopya döner.
  TeamState copyWith({
    List<MemberModel>? members,
    bool? isFetching,
    bool? isError,
  }) => TeamState(
    members: members ?? this.members,
    isFetching: isFetching ?? this.isFetching,
    isError: isError ?? this.isError,
  );
}
