import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:mad_mini_project/utils/image_source_utils.dart';

void main() {
  group('image_source_utils', () {
    test('buildDataImageUri and decodeDataImageUri round-trip bytes', () {
      final Uint8List bytes = Uint8List.fromList(<int>[1, 2, 3, 4, 5, 255]);

      final String uri = buildDataImageUri(bytes);
      final Uint8List? decoded = decodeDataImageUri(uri);

      expect(isDataImageUri(uri), isTrue);
      expect(decoded, isNotNull);
      expect(decoded, orderedEquals(bytes));
    });

    test('decodeDataImageUri returns null for non-data URI input', () {
      final Uint8List? decoded = decodeDataImageUri(
        'https://example.com/a.jpg',
      );

      expect(isDataImageUri('https://example.com/a.jpg'), isFalse);
      expect(decoded, isNull);
    });

    test('decodeDataImageUri returns null for malformed payload', () {
      final Uint8List? decoded = decodeDataImageUri(
        'data:image/jpeg;base64,%%%',
      );

      expect(decoded, isNull);
    });
  });
}
