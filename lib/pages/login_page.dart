import 'package:flutter/material.dart';
import '../widgets/custom_input_fields.dart';
import '../widgets/rounded_button.dart';
import '../providers/authentication_provider.dart';
import '../services/navigation_service.dart';
import 'package:provider/provider.dart';
import 'package:get_it/get_it.dart';

class LoginPage extends StatefulWidget {
  @override
  State<StatefulWidget> createState() {
    return _LoginPageState();
  }
}

class _LoginPageState extends State<LoginPage> with TickerProviderStateMixin {
  late double _deviceHeight;
  late double _deviceWidth;
  late AuthenticationProvider _auth;
  late NavigationService _navigation;

  final _loginFormKey = GlobalKey<FormState>();

  String? _email;
  String? _password;

  late AnimationController _animationController;
  late AnimationController _floatingController;
  late Animation<double> _fadeAnimation;
  late Animation<Offset> _slideAnimation;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: Duration(milliseconds: 1200),
    );

    _floatingController = AnimationController(
      vsync: this,
      duration: Duration(seconds: 3),
    )..repeat(reverse: true);

    _fadeAnimation = Tween<double>(begin: 0.0, end: 1.0).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Interval(0.0, 0.6, curve: Curves.easeOut),
      ),
    );

    _slideAnimation = Tween<Offset>(
      begin: Offset(0, 0.5),
      end: Offset.zero,
    ).animate(
      CurvedAnimation(
        parent: _animationController,
        curve: Interval(0.2, 1.0, curve: Curves.easeOutCubic),
      ),
    );

    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    _floatingController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    _deviceHeight = MediaQuery.of(context).size.height;
    _deviceWidth = MediaQuery.of(context).size.width;
    _auth = Provider.of<AuthenticationProvider>(context);
    _navigation = GetIt.instance.get<NavigationService>();
    return _buildUI();
  }

  Widget _buildUI() {
    return Scaffold(
      body: Container(
        height: _deviceHeight,
        width: _deviceWidth,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color.fromRGBO(20, 19, 30, 1.0),
              Color.fromRGBO(36, 35, 49, 1.0),
              Color.fromRGBO(45, 43, 60, 1.0),
            ],
          ),
        ),
        child: Stack(
          children: [
            // Animated background elements
            ...List.generate(5, (index) => _buildFloatingBubble(index)),

            // Main content
            SafeArea(
              child: SingleChildScrollView(
                physics: BouncingScrollPhysics(),
                child: Container(
                  height: _deviceHeight - MediaQuery.of(context).padding.top,
                  padding: EdgeInsets.symmetric(horizontal: _deviceWidth * 0.08),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Spacer(flex: 2),
                      _buildHeader(),
                      Spacer(flex: 1),
                      _buildLoginForm(),
                      SizedBox(height: _deviceHeight * 0.03),
                      _buildLoginButton(),
                      SizedBox(height: _deviceHeight * 0.03),
                      _buildRegisterLink(),
                      Spacer(flex: 2),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFloatingBubble(int index) {
    final sizes = [150.0, 200.0, 120.0, 180.0, 100.0];
    final positions = [
      Offset(-50, 100),
      Offset(_deviceWidth - 100, 200),
      Offset(50, _deviceHeight - 300),
      Offset(_deviceWidth - 150, _deviceHeight - 400),
      Offset(_deviceWidth / 2, 150),
    ];

    return AnimatedBuilder(
      animation: _floatingController,
      builder: (context, child) {
        return Positioned(
          left: positions[index].dx,
          top: positions[index].dy + (20 * _floatingController.value),
          child: Container(
            width: sizes[index],
            height: sizes[index],
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  Color.fromRGBO(88, 86, 214, 0.15),
                  Color.fromRGBO(131, 58, 180, 0.05),
                  Colors.transparent,
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  Widget _buildHeader() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Column(
        children: [
          Container(
            padding: EdgeInsets.all(24),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color.fromRGBO(88, 86, 214, 1.0),
                  Color.fromRGBO(131, 58, 180, 1.0),
                ],
              ),
              boxShadow: [
                BoxShadow(
                  color: Color.fromRGBO(88, 86, 214, 0.5),
                  blurRadius: 40,
                  spreadRadius: 5,
                ),
              ],
            ),
            child: Icon(
              Icons.chat_bubble_rounded,
              size: 48,
              color: Colors.white,
            ),
          ),
          SizedBox(height: 30),
          ShaderMask(
            shaderCallback: (bounds) => LinearGradient(
              colors: [
                Color.fromRGBO(88, 86, 214, 1.0),
                Color.fromRGBO(131, 58, 180, 1.0),
              ],
            ).createShader(bounds),
            child: Text(
              'Chatify',
              style: TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.w800,
                color: Colors.white,
                letterSpacing: -1,
              ),
            ),
          ),
          SizedBox(height: 8),
          Text(
            'Sign in to continue',
            style: TextStyle(
              fontSize: 16,
              color: Colors.white54,
              fontWeight: FontWeight.w400,
              letterSpacing: 0.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginForm() {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Form(
          key: _loginFormKey,
          child: Column(
            children: [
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
              ),
              SizedBox(height: 20),
              _buildInputField(
                icon: Icons.lock_outline_rounded,
                hintText: "Password",
                obscureText: true,
                onSaved: (_value) {
                  setState(() {
                    _password = _value;
                  });
                },
                regEx: r".{8,}",
              ),
              SizedBox(height: 12),
              Align(
                alignment: Alignment.centerRight,
                child: TextButton(
                  onPressed: () {
                    // Forgot password
                  },
                  style: TextButton.styleFrom(
                    padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  ),
                  child: Text(
                    'Forgot Password?',
                    style: TextStyle(
                      color: Color.fromRGBO(88, 86, 214, 1.0),
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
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
  }) {
    return Container(
      decoration: BoxDecoration(
        color: Color.fromRGBO(45, 43, 60, 0.6),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Color.fromRGBO(88, 86, 214, 0.3),
          width: 1.5,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Row(
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 18),
            child: Icon(
              icon,
              color: Color.fromRGBO(88, 86, 214, 1.0),
              size: 22,
            ),
          ),
          Expanded(
            child: CustomTextFormField(
              onSaved: onSaved,
              regEx: regEx,
              hintText: hintText,
              obscureText: obscureText,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildLoginButton() {
    return SlideTransition(
      position: _slideAnimation,
      child: FadeTransition(
        opacity: _fadeAnimation,
        child: Container(
          height: 60,
          width: double.infinity,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [
                Color.fromRGBO(88, 86, 214, 1.0),
                Color.fromRGBO(131, 58, 180, 1.0),
              ],
            ),
            borderRadius: BorderRadius.circular(16),
            boxShadow: [
              BoxShadow(
                color: Color.fromRGBO(88, 86, 214, 0.5),
                blurRadius: 20,
                offset: Offset(0, 10),
              ),
            ],
          ),
          child: Material(
            color: Colors.transparent,
            child: InkWell(
              onTap: () async {
                if (_loginFormKey.currentState!.validate()) {
                  _loginFormKey.currentState!.save();

                  _showLoadingDialog();

                  try {
                    await _auth.loginUsingEmailAndPassword(_email!, _password!);
                    Navigator.pop(context);
                  } catch (error) {
                    Navigator.pop(context);
                    _showSnackBar('Login failed. Please check your credentials.', isError: true);
                  }
                }
              },
              borderRadius: BorderRadius.circular(16),
              child: Center(
                child: Text(
                  'Sign In',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 1,
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildRegisterLink() {
    return FadeTransition(
      opacity: _fadeAnimation,
      child: Container(
        padding: EdgeInsets.symmetric(vertical: 16, horizontal: 24),
        decoration: BoxDecoration(
          color: Color.fromRGBO(45, 43, 60, 0.4),
          borderRadius: BorderRadius.circular(30),
          border: Border.all(
            color: Color.fromRGBO(88, 86, 214, 0.2),
            width: 1,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              'Don\'t have an account?',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            SizedBox(width: 8),
            GestureDetector(
              onTap: () => _navigation.navigateToRoute('/register'),
              child: Text(
                'Sign Up',
                style: TextStyle(
                  color: Color.fromRGBO(88, 86, 214, 1.0),
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                  decoration: TextDecoration.underline,
                  decorationColor: Color.fromRGBO(88, 86, 214, 1.0),
                  decorationThickness: 2,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _showSnackBar(String message, {required bool isError}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Container(
          padding: EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                padding: EdgeInsets.all(8),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  shape: BoxShape.circle,
                ),
                child: Icon(
                  isError ? Icons.error_outline : Icons.check_circle_outline,
                  color: Colors.white,
                  size: 20,
                ),
              ),
              SizedBox(width: 16),
              Expanded(
                child: Text(
                  message,
                  style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
        backgroundColor: isError
            ? Color.fromRGBO(220, 53, 69, 1.0)
            : Color.fromRGBO(40, 167, 69, 1.0),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
        ),
        margin: EdgeInsets.all(20),
        duration: Duration(seconds: 3),
        elevation: 8,
      ),
    );
  }

  void _showLoadingDialog() {
    showDialog(
      context: context,
      barrierDismissible: false,
      barrierColor: Colors.black.withOpacity(0.7),
      builder: (context) => Center(
        child: Container(
          padding: EdgeInsets.all(32),
          margin: EdgeInsets.symmetric(horizontal: 40),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [
                Color.fromRGBO(45, 43, 60, 1.0),
                Color.fromRGBO(36, 35, 49, 1.0),
              ],
            ),
            borderRadius: BorderRadius.circular(24),
            border: Border.all(
              color: Color.fromRGBO(88, 86, 214, 0.3),
              width: 1.5,
            ),
            boxShadow: [
              BoxShadow(
                color: Color.fromRGBO(88, 86, 214, 0.3),
                blurRadius: 30,
                spreadRadius: 5,
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: LinearGradient(
                    colors: [
                      Color.fromRGBO(88, 86, 214, 0.3),
                      Color.fromRGBO(131, 58, 180, 0.3),
                    ],
                  ),
                ),
                child: CircularProgressIndicator(
                  strokeWidth: 3,
                  valueColor: AlwaysStoppedAnimation<Color>(
                    Color.fromRGBO(88, 86, 214, 1.0),
                  ),
                ),
              ),
              SizedBox(height: 24),
              Text(
                'Signing you in...',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                  letterSpacing: 0.5,
                ),
              ),
              SizedBox(height: 8),
              Text(
                'Please wait',
                style: TextStyle(
                  color: Colors.white60,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}