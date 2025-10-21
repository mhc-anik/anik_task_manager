class Urls {
  static const String baseUrl = 'http://35.73.30.144:2005/api/v1';

  static const String registrationUrl = '$baseUrl/Registration';
  static const String loginUrl = '$baseUrl/Login';
  static const String createTaskUrl = '$baseUrl/createTask';
  static const String taskStatusCountUrl = '$baseUrl/taskStatusCount';
  static const String newTaskListUrl = '$baseUrl/listTaskByStatus/New';
  static const String progressTaskListUrl = '$baseUrl/listTaskByStatus/Progress';

  static String listTaskByStatus(String status) => '$baseUrl/listTaskByStatus/$status';

  static String updateTaskStatusUrl(String id, String newStatus) =>
      '$baseUrl/updateTaskStatus/$id/$newStatus';

  static String deleteTaskUrl(String id) => '$baseUrl/deleteTask/$id';

  static const String updateProfileUrl = '$baseUrl/ProfileUpdate';
}