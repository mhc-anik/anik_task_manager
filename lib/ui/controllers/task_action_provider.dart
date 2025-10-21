import 'package:flutter/foundation.dart';
import '../../data/services/api_caller.dart';
import '../../data/utils/urls.dart';

class TaskActionProvider extends ChangeNotifier {
  bool _deleting = false;
  bool _updating = false;

  bool get deleting => _deleting;
  bool get updating => _updating;

  Future<bool> deleteTask(String id) async {
    _deleting = true;
    notifyListeners();

    final response = await ApiCaller.getRequest(url: Urls.deleteTaskUrl(id));

    _deleting = false;
    notifyListeners();

    return response.isSuccess;
  }

  Future<bool> updateStatus(String id, String status) async {
    _updating = true;
    notifyListeners();

    final response = await ApiCaller.getRequest(
      url: Urls.updateTaskStatusUrl(id, status),
    );

    _updating = false;
    notifyListeners();

    return response.isSuccess;
  }
}