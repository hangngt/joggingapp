import 'package:flutter/material.dart';
import 'package:joggapp/core/color.dart';

class DayItem extends StatelessWidget {
  // const DayItem({super.key});
  final DateTime day;
  final bool isActive;
  final bool isCurrentMonth;

  const DayItem({
    super.key,
    required this.day,
    required this.isActive,
    required this.isCurrentMonth,
  });

  @override
  Widget build(BuildContext context) {
    const dayNames = ["Mon", "Tue", "Wed", "Thu", "Fri", "Sat", "Sun"];
    return Column(
      children: [
        const SizedBox(height: 10),
        Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: isActive ? TColor.calendaritem : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            border:
                isActive
                    ? null
                    : Border.all(color: Colors.grey[300]!, width: 1),
          ),
          child: Column(
            children: [
              Text(
                dayNames[day.weekday - 1],
                style: TextStyle(
                  color:
                      isCurrentMonth
                          ? const Color.fromARGB(255, 100, 73, 73)
                          : Colors.grey[400],
                  fontSize: 12,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                day.day.toString(),
                style: TextStyle(
                  color:
                      isActive
                          ? TColor.textcolor
                          : isCurrentMonth
                          ? Colors.black
                          : Colors.grey,
                  fontWeight: isActive ? FontWeight.w900 : FontWeight.normal,
                  fontSize: 17,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
