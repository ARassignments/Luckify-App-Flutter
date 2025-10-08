import 'package:hive/hive.dart';
part 'student_model.g.dart';

@HiveType(typeId: 1)
class StudentModel extends HiveObject {
  @HiveField(0)
  String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  String center;

  @HiveField(3)
  String course;

  @HiveField(4)
  String category;

  @HiveField(5)
  bool isWinner;

  StudentModel({
    required this.id,
    required this.name,
    required this.center,
    required this.course,
    required this.category,
    this.isWinner = false,
  });
}