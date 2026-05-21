import 'package:hive_flutter/hive_flutter.dart';
import 'package:lumora/core/constants/app_constants.dart';

class LocalStorage {
  static Future<void> init() async {
    await Hive.initFlutter();
    await Hive.openBox<String>(AppConstants.hiveThemeBox);
    await Hive.openBox<List>(AppConstants.hiveSearchHistoryBox);
    await Hive.openBox(AppConstants.hiveBookmarksBox);
  }

  Box<String> get themeBox => Hive.box<String>(AppConstants.hiveThemeBox);
  Box<List> get searchHistoryBox =>
      Hive.box<List>(AppConstants.hiveSearchHistoryBox);
  Box get bookmarksBox => Hive.box(AppConstants.hiveBookmarksBox);
}
