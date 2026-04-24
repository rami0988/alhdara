import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:final_project_user/modules/profile_section/warranties/warranties_view.dart';
import '../../../../widgets/widgets.dart';
import '../../../widgets/filler_widgets.dart';
import '../../../widgets/view_widgets.dart';
import '../bills/bills_view.dart';
import '../logs/logs_view.dart';
import '../my_products/my_products_view.dart';
import 'profile_cubit.dart';
import 'profile_states.dart';

class ProfileView extends StatelessWidget {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final isDarkMode = Theme.of(context).brightness == Brightness.dark;
    return BlocProvider(
      create: (context) => ProfileCubit()..fetchProfile(),
      child: BlocConsumer<ProfileCubit, ProfileStates>(
        listener: (context, state) {},
        builder: (context, state) {
          final cubit = ProfileCubit.get(context);

          if (state is ProfileLoadingState) {
            return profileLoadingShimmer(context);
          } else if (state is ProfileErrorState) {
            return Center(child: Text('Error: ${state.error}'));
          }

          // Check if we have profile data (either from success state or cached data)
          if (cubit.profile != null) {
            final profile = cubit.profile!;
            return Scaffold(
              body: SingleChildScrollView(
                child: Column(
                  children: [
                    ProfileHeader(context, profile),
                    toggleView(context, cubit, 'حسابي', 'الإعدادات'),
                    cubit.showtext1
                        ? settings(context, cubit, state, isDarkMode)
                        : Column(
                          children: [
                            //name
                            titleAndTextUnder(
                              context,
                              'الاسم',
                              '${profile.name}',
                            ),
                            //email
                            titleAndTextUnder(
                              context,
                              'البريد الإلكتروني',
                              '${profile.email}',
                            ),
                            //number
                            titleAndTextUnder(
                              context,
                              'الرقم',
                              '${profile.number}',
                            ),
                            //set
                            ListTile(
                              title: smallTitle("عرض  المشتريات الخاصة بي"),
                              onTap:
                                  () => navigateTo(context, MyProductsView()),
                              trailing: const Icon(
                                Icons.arrow_forward_ios_rounded,
                              ),
                            ),
                            //logs
                            ListTile(
                              title: smallTitle("عرض سجلات الصيانة"),
                              onTap: () => navigateTo(context, LogsView()),
                              trailing: const Icon(
                                Icons.arrow_forward_ios_rounded,
                              ),
                            ),
                            //bills
                            ListTile(
                              title: smallTitle("عرض فواتير الشراء"),
                              onTap: () => navigateTo(context, BillsView()),
                              trailing: const Icon(
                                Icons.arrow_forward_ios_rounded,
                              ),
                            ),
                            ListTile(
                              title: smallTitle("الكفالات الخاصة بي "),
                              onTap:
                                  () => navigateTo(context, WarrantiesView()),
                              trailing: const Icon(
                                Icons.arrow_forward_ios_rounded,
                              ),
                            ),
                          ],
                        ),
                  ],
                ),
              ),
            );
          }

          // Fallback only when we don't have profile data and it's not loading
          return const Center(child: CircularProgressIndicator());
        },
      ),
    );
  }
}
