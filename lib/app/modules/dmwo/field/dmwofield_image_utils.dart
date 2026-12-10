import 'dart:io';

import 'package:ministry_of_minority_affairs/app/utils/network_constants.dart';

bool isLocalDmwoImagePath(String value) {
  if (value.startsWith('file://') || File(value).existsSync()) return true;
  return value.startsWith('/data/') ||
      value.startsWith('/storage/') ||
      value.startsWith('/var/mobile/') ||
      value.startsWith('/private/var/mobile/');
}

File dmwoImageFile(String source) =>
    source.startsWith('file://')
        ? File.fromUri(Uri.parse(source))
        : File(source);

String dmwoImageUrl(String source) {
  final uri = Uri.tryParse(source);
  if (uri != null && (uri.scheme == 'http' || uri.scheme == 'https')) {
    return source;
  }
  return Uri.parse(NetworkConstants.baseUrl).resolve(source).toString();
}
