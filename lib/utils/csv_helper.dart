import 'package:csv/csv.dart';
import 'package:luckify/models/student_model.dart';

List<StudentModel> parseCsv(String csvContent) {
  final rows = const CsvToListConverter().convert(csvContent, eol: '\n');
  final students = <StudentModel>[];

  for (int i = 1; i < rows.length; i++) {
    final row = rows[i];
    if (row.length < 5) continue;
    students.add(StudentModel(
      id: row[0].toString(),
      name: row[1].toString(),
      center: row[2].toString(),
      course: row[3].toString(),
      category: row[4].toString(),
    ));
  }
  return students;
}