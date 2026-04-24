import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';

import '../../../widgets/filler_widgets.dart';
import '../../../widgets/widgets.dart';
import 'edit_profile_cubit.dart';
import 'edit_profile_states.dart';

class EditProfileView extends StatefulWidget {
  const EditProfileView({super.key});

  @override
  State<EditProfileView> createState() => _EditProfileViewState();
}

class _EditProfileViewState extends State<EditProfileView> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();

  File? imageFile;
  bool _isInitialized = false;

  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => imageFile = File(picked.path));
    }
  }

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    numberController.dispose();
    passwordController.dispose();
    confirmPasswordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => EditProfileCubit()..fetchProfile(),
      child: Scaffold(
        appBar: myAppBar(context, '', false),
        body: BlocConsumer<EditProfileCubit, EditProfileStates>(
          listener: (context, state) {
            if (state is EditProfileSucsessState) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text('تم التعديل بنجاح')));
              // Navigate back with result to trigger rebuild
              Navigator.pop(context, true); // Pass true to indicate success
            }
          },
          builder: (context, state) {
            final cubit = EditProfileCubit.get(context);

            if (state is ProfileLoadingState) {
              return profileLoadingShimmer(context);
            } else if (state is ProfileErrorState) {
              return Center(child: Text('Error: ${state.error}'));
            }

            final profile = cubit.profile;
            if (profile != null && !_isInitialized) {
              nameController.text = profile.name;
              emailController.text = profile.email;
              numberController.text = profile.number;
              if (profile.photo != null && profile.photo!.isNotEmpty) {
                imageFile = File(profile.photo!);
              }
              _isInitialized = true;
            }

            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 30,
                  vertical: 40,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Image.asset("assets/images/4.jpg", height: 100),
                      const SizedBox(height: 20),

                      // Name
                      TextFormField(
                        controller: nameController,
                        decoration: const InputDecoration(
                          labelText: "الاسم",
                          border: OutlineInputBorder(),
                        ),
                        validator:
                            (value) =>
                                value == null || value.isEmpty
                                    ? 'الاسم مطلوب'
                                    : null,
                      ),
                      const SizedBox(height: 15),

                      // Email
                      TextFormField(
                        controller: emailController,
                        decoration: const InputDecoration(
                          labelText: "البريد الإلكتروني",
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty)
                            return 'البريد الإلكتروني مطلوب';
                          if (!RegExp(
                            r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$',
                          ).hasMatch(value)) {
                            return 'البريد الإلكتروني غير صالح';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),

                      // Phone
                      TextFormField(
                        controller: numberController,
                        decoration: const InputDecoration(
                          labelText: "رقم الهاتف",
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'رقم الهاتف مطلوب';
                          }
                          if (!RegExp(
                            r'^\+?[1-9]\d{1,14}$',
                          ).hasMatch(value.replaceAll(RegExp(r'\s+'), ''))) {
                            return 'رقم الهاتف غير صالح';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      // Password Field
                      TextFormField(
                        controller: passwordController,
                        obscureText: !_passwordVisible,
                        decoration: InputDecoration(
                          labelText: "كلمة المرور (اختياري)",
                          border: const OutlineInputBorder(),
                          prefixIcon: IconButton(
                            icon: Icon(
                              _passwordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _passwordVisible = !_passwordVisible;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value != null &&
                              value.isNotEmpty &&
                              value.length < 8) {
                            return 'كلمة المرور يجب أن تكون 8 أحرف على الأقل';
                          }
                          return null;
                        },
                      ),

                      // Confirm Password Field
                      TextFormField(
                        controller: confirmPasswordController,
                        obscureText: !_confirmPasswordVisible,
                        decoration: InputDecoration(
                          labelText: "تأكيد كلمة المرور",
                          border: const OutlineInputBorder(),
                          prefixIcon: IconButton(
                            icon: Icon(
                              _confirmPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              setState(() {
                                _confirmPasswordVisible =
                                    !_confirmPasswordVisible;
                              });
                            },
                          ),
                        ),
                        validator: (value) {
                          final password = passwordController.text;
                          if (password.isNotEmpty) {
                            if (value == null || value.isEmpty) {
                              return 'يرجى تأكيد كلمة المرور';
                            }
                            if (value != password) {
                              return 'كلمتا المرور غير متطابقتين';
                            }
                          }
                          return null;
                        },
                      ),

                      const SizedBox(height: 15),

                      // Image Picker
                      ElevatedButton(
                        onPressed: _pickImage,
                        child: Text(
                          imageFile == null
                              ? "اختيار صورة جديدة (اختياري)"
                              : "تم اختيار صورة",
                        ),
                      ),
                      const SizedBox(height: 20),

                      // Submit
                      ElevatedButton(
                        onPressed: () {
                          if (_formKey.currentState!.validate()) {
                            cubit.editProfile(
                              name: nameController.text,
                              email: emailController.text,
                              number: numberController.text,
                              password:
                                  passwordController.text.isEmpty
                                      ? null
                                      : passwordController.text,
                              confirmPassword:
                                  confirmPasswordController.text.isEmpty
                                      ? null
                                      : confirmPasswordController.text,
                              image: imageFile,
                            );
                          }
                        },
                        child: Text(
                          "تحديث الملف الشخصي",
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ],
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
