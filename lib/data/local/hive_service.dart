import '../../core/utils/common_imports.dart';

class HiveService {
  static const expenseBox = 'expenses';
  static const syncBox = 'sync_queue';

  Future<void> init() async {
    await Hive.openBox(expenseBox);
    await Hive.openBox(syncBox);
  }
}
