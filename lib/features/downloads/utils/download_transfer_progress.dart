/// A transfer can reach its estimated byte total before the final file exists.
/// The downloader's completion event remains the only terminal transition.
({int totalBytes, double fraction}) activeTransferProgress({
  required int receivedBytes,
  required int? totalBytes,
  required bool estimated,
}) {
  final total = totalBytes ?? 0;
  if (total <= 0 || (estimated && total <= receivedBytes)) {
    return (totalBytes: 0, fraction: 0);
  }
  return (
    totalBytes: total,
    fraction: (receivedBytes / total).clamp(0.0, 0.99).toDouble(),
  );
}

bool hasCompleteDownloadFile({
  required int fileSize,
  required int? expectedBytes,
  required bool estimated,
}) =>
    fileSize > 0 &&
    (estimated || expectedBytes == null || fileSize >= expectedBytes);
