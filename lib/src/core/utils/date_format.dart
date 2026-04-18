import 'package:intl/intl.dart';

String formatDateTime(DateTime? dateTime) {
  if (dateTime == null) return 'No deadline';
  return DateFormat('EEE, MMM d • HH:mm').format(dateTime);
}

String formatShortDate(DateTime dateTime) {
  return DateFormat('MMM d').format(dateTime);
}
