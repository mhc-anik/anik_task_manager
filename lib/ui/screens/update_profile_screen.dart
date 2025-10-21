import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../../data/models/user_model.dart';
import '../controllers/auth_controller.dart';
import '../controllers/update_profile_provider.dart';
import '../widgets/centered_progress_indicator.dart';
import '../widgets/photo_picker_field.dart';
import '../widgets/screen_background.dart';
import '../widgets/snack_bar_message.dart';
import '../widgets/tm_app_bar.dart';

class UpdateProfileScreen extends StatelessWidget {
  const UpdateProfileScreen({super.key});
  static const String name = '/update-profile';

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => UpdateProfileProvider(),
      child: _UpdateProfileForm(),
    );
  }
}

class _UpdateProfileForm extends StatefulWidget {
  @override
  State<_UpdateProfileForm> createState() => _UpdateProfileFormState();
}

class _UpdateProfileFormState extends State<_UpdateProfileForm> {
  final TextEditingController _emailTEController = TextEditingController();
  final TextEditingController _firstNameTEController = TextEditingController();
  final TextEditingController _lastNameTEController = TextEditingController();
  final TextEditingController _mobileTEController = TextEditingController();
  final TextEditingController _passwordTEController = TextEditingController();
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final ImagePicker _imagePicker = ImagePicker();

  @override
  void initState() {
    super.initState();
    final user = AuthController.userModel!;
    _emailTEController.text = user.email;
    _firstNameTEController.text = user.firstName;
    _lastNameTEController.text = user.lastName;
    _mobileTEController.text = user.mobile;
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<UpdateProfileProvider>();

    return Scaffold(
      appBar: TMAppBar(fromUpdateProfile: true),
      body: ScreenBackground(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              key: _formKey,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 24),
                  Text('Update Profile', style: Theme.of(context).textTheme.titleLarge),
                  const SizedBox(height: 24),
                  PhotoPickerField(
                    onTap: _pickImage,
                    selectedPhoto: provider.selectedImage,
                  ),
                  const SizedBox(height: 8),
                  TextFormField(controller: _emailTEController, enabled: false, decoration: InputDecoration(hintText: 'Email')),
                  const SizedBox(height: 8),
                  TextFormField(controller: _firstNameTEController, decoration: InputDecoration(hintText: 'First name'), validator: _requiredValidator),
                  const SizedBox(height: 8),
                  TextFormField(controller: _lastNameTEController, decoration: InputDecoration(hintText: 'Last name'), validator: _requiredValidator),
                  const SizedBox(height: 8),
                  TextFormField(controller: _mobileTEController, decoration: InputDecoration(hintText: 'Mobile'), validator: _requiredValidator),
                  const SizedBox(height: 8),
                  TextFormField(controller: _passwordTEController, obscureText: true, decoration: InputDecoration(hintText: 'Password (Optional)'), validator: _passwordValidator),
                  const SizedBox(height: 16),
                  Visibility(
                    visible: !provider.inProgress,
                    replacement: CenteredProgressIndicator(),
                    child: FilledButton(
                      onPressed: () => _onTapUpdate(context),
                      child: Icon(Icons.arrow_circle_right_outlined),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  String? _requiredValidator(String? value) => value?.trim().isEmpty ?? true ? 'Required field' : null;
  String? _passwordValidator(String? value) => (value != null && value.isNotEmpty && value.length < 6) ? 'Password must be 6+ characters' : null;

  Future<void> _pickImage() async {
    final image = await _imagePicker.pickImage(source: ImageSource.gallery);
    if (image != null) {
      context.read<UpdateProfileProvider>().pickImage(image);
    }
  }

  Future<void> _onTapUpdate(BuildContext context) async {
    if (_formKey.currentState!.validate()) {
      final provider = context.read<UpdateProfileProvider>();
      final success = await provider.updateProfile(
        email: _emailTEController.text,
        firstName: _firstNameTEController.text,
        lastName: _lastNameTEController.text,
        mobile: _mobileTEController.text,
        password: _passwordTEController.text,
      );

      if (success) {
        _passwordTEController.clear();
        showSnackBarMessage(context, 'প্রোফাইল আপডেট হয়েছে!');
      } else {
        showSnackBarMessage(context, 'আপডেট ব্যর্থ হয়েছে');
      }
    }
  }

  @override
  void dispose() {
    _emailTEController.dispose();
    _firstNameTEController.dispose();
    _lastNameTEController.dispose();
    _mobileTEController.dispose();
    _passwordTEController.dispose();
    super.dispose();
  }
}