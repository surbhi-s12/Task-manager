import 'package:realm/realm.dart';

part 'task.realm.dart';

@RealmModel()
class _Task {
  @PrimaryKey()
  late int id;
  late String title;
  late bool completed;
  late bool isSynced = false;
}