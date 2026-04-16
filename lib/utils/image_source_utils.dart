import 'dart:convert';
import 'dart:typed_data';

bool isDataImageUri(String source) {
  return source.trimLeft().startsWith('data:image');
}

Uint8List? decodeDataImageUri(String source) {
  final String normalized = source.trim();
  if (!isDataImageUri(normalized)) {
    return null;
  }

  final int commaIndex = normalized.indexOf(',');
  if (commaIndex == -1 || commaIndex == normalized.length - 1) {
    return null;
  }

  try {
    final String payload = normalized.substring(commaIndex + 1);
    return base64Decode(payload);
  } catch (_) {
    return null;
  }
}

String buildDataImageUri(Uint8List bytes, {String mimeType = 'image/jpeg'}) {
  return 'data:$mimeType;base64,${base64Encode(bytes)}';
}
