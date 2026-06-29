import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get_it/get_it.dart';
import 'package:provider/provider.dart';

import '../services/media_service.dart';
import '../services/database_service.dart';
import '../services/cloud_storage_service.dart';
import '../services/navigation_service.dart';

import '../widgets/custom_input_fields.dart';
import '../widgets/rounded_image.dart';

import '../providers/authentication_provider.dart';

class RegisterPage extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _RegisterPageState();
  }
}

class _RegisterPageState extends State<RegisterPage> with SingleTickerProviderStateMixin {
  late double _deviceHeight;
  late double _deviceWidth;

  late AuthenticationProvider _auth;
  late DatabaseService _db;
  late CloudStorageService _cloudStorage;
  late NavigationService _navigation;

  String? _email;
  String? _password;
  String? _name;

  PlatformFile? _profileImage;

  final _registerFormKey = GlobalKey<FormState>();
  late AnimationController _animationController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 800),
    );

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeInOut),
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.3),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutCubic),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _auth = Provider.of<AuthenticationProvider>(context);
    _db = GetIt.instance.get<DatabaseService>();
    _cloudStorage = GetIt.instance.get<CloudStorageService>();
    _navigation = GetIt.instance.get<NavigationService>();
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;
    return _buildUI();
  }

  Widget _buildUI() {
    return Scaffold(
      body: Container(
        height: _deviceHeight,
        width: _deviceWidth,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Color.fromRGBO(36, 35, 49, 1.0),
              Color.fromRGBO(50, 48, 70, 1.0),
            ],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            physics: BouncingScrollPhysics(),
            child: Padding(
              padding: EdgeInsets.symmetric(
                horizontal: _deviceWidth * 0.06,
              ),
              child: Column(
                children: [
                  SizedBox(height: _deviceHeight * 0.03),
                  _buildHeader(),
                  SizedBox(height: _deviceHeight * 0.04),
                  _buildMainCard(),
                  SizedBox(height: _deviceHeight * 0.03),
                  _buildFooter(),
                  SizedBox(height: _deviceHeight * 0.03),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                icon: Icon(Icons.arrow_back_ios, color: Colors.white),
                onPressed: () => _navigation.goBack(),
              ),
              Spacer(),
            ],
          ),
          SizedBox(height: _deviceHeight * 0.02),
          Text(
            'Create Account',
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.bold,
              color: Colors.white,
              letterSpacing: 0.5,
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Sign up to get started',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white70,
              letterSpacing: 0.3,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMainCard() {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          padding: EdgeInsets.all(_deviceWidth * 0.06),
          decoration: BoxDecoration(
            color: Color.fromRGBO(30, 29, 37, 0.8),
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.3),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            children: [
              _profileImageField(),
              SizedBox(height: _deviceHeight * 0.04),
              _registerForm(),
              SizedBox(height: _deviceHeight * 0.04),
              _registerButton(),
            ],
          ),
        ),
      ),
    );
  }

  Widget _profileImageField() {
    return Column(
      children: [
        Stack(
          children: [
            Container(
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: LinearGradient(
                  colors: [
                    Color.fromRGBO(88, 86, 214, 0.6),
                    Color.fromRGBO(131, 58, 180, 0.6),
                  ],
                ),
                boxShadow: [
                  BoxShadow(
                    color: Color.fromRGBO(88, 86, 214, 0.4),
                    blurRadius: 20,
                    spreadRadius: 2,
                  ),
                ],
              ),
              padding: EdgeInsets.all(4),
              child: GestureDetector(
                onTap: () {
                  GetIt.instance
                      .get<MediaService>()
                      .pickImageFromLibrary()
                      .then(
                        (_file) {
                      setState(
                            () {
                          _profileImage = _file;
                        },
                      );
                    },
                  );
                },
                child: () {
                  if (_profileImage != null) {
                    return RoundedImageFile(
                      key: UniqueKey(),
                      image: _profileImage!,
                      size: _deviceHeight * 0.16,
                    );
                  } else {
                    return Container(
                      height: _deviceHeight * 0.16,
                      width: _deviceHeight * 0.16,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Color.fromRGBO(50, 48, 70, 1.0),
                      ),
                      child: Icon(
                        Icons.person_outline,
                        size: _deviceHeight * 0.08,
                        color: Colors.white54,
                      ),
                    );
                  }
                }(),
              ),
            ),
            Positioned(
              bottom: 0,
              right: 0,
              child: Container(
                height: 40,
                width: 40,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Color.fromRGBO(88, 86, 214, 1.0),
                      Color.fromRGBO(131, 58, 180, 1.0),
                    ],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color.fromRGBO(88, 86, 214, 0.5),
                      blurRadius: 8,
                      spreadRadius: 1,
                    ),
                  ],
                ),
                child: Icon(
                  Icons.camera_alt,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
          ],
        ),
        SizedBox(height: 12),
        Text(
          'Tap to upload photo',
          style: TextStyle(
            fontSize: 13,
            color: Colors.white60,
            letterSpacing: 0.3,
          ),
        ),
      ],
    );
  }

Widget _registerForm() {
  return AutofillGroup(  // This is crucial
    child: Form(
      key: _registerFormKey,
      child: Column(
        children: [
          _buildInputField(
            icon: Icons.person_outline,
            hintText: "Full Name",
            obscureText: false,
            onSaved: (_value) {
              setState(() {
                _name = _value;
              });
            },
            regEx: r'.{3,}',
            autofillHints: [AutofillHints.name],
          ),
          SizedBox(height: 20),
          _buildInputField(
            icon: Icons.email_outlined,
            hintText: "Email Address",
            obscureText: false,
            onSaved: (_value) {
              setState(() {
                _email = _value;
              });
            },
            regEx: r"^[a-zA-Z0-9.a-zA-Z0-9.!#$%&'*+-/=?^_`{|}~]+@[a-zA-Z0-9]+\.[a-zA-Z]+",
            autofillHints: [AutofillHints.email],
          ),
          SizedBox(height: 20),
          _buildInputField(
            icon: Icons.lock_outline,
            hintText: "Password",
            obscureText: true,
            onSaved: (_value) {
              setState(() {
                _password = _value;
              });
            },
            regEx: r'.{8,}',
            autofillHints: [AutofillHints.newPassword],  // This triggers save prompt on signup
          ),
        ],
      ),
    ),
  );
}

Widget _buildInputField({
  required IconData icon,
  required String hintText,
  required bool obscureText,
  required Function(String?) onSaved,
  required String regEx,
  List<String>? autofillHints,  // Add this parameter
}) {
  return Container(
    decoration: BoxDecoration(
      color: Color.fromRGBO(50, 48, 70, 0.5),
      borderRadius: BorderRadius.circular(16),
      border: Border.all(
        color: Colors.white.withOpacity(0.1),
        width: 1,
      ),
    ),
    child: CustomTextFormField(
      onSaved: onSaved,
      regEx: regEx,
      hintText: hintText,
      obscureText: obscureText,
      autofillHints: autofillHints,  // Forward it
    ),
  );
}

  Widget _registerButton() {
    return Container(
      height: _deviceHeight * 0.07,
      width: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color.fromRGBO(88, 86, 214, 1.0),
            Color.fromRGBO(131, 58, 180, 1.0),
          ],
        ),
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Color.fromRGBO(88, 86, 214, 0.4),
            blurRadius: 15,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          onTap: () async {
            print('Register button pressed');

            if (!_registerFormKey.currentState!.validate()) {
              print('Form is not valid');
              _showSnackBar('Please fill all fields correctly', isError: true);
              return;
            }

            if (_profileImage == null) {
              print('No profile image selected');
              _showSnackBar('Please select a profile image', isError: true);
              return;
            }

            _registerFormKey.currentState!.save();
            print('Form saved: name=$_name email=$_email');

            // Show loading
            _showLoadingDialog();

            String? _uid = await _auth
                .registerUserUsingEmailAndPassword(_email!, _password!);
            print('registerUserUsingEmailAndPassword returned uid=$_uid');

            if (_uid == null) {
              Navigator.pop(context); // Close loading
              _showSnackBar('Failed to register user', isError: true);
              return;
            }

            String? _imageURL =
            await _cloudStorage.uploadUserImage(_profileImage!);
            print('uploadUserImage returned url=$_imageURL');

            if (_imageURL == null) {
              Navigator.pop(context); // Close loading
              _showSnackBar('Failed to upload profile image', isError: true);
              return;
            }

            await _db.createUser(_uid, _email!, _name!, _imageURL);
            print('createUser completed for uid=$_uid');

            Navigator.pop(context); // Close loading
            _showSnackBar('Registration successful!', isError: false);

            TextInput.finishAutofillContext();

            Future.delayed(Duration(seconds: 1), () {
              _navigation.goBack();
            });
          },
          borderRadius: BorderRadius.circular(16),
          child: Center(
            child: Text(
              'Create Account',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.white,
                letterSpacing: 0.5,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFooter() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Text(
            'Already have an account?',
            style: TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          TextButton(
            onPressed: () => _navigation.goBack(),
            child: Text(
              'Sign In',
              style: TextStyle(
                color: Color.fromRGBO(88, 86, 214, 1.0),
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              isError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
            ),
            SizedBox(width: 12),
            Expanded(
              child: Text(
                message,
                style: TextStyle(fontSize: 14),
              ),
            ),
          ],
        ),
        backgroundColor: isError
            ? Colors.red.shade600
            : Colors.green.shade600,
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        margin: EdgeInsets.all(16),
        duration: Duration(seconds: 3),
      ),
    );
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => Center(
        child: Container(
          padding: EdgeInsets.all(24),
          decoration: BoxDecoration(
            color: Color.fromRGBO(30, 29, 37, 1.0),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(
                  Color.fromRGBO(88, 86, 214, 1.0),
                ),
              ),
              SizedBox(height: 16),
              Text(
                'Creating your account...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 14,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}