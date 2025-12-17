import '../../core/utils/common_imports.dart';
part 'sync_action.g.dart';
@HiveType(typeId: 1)
class SyncAction extends HiveObject {
  @HiveField(0)
  String expenseId;

  @HiveField(1)
  String action; // create, update, delete

  SyncAction(this.expenseId, this.action);
}
