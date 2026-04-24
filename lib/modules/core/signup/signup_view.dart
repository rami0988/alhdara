import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:image_picker/image_picker.dart';
import '../../../resources/color_manager.dart';
import '../verify/verify_view.dart';
import 'signup_cubit.dart';
import 'signup_states.dart';

class SignUpView extends StatefulWidget {
  const SignUpView({super.key});

  @override
  State<SignUpView> createState() => _SignUpViewState();
}

class _SignUpViewState extends State<SignUpView> {
  final _formKey = GlobalKey<FormState>();
  final nameController = TextEditingController();
  final emailController = TextEditingController();
  final numberController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  File? imageFile;

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => imageFile = File(picked.path));
    }
  }

  bool _passwordVisible = false;
  bool _confirmPasswordVisible = false;

  String? _validatePhoneNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'رقم الهاتف مطلوب';
    }

    if (!RegExp(
      r'^\+?[1-9]\d{1,14}$',
    ).hasMatch(value.replaceAll(RegExp(r'\s+'), ''))) {
      return 'رقم الهاتف غير صالح';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SignUpCubit(),
      child: Scaffold(
        body: BlocConsumer<SignUpCubit, SignUpState>(
          listener: (context, state) {
            if (state is SignUpError) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(state.error),
                  backgroundColor: Colors.red,
                  duration: Duration(seconds: 5),
                ),
              );
            } else if (state is SignUpSuccess) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.message)));
              Navigator.pushReplacement(
                context,
                MaterialPageRoute(
                  builder: (_) => VerifyCodeView(email: emailController.text),
                ),
              );
            }
          },
          builder: (context, state) {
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
                          ).hasMatch(value))
                            return 'البريد الإلكتروني غير صالح';
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: numberController,
                        decoration: const InputDecoration(
                          labelText: "رقم الهاتف",
                          border: OutlineInputBorder(),
                        ),
                        validator: _validatePhoneNumber,
                      ),
                      const SizedBox(height: 15),
                      TextFormField(
                        controller: passwordController,
                        obscureText: !_passwordVisible,
                        decoration: InputDecoration(
                          labelText: "كلمة المرور",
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
                        validator:
                            (value) =>
                                value == null || value.length < 6
                                    ? 'كلمة المرور يجب أن تكون 6 أحرف على الأقل'
                                    : null,
                      ),
                      const SizedBox(height: 15),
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
                        validator:
                            (value) =>
                                value != passwordController.text
                                    ? 'كلمتا المرور غير متطابقتين'
                                    : null,
                      ),
                      const SizedBox(height: 15),
                      ElevatedButton(
                        onPressed: _pickImage,
                        child: Text(
                          imageFile == null
                              ? "اختيار صورة (اختياري)"
                              : "تم اختيار صورة",
                        ),
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed:
                            state is SignUpLoading
                                ? null
                                : () {
                                  if (_formKey.currentState!.validate()) {
                                    context.read<SignUpCubit>().register(
                                      name: nameController.text,
                                      email: emailController.text,
                                      number: numberController.text,
                                      password: passwordController.text,
                                      confirmPassword:
                                          confirmPasswordController.text,
                                      image: imageFile,
                                    );
                                  }
                                },
                        child:
                            state is SignUpLoading
                                ? const Text("جاري التسجيل...")
                                : Text(
                                  "تسجيل",
                                  style: TextStyle(color: ColorManager.white),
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
