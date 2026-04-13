import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:claudsoft_app/core/constants/app_strings.dart';
import 'package:claudsoft_app/core/theme/app_colors.dart';
import 'package:claudsoft_app/core/theme/glass_theme.dart';

import 'package:claudsoft_app/core/utils/app_helper.dart';
import 'package:claudsoft_app/core/utils/app_validator.dart';
import 'package:claudsoft_app/features/profile/presentation/cubit/edit_profile_cubit.dart';
import 'package:claudsoft_app/features/profile/presentation/cubit/edit_profile_state.dart';
import 'package:claudsoft_app/features/profile/presentation/cubit/profile_cubit.dart';

import 'package:claudsoft_app/shared/widgets/widgets.dart';
import 'package:claudsoft_app/shared/widgets/common_scaffold.dart';

/// Edit profile screen for updating user information
class EditProfileScreen extends StatefulWidget {
  const EditProfileScreen({super.key});

  @override
  State<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends State<EditProfileScreen> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nameController;
  late TextEditingController _phoneController;
  late TextEditingController _bioController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController();
    _phoneController = TextEditingController();
    _bioController = TextEditingController();
  }

  @override
  void dispose() {
    _nameController.dispose();
    _phoneController.dispose();
    _bioController.dispose();
    super.dispose();
  }

  void _onSave() {
    if (!_formKey.currentState!.validate()) return;

    context.read<EditProfileCubit>().updateProfile(
      name: _nameController.text.trim(),
      phone: _phoneController.text.trim(),
      bio: _bioController.text.trim(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<EditProfileCubit, EditProfileState>(
      listener: (context, state) {
        if (state is EditProfileSuccess) {
          AppHelper.showSuccessSnackBar(context, AppStrings.profileUpdated);
          context.read<ProfileCubit>().loadProfile();
          Navigator.pop(context);
        } else if (state is EditProfileError) {
          AppHelper.showErrorSnackBar(context, state.message);
        }
      },
      child: CommonScaffold(
        title: AppStrings.editProfile,
        body: BlocBuilder<EditProfileCubit, EditProfileState>(
          builder: (context, state) {
            final glass = GlassTheme.of(context);
            return SingleChildScrollView(
              padding: const EdgeInsets.all(24),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // Avatar Section
                    Center(
                      child: Stack(
                        children: [
                          Container(
                            width: 100,
                            height: 100,
                            decoration: BoxDecoration(
                              color: glass.iconCircleBackground,
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: glass.borderColor,
                                width: 3,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: glass.shadowColor,
                                  blurRadius: 15,
                                  offset: const Offset(0, 5),
                                ),
                              ],
                            ),
                            child: const Icon(
                              Icons.person,
                              size: 50,
                              color: AppColors.primaryBlueLight,
                            ),
                          ),
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              padding: const EdgeInsets.all(6),
                              decoration: const BoxDecoration(
                                color: AppColors.primaryBlue,
                                shape: BoxShape.circle,
                              ),
                              child: const Icon(
                                Icons.camera_alt,
                                size: 18,
                                color: AppColors.textWhite,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 32),
                    // Name Field
                    CustomTextFormField(
                      controller: _nameController,
                      label: AppStrings.fullName,
                      hint: AppStrings.fullName,
                      prefixIcon: const Icon(Icons.person_outline),
                      validator: (value) => AppValidator.validateRequired(
                        value,
                        AppStrings.fullName,
                      ),
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 20),
                    // Phone Field
                    CustomTextFormField(
                      controller: _phoneController,
                      label: AppStrings.phone,
                      hint: AppStrings.phone,
                      keyboardType: TextInputType.phone,
                      prefixIcon: const Icon(Icons.phone_outlined),
                      validator: AppValidator.validatePhone,
                      textInputAction: TextInputAction.next,
                    ),
                    const SizedBox(height: 20),
                    // Bio Field
                    CustomTextFormField(
                      controller: _bioController,
                      label: AppStrings.bio,
                      hint: AppStrings.bio,
                      maxLines: 3,
                      prefixIcon: const Icon(Icons.info_outline),
                      textInputAction: TextInputAction.done,
                    ),
                    const SizedBox(height: 32),
                    // Save Button
                    BlocBuilder<EditProfileCubit, EditProfileState>(
                      builder: (context, state) {
                        return CustomButton(
                          text: AppStrings.save,
                          isLoading: state is EditProfileLoading,
                          onPressed: _onSave,
                        );
                      },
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
