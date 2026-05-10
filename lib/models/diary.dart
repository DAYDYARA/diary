class Diary {
  String title;
  String text;
  String date;
  String? image;
  String mood;

  Diary(this.title, this.text, this.date, this.image, this.mood);

  Map<String, dynamic> toMap() => {
        'title': title,
        'text': text,
        'date': date,
        'image': image,
        'mood': mood,
      };

  factory Diary.fromMap(Map<String, dynamic> map) {
    return Diary(
      map['title'] ?? '',
      map['text'] ?? '',
      map['date'] ?? '',
      map['image'],
      map['mood'] ?? '😐',
    );
  }
}