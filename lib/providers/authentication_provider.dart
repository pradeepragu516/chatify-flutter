import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get_it/get_it.dart';

import '../services/database_service.dart';
import '../services/navigation_service.dart';
import '../services/media_service.dart';
import '../services/cloud_storage_service.dart';
import '../models/chat_user.dart';

class AuthenticationProvider extends ChangeNotifier {
  late final FirebaseAuth _auth;
  late final NavigationService _navigationService;
  late final DatabaseService _databaseService;
  late final MediaService _mediaService;
  late final CloudStorageService _cloudStorageService;
  late ChatUser user;

  AuthenticationProvider() {
    _auth = FirebaseAuth.instance;
    _navigationService = GetIt.instance.get<NavigationService>();
    _databaseService = GetIt.instance.get<DatabaseService>();
    _mediaService = GetIt.instance.get<MediaService>();
    _cloudStorageService = GetIt.instance.get<CloudStorageService>();

    // Optional: only for testing; remove if you want persistent sessions.
    _auth.signOut();

    _auth.authStateChanges().listen((_user) async {
      print('authStateChanges: ${_user?.uid}');
      if (_user != null) {
        try {
          await _databaseService.updateUserLastSeenTime(_user.uid);
          final _snapshot = await _databaseService.getUser(_user.uid);
          final _userData =
          _snapshot.data()! as Map<String, dynamic>;

          user = ChatUser.fromJSON({
            "uid": _user.uid,
            "name": _userData["name"],
            "email": _userData["email"],
            "last_active": _userData["last_active"],
            "image": _userData["image"],
          });

          _navigationService
              .removeAndNavigateToRoute('/home');
        } catch (e) {
          print('Error loading user data: $e');
        }
      } else {
        _navigationService
            .removeAndNavigateToRoute('/login');
      }
    });
  }

  Future<void> updateProfileImage() async {
    PlatformFile? file =
    await _mediaService.pickImageFromLibrary();
    if (file == null) return;

    String? imageUrl =
    await _cloudStorageService.uploadUserImage(file);
    if (imageUrl == null) return;

    final uid = _auth.currentUser!.uid;

    await _databaseService.updateUserImage(
      uid: uid,
      imageUrl: imageUrl,
    );

    notifyListeners();
  }

  Future<void> loginUsingEmailAndPassword(
      String _email, String _password) async {
    try {
      await _auth.signInWithEmailAndPassword(
          email: _email, password: _password);
    } on FirebaseAuthException catch (e) {
      print(
          "Error logging user into firebase: ${e.code} ${e.message}");
    } catch (e) {
      print(e);
    }
  }

  Future<String?> registerUserUsingEmailAndPassword(
      String _email, String _password) async {
    try {
      UserCredential _credentials =
      await _auth.createUserWithEmailAndPassword(
        email: _email,
        password: _password,
      );
      print('Registered user: ${_credentials.user!.uid}');
      return _credentials.user!.uid;
    } on FirebaseAuthException catch (e) {
      print(
          "Error registering user: ${e.code} ${e.message}");
      return null;
    } catch (e) {
      print('Unknown error registering user: $e');
      return null;
    }
  }

  Future<void> logout() async {
    try {
      await _auth.signOut();
    } catch (e) {
      print(e);
    }
  }
}
