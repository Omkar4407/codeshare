import 'dart:ui';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import '../services/auth_service.dart';
import '../utils/animations.dart';
import '../utils/text_utils.dart';
import '../data/bg_data.dart';

class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final AuthService _authService = AuthService();
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _nameController = TextEditingController();
  
  int selectedIndex = 0;
  bool showOption = false;
  bool _isLogin = true;
  bool _isLoading = false;
  bool _obscurePassword = true;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _nameController.dispose();
    super.dispose();
  }

  void _toggleMode() {
    setState(() {
      _isLogin = !_isLogin;
      _errorMessage = null;
      _formKey.currentState?.reset();
    });
  }

  Future<void> _handleSubmit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      if (_isLogin) {
        // Login
        try {
          await _authService.login(
            _emailController.text.trim(),
            _passwordController.text,
          );

          if (mounted) {
            // Navigate to home page (will be created later)
            Navigator.of(context).pushReplacementNamed('/home');
          }
        } on AuthException catch (e) {
          setState(() {
            _errorMessage = e.message;
          });
        } catch (e) {
          setState(() {
            _errorMessage = 'An error occurred. Please try again.';
          });
        }
      } else {
        // Register
        final result = await _authService.register(
          _emailController.text.trim(),
          _passwordController.text,
          _nameController.text.trim(),
        );

        if (result.success && mounted) {
          if (result.requiresEmailConfirmation) {
            // Email confirmation required - show success message
            setState(() {
              _errorMessage = null;
            });
            
            // Show success dialog
            if (mounted) {
              showDialog(
                context: context,
                builder: (context) => AlertDialog(
                  title: const Text('Account Created'),
                  content: Text(result.message ?? 'Account created. Please verify your email.'),
                  actions: [
                    TextButton(
                      onPressed: () {
                        Navigator.of(context).pop();
                        // Switch to login mode
                        _toggleMode();
                      },
                      child: const Text('OK'),
                    ),
                  ],
                ),
              );
            }
          } else {
            // No email confirmation required - auto login
            try {
              await _authService.login(
                _emailController.text.trim(),
                _passwordController.text,
              );

              if (mounted) {
                Navigator.of(context).pushReplacementNamed('/home');
              }
            } catch (e) {
              setState(() {
                _errorMessage = 'Registration successful, but login failed. Please try logging in.';
              });
            }
          }
        } else {
          // Registration failed
          setState(() {
            _errorMessage = result.message ?? 'Registration failed. Please try again.';
          });
        }
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'An error occurred. Please try again.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: Container(
        margin: const EdgeInsets.symmetric(vertical: 10),
        height: 49,
        width: double.infinity,
        child: Row(
          children: [
            Expanded(
              child: showOption
                  ? ShowUpAnimation(
                      delay: 100,
                      child: ListView.builder(
                        shrinkWrap: true,
                        itemCount: bgList.length,
                        scrollDirection: Axis.horizontal,
                        itemBuilder: (context, index) {
                          return GestureDetector(
                            onTap: () {
                              setState(() {
                                selectedIndex = index;
                              });
                            },
                            child: CircleAvatar(
                              radius: 30,
                              backgroundColor: selectedIndex == index
                                  ? Colors.white
                                  : Colors.transparent,
                              child: Padding(
                                padding: const EdgeInsets.all(1),
                                child: CircleAvatar(
                                  radius: 30,
                                  backgroundImage: AssetImage(bgList[index]),
                                ),
                              ),
                            ),
                          );
                        },
                      ),
                    )
                  : const SizedBox(),
            ),
            const SizedBox(width: 20),
            showOption
                ? GestureDetector(
                    onTap: () {
                      setState(() {
                        showOption = false;
                      });
                    },
                    child: const Icon(Icons.close, color: Colors.white, size: 30),
                  )
                : GestureDetector(
                    onTap: () {
                      setState(() {
                        showOption = true;
                      });
                    },
                    child: CircleAvatar(
                      backgroundColor: Colors.white,
                      child: Padding(
                        padding: const EdgeInsets.all(1),
                        child: CircleAvatar(
                          radius: 30,
                          backgroundImage: AssetImage(bgList[selectedIndex]),
                        ),
                      ),
                    ),
                  )
          ],
        ),
      ),
      body: Container(
        height: double.infinity,
        width: double.infinity,
        decoration: BoxDecoration(
          image: DecorationImage(
            image: AssetImage(bgList[selectedIndex]),
            fit: BoxFit.fill,
          ),
        ),
        alignment: Alignment.center,
        child: SingleChildScrollView(
          child: Container(
            height: _isLogin ? 450 : 550,
            width: double.infinity,
            margin: const EdgeInsets.symmetric(horizontal: 30),
            decoration: BoxDecoration(
              border: Border.all(color: Colors.white),
              borderRadius: BorderRadius.circular(15),
              color: Colors.black.withValues(alpha: 0.1),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(20),
              child: BackdropFilter(
                filter: ImageFilter.blur(sigmaY: 5, sigmaX: 5),
                child: Padding(
                  padding: const EdgeInsets.all(25),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Spacer(),
                        Center(
                          child: TextUtil(
                            text: _isLogin ? "Login" : "Register",
                            weight: true,
                            size: 30,
                          ),
                        ),
                        const Spacer(),
                        // Name field (only for registration)
                        if (!_isLogin) ...[
                          TextUtil(text: "Full Name"),
                          Container(
                            height: 35,
                            decoration: const BoxDecoration(
                              border: Border(bottom: BorderSide(color: Colors.white)),
                            ),
                            child: TextFormField(
                              controller: _nameController,
                              style: const TextStyle(color: Colors.white),
                              decoration: const InputDecoration(
                                suffixIcon: Icon(Icons.person, color: Colors.white),
                                fillColor: Colors.white,
                                border: InputBorder.none,
                              ),
                              validator: (value) {
                                if (value == null || value.trim().isEmpty) {
                                  return '';
                                }
                                return null;
                              },
                            ),
                          ),
                          const Spacer(),
                        ],
                        TextUtil(text: "Email"),
                        Container(
                          height: 35,
                          decoration: const BoxDecoration(
                            border: Border(bottom: BorderSide(color: Colors.white)),
                          ),
                          child: TextFormField(
                            controller: _emailController,
                            keyboardType: TextInputType.emailAddress,
                            style: const TextStyle(color: Colors.white),
                            decoration: const InputDecoration(
                              suffixIcon: Icon(Icons.mail, color: Colors.white),
                              fillColor: Colors.white,
                              border: InputBorder.none,
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return '';
                              }
                              if (!value.contains('@') || !value.contains('.')) {
                                return '';
                              }
                              return null;
                            },
                          ),
                        ),
                        const Spacer(),
                        TextUtil(text: "Password"),
                        Container(
                          height: 35,
                          decoration: const BoxDecoration(
                            border: Border(bottom: BorderSide(color: Colors.white)),
                          ),
                          child: TextFormField(
                            controller: _passwordController,
                            obscureText: _obscurePassword,
                            style: const TextStyle(color: Colors.white),
                            decoration: InputDecoration(
                              suffixIcon: IconButton(
                                icon: Icon(
                                  _obscurePassword
                                      ? Icons.visibility
                                      : Icons.visibility_off,
                                  color: Colors.white,
                                ),
                                onPressed: () {
                                  setState(() {
                                    _obscurePassword = !_obscurePassword;
                                  });
                                },
                              ),
                              fillColor: Colors.white,
                              border: InputBorder.none,
                            ),
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return '';
                              }
                              if (!_isLogin && value.length < 6) {
                                return '';
                              }
                              return null;
                            },
                          ),
                        ),
                        const Spacer(),
                        // Error message
                        if (_errorMessage != null) ...[
                          Container(
                            padding: const EdgeInsets.symmetric(vertical: 8),
                            child: TextUtil(
                              text: _errorMessage!,
                              size: 12,
                              color: Colors.red[300],
                            ),
                          ),
                          const Spacer(),
                        ],
                        // Remember Me checkbox (for login only)
                        if (_isLogin) ...[
                          Row(
                            children: [
                              Container(
                                height: 15,
                                width: 15,
                                color: Colors.white,
                              ),
                              const SizedBox(width: 10),
                              Expanded(
                                child: TextUtil(
                                  text: "Remember Me , FORGET PASSWORD",
                                  size: 12,
                                  weight: true,
                                ),
                              )
                            ],
                          ),
                          const Spacer(),
                        ] else ...[
                          const Spacer(),
                        ],
                        // Login/Register button
                        GestureDetector(
                          onTap: _isLoading ? null : _handleSubmit,
                          child: Container(
                            height: 40,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(30),
                            ),
                            alignment: Alignment.center,
                            child: _isLoading
                                ? const SizedBox(
                                    height: 20,
                                    width: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      valueColor: AlwaysStoppedAnimation<Color>(Colors.black),
                                    ),
                                  )
                                : TextUtil(
                                    text: _isLogin ? "Log In" : "Sign Up",
                                    color: Colors.black,
                                  ),
                          ),
                        ),
                        const Spacer(),
                        // Toggle between login and register
                        Center(
                          child: GestureDetector(
                            onTap: _toggleMode,
                            child: TextUtil(
                              text: _isLogin
                                  ? "Don't have a account REGISTER"
                                  : "Already have an account LOGIN",
                              size: 12,
                              weight: true,
                            ),
                          ),
                        ),
                        const Spacer(),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

