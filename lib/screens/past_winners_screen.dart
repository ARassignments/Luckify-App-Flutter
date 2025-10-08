import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/student_model.dart';
import '../utils/hive_boxes.dart';

class PastWinnersScreen extends StatelessWidget {
  const PastWinnersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Winners History')),
      body: ValueListenableBuilder(
        valueListenable: HiveBoxes.getStudents().listenable(),
        builder: (context, box, _) {
          final allWinners = box.values
              .where((s) => s.isWinner)
              .toList()
            ..sort((a, b) => a.category.compareTo(b.category));

          if (allWinners.isEmpty) {
            return const Center(
              child: Text('No winners yet!',
                  style: TextStyle(fontSize: 18, color: Colors.grey)),
            );
          }

          // Group by category
          final Map<String, List<StudentModel>> grouped = {};
          for (var s in allWinners) {
            grouped.putIfAbsent(s.category, () => []).add(s);
          }

          return ListView(
            padding: const EdgeInsets.all(16),
            children: grouped.entries.map((entry) {
              final category = entry.key;
              final winners = entry.value;

              return Card(
                elevation: 4,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                margin: const EdgeInsets.only(bottom: 16),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        category,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: Colors.deepPurple,
                        ),
                      ),
                      const Divider(),
                      ...winners.map((s) => ListTile(
                            leading: const Icon(Icons.person,
                                color: Colors.deepPurple),
                            title: Text(s.name),
                            subtitle: Text('${s.center} - ${s.course}'),
                          )),
                    ],
                  ),
                ),
              );
            }).toList(),
          );
        },
      ),
    );
  }
}
