import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import '../controllers/auth_controller.dart';
import '../screens/login_screen.dart';
import '../screens/update_profile_screen.dart';

class TMAppBar extends StatefulWidget implements PreferredSizeWidget {
  const TMAppBar({super.key, this.fromUpdateProfile});

  final bool? fromUpdateProfile;

  @override
  State<TMAppBar> createState() => _TMAppBarState();

  @override
  Size get preferredSize => Size.fromHeight(kToolbarHeight);
}

class _TMAppBarState extends State<TMAppBar> {
  Uint8List? _decodedPhoto;

  @override
  void initState() {
    super.initState();
    _decodeProfilePhoto();
  }

  void _decodeProfilePhoto() {
    final photo = AuthController.userModel?.photo ?? '';
    if (photo.isNotEmpty) {
      try {
        final decoded = jsonDecode(photo);
        if (decoded is List) {
          _decodedPhoto = Uint8List.fromList(decoded.cast<int>());
        }
      } catch (_) {
        _decodedPhoto = null;
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = AuthController.userModel;

    return AppBar(
      backgroundColor: Colors.green,
      title: GestureDetector(
        onTap: () {
          if (widget.fromUpdateProfile ?? false) return;
          Navigator.pushNamed(context, UpdateProfileScreen.name);
        },
        child: Row(
          children: [
            CircleAvatar(
              backgroundColor: Colors.white,
              radius: 20,
              child: _decodedPhoto != null
                  ? ClipOval(
                child: Image.memory(
                  _decodedPhoto!,
                  fit: BoxFit.cover,
                  width: 40,
                  height: 40,
                ),
              )
                  : Icon(Icons.person),
            ),
            const SizedBox(width: 8),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  user?.fullName ?? '',
                  style: Theme.of(context).textTheme.titleSmall?.copyWith(color: Colors.white),
                ),
                Text(
                  user?.email ?? '',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Colors.white),
                ),
              ],
            ),
          ],
        ),
      ),
      actions: [
        IconButton(
          onPressed: _signOut,
          icon: Icon(Icons.logout),
        ),
      ],
    );
  }

  Future<void> _signOut() async {
    await AuthController.clearUserData();
    if (mounted) {
      Navigator.pushNamedAndRemoveUntil(context, LoginScreen.name, (route) => false);
    }
  }
}