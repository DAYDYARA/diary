import 'package:flutter/material.dart';
import '../models/diary.dart';
import '../services/hive_service.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:io';

class AddScreen extends StatefulWidget {
  final Diary? edit;
  final int? index;

  AddScreen({this.edit, this.index});

  @override
  _AddScreenState createState() => _AddScreenState();
}

class _AddScreenState extends State<AddScreen> {
  TextEditingController titleController = TextEditingController();
  TextEditingController controller = TextEditingController();

  DateTime selectedDate = DateTime.now();
  File? image;
  String mood = "😐";

  @override
  void initState() {
    super.initState();

    if (widget.edit != null) {
      titleController.text = widget.edit!.title;
      controller.text = widget.edit!.text;
      selectedDate = DateTime.parse(widget.edit!.date);
      mood = widget.edit!.mood;

      if (widget.edit!.image != null) {
        image = File(widget.edit!.image!);
      }
    }
  }

  void pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: selectedDate,
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() => selectedDate = picked);
    }
  }

  Future pickImage() async {
    try {
      final picked = await ImagePicker().pickImage(
        source: ImageSource.gallery,
        imageQuality: 70,
      );

      if (picked != null) {
        setState(() => image = File(picked.path));
      }
    } catch (e) {
      print("ERROR IMAGE: $e");
    }
  }

  void save() {
    final date = selectedDate.toIso8601String();

    final newDiary = Diary(
      titleController.text,
      controller.text,
      date,
      image?.path,
      mood,
    );

    if (widget.edit != null) {
      HiveService.update(widget.index!, newDiary);
    } else {
      HiveService.add(newDiary);
    }

    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text("Tambah Diary")),
      body: Padding(
        padding: EdgeInsets.all(16),
        child: ListView(
          children: [
            TextField(
              controller: titleController,
              decoration: InputDecoration(
                labelText: "Judul",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),

            TextField(
              controller: controller,
              maxLines: 5,
              decoration: InputDecoration(
                labelText: "Isi Diary",
                border: OutlineInputBorder(),
              ),
            ),
            SizedBox(height: 10),

            TextButton(
              onPressed: pickDate,
              child: Text(
                "Tanggal: ${DateFormat('dd MMM yyyy').format(selectedDate)}",
              ),
            ),

            SizedBox(height: 10),

            // 😊 MOOD PICKER
            Wrap(
              spacing: 10,
              children: ["😄", "😐", "😢", "😡", "😍"].map((m) {
                return GestureDetector(
                  onTap: () => setState(() => mood = m),
                  child: Container(
                    padding: EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: mood == m ? Colors.blue : Colors.grey[200],
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(m, style: TextStyle(fontSize: 20)),
                  ),
                );
              }).toList(),
            ),

            SizedBox(height: 10),

            image != null
                ? Image.file(image!, height: 150)
                : Text("Belum ada foto"),

            ElevatedButton(
              onPressed: pickImage,
              child: Text("Tambah Foto"),
            ),

            SizedBox(height: 20),

            ElevatedButton(
              onPressed: save,
              child: Text("Simpan"),
            ),
          ],
        ),
      ),
    );
  }
}