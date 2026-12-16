/// The form edits the images of an item as one comma-separated text.
List<String> parseImageUrls(String text) => text
    .split(',')
    .map((url) => url.trim())
    .where((url) => url.isNotEmpty)
    .toList();
