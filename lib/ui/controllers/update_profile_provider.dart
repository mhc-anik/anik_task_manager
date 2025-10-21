import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:image_picker/image_picker.dart';
import '../../data/models/user_model.dart';
import '../../data/services/api_caller.dart';
import '../../data/utils/urls.dart';
import 'auth_controller.dart';

class UpdateProfileProvider extends ChangeNotifier {
  bool _inProgress = false;
  XFile? _selectedImage;

  bool get inProgress => _inProgress;
  XFile? get selectedImage => _selectedImage;

  void pickImage(XFile image) {
    _selectedImage = image;
    notifyListeners();
  }

  Future<bool> updateProfile({
    required String email,
    required String firstName,
    required String lastName,
    required String mobile,
    required String password,
  }) async {
    _inProgress = true;
    notifyListeners();

    final Map<String, dynamic> requestBody = {
      "email": email,
      "firstName": firstName.trim(),
      "lastName": lastName.trim(),
      "mobile": mobile.trim(),
    };

    if (password.isNotEmpty) {
      requestBody['password'] = password;
    }

    String? encodedPhoto;
    if (_selectedImage != null) {
      List<int> bytes = await _selectedImage!.readAsBytes();
      encodedPhoto = jsonEncode(bytes);
      requestBody['photo'] = encodedPhoto;
    }

    final response = await ApiCaller.postRequest(
      url: Urls.updateProfileUrl,
      body: requestBody,
    );

    _inProgress = false;
    notifyListeners();

    if (response.isSuccess) {
      UserModel model = UserModel(
        id: AuthController.userModel!.id,
        email: email,
        firstName: firstName.trim(),
        lastName: lastName.trim(),
        mobile: mobile.trim(),
        photo: encodedPhoto ?? AuthController.userModel!.photo,
      );
      await AuthController.updateUserData(model);
      return true;
    } else {
      return false;
    }
  }
}