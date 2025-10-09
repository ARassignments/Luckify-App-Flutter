import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:csv/csv.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import '/components/appsnackbar.dart';
import '/components/not_found.dart';
import '/theme/theme.dart';
import '../models/student_model.dart';
import '../utils/hive_boxes.dart';

class ImportCSVScreen extends StatefulWidget {
  const ImportCSVScreen({super.key});

  @override
  State<ImportCSVScreen> createState() => _ImportCSVScreenState();
}

class _ImportCSVScreenState extends State<ImportCSVScreen> {
  String? selectedCategory;
  bool hasExistingData = false;
  bool _isImporting = false;
  List<StudentModel> categoryStudents = [];
  List<StudentModel> filteredStudents = []; // 👈 for search filter
  final TextEditingController _searchController = TextEditingController();

  Future<void> importCSV() async {
    if (selectedCategory == null) return;

    setState(() => _isImporting = true); // ⏳ Start loading

    try {
      final result = await FilePicker.platform.pickFiles(
        withData: true,
        type: FileType.custom,
        allowedExtensions: ['csv'],
      );
      if (result == null) {
        setState(() => _isImporting = false);
        return;
      }

      final bytes = result.files.first.bytes;
      if (bytes == null) {
        setState(() => _isImporting = false);
        return;
      }

      final csvStr = utf8.decode(bytes);
      final csvTable = const CsvToListConverter().convert(csvStr, eol: '\n');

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
          .where(
            (e) =>
                e.category.trim().toLowerCase() ==
                selectedCategory!.trim().toLowerCase(),
          )
          .toList();

      final box = HiveBoxes.getStudents();

      box.values
          .where((e) => e.category == selectedCategory)
          .toList()
          .forEach((e) => e.delete());

      for (var s in students) {
        box.add(s);
      }

      setState(() {
        hasExistingData = students.isNotEmpty;
        categoryStudents = students;
        filteredStudents = students;
        _searchController.clear();
      });

      AppSnackBar.show(
        context,
        message: hasExistingData
            ? 'CSV Reuploaded Successfully!'
            : 'CSV Imported Successfully!',
        type: AppSnackBarType.success,
      );
    } catch (e) {
      AppSnackBar.show(
        context,
        message: 'Failed to import CSV: $e',
        type: AppSnackBarType.error,
      );
    } finally {
      setState(() => _isImporting = false); // ✅ Stop loading always
    }
  }

  void _checkExistingData(String? category) {
    if (category == null) return;
    final box = HiveBoxes.getStudents();
    final filtered = box.values
        .where(
          (s) =>
              s.category.trim().toLowerCase() == category.trim().toLowerCase(),
        )
        .toList();

    setState(() {
      hasExistingData = filtered.isNotEmpty;
      categoryStudents = filtered;
      filteredStudents = filtered;
      _searchController.clear();
    });
  }

  Future<void> _deleteStudent(StudentModel student) async {
    await student.delete();
    setState(() {
      categoryStudents.remove(student);
      filteredStudents.remove(student);
      hasExistingData = categoryStudents.isNotEmpty;
    });

    AppSnackBar.show(
      context,
      message: 'Student "${student.name}" deleted successfully!',
      type: AppSnackBarType.success,
    );
  }

  void _filterStudents(String query) {
    final q = query.toLowerCase();
    setState(() {
      filteredStudents = categoryStudents.where((s) {
        return s.id.toLowerCase().contains(q) ||
            s.name.toLowerCase().contains(q) ||
            s.center.toLowerCase().contains(q) ||
            s.course.toLowerCase().contains(q);
      }).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    final categories = HiveBoxes.getCategories().values.toList();

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Students Import in CSV",
          style: AppTheme.textTitle(
            context,
          ).copyWith(fontSize: 20, fontFamily: AppFontFamily.poppinsLight),
        ),
        leading: IconButton(
          icon: const Icon(HugeIconsStroke.arrowLeft01, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                InputDecorator(
                  decoration: InputDecoration(
                    labelText: 'Select Category',
                    prefixIcon: const Padding(
                      padding: EdgeInsets.only(left: 16.0, right: 8.0),
                      child: Icon(HugeIconsSolid.catalogue),
                    ),
                    contentPadding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 4,
                    ),
                  ),
                  child: DropdownButtonHideUnderline(
                    child: DropdownButton<String>(
                      hint: const Text('Select Category'),
                      icon: const Icon(HugeIconsSolid.arrowDown01, size: 16),
                      style: AppInputDecoration.inputTextStyle(context),
                      isExpanded: true,
                      value: selectedCategory,
                      items: categories
                          .map(
                            (cat) => DropdownMenuItem(
                              value: cat.name,
                              child: Text(cat.name),
                            ),
                          )
                          .toList(),
                      onChanged: (v) {
                        setState(() {
                          selectedCategory = v;
                        });
                        _checkExistingData(v);
                      },
                    ),
                  ),
                ),
                const SizedBox(height: 16),
                FlatButton(
                  text: hasExistingData ? "Reupload CSV" : "Import CSV",
                  onPressed: _isImporting ? null : importCSV,
                  icon: HugeIconsSolid.upload02,
                  loading: _isImporting,
                  disabled: selectedCategory == null || _isImporting,
                ),
                const SizedBox(height: 16),
              ],
            ),
          ),

          if (selectedCategory != null) ...[
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 10),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    "Students in '$selectedCategory' Category",
                    style: AppTheme.textTitle(
                      context,
                    ).copyWith(fontSize: 16, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 10),

                  // 👇 Search bar
                  TextFormField(
                    controller: _searchController,
                    onChanged: _filterStudents,
                    autovalidateMode: AutovalidateMode.onUserInteraction,
                    decoration: InputDecoration(
                      labelText: 'Search Here',
                      hintText: 'Search by ID, Name, Center, or Course',
                      counter: const SizedBox.shrink(),
                      prefixIcon: Padding(
                        padding: const EdgeInsets.only(left: 16.0, right: 8.0),
                        child: Icon(HugeIconsSolid.search01),
                      ),
                      suffixIcon: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (_searchController.text.isNotEmpty)
                            Padding(
                              padding: const EdgeInsets.only(right: 8, left: 8),
                              child: IconButton(
                                icon: const Icon(HugeIconsStroke.cancel02),
                                onPressed: () {
                                  _searchController.clear();
                                  _filterStudents('');
                                },
                              ),
                            ),
                        ],
                      ),
                    ),
                    style: AppInputDecoration.inputTextStyle(context),
                    keyboardType: TextInputType.name,
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return null;
                      } else if (!RegExp(r'^[a-zA-Z0-9 ]+$').hasMatch(value)) {
                        return 'Must contain only letters or digits';
                      }
                      return null;
                    },
                    maxLength: 20,
                  ),
                  if (_searchController.text.trim().isNotEmpty) ...[
                    const SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        RichText(
                          textAlign: TextAlign.start,
                          text: TextSpan(
                            style: AppTheme.textSearchInfo(context),
                            children: [
                              const TextSpan(text: 'Result for "'),
                              TextSpan(
                                text: _searchController.text,
                                style: AppTheme.textSearchInfoLabeled(context),
                              ),
                              const TextSpan(text: '"'),
                            ],
                          ),
                        ),
                        RichText(
                          textAlign: TextAlign.end,
                          text: TextSpan(
                            style: AppTheme.textSearchInfoLabeled(context),
                            children: [
                              TextSpan(
                                text: filteredStudents.length.toString(),
                              ),
                              const TextSpan(text: ' found'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                  const SizedBox(height: 10),
                ],
              ),
            ),
            Expanded(
              child: filteredStudents.isEmpty
                  ? const Center(
                      child: NotFoundWidget(
                        title: 'No Students Found',
                        message: 'No students match your search.',
                      ),
                    )
                  : ListView.builder(
                      itemCount: filteredStudents.length,
                      itemBuilder: (context, index) {
                        final s = filteredStudents[index];
                        return Card(
                          elevation: 0,
                          margin: EdgeInsets.only(
                            left: 20,
                            right: 20,
                            top: index == 0 ? 0 : 2,
                            bottom: index == filteredStudents.length - 1
                                ? 0
                                : 8,
                          ),
                          color: AppTheme.customListBg(context),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: ListTile(
                            contentPadding: EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            leading: Row(
                              mainAxisSize: MainAxisSize.min,
                              mainAxisAlignment: MainAxisAlignment.center,
                              crossAxisAlignment: CrossAxisAlignment.center,
                              spacing: 8,
                              children: [
                                Text(
                                  (index + 1).toString().padLeft(2, '0'),
                                  style: const TextStyle(
                                    fontFamily: AppFontFamily.poppinsMedium,
                                  ),
                                ),
                                CircleAvatar(
                                  backgroundColor: AppTheme.cardDarkBg(context),
                                  radius: 30,
                                  child: Text(
                                    s.name.isNotEmpty
                                        ? s.name[0].toUpperCase()
                                        : '?',
                                    style: AppTheme.textTitle(context).copyWith(
                                      fontSize: 20,
                                      fontFamily: AppFontFamily.poppinsLight,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            title: Text(
                              s.name,
                              style: AppTheme.textLabel(context).copyWith(
                                fontFamily: AppFontFamily.poppinsSemiBold,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Column(
                              children: [
                                Row(
                                  children: [
                                    Icon(HugeIconsStroke.userAccount, size: 16),
                                    const SizedBox(width: 6),
                                    Text(
                                      s.id,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      softWrap: true,

                                      style: const TextStyle(
                                        fontSize: 11,
                                        fontFamily: AppFontFamily.poppinsMedium,
                                      ),
                                    ),
                                  ],
                                ),
                                Row(
                                  spacing: 10,
                                  children: [
                                    Row(
                                      children: [
                                        Icon(
                                          HugeIconsStroke.building03,
                                          size: 16,
                                        ),
                                        const SizedBox(width: 6),
                                        Text(
                                          s.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          softWrap: true,

                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontFamily:
                                                AppFontFamily.poppinsMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      children: [
                                        Icon(HugeIconsStroke.course, size: 16),
                                        const SizedBox(width: 6),
                                        Text(
                                          s.course,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          softWrap: true,

                                          style: const TextStyle(
                                            fontSize: 11,
                                            fontFamily:
                                                AppFontFamily.poppinsMedium,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ],
                            ),
                            // subtitle: Text(
                            //   "ID: ${s.id}\nCenter: ${s.center}\nCourse: ${s.course}",
                            // ),
                            trailing: IconButton(
                              icon: Icon(
                                HugeIconsSolid.delete01,
                                color: AppTheme.iconColorTwo(context),
                                size: 20,
                              ),
                              onPressed: () async {
                                final confirm = await showDialog<bool>(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    title: const Text('Confirm Delete'),
                                    content: Text(
                                      'Are you sure you want to delete "${s.name}"?',
                                    ),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, false),
                                        child: const Text('Cancel'),
                                      ),
                                      ElevatedButton(
                                        onPressed: () =>
                                            Navigator.pop(ctx, true),
                                        style: ElevatedButton.styleFrom(
                                          backgroundColor: Colors.redAccent,
                                        ),
                                        child: const Text('Delete'),
                                      ),
                                    ],
                                  ),
                                );

                                if (confirm == true) {
                                  _deleteStudent(s);
                                }
                              },
                            ),
                          ),
                        );
                      },
                    ),
            ),
            SizedBox(height: 20),
          ],
        ],
      ),
    );
  }
}
