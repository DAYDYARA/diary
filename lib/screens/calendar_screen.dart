import 'package:flutter/material.dart';
import 'package:table_calendar/table_calendar.dart';
import '../services/hive_service.dart';
import '../models/diary.dart';
import 'package:intl/intl.dart';

class CalendarScreen extends StatefulWidget {
  @override
  _CalendarScreenState createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  DateTime selectedDay = DateTime.now();
  List<Diary> diaries = [];

  @override
  void initState() {
    super.initState();
    diaries = HiveService.getAll();
  }

  List<Diary> getDayDiary(DateTime day) {
    return diaries.where((d) {
      final dDate = DateTime.parse(d.date);
      return dDate.year == day.year &&
          dDate.month == day.month &&
          dDate.day == day.day;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    final todayDiary = getDayDiary(selectedDay);

    return Scaffold(
      appBar: AppBar(title: Text("Calendar")),
      body: Column(
        children: [
          TableCalendar(
            firstDay: DateTime(2000),
            lastDay: DateTime(2100),
            focusedDay: selectedDay,
            selectedDayPredicate: (day) => isSameDay(day, selectedDay),
            onDaySelected: (sel, foc) {
              setState(() => selectedDay = sel);
            },
          ),

          Expanded(
            child: todayDiary.isEmpty
                ? Center(child: Text("Tidak ada diary"))
                : ListView(
                    children: todayDiary.map((d) {
                      return ListTile(
                        title: Text(d.title),
                        subtitle: Text(
                          "${d.mood} - ${DateFormat('dd MMM').format(DateTime.parse(d.date))}",
                        ),
                      );
                    }).toList(),
                  ),
          )
        ],
      ),
    );
  }
}