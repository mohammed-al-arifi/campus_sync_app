import 'package:campus_sync_app/screens/sign_up_screen.dart';
// import 'package:campus_sync_app/screens/signup_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isAdmin = false;
  bool _isLoading = false;

  bool _hidePassword = true;
  AutovalidateMode _autoValidateMode = AutovalidateMode.disabled;

  @override
  void initState() {
    super.initState();
    _emailController.text = 'me@me.com';
    _passwordController.text = '111111';
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  String? _validateEmail(String? v) {
    final value = (v ?? '').trim();
    if (value.isEmpty) return 'الإيميل مطلوب';

    final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
    if (!emailRegex.hasMatch(value)) return 'أدخل إيميل صالح ';
    return null;
  }

  String? _validatePassword(String? v) {
    final value = v ?? '';
    if (value.isEmpty) return 'كلمة المرور مطلوبة';
    if (value.length < 6) return 'يجب ان يكون طول كلمة المرور أكبر من او مساوي ل 6 حروف';
    return null;
  }

  void _showSnack(String msg) {
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  Future<void> _handleLogin() async {
    FocusScope.of(context).unfocus();

    setState(() {
      _autoValidateMode = AutovalidateMode.onUserInteraction;
    });

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    setState(() => _isLoading = true);

    final authProvider = context.read<AuthProvider>();
    final success = await authProvider.login(
      _emailController.text.trim(),
      _passwordController.text,
      _isAdmin,
    );

    if (!mounted) return;
    setState(() => _isLoading = false);

    if (!success) {

      _showSnack('تسجيل الدخول فشل ,راجع كلمة المرور والايميل ');
      return;
    }

  
    final name =
        authProvider.userName.isNotEmpty ? authProvider.userName : 'Welcome';
    final role = authProvider.isAdmin ? 'Admin' : 'Student';

    _showSnack('Welcome $name ($role) ✅');

    await Future.delayed(const Duration(milliseconds: 400));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        height: MediaQuery.of(context).size.height,
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Colors.blue.shade50, Colors.blue.shade100],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            child: Padding(
              padding: const EdgeInsets.all(24.0),
              child: Form(
                key: _formKey,
                autovalidateMode: _autoValidateMode,
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox(height: 40),

                    Icon(Icons.school, size: 80, color: Colors.blue.shade600),
                    const SizedBox(height: 20),

                    const Text(
                      'منصة تنسيق الجامعة',
                      style: TextStyle(
                        fontSize: 32,
                        fontWeight: FontWeight.bold,
                        color: Colors.black87,
                      ),
                    ),
                    const SizedBox(height: 8),

                    const Text(
                      'حياتك الجامعية متزامنة ',
                      style: TextStyle(fontSize: 14, color: Colors.grey),
                    ),
                    const SizedBox(height: 40),

                    // Role Selection
                    Row(
                      children: [
                        // Expanded(
                        //   child: GestureDetector(
                        //     onTap: () => setState(() => _isAdmin = false),
                        //     child: Container(
                        //       padding: const EdgeInsets.symmetric(vertical: 12),
                        //       decoration: BoxDecoration(
                        //         color: !_isAdmin
                        //             ? Colors.blue
                        //             : Colors.grey.shade200,
                        //         borderRadius: BorderRadius.circular(8),
                        //       ),
                        //       child: Text(
                        //         'Student',
                        //         textAlign: TextAlign.center,
                        //         style: TextStyle(
                        //           color:
                        //               !_isAdmin ? Colors.white : Colors.grey,
                        //           fontWeight: FontWeight.w600,
                        //         ),
                        //       ),
                        //     ),
                        //   ),
                        // ),
                        // const SizedBox(width: 12),
                        // Expanded(
                        //   child: GestureDetector(
                        //     onTap: () => setState(() => _isAdmin = true),
                        //     child: Container(
                        //       padding: const EdgeInsets.symmetric(vertical: 12),
                        //       decoration: BoxDecoration(
                        //         color: _isAdmin
                        //             ? Colors.blue
                        //             : Colors.grey.shade200,
                        //         borderRadius: BorderRadius.circular(8),
                        //       ),
                        //       child: Text(
                        //         'Admin',
                        //         textAlign: TextAlign.center,
                        //         style: TextStyle(
                        //           color:
                        //               _isAdmin ? Colors.white : Colors.grey,
                        //           fontWeight: FontWeight.w600,
                        //         ),
                        //       ),
                        //     ),
                        //   ),
                        // ),
                      ],
                    ),
                    const SizedBox(height: 24),

                    // Email Field
                    TextFormField(
                      controller: _emailController,
                      validator: _validateEmail,
                      keyboardType: TextInputType.emailAddress,
                      textInputAction: TextInputAction.next,
                      decoration: InputDecoration(
                        labelText: 'عنوان الايميل',
                        hintText: 'alex@uni.edu',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.email),
                      ),
                    ),
                    const SizedBox(height: 16),

                    // Password Field
                    TextFormField(
                      controller: _passwordController,
                      validator: _validatePassword,
                      obscureText: _hidePassword,
                      textInputAction: TextInputAction.done,
                      onFieldSubmitted:
                          (_) => _isLoading ? null : _handleLogin(),
                      decoration: InputDecoration(
                        labelText: 'كلمة المرور',
                        hintText: 'password123',
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                        prefixIcon: const Icon(Icons.lock),
                        suffixIcon: IconButton(
                          onPressed:
                              () => setState(
                                () => _hidePassword = !_hidePassword,
                              ),
                          icon: Icon(
                            _hidePassword
                                ? Icons.visibility_off
                                : Icons.visibility,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(height: 24),

                    // Sign In Button
                    SizedBox(
                      width: double.infinity,
                      height: 48,
                      child: ElevatedButton(
                        onPressed: _isLoading ? null : _handleLogin,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.blue,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(8),
                          ),
                        ),
                        child:
                            _isLoading
                                ? const SizedBox(
                                  height: 24,
                                  width: 24,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    valueColor: AlwaysStoppedAnimation<Color>(
                                      Colors.white,
                                    ),
                                  ),
                                )
                                : const Text(
                                  'تسجيل الدخول',
                                  style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                      ),
                    ),
                    const SizedBox(height: 16),

                    GestureDetector(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const SignupScreen(),
                          ),
                        );
                      },
                      child: Text(
                        "ليس لديك حساب من قبل ؟ أنشى حساب جديد",
                        style: TextStyle(
                          color: Colors.grey.shade600,
                          fontSize: 14,
                          decoration: TextDecoration.underline,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
