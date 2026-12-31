import 'package:flutter_test/flutter_test.dart';

import 'package:chanolite/utils/archive_parts.dart';

void main() {
  group('archive_parts', () {
    test('detects split archive part URLs', () {
      expect(isSplitArchiveUrl('https://storage.chanomhub.com/public/game.7z.001'), isTrue);
      expect(isSplitArchiveUrl('https://storage.chanomhub.com/public/game.zip.003?x=1'), isTrue);
      expect(isSplitArchiveUrl('https://storage.chanomhub.com/public/game.7z'), isFalse);
      expect(isSplitArchiveUrl('https://storage.chanomhub.com/public/game.exe'), isFalse);
    });

    test('derives the archive base name from a part URL', () {
      expect(
        archiveBaseNameFromPartUrl(
            'https://storage.chanomhub.com/public/slug/RJ01657059.7z.002'),
        'RJ01657059.7z',
      );
      expect(
        archiveBaseNameFromPartUrl('https://x.test/Game%20Name.zip.001'),
        'Game Name.zip',
      );
      expect(archiveBaseNameFromPartUrl('https://x.test/Game.7z'), isNull);
    });

    test('fileNameFromUrl decodes the last path segment', () {
      expect(fileNameFromUrl('https://x.test/a/Game%20v1.2.7z.001'), 'Game v1.2.7z.001');
      expect(fileNameFromUrl('https://x.test/'), 'download');
    });
  });
}
