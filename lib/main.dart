import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'widgets/animated_avatar.dart';
import 'services/auth_service.dart';
import 'utils/supabase_config.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  
  await SupabaseConfig.initialize();


  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: AuthScreen(),
    );
  }
}

/* ========================= AUTH SCREEN ========================= */

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key});

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  bool isLogin = true;
  bool isPasswordFocused = false;
  double lookValue = 0;

  bool isLoading = false;
  bool showSuccess = false;
  bool showFailure = false;

  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final usernameController = TextEditingController();

  final emailFocus = FocusNode();
  final passwordFocus = FocusNode();
  final usernameFocus = FocusNode();

  @override
  void initState() {
    super.initState();
    emailFocus.addListener(_handleFocusChange);
    passwordFocus.addListener(_handleFocusChange);
    usernameFocus.addListener(_handleFocusChange);
  }

  void _handleFocusChange() {
    final hasFocus =
        emailFocus.hasFocus ||
        passwordFocus.hasFocus ||
        usernameFocus.hasFocus;

    if (!hasFocus) {
      setState(() {
        isPasswordFocused = false;
        lookValue = 0; // return avatar to idle
      });
    }
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    usernameController.dispose();
    emailFocus.dispose();
    passwordFocus.dispose();
    usernameFocus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF7F2F7),
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            children: [
              AnimatedAvatar(
                isPasswordFocused: isPasswordFocused,
                lookValue: lookValue,
                success: showSuccess,
                failure: showFailure,
              ),

              const SizedBox(height: 20),

              isLogin ? _loginForm() : _signupForm(),

              const Spacer(),

              GestureDetector(
                onTap: () {
                  setState(() {
                    isLogin = !isLogin;
                    showSuccess = false;
                    showFailure = false;
                    lookValue = 0;
                    isPasswordFocused = false;
                  });
                },
                child: Text(
                  isLogin
                      ? "Don’t have an account? Sign up!"
                      : "Already have an account? Login",
                  style: const TextStyle(
                    color: Colors.blue,
                    fontSize: 16,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /* ---------------- LOGIN FORM ---------------- */

  Widget _loginForm() {
    return Column(
      children: [
        TextField(
          controller: emailController,
          focusNode: emailFocus,
          decoration: const InputDecoration(labelText: 'Email'),
          onChanged: (v) => setState(() => lookValue = v.length * 4),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: passwordController,
          focusNode: passwordFocus,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Password'),
          onTap: () => setState(() => isPasswordFocused = true),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: isLoading ? null : _login,
          child: isLoading
              ? const CircularProgressIndicator()
              : const Text('Login'),
        ),
      ],
    );
  }

  /* ---------------- SIGNUP FORM ---------------- */

  Widget _signupForm() {
    return Column(
      children: [
        TextField(
          controller: usernameController,
          focusNode: usernameFocus,
          decoration: const InputDecoration(labelText: 'Username'),
          onChanged: (v) => setState(() => lookValue = v.length * 4),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: emailController,
          focusNode: emailFocus,
          decoration: const InputDecoration(labelText: 'Email'),
          onChanged: (v) => setState(() => lookValue = v.length * 4),
        ),
        const SizedBox(height: 16),
        TextField(
          controller: passwordController,
          focusNode: passwordFocus,
          obscureText: true,
          decoration: const InputDecoration(labelText: 'Password'),
          onTap: () => setState(() => isPasswordFocused = true),
        ),
        const SizedBox(height: 16),
        ElevatedButton(
          onPressed: isLoading ? null : _signup,
          child: isLoading
              ? const CircularProgressIndicator()
              : const Text('Sign Up'),
        ),
      ],
    );
  }

  /* ---------------- AUTH LOGIC ---------------- */

  Future<void> _login() async {
    setState(() {
      isLoading = true;
      showSuccess = false;
      showFailure = false;
    });

    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      setState(() => showSuccess = true);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Login successful')),
      );

      await Future.delayed(const Duration(milliseconds: 900));

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } catch (e) {
      setState(() => showFailure = true);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(e.toString())),
      );
    }

    setState(() => isLoading = false);
  }

  Future<void> _signup() async {
  setState(() {
    isLoading = true;
    showSuccess = false;
    showFailure = false;
  });

  try {
    final res = await Supabase.instance.client.auth.signUp(
      email: emailController.text.trim(),
      password: passwordController.text.trim(),
    );

    /// 🔴 CASE: EMAIL ALREADY EXISTS
    /// Supabase reuses the account and creates a session
    if (res.user != null && res.user!.identities!.isEmpty) {
      // ⛔ FORCE LOGOUT (CRITICAL)
      await Supabase.instance.client.auth.signOut();

      setState(() {
        showFailure = true;
        isLogin = true; // switch to login UI
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Account already exists. Please log in."),
        ),
      );

      return; // ⛔ DO NOT NAVIGATE
    }

    /// ✅ CASE: NEW USER
    setState(() => showSuccess = true);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          "Signup successful. Please check your email before logging in.",
        ),
      ),
    );

    // ⛔ IMPORTANT:
    // DO NOT navigate to HomeScreen on signup

  } catch (e) {
    setState(() => showFailure = true);

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(e.toString())),
    );
  }

  setState(() => isLoading = false);
}

}

/* ========================= HOME SCREEN ========================= */

class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final user = Supabase.instance.client.auth.currentUser;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Home'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await Supabase.instance.client.auth.signOut();
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(builder: (_) => const AuthScreen()),
              );
            },
          ),
        ],
      ),
      body: Center(
        child: Text(
          'Welcome ${user?.email ?? ''}',
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
