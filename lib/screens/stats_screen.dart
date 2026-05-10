import 'package:flutter/material.dart';
import '../services/hive_service.dart';
import '../models/diary.dart';

class StatsScreen extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    List<Diary> diaries = HiveService.getAll();

    Map<String, int> moodCount = {};

    for (var d in diaries) {
      moodCount[d.mood] = (moodCount[d.mood] ?? 0) + 1;
    }

    return Scaffold(
      appBar: AppBar(title: Text("Statistik Mood")),
      body: ListView(
        children: moodCount.entries.map((e) {
          return ListTile(
            title: Text(e.key, style: TextStyle(fontSize: 20)),
            trailing: Text("${e.value}x"),
          );
        }).toList(),
      ),
    );
  }
}