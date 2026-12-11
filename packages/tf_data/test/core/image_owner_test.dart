import 'package:flutter_test/flutter_test.dart';
import 'package:tf_data/tf_data.dart';

const _file = '20261008T201501Z_3f9a1c2b7d4e5f60.jpg';

void main() {
  group('ImageOwner.pathFor', () {
    test('beş kurucu StoragePaths üreticileriyle aynı yolu verir', () {
      expect(
        const ImageOwner.clubLogo().pathFor(_file),
        StoragePaths.clubLogo(_file),
      );
      expect(
        const ImageOwner.project('p1').pathFor(_file),
        StoragePaths.projectImage('p1', _file),
      );
      expect(
        const ImageOwner.event('e1').pathFor(_file),
        StoragePaths.eventImage('e1', _file),
      );
      expect(
        const ImageOwner.member('m1').pathFor(_file),
        StoragePaths.memberPhoto('m1', _file),
      );
      expect(
        const ImageOwner.gallery('g1').pathFor(_file),
        StoragePaths.galleryImage('g1', _file),
      );
    });

    test("clubLogo kimliği 'main'", () {
      expect(const ImageOwner.clubLogo().id, 'main');
      expect(const ImageOwner.clubLogo().kind, ImageOwnerKind.clubLogo);
    });

    test('boş ya da / içeren kimlikte ArgumentError', () {
      expect(
        () => const ImageOwner.project('').pathFor(_file),
        throwsArgumentError,
      );
      expect(
        () => const ImageOwner.gallery('a/b').pathFor(_file),
        throwsArgumentError,
      );
    });
  });

  group('ImageOwner.owns', () {
    test('doğru kökte ve kimlikte true', () {
      expect(
        const ImageOwner.clubLogo().owns(StoragePaths.clubLogo(_file)),
        isTrue,
      );
      expect(
        const ImageOwner.project('p1').owns(
          StoragePaths.projectImage('p1', _file),
        ),
        isTrue,
      );
      expect(
        const ImageOwner.event('e1').owns(StoragePaths.eventImage('e1', _file)),
        isTrue,
      );
      expect(
        const ImageOwner.member('m1').owns(
          StoragePaths.memberPhoto('m1', _file),
        ),
        isTrue,
      );
      expect(
        const ImageOwner.gallery('g1').owns(
          StoragePaths.galleryImage('g1', _file),
        ),
        isTrue,
      );
    });

    test('başka kimlikte ya da kökte false', () {
      expect(
        const ImageOwner.project('p1').owns(
          StoragePaths.projectImage('p2', _file),
        ),
        isFalse,
      );
      expect(
        const ImageOwner.gallery('g1')
            .owns(StoragePaths.eventImage('g1', _file)),
        isFalse,
      );
    });
  });

  test('eşitlik tür ve kimliğe göre (props)', () {
    expect(const ImageOwner.project('x'), const ImageOwner.project('x'));
    expect(
      const ImageOwner.project('x'),
      isNot(const ImageOwner.event('x')),
    );
    expect(
      const ImageOwner.project('x'),
      isNot(const ImageOwner.project('y')),
    );
    expect(const ImageOwner.member('m1').props, [ImageOwnerKind.member, 'm1']);
  });
}
