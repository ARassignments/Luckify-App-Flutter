import 'package:hive/hive.dart';
import '/models/student_model.dart';
import '/models/category_model.dart';

class HiveBoxes {
  static Box<CategoryModel> getCategories() =>
      Hive.box<CategoryModel>('categories');
  static Box<StudentModel> getStudents() =>
      Hive.box<StudentModel>('students');
}
