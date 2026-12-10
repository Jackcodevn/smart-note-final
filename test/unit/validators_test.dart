import 'package:flutter_test/flutter_test.dart';
import 'package:smart_notes/core/utils/validators.dart';
import 'package:smart_notes/data/models/attachment.dart';

void main() {
  group('Validators', () {
    test('email', () {
      expect(Validators.email(''), 'Enter your email');
      expect(Validators.email('jack@'), 'Enter a valid email address');
      expect(Validators.email(' jack@tdtu.edu.vn '), isNull);
    });

    test('password confirmation must match', () {
      final confirm = Validators.confirm(() => 'secret1');
      expect(confirm('secret2'), 'Passwords do not match');
      expect(confirm('secret1'), isNull);
      expect(Validators.password('12345'), isNotNull);
    });

    test('note password needs at least 4 characters', () {
      expect(Validators.notePassword('abc'), isNotNull);
      expect(Validators.notePassword('abcd'), isNull);
    });
  });

  group('AttachmentRules', () {
    test('detects kind from the extension', () {
      expect(AttachmentRules.kindOf('photo.JPG'), AttachmentKind.image);
      expect(AttachmentRules.kindOf('clip.mp4'), AttachmentKind.video);
      expect(AttachmentRules.kindOf('report.pdf'), AttachmentKind.file);
      expect(AttachmentRules.kindOf('virus.exe'), isNull);
    });

    test('rejects unsupported types, empty and oversized files', () {
      expect(AttachmentRules.validate('virus.exe', 100), contains('unsupported'));
      expect(AttachmentRules.validate('a.png', 0), contains('empty'));
      expect(AttachmentRules.validate('a.png', AttachmentRules.maxImageBytes + 1), contains('larger'));
      expect(AttachmentRules.validate('a.png', 1024), isNull);
    });

    test('avatar must be a small image', () {
      expect(AttachmentRules.validateAvatar('me.gif', 10), isNotNull);
      expect(AttachmentRules.validateAvatar('me.png', 3 * 1024 * 1024), isNotNull);
      expect(AttachmentRules.validateAvatar('me.webp', 1024), isNull);
    });
  });
}
