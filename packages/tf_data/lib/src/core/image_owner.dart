import 'package:equatable/equatable.dart';
import 'package:tf_data/src/constants/firestore_collections.dart';
import 'package:tf_data/src/constants/storage_paths.dart';

/// Görselin ait olduğu kayıt türü; her tür bir Storage köküne karşılık gelir.
enum ImageOwnerKind {
  /// Kulüp logosu (`club/main/…`).
  clubLogo,

  /// Proje görseli (`projects/{id}/…`).
  project,

  /// Etkinlik görseli (`events/{id}/…`).
  event,

  /// Üye fotoğrafı (`members/{id}/…`).
  member,

  /// Galeri görseli (`gallery/{id}/…`).
  gallery,
}

/// Bir görselin ait olduğu kayıt: Storage kökü + kimlik (D-46).
final class ImageOwner extends Equatable {
  /// Kulüp logosu; kimlik daima [FirestoreCollections.clubInfoDoc].
  const ImageOwner.clubLogo()
    : kind = ImageOwnerKind.clubLogo,
      id = FirestoreCollections.clubInfoDoc;

  /// [id] projesinin görseli.
  const ImageOwner.project(this.id) : kind = ImageOwnerKind.project;

  /// [id] etkinliğinin görseli.
  const ImageOwner.event(this.id) : kind = ImageOwnerKind.event;

  /// [id] üyesinin fotoğrafı.
  const ImageOwner.member(this.id) : kind = ImageOwnerKind.member;

  /// [id] galeri kaydının görseli.
  const ImageOwner.gallery(this.id) : kind = ImageOwnerKind.gallery;

  /// Kayıt türü (Storage kökü).
  final ImageOwnerKind kind;

  /// Kaydın kimliği.
  final String id;

  /// StoragePaths üreticisiyle tam yol; geçersiz kimlik ya da adda
  /// ArgumentError.
  String pathFor(String fileName) => switch (kind) {
    ImageOwnerKind.clubLogo => StoragePaths.clubLogo(fileName),
    ImageOwnerKind.project => StoragePaths.projectImage(id, fileName),
    ImageOwnerKind.event => StoragePaths.eventImage(id, fileName),
    ImageOwnerKind.member => StoragePaths.memberPhoto(id, fileName),
    ImageOwnerKind.gallery => StoragePaths.galleryImage(id, fileName),
  };

  /// [path] bu kaydın görsel yolu mu (StoragePaths.is*; fırlatmaz).
  bool owns(String path) => switch (kind) {
    ImageOwnerKind.clubLogo => StoragePaths.isClubLogo(path),
    ImageOwnerKind.project => StoragePaths.isProjectImage(path, id),
    ImageOwnerKind.event => StoragePaths.isEventImage(path, id),
    ImageOwnerKind.member => StoragePaths.isMemberPhoto(path, id),
    ImageOwnerKind.gallery => StoragePaths.isGalleryImage(path, id),
  };

  @override
  List<Object?> get props => [kind, id];
}
