import 'package:intl/intl.dart';
import 'package:timeago/timeago.dart' as timeago;

class DateFormatter {
  DateFormatter._();
  static String format(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inDays < 7) {
      return timeago.format(dateTime, allowFromNow: true);
    }

    return DateFormat('MMM d, y').format(dateTime);
  }

  /// Always returns an absolute formatted date string.
  static String formatAbsolute(DateTime dateTime) {
    return DateFormat('MMMM d, y • h:mm a').format(dateTime);
  }
}