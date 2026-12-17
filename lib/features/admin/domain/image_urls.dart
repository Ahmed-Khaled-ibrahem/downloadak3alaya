final _separator = RegExp(r'\s*[,\n]\s*(?=https?://)', caseSensitive: false);
final _webAddress = RegExp(r'^https?://\S+$', caseSensitive: false);

/// The form edits the images of an item as one comma-separated text.
///
/// Only a comma in front of the next link separates two links, because a link
/// can contain commas itself.
List<String> parseImageUrls(String text) => text
    .split(_separator)
    // A comma left over at the start or the end.
    .map((url) => url.replaceAll(RegExp(r'^[\s,]+|[\s,]+$'), ''))
    .where((url) => url.isNotEmpty)
    .toList();

bool isImageUrl(String text) => _webAddress.hasMatch(text);
