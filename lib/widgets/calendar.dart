import 'package:flutter/material.dart';
import 'package:joggapp/widgets/dayitem.dart';

class Calendar extends StatelessWidget {
  const Calendar({super.key});

  @override
  Widget build(BuildContext context) {
    final date = DateTime.now();
    final startweek = date.subtract(Duration(days: date.weekday - 1));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          _getMonth(date),
          style: const TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: List.generate(7, (index) {
            final currentday = startweek.add(Duration(days: index));
            final isActive = _isSameday(currentday, date);
            final isCurrentmonth = currentday.month == date.month;

            return DayItem(
              day: currentday,
              isActive: isActive,
              isCurrentMonth: isCurrentmonth,
            );
          }),
        ),
      ],
    );
  }

  String _getMonth(DateTime date) {
    const months = [
      'January',
      'February',
      'March',
      'April',
      'May',
      'June',
      'July',
      'August',
      'September',
      'October',
      'November',
      'December',
    ];
    return '${months[date.month - 1]} ${date.year}';
  }

  bool _isSameday(DateTime date1, DateTime date2) {
    return date1.year == date2.year &&
        date1.month == date2.month &&
        date1.day == date2.day;
  }
}
