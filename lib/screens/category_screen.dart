import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:hugeicons_pro/hugeicons.dart';
import '/components/appsnackbar.dart';
import '/components/not_found.dart';
import '/theme/theme.dart';
import '../models/category_model.dart';
import '../utils/hive_boxes.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  final TextEditingController searchController = TextEditingController();
  final TextEditingController nameController = TextEditingController();
  String searchQuery = '';

  @override
  void dispose() {
    searchController.dispose();
    nameController.dispose();
    super.dispose();
  }

  void _openAddCategorySheet() {
    nameController.clear();
    String winnerType = 'single';
    int numberOfWinners = 1;
    bool isLoading = false;
    bool isFormValid = false;

    final formKey = GlobalKey<FormState>();

    showModalBottomSheet(
      showDragHandle: true,
      isScrollControlled: true,
      context: context,
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      builder: (context) {
        return Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(context).viewInsets.bottom + 20,
            left: 20,
            right: 20,
          ),
          child: StatefulBuilder(
            builder: (context, setModalState) {
              Future<void> addCategory() async {
                if (!formKey.currentState!.validate())
                  return; // ✅ validation check

                final name = nameController.text.trim();
                final box = HiveBoxes.getCategories();

                // Check duplicate
                final exists = box.values.any(
                  (cat) => cat.name.toLowerCase() == name.toLowerCase(),
                );
                if (exists) {
                  AppSnackBar.show(
                    context,
                    message: 'Category "$name" already exists!',
                    type: AppSnackBarType.error,
                  );
                  return;
                }

                setModalState(() => isLoading = true);
                await box.add(
                  CategoryModel(
                    name: name.trim(),
                    winnerType: winnerType,
                    numberOfWinners: winnerType == 'multiple'
                        ? numberOfWinners
                        : null,
                  ),
                );

                setModalState(() => isLoading = false);
                Navigator.pop(context);
                AppSnackBar.show(
                  context,
                  message: 'Category "$name" added successfully!',
                  type: AppSnackBarType.success,
                );
              }

              return Wrap(
                children: [
                  Form(
                    key: formKey,
                    onChanged: () {
                      // Whenever any field changes → check form validity
                      setModalState(() {
                        isFormValid = formKey.currentState?.validate() ?? false;
                      });
                    },
                    child: Column(
                      spacing: 16,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(
                          "Add Category",
                          textAlign: TextAlign.center,
                          style: AppTheme.textLabel(context).copyWith(
                            fontSize: 16,
                            fontFamily: AppFontFamily.poppinsBold,
                          ),
                        ),
                        Divider(color: AppTheme.dividerBg(context)),

                        /// --- Category Name ---
                        TextFormField(
                          controller: nameController,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          decoration: InputDecoration(
                            labelText: 'Category Name',
                            hintText: 'Must be unique & only letters',
                            counter: const SizedBox.shrink(),
                            prefixIcon: Padding(
                              padding: const EdgeInsets.only(
                                left: 16.0,
                                right: 8.0,
                              ),
                              child: Icon(HugeIconsSolid.catalogue),
                            ),
                            suffixIcon: nameController.text.isNotEmpty
                                ? IconButton(
                                    icon: const Icon(HugeIconsStroke.cancel02),
                                    onPressed: () {
                                      nameController.clear();
                                      setModalState(() {
                                        isFormValid =
                                            formKey.currentState?.validate() ??
                                            false;
                                      });
                                    },
                                  )
                                : null,
                          ),
                          style: AppInputDecoration.inputTextStyle(context),
                          keyboardType: TextInputType.name,
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Category name is required';
                            } else if (!RegExp(
                              r'^[a-zA-Z ]+$',
                            ).hasMatch(value)) {
                              return 'Must contain only letters';
                            } else if (value.length < 3) {
                              return 'Must be at least 3 characters';
                            }
                            return null;
                          },
                          maxLength: 20,
                        ),

                        /// --- Winner Type Selector ---
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: InputDecorator(
                                decoration: InputDecoration(
                                  labelText: 'Winners Type',
                                  counter: const SizedBox.shrink(),
                                  prefixIcon: Padding(
                                    padding: const EdgeInsets.only(
                                      left: 16.0,
                                      right: 8.0,
                                    ),
                                    child: Icon(HugeIconsSolid.bloodType),
                                  ),
                                  contentPadding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 4,
                                  ),
                                ),
                                child: DropdownButtonHideUnderline(
                                  child: DropdownButton<String>(
                                    icon: Icon(
                                      HugeIconsSolid.arrowDown01,
                                      size: 16,
                                    ),
                                    style: AppInputDecoration.inputTextStyle(
                                      context,
                                    ),
                                    isExpanded: true,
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
                                    onChanged: (v) {
                                      setModalState(() {
                                        winnerType = v ?? 'single';
                                        isFormValid =
                                            formKey.currentState?.validate() ??
                                            false;
                                      });
                                    },
                                  ),
                                ),
                              ),
                            ),

                            /// --- Winner Count (if multiple) ---
                            if (winnerType == 'multiple') ...[
                              const SizedBox(width: 12),
                              Expanded(
                                child: TextFormField(
                                  autovalidateMode:
                                      AutovalidateMode.onUserInteraction,
                                  decoration: InputDecoration(
                                    labelText: 'No of Winners',
                                    hintText: '1–4 only',
                                    counter: const SizedBox.shrink(),
                                    prefixIcon: Padding(
                                      padding: const EdgeInsets.only(
                                        left: 16.0,
                                        right: 8.0,
                                      ),
                                      child: Icon(HugeIconsSolid.code),
                                    ),
                                  ),
                                  onChanged: (v) {
                                    numberOfWinners = int.tryParse(v) ?? 1;
                                    setModalState(() {
                                      isFormValid =
                                          formKey.currentState?.validate() ??
                                          false;
                                    });
                                  },
                                  style: AppInputDecoration.inputTextStyle(
                                    context,
                                  ),
                                  keyboardType: TextInputType.number,
                                  validator: (value) {
                                    if (winnerType == 'single') return null;
                                    if (value == null || value.isEmpty) {
                                      return 'Winning number required';
                                    } else if (!RegExp(
                                      r'^[0-9]+$',
                                    ).hasMatch(value)) {
                                      return 'Must contain only digits';
                                    } else {
                                      int number = int.tryParse(value) ?? 0;
                                      if (number < 1) {
                                        return 'Must be at least 1';
                                      } else if (number > 4) {
                                        return 'Cannot be more than 4 winners';
                                      }
                                    }
                                    return null;
                                  },
                                  maxLength: 1,
                                ),
                              ),
                            ],
                          ],
                        ),

                        /// --- Submit Button ---
                        FlatButton(
                          text: 'Add Category',
                          loading: isLoading,
                          onPressed: (!isFormValid || isLoading)
                              ? null
                              : addCategory,
                          disabled: isLoading || !isFormValid,
                        ),
                      ],
                    ),
                  ),
                ],
              );
            },
          ),
        );
      },
    );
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
      AppSnackBar.show(
        context,
        message: 'Category ${name} deleted successfully!',
        type: AppSnackBarType.success,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        centerTitle: true,
        title: Text(
          "Manage Categories",
          style: AppTheme.textTitle(
            context,
          ).copyWith(fontSize: 20, fontFamily: AppFontFamily.poppinsLight),
        ),
        leading: IconButton(
          icon: const Icon(HugeIconsStroke.arrowLeft01, size: 20),
          onPressed: () => Navigator.pop(context),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppTheme.customListBg(context),
        icon: Icon(
          HugeIconsSolid.add01,
          color: AppTheme.iconColor(context),
          size: 16,
        ),
        label: Text("Add Category", style: AppTheme.textLabel(context)),
        onPressed: _openAddCategorySheet,
      ),
      body: ValueListenableBuilder(
        valueListenable: HiveBoxes.getCategories().listenable(),
        builder: (context, box, _) {
          final allItems = box.values.toList();
          final allKeys = box.keys.cast<int>().toList();

          final items = allItems
              .where((cat) => cat.name.toLowerCase().contains(searchQuery))
              .toList();
          final keys = allKeys
              .where(
                (i) => allItems[allKeys.indexOf(i)].name.toLowerCase().contains(
                  searchQuery,
                ),
              )
              .toList();

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 20,
                  vertical: 10,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    TextFormField(
                      controller: searchController,
                      onChanged: (v) =>
                          setState(() => searchQuery = v.toLowerCase()),
                      decoration: InputDecoration(
                        labelText: 'Search Here',
                        hintText: 'Search by name',
                        prefixIcon: Padding(
                          padding: const EdgeInsets.only(
                            left: 16.0,
                            right: 8.0,
                          ),
                          child: Icon(HugeIconsSolid.search01),
                        ),
                        suffixIcon: searchController.text.isNotEmpty
                            ? IconButton(
                                icon: const Icon(HugeIconsStroke.cancel02),
                                onPressed: () {
                                  searchController.clear();
                                  setState(() => searchQuery = '');
                                },
                              )
                            : null,
                      ),
                    ),
                    const SizedBox(height: 3),
                    if (searchController.text.trim().isNotEmpty) ...[
                      const SizedBox(height: 10),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          RichText(
                            text: TextSpan(
                              style: AppTheme.textSearchInfo(context),
                              children: [
                                const TextSpan(text: 'Result for "'),
                                TextSpan(
                                  text: searchController.text,
                                  style: AppTheme.textSearchInfoLabeled(
                                    context,
                                  ),
                                ),
                                const TextSpan(text: '"'),
                              ],
                            ),
                          ),
                          RichText(
                            text: TextSpan(
                              style: AppTheme.textSearchInfoLabeled(context),
                              children: [
                                TextSpan(text: items.length.toString()),
                                const TextSpan(text: ' found'),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ],
                  ],
                ),
              ),
              Expanded(
                child: items.isEmpty
                    ? Center(
                        child: NotFoundWidget(
                          title: 'No Categories Found',
                          message: searchQuery.isEmpty
                              ? 'No categories added yet. Tap the add category button to add a new category.'
                              : 'No categories match your search. Please try a different keyword.',
                        ),
                      )
                    : ListView.builder(
                        itemCount: items.length,
                        itemBuilder: (_, i) {
                          final cat = items[i];
                          final key = keys[i];

                          return Card(
                            margin: EdgeInsets.only(
                              left: 20,
                              right: 20,
                              top: i == 0 ? 0 : 2,
                              bottom: i == items.length - 1 ? 0 : 8,
                            ),
                            color: AppTheme.customListBg(context),
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(10),
                            ),
                            elevation: 0,
                            child: ListTile(
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 8,
                              ),
                              leading: Row(
                                mainAxisSize: MainAxisSize.min,
                                crossAxisAlignment: CrossAxisAlignment.center,
                                spacing: 8,
                                children: [
                                  Text(
                                    (i + 1).toString().padLeft(2, '0'),
                                    style: const TextStyle(
                                      fontFamily: AppFontFamily.poppinsMedium,
                                    ),
                                  ),
                                  CircleAvatar(
                                    backgroundColor: AppTheme.cardDarkBg(
                                      context,
                                    ),
                                    radius: 30,
                                    child: Text(
                                      cat.name.substring(0, 1).toUpperCase(),
                                      style: AppTheme.textTitle(context)
                                          .copyWith(
                                            fontSize: 20,
                                            fontFamily:
                                                AppFontFamily.poppinsLight,
                                          ),
                                    ),
                                  ),
                                ],
                              ),
                              title: Text(
                                cat.name,
                                style: AppTheme.textLabel(context).copyWith(
                                  fontFamily: AppFontFamily.poppinsSemiBold,
                                  fontSize: 16,
                                ),
                              ),
                              subtitle: Text(
                                cat.winnerType == 'single'
                                    ? 'Single Winner'
                                    : 'Multiple • ${cat.numberOfWinners} Winners',
                                style: const TextStyle(
                                  fontSize: 11,
                                  fontFamily: AppFontFamily.poppinsMedium,
                                ),
                              ),
                              trailing: IconButton(
                                icon: Icon(
                                  HugeIconsSolid.delete01,
                                  color: AppTheme.iconColorTwo(context),
                                  size: 20,
                                ),
                                onPressed: () => deleteCategory(key, cat.name),
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}
