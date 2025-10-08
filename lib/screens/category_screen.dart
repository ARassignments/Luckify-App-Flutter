import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import 'package:luckify/theme/theme.dart';
import '../models/category_model.dart';
import '../utils/hive_boxes.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController searchController = TextEditingController();
  String winnerType = 'single';
  int numberOfWinners = 1;
  String searchQuery = '';

  @override
  void dispose() {
    nameController.dispose();
    searchController.dispose();
    super.dispose();
  }

  void addCategory() {
    final name = nameController.text.trim();

    if (name.isEmpty) {
      _showSnack('Please enter a category name');
      return;
    }

    final box = HiveBoxes.getCategories();

    // 🔹 Duplicate check
    final exists = box.values.any(
      (cat) => cat.name.toLowerCase() == name.toLowerCase(),
    );
    if (exists) {
      _showSnack('Category "$name" already exists!');
      return;
    }

    // 🔹 Add new category
    box.add(
      CategoryModel(
        name: name,
        winnerType: winnerType,
        numberOfWinners: winnerType == 'multiple' ? numberOfWinners : null,
      ),
    );

    nameController.clear();
    setState(() {});
    _showSnack('Category "$name" added successfully!');
  }

  void deleteCategory(int key, String name) async {
    final box = HiveBoxes.getCategories();

    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Category'),
        content: Text('Are you sure you want to delete "$name"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm ?? false) {
      await box.delete(key);
      _showSnack('Category "$name" deleted successfully!');
    }
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  @override
  Widget build(BuildContext context) {
    final screenHeight = MediaQuery.of(context).size.height;

    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        titleSpacing: 0,
        centerTitle: true,
        title: Text(
          "Manage Categories",
          style: AppTheme.textTitle(
            context,
          ).copyWith(fontSize: 20, fontFamily: AppFontFamily.poppinsLight),
        ),
        leading: IconButton(
          icon: const Icon(HugeIconsStroke.arrowLeft01, size: 20),
          onPressed: () {
            Navigator.pop(context);
          },
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: screenHeight * 0.85),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppTheme.cardBg(context),
                  borderRadius: BorderRadius.circular(16),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.05),
                      blurRadius: 5,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: nameController,
                      autovalidateMode: AutovalidateMode.onUserInteraction,
                      decoration: InputDecoration(
                        labelText: 'Enter Category Name',
                        hintText: 'Enter Only Text',
                        counter: const SizedBox.shrink(),
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(
                            left: 16.0,
                            right: 8.0,
                          ),
                          child: Icon(HugeIconsSolid.catalogue),
                        ),
                        suffixIcon: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            if (nameController.text.isNotEmpty)
                              IconButton(
                                icon: const Icon(HugeIconsStroke.cancel02),
                                onPressed: () {
                                  nameController.clear();
                                },
                              ),
                          ],
                        ),
                      ),
                      style: AppInputDecoration.inputTextStyle(context),
                      keyboardType: TextInputType.name,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return "Please enter category name";
                        } else if (!RegExp(r'^[a-zA-Z ]+$').hasMatch(value)) {
                          return 'Must contain only letters or digits';
                        }
                        return null;
                      },
                      maxLength: 20,
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        const Text(
                          "Winner Type: ",
                          style: TextStyle(fontWeight: FontWeight.w500),
                        ),
                        const SizedBox(width: 10),
                        DropdownButton<String>(
                          value: winnerType,
                          items: const [
                            DropdownMenuItem(
                              value: 'single',
                              child: Text('Single Winner'),
                            ),
                            DropdownMenuItem(
                              value: 'multiple',
                              child: Text('Multiple Winners'),
                            ),
                          ],
                          onChanged: (v) => setState(() => winnerType = v!),
                        ),
                        if (winnerType == 'multiple') ...[
                          const SizedBox(width: 12),
                          Expanded(
                            child: TextField(
                              keyboardType: TextInputType.number,
                              decoration: const InputDecoration(
                                labelText: 'No of Winners',
                                border: OutlineInputBorder(),
                              ),
                              onChanged: (v) =>
                                  numberOfWinners = int.tryParse(v) ?? 1,
                            ),
                          ),
                        ],
                      ],
                    ),
                    const SizedBox(height: 12),

                    FlatButton(
                      text: 'Add Category',
                      onPressed: addCategory,
                      icon: HugeIconsSolid.add01,
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 20),
              const Divider(thickness: 1.2),
              const SizedBox(height: 10),

              // 🔹 Search Bar
              TextField(
                controller: searchController,
                onChanged: (v) => setState(() => searchQuery = v.toLowerCase()),
                decoration: InputDecoration(
                  hintText: 'Search category...',
                  prefixIcon: const Icon(Icons.search),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
              ),

              const SizedBox(height: 12),

              // 🔹 Categories List
              ValueListenableBuilder(
                valueListenable: HiveBoxes.getCategories().listenable(),
                builder: (context, box, _) {
                  final allItems = box.values.toList();
                  final allKeys = box.keys.cast<int>().toList();

                  // 🔹 Filter by search
                  final items = allItems
                      .where(
                        (cat) => cat.name.toLowerCase().contains(searchQuery),
                      )
                      .toList();

                  final keys = allKeys
                      .where(
                        (i) => allItems[allKeys.indexOf(i)].name
                            .toLowerCase()
                            .contains(searchQuery),
                      )
                      .toList();

                  if (items.isEmpty) {
                    return Padding(
                      padding: const EdgeInsets.only(top: 40),
                      child: Center(
                        child: Text(
                          'No categories found.',
                          style: TextStyle(
                            color: Colors.grey[600],
                            fontSize: 16,
                          ),
                        ),
                      ),
                    );
                  }

                  return ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: items.length,
                    separatorBuilder: (_, __) =>
                        const Divider(height: 1, color: Colors.grey),
                    itemBuilder: (_, i) {
                      final cat = items[i];
                      final key = keys[i];

                      return ListTile(
                        contentPadding: const EdgeInsets.symmetric(
                          horizontal: 8,
                        ),
                        leading: CircleAvatar(
                          backgroundColor: Colors.blueAccent,
                          child: Text(
                            cat.name.substring(0, 1).toUpperCase(),
                            style: const TextStyle(color: Colors.white),
                          ),
                        ),
                        title: Text(
                          cat.name,
                          style: const TextStyle(fontWeight: FontWeight.w600),
                        ),
                        subtitle: Text(
                          cat.winnerType == 'single'
                              ? 'Single Winner'
                              : 'Multiple (${cat.numberOfWinners}) Winners',
                        ),
                        trailing: IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => deleteCategory(key, cat.name),
                        ),
                      );
                    },
                  );
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
