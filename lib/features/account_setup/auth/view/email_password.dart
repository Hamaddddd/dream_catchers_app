import 'package:flutter/material.dart';
import 'package:get/get.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/text_styles.dart';
import '../../../../core/widgets/reuseable_textfield.dart';
import '../../../../core/widgets/custom_dialog.dart';
import 'package:dream_catchers_app/core/routes/app_navigator.dart';
import '../controller/auth_controller.dart';

class EmailPasswordScreen extends StatefulWidget {
  final bool isSignUp;

  const EmailPasswordScreen({
    super.key,
    required this.isSignUp,
  });

  @override
  State<EmailPasswordScreen> createState() => _EmailPasswordScreenState();
}

class _EmailPasswordScreenState extends State<EmailPasswordScreen> {
  final _authController = Get.find<AuthController>();
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  bool _obscurePassword = true;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 24.0),
              child: ConstrainedBox(
                constraints: BoxConstraints(
                  minHeight: constraints.maxHeight,
                ),
                child: IntrinsicHeight(
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SizedBox(height: 16),

                        Align(
                          alignment: Alignment.centerLeft,
                          child: GestureDetector(
                            onTap: () => AppNavigator.pop(),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: AppColors.primary,
                                border: Border.all(color: const Color(0xFFE5E7EB)),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: const Icon(
                                Icons.arrow_back_ios_new_rounded,
                                size: 18,
                                color: AppColors.black,
                              ),
                            ),
                          ),
                        ),
                        
                        const SizedBox(height: 32),

                        Text(
                          widget.isSignUp ? 'Register' : 'Welcome Back!',
                          style: TextStyles.screenTitle,
                        ),
                        
                        const SizedBox(height: 8),

                        Text(
                          widget.isSignUp
                              ? 'Sign up to start sharing and exploring dreams.'
                              : 'Sign in to catch up on what you\'ve missed.',
                          style: TextStyles.screenSubtitle,
                        ),
                        
                        const SizedBox(height: 32),

                        const Text(
                          'Email',
                          style: TextStyles.inputLabel,
                        ),
                        const SizedBox(height: 8),

                        ReusableTextField(
                          controller: _emailController,
                          hintText: 'Enter email address',
                          keyboardType: TextInputType.emailAddress,
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Please enter your email';
                            }
                            final emailRegex = RegExp(r'^[^@]+@[^@]+\.[^@]+$');
                            if (!emailRegex.hasMatch(value)) {
                              return 'Please enter a valid email address';
                            }
                            return null;
                          },
                        ),
                        
                        const SizedBox(height: 24),

                        const Text(
                          'Password',
                          style: TextStyles.inputLabel,
                        ),
                        const SizedBox(height: 8),

                        ReusableTextField(
                          controller: _passwordController,
                          hintText: 'Enter password',
                          obscureText: _obscurePassword,
                          keyboardType: TextInputType.visiblePassword,
                          suffixIcon: IconButton(
                            icon: Icon(
                              _obscurePassword 
                                  ? Icons.visibility_off_outlined 
                                  : Icons.visibility_outlined,
                              color: AppColors.textGray,
                              size: 20,
                            ),
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Please enter your password';
                            }
                            if (value.length < 6) {
                              return 'Password must be at least 6 characters long';
                            }
                            return null;
                          },
                        ),
                        
                        const Spacer(),
                        const SizedBox(height: 32),

                        SizedBox(
                          width: double.infinity,
                          height: 56,
                          child: ElevatedButton(
                            onPressed: () async {
                              if (_formKey.currentState!.validate()) {
                                final email = _emailController.text.trim();
                                final password = _passwordController.text.trim();

                                 if (widget.isSignUp) {
                                  final success = await _authController.signUp(context, email, password);
                                  if (success && context.mounted) {
                                    await CustomDialog.show(
                                      context,
                                      title: 'Check your Inbox',
                                      message: 'A verification link has been sent to $email. Please verify your email, then sign in to complete your profile.',
                                    );
                                    if (context.mounted) {
                                      AppNavigator.pop();
                                    }
                                  }
                                } else {
                                  final success = await _authController.signIn(context, email, password);
                                  if (success && context.mounted) {
                                    final hasProfile = await _authController.userHasProfile();
                                    if (context.mounted) {
                                      if (hasProfile) {
                                        AppNavigator.toPosts();
                                      } else {
                                        AppNavigator.toUserDetails(
                                          initialEmail: email,
                                        );
                                      }
                                    }
                                  }
                                }
                              }
                            },
                            style: ElevatedButton.styleFrom(
                              backgroundColor: AppColors.buttonBlue,
                              foregroundColor: AppColors.primary,
                              elevation: 0,
                              shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12),
                              ),
                            ),
                            child: Obx(() {
                              if (_authController.isLoading.value) {
                                return const SizedBox(
                                  height: 20,
                                  width: 20,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.5,
                                    color: AppColors.primary,
                                  ),
                                );
                              }
                              return const Text(
                                'Continue',
                                style: TextStyles.buttonText,
                              );
                            }),
                          ),
                        ),
                        const SizedBox(height: 24),
                      ],
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}
