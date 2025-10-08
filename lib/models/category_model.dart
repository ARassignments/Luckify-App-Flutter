import 'package:hive/hive.dart';
part 'category_model.g.dart';

@HiveType(typeId: 0)
class CategoryModel extends HiveObject {
  @HiveField(0)
  String name;

  @HiveField(1)
  String winnerType; // single or multiple

  @HiveField(2)
  int? numberOfWinners;

  CategoryModel({
    required this.name,
    required this.winnerType,
    this.numberOfWinners,
  });
}