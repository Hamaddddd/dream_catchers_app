import 'package:flutter/material.dart';
import 'package:get/get.dart';

import 'package:dream_catchers_app/core/routes/app_navigator.dart';
import 'package:dream_catchers_app/core/widgets/app_dropdown_field.dart';
import 'package:dream_catchers_app/core/widgets/birthday_date_picker.dart';
import 'package:dream_catchers_app/core/widgets/custom_dialog.dart';
import 'package:dream_catchers_app/core/widgets/reuseable_textfield.dart';
import 'package:dream_catchers_app/core/utils/app_colors.dart';
import 'package:dream_catchers_app/core/utils/text_styles.dart';
import '../controller/user_details_controller.dart';
import '../model/personality_type.dart';
import '../widgets/personality_toggle.dart';

class UserDetailsScreen extends StatefulWidget {
  final String? initialEmail;

  const UserDetailsScreen({
    super.key,
    this.initialEmail,
  });

  @override
  State<UserDetailsScreen> createState() => _UserDetailsScreenState();
}

class _UserDetailsScreenState extends State<UserDetailsScreen> {
  final _userDetailsController = Get.find<UserDetailsController>();
  final _formKey = GlobalKey<FormState>();

  final _usernameController = TextEditingController();
  final _emailController = TextEditingController();
  final _birthdayController = TextEditingController();
  final _ethnicityController = TextEditingController();

  String? _selectedGender;
  String? _selectedRelationshipStatus;
  String? _selectedEducation;

  EnergyType? _selectedEnergy;
  InformationType? _selectedInformation;
  DecisionType? _selectedDecision;
  LifestyleType? _selectedLifestyle;

  final List<String> _genderOptions = [
    'Male',
    'Female',
    'Non-binary',
    'Prefer not to say',
  ];

  final List<String> _relationshipOptions = [
    'Single',
    'In a relationship',
    'Engaged',
    'Married',
    'Divorced',
    'Widowed',
    'Other',
  ];

  final List<String> _educationOptions = [
    'High School',
    'Associate\'s Degree',
    'Bachelor\'s Degree',
    'Master\'s Degree',
    'Doctorate / PhD',
    'Other',
  ];

  PersonalitySelection get _personalitySelection => PersonalitySelection(
        energy: _selectedEnergy,
        information: _selectedInformation,
        decision: _selectedDecision,
        lifestyle: _selectedLifestyle,
      );

  @override
  void initState() {
    super.initState();
    if (widget.initialEmail != null) {
      _emailController.text = widget.initialEmail!;
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _emailController.dispose();
    _birthdayController.dispose();
    _ethnicityController.dispose();
    super.dispose();
  }

  Future<void> _selectBirthday(BuildContext context) async {
    final DateTime? picked = await showBirthdayDatePicker(context);
    if (picked != null) {
      setState(() {
        _birthdayController.text =
            '${picked.year}-${picked.month.toString().padLeft(2, '0')}-${picked.day.toString().padLeft(2, '0')}';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.primary,
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 24.0,
                  vertical: 16.0,
                ),
                child: Row(
                  children: [
                    GestureDetector(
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
                  ],
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(horizontal: 24.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'About You',
                        style: TextStyles.screenTitle,
                      ),
                      const SizedBox(height: 8),
                      const Text(
                        'Help us get to know you better to customize your experience.',
                        style: TextStyles.screenSubtitle,
                      ),
                      const SizedBox(height: 32),
                      const Text(
                        'Username',
                        style: TextStyles.inputLabel,
                      ),
                      const SizedBox(height: 8),
                      ReusableTextField(
                        controller: _usernameController,
                        hintText: 'Choose a unique username',
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a username';
                          }
                          if (value.trim().length < 3) {
                            return 'Username must be at least 3 characters';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Email Address',
                        style: TextStyles.inputLabel,
                      ),
                      const SizedBox(height: 8),
                      ReusableTextField(
                        controller: _emailController,
                        hintText: 'Enter your email address',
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
                        'Birthday',
                        style: TextStyles.inputLabel,
                      ),
                      const SizedBox(height: 8),
                      GestureDetector(
                        onTap: () => _selectBirthday(context),
                        child: AbsorbPointer(
                          child: ReusableTextField(
                            controller: _birthdayController,
                            hintText: 'Select your date of birth',
                            validator: (value) {
                              if (value == null || value.isEmpty) {
                                return 'Please select your birthday';
                              }
                              return null;
                            },
                          ),
                        ),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Gender',
                        style: TextStyles.inputLabel,
                      ),
                      const SizedBox(height: 8),
                      AppDropdownField(
                        hintText: 'Select your gender',
                        value: _selectedGender,
                        items: _genderOptions,
                        onChanged: (value) {
                          setState(() => _selectedGender = value);
                        },
                        validator: (value) =>
                            value == null ? 'Please select your gender' : null,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Relationship Status',
                        style: TextStyles.inputLabel,
                      ),
                      const SizedBox(height: 8),
                      AppDropdownField(
                        hintText: 'Select status',
                        value: _selectedRelationshipStatus,
                        items: _relationshipOptions,
                        onChanged: (value) {
                          setState(() => _selectedRelationshipStatus = value);
                        },
                        validator: (value) => value == null
                            ? 'Please select relationship status'
                            : null,
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Ethnicity',
                        style: TextStyles.inputLabel,
                      ),
                      const SizedBox(height: 8),
                      ReusableTextField(
                        controller: _ethnicityController,
                        hintText: 'Enter your ethnicity (optional)',
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Personality Type (MBTI)',
                        style: TextStyles.inputLabel,
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Select the option that best describes you in each dimension.',
                        style: TextStyle(
                          fontSize: 13,
                          color: AppColors.textGray,
                        ),
                      ),
                      const SizedBox(height: 16),
                      PersonalityToggle<EnergyType>(
                        title: 'ENERGY DIMENSION',
                        optionA: EnergyType.introvert,
                        labelA: 'Introvert (I)',
                        optionB: EnergyType.extrovert,
                        labelB: 'Extrovert (E)',
                        selectedValue: _selectedEnergy,
                        onSelected: (val) =>
                            setState(() => _selectedEnergy = val),
                      ),
                      const SizedBox(height: 18),
                      PersonalityToggle<InformationType>(
                        title: 'INFORMATION DIMENSION',
                        optionA: InformationType.sensing,
                        labelA: 'Sensing (S)',
                        optionB: InformationType.intuition,
                        labelB: 'Intuition (N)',
                        selectedValue: _selectedInformation,
                        onSelected: (val) =>
                            setState(() => _selectedInformation = val),
                      ),
                      const SizedBox(height: 18),
                      PersonalityToggle<DecisionType>(
                        title: 'DECISIONS DIMENSION',
                        optionA: DecisionType.feeling,
                        labelA: 'Feeling (F)',
                        optionB: DecisionType.thinking,
                        labelB: 'Thinking (T)',
                        selectedValue: _selectedDecision,
                        onSelected: (val) =>
                            setState(() => _selectedDecision = val),
                      ),
                      const SizedBox(height: 18),
                      PersonalityToggle<LifestyleType>(
                        title: 'LIFESTYLE DIMENSION',
                        optionA: LifestyleType.perceiving,
                        labelA: 'Perceiving (P)',
                        optionB: LifestyleType.judging,
                        labelB: 'Judging (J)',
                        selectedValue: _selectedLifestyle,
                        onSelected: (val) =>
                            setState(() => _selectedLifestyle = val),
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Highest Education Level',
                        style: TextStyles.inputLabel,
                      ),
                      const SizedBox(height: 8),
                      AppDropdownField(
                        hintText: 'Select highest level achieved',
                        value: _selectedEducation,
                        items: _educationOptions,
                        onChanged: (value) {
                          setState(() => _selectedEducation = value);
                        },
                        validator: (value) => value == null
                            ? 'Please select education level'
                            : null,
                      ),
                      const SizedBox(height: 40),
                      SizedBox(
                        width: double.infinity,
                        height: 56,
                        child: ElevatedButton(
                          onPressed: () async {
                            if (!_formKey.currentState!.validate()) return;

                            if (!_personalitySelection.isComplete) {
                              if (context.mounted) {
                                CustomDialog.show(
                                  context,
                                  title: 'Incomplete MBTI',
                                  message:
                                      'Please complete all 4 MBTI dimensions.',
                                  isError: true,
                                );
                              }
                              return;
                            }

                            final success =
                                await _userDetailsController.saveUserDetails(
                              context,
                              {
                                'username': _usernameController.text.trim(),
                                'email': _emailController.text.trim(),
                                'birthday': _birthdayController.text.trim(),
                                'gender': _selectedGender,
                                'relationship_status':
                                    _selectedRelationshipStatus,
                                'ethnicity': _ethnicityController.text.trim(),
                                'personality_type':
                                    _personalitySelection.mbtiCode,
                                'highest_education_level': _selectedEducation,
                                'created_at':
                                    DateTime.now().toIso8601String(),
                              },
                            );

                            if (success && context.mounted) {
                              await CustomDialog.show(
                                context,
                                title: 'Profile Saved',
                                message:
                                    'Your profile has been created successfully!',
                              );
                              if (context.mounted) {
                                AppNavigator.toPosts();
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
                            if (_userDetailsController.isLoading.value) {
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
                      const SizedBox(height: 40),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
