import 'package:flutter/material.dart';
import '../shared_widgets/custom_text_field.dart';
import '../theme/app_theme.dart';
import '../trips_and_places/main_nav_screen.dart';
import 'auth_provider.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _auth = AuthProvider.instance;

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmPasswordController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    final success = await _auth.register(
      fullName: _fullNameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;

    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Գրանցումը հաջողությամբ ավարտվեց'),
          backgroundColor: AppColors.success,
        ),
      );
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (_) => const MainNavScreen()),
            (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ստեղծել հաշիվ'),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: _auth,
          builder: (context, _) {
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    const Text(
                      'Միացիր TravelBuddie-ին',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textDark,
                      ),
                    ),
                    const SizedBox(height: 6),
                    const Text(
                      'Պահպանիր քո ուղևորությունները, ցանկալի վայրերն ու բյուջեն մեկ տեղում',
                      style: TextStyle(
                        fontSize: 14,
                        color: AppColors.textGrey,
                      ),
                    ),
                    const SizedBox(height: 24),

                    if (_auth.errorMessage != null) ...[
                      Container(
                        padding: const EdgeInsets.all(12),
                        margin: const EdgeInsets.only(bottom: 16),
                        decoration: BoxDecoration(
                          color: AppColors.error.withValues(alpha: 0.1),
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: AppColors.error.withValues(alpha: 0.4),
                          ),
                        ),
                        child: Row(
                          children: [
                            const Icon(
                              Icons.error_outline_rounded,
                              color: AppColors.error,
                              size: 20,
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(
                                _auth.errorMessage!,
                                style: const TextStyle(
                                  color: AppColors.error,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],

                    CustomTextField(
                      controller: _fullNameController,
                      label: 'Անուն Ազգանուն',
                      icon: Icons.person_rounded,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Մուտքագրեք ձեր անունը և ազգանունը';
                        }
                        if (val.trim().length < 2) {
                          return 'Անունը չափազանց կարճ է';
                        }
                        return null;
                      },
                    ),

                    CustomTextField(
                      controller: _emailController,
                      label: 'Էլ. փոստ',
                      icon: Icons.email_rounded,
                      keyboardType: TextInputType.emailAddress,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Մուտքագրեք էլ. փոստը';
                        }
                        if (!val.contains('@') || !val.contains('.')) {
                          return 'Մուտքագրեք ճիշտ էլ. փոստ';
                        }
                        return null;
                      },
                    ),

                    CustomTextField(
                      controller: _passwordController,
                      label: 'Գաղտնաբառ',
                      icon: Icons.lock_rounded,
                      isPassword: true,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Մուտքագրեք գաղտնաբառը';
                        }
                        if (val.trim().length < 6) {
                          return 'Գաղտնաբառը պետք է լինի առնվազն 6 նիշ';
                        }
                        return null;
                      },
                    ),

                    CustomTextField(
                      controller: _confirmPasswordController,
                      label: 'Կրկնել գաղտնաբառը',
                      icon: Icons.lock_outline_rounded,
                      isPassword: true,
                      validator: (val) {
                        if (val == null || val.trim().isEmpty) {
                          return 'Կրկնեք գաղտնաբառը';
                        }
                        if (val != _passwordController.text) {
                          return 'Գաղտնաբառերը չեն համընկնում';
                        }
                        return null;
                      },
                    ),

                    const SizedBox(height: 12),

                    ElevatedButton(
                      onPressed: _auth.isLoading ? null : _handleRegister,
                      child: _auth.isLoading
                          ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(
                          strokeWidth: 2.5,
                          color: Colors.white,
                        ),
                      )
                          : const Text('Գրանցվել'),
                    ),

                    const SizedBox(height: 20),

                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        const Text(
                          'Արդեն ունե՞ս հաշիվ։ ',
                          style: TextStyle(
                            color: AppColors.textGrey,
                            fontSize: 14,
                          ),
                        ),
                        GestureDetector(
                          onTap: () {
                            _auth.clearError();
                            Navigator.pop(context);
                          },
                          child: const Text(
                            'Մուտք գործել',
                            style: TextStyle(
                              color: AppColors.primary,
                              fontWeight: FontWeight.bold,
                              fontSize: 14,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}