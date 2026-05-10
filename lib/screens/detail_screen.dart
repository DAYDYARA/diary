import 'package:flutter/material.dart';
import '../models/diary.dart';
import '../services/hive_service.dart';
import 'add_screen.dart';
import 'dart:io';
import 'package:intl/intl.dart';

class DetailScreen extends StatelessWidget {
  final int index;
  final Diary diary;

  DetailScreen({required this.index, required this.diary});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Detail"),
        actions: [
          IconButton(
            icon: Icon(Icons.delete),
            onPressed: () {
              HiveService.delete(index);
              Navigator.pop(context);
            },
          ),
          IconButton(
            icon: Icon(Icons.edit),
            onPressed: () async {
              await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) =>
                      AddScreen(edit: diary, index: index),
                ),
              );
              Navigator.pop(context);
            },
          )
        ],
      ),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: ListView(
          children: [
            Text(
              diary.title,
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
            ),
            SizedBox(height: 5),
            Text(
              DateFormat('dd MMM yyyy')
                  .format(DateTime.parse(diary.date)),
            ),
            SizedBox(height: 10),
            if (diary.image != null)
              Image.file(File(diary.image!)),
            SizedBox(height: 10),
            Text(diary.text),
          ],
        ),
      ),
    );
  }
}