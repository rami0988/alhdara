import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../resources/color_manager.dart';
import 'verify_cubit.dart';
import 'verify_states.dart';

class VerifyCodeView extends StatelessWidget {
  final String email;
  final codeController = TextEditingController();

  VerifyCodeView({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => VerifyCubit(),
      child: Scaffold(
        appBar: AppBar(title: const Text('التحقق من البريد الإلكتروني')),
        body: BlocConsumer<VerifyCubit, VerifyState>(
          listener: (context, state) {
            if (state is VerifySuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Verification successful")),
              );
              Navigator.pushReplacementNamed(context, '/home');
            } else if (state is VerifyError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.error)));
            } else if (state is ResendVerifySuccess) {
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text("Verification code resent successfully"),
                ),
              );
            } else if (state is ResendVerifyError) {
              ScaffoldMessenger.of(
                context,
              ).showSnackBar(SnackBar(content: Text(state.error)));
            }
          },
          builder: (context, state) {
            return Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  const Text("ادخل رمز التحقق الذي تم إرساله إليك"),
                  const SizedBox(height: 20),
                  TextField(
                    controller: codeController,
                    decoration: const InputDecoration(
                      labelText: 'رمز التحقق',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 20),
                  //verify
                  ElevatedButton(
                    onPressed:
                        state is VerifyLoading
                            ? null
                            : () {
                              context.read<VerifyCubit>().verifyEmail(
                                email: email,
                                verification_code: codeController.text,
                              );
                            },
                    child:
                        state is VerifyLoading
                            ? const CircularProgressIndicator()
                            : const Text('تحقق'),
                  ),
                  //resend
                  Padding(
                    padding: const EdgeInsets.all(8.0),
                    child: TextButton(
                      onPressed:
                          state is ResendVerifyLoading
                              ? null
                              : () {
                                context.read<VerifyCubit>().resendVerifyEmail(
                                  email: email,
                                );
                              },
                      child:
                          state is ResendVerifyLoading
                              ? const Text(
                                'يتم التحقق...',
                                style: TextStyle(
                                  color: ColorManager.greyTransparent,
                                ),
                              )
                              : const Text(
                                'أعد إرسال الرمز',
                                style: TextStyle(color: ColorManager.blue),
                              ),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
