import 'package:hive/hive.dart';
import '../models/diary.dart';

class HiveService {
  static final box = Hive.box('diaryBox');

  static List<Diary> getAll() {
    return box.values
        .map((e) => Diary.fromMap(Map<String, dynamic>.from(e)))
        .toList();
  }

  static void add(Diary d) {
    box.add(d.toMap());
  }

  static void delete(int index) {
    box.deleteAt(index);
  }

  static void update(int index, Diary d) {
    box.putAt(index, d.toMap());
  }
}