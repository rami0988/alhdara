import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../resources/color_manager.dart';
import '../../../resources/routes_manager.dart';
import '../../../widgets/widgets.dart';
import '../../home/home_layout_view.dart';
import '../signup/signup_view.dart';
import 'login_cubit.dart';
import 'states.dart';

class LoginView extends StatelessWidget {
  const LoginView({super.key});

  @override
  Widget build(BuildContext context) {
    final emailController = TextEditingController();
    final passwordController = TextEditingController();
    final _formKey = GlobalKey<FormState>();

    return BlocProvider(
      create: (_) => LoginCubit(),
      child: Scaffold(
        body: BlocConsumer<LoginCubit, LoginState>(
          listener: (context, state) {
            if (state is LoginError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.error)));
            } else if (state is LoginSuccess) {
              Navigator.pushReplacementNamed(
                context,
                Routes.homeRoute,
                arguments: state.user,
              );
            }
          },
          builder: (context, state) {
            return SingleChildScrollView(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                  horizontal: 60,
                  vertical: 40,
                ),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Image.asset("assets/images/4.jpg", height: 150),
                      const SizedBox(height: 20),
                      //email
                      TextFormField(
                        controller: emailController,
                        decoration: const InputDecoration(
                          labelText: "البريد الإلكتروني",
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return ' البريد الإلكتروني حقل مطلوب';
                          }
                          if (!RegExp(
                            r'^[\w-\.]+@([\w-]+\.)+[\w]{2,4}$',
                          ).hasMatch(value)) {
                            return 'أدخل عنوان بريد حقيقي رجاء';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 15),
                      //password
                      TextFormField(
                        controller: passwordController,
                        obscureText:
                            !context.watch<LoginCubit>().isPasswordVisible,
                        decoration: InputDecoration(
                          labelText: "كلمة السر",
                          border: OutlineInputBorder(),
                          prefixIcon: IconButton(
                            icon: Icon(
                              context.watch<LoginCubit>().isPasswordVisible
                                  ? Icons.visibility
                                  : Icons.visibility_off,
                            ),
                            onPressed: () {
                              context
                                  .read<LoginCubit>()
                                  .togglePasswordVisibility();
                            },
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'كلمة السر حقل مطلوب';
                          }
                          if (value.length < 6) {
                            return 'يجب على كلمة السر السر أن تكون مكونة من 8 محارف على الأقل';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      ElevatedButton(
                        onPressed:
                            state is LoginLoading
                                ? null
                                : () {
                                  context.read<LoginCubit>().login(
                                    email: emailController.text,
                                    password: passwordController.text,
                                  );
                                },
                        child:
                            state is LoginLoading
                                ? Text(
                                  "جاري تسجيل الدخول...",
                                  style: TextStyle(color: Colors.white),
                                )
                                : Text(
                                  "تسجيل الدخول",
                                  style: TextStyle(color: ColorManager.white),
                                ),
                      ),
                      //signup
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('ليس لديك لديك حساب ؟'),
                          TextButton(
                            onPressed: () {
                              navigateTo(context, SignUpView());
                            },
                            child: const Text(
                              " أنشأ حساب",
                              style: TextStyle(color: ColorManager.blue),
                            ),
                          ),
                        ],
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text('وضع الضيف'),
                          TextButton(
                            onPressed: () {
                              navigateTo(context, HomeLayoutView());
                            },
                            child: const Text(
                              "->",
                              style: TextStyle(color: ColorManager.blue),
                            ),
                          ),
                        ],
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
