import 'package:intl/intl.dart';
import 'package:shonenx/features/history/domain/models/history_entry.dart';

String formatContinueItemCode(HistoryEntry entry, bool isWatching) {
  final numStr = entry.itemNumber % 1 == 0
      ? entry.itemNumber.toInt().toString()
      : entry.itemNumber.toString();
  return isWatching ? 'EP $numStr' : 'CH $numStr';
}

String? formatContinueStatusMicroLabel({
  required HistoryEntry entry,
  required bool isWatching,
  required double progressRatio,
  required bool isCompleted,
}) {
  if (entry.total <= 0) return null;
  if (isCompleted) return 'DONE';
  if (isWatching) {
    final remainingMs = (entry.total - entry.progress).clamp(0, entry.total);
    final remaining = Duration(milliseconds: remainingMs);
    final hours = remaining.inHours;
    final mins = remaining.inMinutes % 60;
    final secs = remaining.inSeconds % 60;
    if (hours > 0) return '${hours}h ${mins}m left';
    if (mins > 0) return '${mins}m left';
    if (secs > 0) return '${secs}s left';
  } else {
    return 'p. ${entry.progress}/${entry.total}';
  }
  final pct = (progressRatio * 100).round();
  return '$pct%';
}

String formatContinueRelativeTime(DateTime dateTime) {
  final diff = DateTime.now().difference(dateTime);
  if (diff.inMinutes < 1) return 'Just now';
  if (diff.inMinutes < 60) return '${diff.inMinutes}m ago';
  if (diff.inHours < 24) return '${diff.inHours}h ago';
  if (diff.inDays == 1) return 'Yesterday';
  if (diff.inDays < 7) return '${diff.inDays}d ago';
  return DateFormat.MMMd().format(dateTime);
}
