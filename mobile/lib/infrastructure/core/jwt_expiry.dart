import 'dart:convert';

DateTime? readJwtExpiry(String token) {
  final List<String> segments = token.split('.');
  if (segments.length != 3) {
    return null;
  }
  try {
    final String payload = utf8.decode(
      base64Url.decode(base64Url.normalize(segments[1])),
    );
    final Object? expiry = (jsonDecode(payload) as Map<String, dynamic>)['exp'];
    return expiry is num
        ? DateTime.fromMillisecondsSinceEpoch(
            (expiry * 1000).round(),
            isUtc: true,
          )
        : null;
  } on FormatException {
    return null;
  } on TypeError {
    return null;
  }
}
