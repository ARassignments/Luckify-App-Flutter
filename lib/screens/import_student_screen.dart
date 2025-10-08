import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';
import '../models/student_model.dart';
import '../utils/hive_boxes.dart';

class ImportCSVScreen extends StatefulWidget {
  const ImportCSVScreen({super.key});

  @override
  State<ImportCSVScreen> createState() => _ImportCSVScreenState();
}

class _ImportCSVScreenState extends State<ImportCSVScreen> {
  String? selectedCategory;

  Future<void> importCSV() async {
    if (selectedCategory == null) return;

    final result = await FilePicker.platform.pickFiles(
      withData: true,
      type: FileType.custom,
      allowedExtensions: ['csv'],
    );
    if (result == null) return;

    final bytes = result.files.first.bytes;
    if (bytes == null) return;

    final csvStr = utf8.decode(bytes);
    final csvTable = const CsvToListConverter().convert(csvStr, eol: '\n');
    print('Full CSV Table:');
    print(csvTable);
    // Skip header
    final students = csvTable
        .skip(1)
        .map((row) {
          return StudentModel(
            id: row[0].toString(),
            name: row[1].toString(),
            center: row[2].toString(),
            course: row[3].toString(),
            category: row[4].toString().trim(),

          );
        })
        .where((e) => e.category.trim().toLowerCase() == selectedCategory!.trim().toLowerCase())
        .toList();

    final box = HiveBoxes.getStudents();

    // Clear previous data for this category
    box.values
        .where((e) => e.category == selectedCategory)
        .toList()
        .forEach((e) => e.delete());

    for (var s in students) {
      box.add(s);
    }

    ScaffoldMessenger.of(
      context,
    ).showSnackBar(const SnackBar(content: Text('CSV Imported Successfully!')));
  }

  @override
  Widget build(BuildContext context) {
    final categories = HiveBoxes.getCategories().values.toList();

    return Scaffold(
      appBar: AppBar(title: const Text('Import CSV')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            DropdownButton<String>(
              value: selectedCategory,
              hint: const Text('Select Category'),
              items: categories
                  .map(
                    (cat) => DropdownMenuItem(
                      value: cat.name,
                      child: Text(cat.name),
                    ),
                  )
                  .toList(),
              onChanged: (v) => setState(() => selectedCategory = v),
            ),
            const SizedBox(height: 20),
            ElevatedButton.icon(
              icon: const Icon(Icons.upload),
              label: const Text('Import CSV'),
              onPressed: importCSV,
            ),
          ],
        ),
      ),
    );
  }
}
