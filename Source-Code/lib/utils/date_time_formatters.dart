import 'package:intl/intl.dart';

abstract final class DateTimeFormatters {
  static String formatJourneyDeparture(DateTime dateTime) =>
      DateFormat('EEE, d MMM yyyy - h:mm a').format(dateTime);

  static String formatDepartureDate(DateTime dateTime) =>
      DateFormat('EEE, d MMM yyyy').format(dateTime);

  static String formatDepartureTime(DateTime dateTime) =>
      DateFormat('h:mm a').format(dateTime);
}
