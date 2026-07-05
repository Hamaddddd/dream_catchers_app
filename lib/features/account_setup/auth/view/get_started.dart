import 'package:flutter/material.dart';
import 'package:dream_catchers_app/core/routes/app_navigator.dart';
import '../../../../core/utils/app_colors.dart';
import '../../../../core/utils/text_styles.dart';

class GetStarted extends StatelessWidget {
  const GetStarted({super.key});

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.of(context).size;
    final headerHeight = size.height * 0.55;

    return Scaffold(
      backgroundColor: AppColors.primary,
      body: Column(
        children: [
          ClipPath(
            clipper: HeaderClipper(),
            child: Container(
              width: double.infinity,
              height: headerHeight,
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  colors: [
                    AppColors.gradientStart,
                    AppColors.gradientEnd,
                  ],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                ),
              ),
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Dream',
                      style: TextStyles.appNameDream,
                    ),
                    const SizedBox(height: 2),
                    const Text(
                      'Catchers',
                      style: TextStyles.appNameCatchers,
                    ),
                  ],
                ),
              ),
            ),
          ),

          Expanded(
            child: SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 24.0),
                child: Column(
                  children: [
                    const SizedBox(height: 32),
                    const Text(
                      'Catch your dreams, share your story',
                      style: TextStyles.tagline,
                      textAlign: TextAlign.center,
                    ),
                    const Spacer(),

                    SizedBox(
                      width: double.infinity,
                      height: 56,
                      child: ElevatedButton(
                        onPressed: () {
                          AppNavigator.toEmailPassword(isSignUp: true);
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.buttonBlue,
                          foregroundColor: AppColors.primary,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Sign up',
                          style: TextStyles.buttonText,
                        ),
                      ),
                    ),
                    
                    const SizedBox(height: 20),

                    GestureDetector(
                      onTap: () {
                        AppNavigator.toEmailPassword(isSignUp: false);
                      },
                      child: RichText(
                        text: const TextSpan(
                          text: 'Already joined? ',
                          style: TextStyles.footerNormal,
                          children: [
                            TextSpan(
                              text: 'Sign in',
                              style: TextStyles.footerLink,
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class HeaderClipper extends CustomClipper<Path> {
  @override
  Path getClip(Size size) {
    final path = Path();
    path.lineTo(0, size.height - 80);
    
    // Draw a smooth curve bulging downwards to the bottom-right corner.
    path.quadraticBezierTo(
      size.width / 2,
      size.height + 60, // Bulge apex
      size.width,
      size.height - 80,
    );
    
    path.lineTo(size.width, 0);
    path.close();
    return path;
  }

  @override
  bool shouldReclip(CustomClipper<Path> oldClipper) => false;
}
