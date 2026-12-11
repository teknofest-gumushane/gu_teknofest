import 'package:tf_data/src/core/app_clock.dart';
import 'package:tf_data/src/core/firebase_result.dart';
import 'package:tf_data/src/core/firestore_error.dart';
import 'package:tf_data/src/models/project_model.dart';
import 'package:tf_data/src/repositories/mock_collection.dart';
import 'package:tf_data/src/repositories/mock_data_source.dart';
import 'package:tf_data/src/repositories/project_repository.dart';
import 'package:tf_data/src/repositories/repository_helpers.dart';

/// [ProjectRepository]'nin sahte uygulaması: `projects.json` okur, yazmalar bellekte
/// kalır.
final class MockProjectRepository implements ProjectRepository {
  /// Sahte repository oluşturur.
  MockProjectRepository(
    MockDataSource source, {
    AppClock clock = const SystemAppClock(),
  }) : _items = MockCollection<ProjectModel>(
         source: source,
         asset: asset,
         idPrefix: 'proje',
         clock: clock,
         parse: (json, id) => ProjectModel.fromJson(json, id: id),
         idOf: (item) => item.id,
         stamp:
             (
               item, {
               id,
               createdAt,
               updatedAt,
               isDeleted,
               deletedAt,
               deletedBy,
               clearDeletion = false,
             }) => item.copyWith(
               id: id,
               createdAt: createdAt,
               updatedAt: updatedAt,
               isDeleted: isDeleted,
               deletedAt: deletedAt,
               deletedBy: deletedBy,
               clearDeletion: clearDeletion,
             ),
       );

  /// Sahte veri dosyasının adı.
  static const String asset = 'projects';

  /// Canlı projelerin sırası: `displayOrder` artan, eşitse `name` artan.
  static int compare(ProjectModel a, ProjectModel b) {
    final byOrder = a.displayOrder.compareTo(b.displayOrder);
    return byOrder != 0 ? byOrder : a.name.compareTo(b.name);
  }

  final MockCollection<ProjectModel> _items;

  @override
  Future<FirestoreResult<List<ProjectModel>>> fetchProjects() =>
      _items.guard(() async {
        final items = await _items.live();
        return items..sort(compare);
      });

  @override
  Future<FirestoreResult<List<ProjectModel>>> fetchDeletedProjects() =>
      _items.guard(_items.deleted);

  @override
  Future<FirestoreResult<ProjectModel>> saveProject(ProjectModel item) async {
    final saved = await _items.save(item);
    return saved == null
        ? const FirebaseFailure(FirestoreError.notFound)
        : FirebaseSuccess(saved);
  }

  @override
  String newProjectId() => _items.newId();

  @override
  Future<FirestoreResult<ProjectModel>> createProject(ProjectModel item) async {
    if (RepositoryHelpers.rejectInvalidIds<ProjectModel>({'id': item.id})
        case final rejected?) {
      return rejected;
    }
    final created = await _items.create(item);
    return created == null
        ? const FirebaseFailure(FirestoreError.alreadyExists)
        : FirebaseSuccess(created);
  }

  @override
  Future<FirestoreResult<void>> softDeleteProject(String id) =>
      _setDeleted(id, deleted: true);

  @override
  Future<FirestoreResult<void>> restoreProject(String id) =>
      _setDeleted(id, deleted: false);

  Future<FirestoreResult<void>> _setDeleted(
    String id, {
    required bool deleted,
  }) async => await _items.setDeleted(id, deleted: deleted)
      ? const FirebaseSuccess(null)
      : const FirebaseFailure(FirestoreError.notFound);
}
