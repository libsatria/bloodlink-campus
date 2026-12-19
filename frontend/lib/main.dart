
import 'package:flutter/material.dart';

import 'models/user_model.dart';
import 'pages/admin/admin_dashboard.dart';
import 'pages/donor/donor_dashboard.dart';
import 'pages/recipient/recipient_dashboard.dart';
import 'services/auth_service.dart';

void main() {
  runApp(const BloodLinkApp());
}


class BloodLinkApp extends StatelessWidget {
  const BloodLinkApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'BloodLink Campus',
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Roboto',
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF9F1D35),
        ),
        scaffoldBackgroundColor: const Color(0xFFF8F8FA),
      ),
      routes: {
        '/login': (context) => const LoginPage(),
      },
      home: const LoginPage(),
    );
  }
}



class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  final AuthService _authService = AuthService();

  bool _obscurePassword = true;
  bool _isLoading = false;

  static const Color primary = Color(0xFF9F1D35);
  static const Color darkRed = Color(0xFF741629);

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // ============================================================
  // LOGIN MELALUI BACKEND API
  // ============================================================


Future<void> _handleLogin() async {
  if (!_formKey.currentState!.validate() || _isLoading) {
    return;
  }

  setState(() {
    _isLoading = true;
  });

  bool loginSuccess = false;

  try {
    final result = await _authService.login(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;

    final data = result['data'];

    if (data is! Map<String, dynamic>) {
      throw Exception('Data login dari server tidak valid.');
    }

    final userData = data['user'];

    if (userData is! Map<String, dynamic>) {
      throw Exception('Data pengguna tidak ditemukan.');
    }

    final user = UserModel.fromJson(userData);

    late final Widget destination;

    switch (user.role.toLowerCase()) {
      case 'pendonor':
        destination = DonorDashboard(user: user);
        break;

      case 'penerima':
        destination = RecipientDashboard(user: user);
        break;

      case 'admin':
        destination = AdminDashboard(user: user);
        break;

      default:
        await _authService.logout();
        throw Exception(
          'Role pengguna tidak dikenali: ${user.role}',
        );
    }

    if (!mounted) return;

    loginSuccess = true;

    Navigator.of(context).pushReplacement(
      MaterialPageRoute(
        builder: (context) => destination,
      ),
    );
  } catch (error) {
    if (!mounted) return;

    final message = error.toString().replaceFirst(
      'Exception: ',
      '',
    );

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: Colors.red,
      ),
    );
  } finally {
    if (mounted && !loginSuccess) {
      setState(() {
        _isLoading = false;
      });
    }
  }
}


  // ============================================================
  // HALAMAN UTAMA LOGIN
  // ============================================================

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.of(context).size.width;
    final isDesktop = width >= 850;

    return Scaffold(
      body: SafeArea(
        child: isDesktop
            ? Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: _buildBrandPanel(),
                  ),
                  Expanded(
                    flex: 6,
                    child: Center(
                      child: SingleChildScrollView(
                        padding: const EdgeInsets.all(28),
                        child: ConstrainedBox(
                          constraints: const BoxConstraints(
                            maxWidth: 430,
                          ),
                          child: _buildLoginForm(),
                        ),
                      ),
                    ),
                  ),
                ],
              )
            : Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 24,
                    vertical: 30,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(
                      maxWidth: 430,
                    ),
                    child: _buildLoginForm(),
                  ),
                ),
              ),
      ),
    );
  }

  // ============================================================
  // BRANDING PANEL
  // ============================================================

  Widget _buildBrandPanel() {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [primary, darkRed],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      padding: const EdgeInsets.all(45),
      child: LayoutBuilder(
        builder: (context, constraints) {
          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Flexible(
                flex: 5,
                child: Center(
                  child: Image.asset(
                    'assets/images/ilustrasi_bloodlink_donation.png',
                    fit: BoxFit.contain,
                    width: constraints.maxWidth * 0.85,
                  ),
                ),
              ),
              const SizedBox(height: 25),
              const Text(
                'BloodLink\nCampus',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 43,
                  fontWeight: FontWeight.bold,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: 20),
              Text(
                'Menghubungkan kepedulian, '
                'mempertemukan kebutuhan darah '
                'dengan calon pendonor di lingkungan kampus.',
                style: TextStyle(
                  color: Colors.white.withValues(alpha: 0.9),
                  fontSize: 16,
                  height: 1.7,
                ),
              ),
              const SizedBox(height: 35),
              const Row(
                children: [
                  Icon(
                    Icons.favorite_rounded,
                    color: Colors.white,
                    size: 22,
                  ),
                  SizedBox(width: 10),
                  Expanded(
                    child: Text(
                      'Setetes darah, harapan bagi sesama.',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 14,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  // ============================================================
  // FORM LOGIN
  // ============================================================

  Widget _buildLoginForm() {
    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Image.asset(
              'assets/logos/bloodlink_logo_default.png',
              width: 155,
              height: 105,
              fit: BoxFit.contain,
            ),
          ),

          const SizedBox(height: 20),

          const Text(
            'Selamat Datang!',
            style: TextStyle(
              fontSize: 29,
              fontWeight: FontWeight.bold,
              color: Color(0xFF252525),
            ),
          ),

          const SizedBox(height: 9),

          const Text(
            'Masuk ke akun BloodLink Campus Anda.',
            style: TextStyle(
              color: Colors.black54,
              fontSize: 14,
            ),
          ),

          const SizedBox(height: 35),

          // EMAIL
          const Text(
            'Email',
            style: TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 9),

          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            decoration: _inputDecoration(
              hint: 'Masukkan email Anda',
              icon: Icons.email_outlined,
            ),
            validator: (value) {
              if (value == null || value.trim().isEmpty) {
                return 'Email wajib diisi.';
              }

              if (!RegExp(
                r'^[^@\s]+@[^@\s]+\.[^@\s]+$',
              ).hasMatch(value.trim())) {
                return 'Format email tidak valid.';
              }

              return null;
            },
          ),

          const SizedBox(height: 22),

          // PASSWORD
          const Text(
            'Password',
            style: TextStyle(
              fontWeight: FontWeight.w600,
            ),
          ),

          const SizedBox(height: 9),

          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            decoration: _inputDecoration(
              hint: 'Masukkan password Anda',
              icon: Icons.lock_outline,
            ).copyWith(
              suffixIcon: IconButton(
                onPressed: () {
                  setState(() {
                    _obscurePassword = !_obscurePassword;
                  });
                },
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
            validator: (value) {
              if (value == null || value.isEmpty) {
                return 'Password wajib diisi.';
              }

              return null;
            },
          ),

          const SizedBox(height: 30),

          // TOMBOL LOGIN
          SizedBox(
            width: double.infinity,
            height: 52,
            child: FilledButton(
              onPressed: _isLoading ? null : _handleLogin,
              style: FilledButton.styleFrom(
                backgroundColor: primary,
                foregroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: _isLoading
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation(
                          Colors.white,
                        ),
                      ),
                    )
                  : const Text(
                      'Masuk',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),

          const SizedBox(height: 25),

          const Center(
            child: Text(
              'BloodLink Campus',
              style: TextStyle(
                color: Colors.black54,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),

          const SizedBox(height: 8),

          const Center(
            child: Text(
              'Platform simulasi layanan donor darah kampus',
              textAlign: TextAlign.center,
              style: TextStyle(
                color: Colors.black45,
                fontSize: 11,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============================================================
  // INPUT DECORATION
  // ============================================================

  InputDecoration _inputDecoration({
    required String hint,
    required IconData icon,
  }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: Icon(
        icon,
        color: Colors.grey,
      ),
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE3E3E8),
        ),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE3E3E8),
        ),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: primary,
          width: 1.5,
        ),
      ),
    );
  }
}
