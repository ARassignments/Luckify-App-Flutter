import 'dart:math';
import 'package:flutter/material.dart';
import 'package:confetti/confetti.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import 'package:luckify/components/appsnackbar.dart';
import 'package:luckify/theme/theme.dart';
import '../models/student_model.dart';
import '../utils/hive_boxes.dart';

class LuckyDrawScreen extends StatefulWidget {
  const LuckyDrawScreen({super.key});

  @override
  State<LuckyDrawScreen> createState() => _LuckyDrawScreenState();
}

class _LuckyDrawScreenState extends State<LuckyDrawScreen> {
  String? selectedCategory;
  List<StudentModel> winners = [];
  final confettiController = ConfettiController(
    duration: const Duration(seconds: 3),
  );

  void startLuckyDraw() {
    if (selectedCategory == null) return;

    final students = HiveBoxes.getStudents().values
        .where((e) => e.category == selectedCategory)
        .toList();

    final category = HiveBoxes.getCategories().values.firstWhere(
      (c) => c.name == selectedCategory,
    );

    if (students.isEmpty) {
      AppSnackBar.show(
        context,
        message: 'No students found for this category',
        type: AppSnackBarType.error,
      );
      return;
    }

    final random = Random();
    final count = category.winnerType == 'single'
        ? 1
        : (category.numberOfWinners ?? 1);

    final selected = (students..shuffle(random)).take(count).toList();

    for (var s in selected) {
      s.isWinner = true;
      s.save();
    }

    setState(() => winners = selected);
    confettiController.play();
  }

  void showStudentsList() {
    if (selectedCategory == null) return;

    final students = HiveBoxes.getStudents().values
        .where((e) => e.category == selectedCategory)
        .toList();

    if (students.isEmpty) {
      AppSnackBar.show(
        context,
        message: 'No students found in this category',
        type: AppSnackBarType.error,
      );
      return;
    }

    showModalBottomSheet(
      showDragHandle: true,
      isScrollControlled: true,
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (_) => DraggableScrollableSheet(
        expand: false,
        builder: (_, controller) => Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            children: [
              Text(
                'Students (${students.length})',
                style: const TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Divider(),
              Expanded(
                child: ListView.builder(
                  controller: controller,
                  itemCount: students.length,
                  itemBuilder: (_, i) {
                    final s = students[i];
                    return ListTile(
                      leading: CircleAvatar(child: Text('${i + 1}')),
                      title: Text(s.name),
                      subtitle: Text('${s.center} - ${s.course}'),
                      trailing: Text(s.category),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    confettiController.dispose();
    super.dispose();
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
          "Lucky Draw",
          style: AppTheme.textTitle(
            context,
          ).copyWith(fontSize: 20, fontFamily: AppFontFamily.poppinsLight),
        ),
        leading: IconButton(
          icon: const Icon(HugeIconsStroke.arrowLeft01, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      body: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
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
                      onChanged: (v) => setState(() => selectedCategory = v),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: [
                    ElevatedButton.icon(
                      icon: const Icon(Icons.emoji_events),
                      label: const Text('Start Lucky Draw'),
                      onPressed: startLuckyDraw,
                    ),
                    ElevatedButton.icon(
                      icon: const Icon(Icons.list),
                      label: const Text('View Students'),
                      onPressed: showStudentsList,
                    ),
                  ],
                ),
                const SizedBox(height: 20),
                if (winners.isNotEmpty) ...[
                  const Text(
                    '🎉 Winners 🎉',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const Divider(),
                  Expanded(
                    child: ListView.builder(
                      itemCount: winners.length,
                      itemBuilder: (_, i) {
                        final s = winners[i];
                        return ListTile(
                          title: Text(s.name),
                          subtitle: Text('${s.center} - ${s.course}'),
                        );
                      },
                    ),
                  ),
                ],
              ],
            ),
          ),
          Align(
            alignment: Alignment.center,
            child: ConfettiWidget(
              confettiController: confettiController,
              blastDirectionality: BlastDirectionality.explosive,
            ),
          ),
        ],
      ),
    );
  }
}
