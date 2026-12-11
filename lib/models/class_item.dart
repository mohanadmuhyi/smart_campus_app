import 'package:hive/hive.dart';
part 'class_item.g.dart';

@HiveType(typeId: 1)
class ClassItem {
  @HiveField(0)
  final String course;
  @HiveField(1)
  final String day;
  @HiveField(2)
  final String time;
  @HiveField(3)
  final String room;
  ClassItem({required this.course, required this.day, required this.time, required this.room});
}
