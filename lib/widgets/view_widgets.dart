import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../modules/products/product_details/product_details_view.dart';
import '../modules/products/product_discover/products_states.dart';
import '../modules/products/set_details/set_details_view.dart';
import '../modules/profile_section/edit_profife/edit_profile_view.dart';
import '../modules/profile_section/profile/profile_cubit.dart';
import '../resources/color_manager.dart';
import '../theme/theme_cubit.dart';
import '../utils/constants.dart';
import 'filler_widgets.dart';
import 'widgets.dart';

Widget productItem(product, context, cubit, {VoidCallback? onTap}) {
  return InkWell(
    onTap:
        onTap ??
        () {
          navigateTo(context, ProductDetailsView(id: product.id));
        },
    child: Card(
      child: Container(
        // margin: const EdgeInsets.only(bottom: 5),
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
        child: Directionality(
          // Add this to support Arabic RTL
          textDirection: TextDirection.rtl,
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // circularImage(context, '${baseUrl2}/storage/${product.mainImage?.filePath}', 30),
              circularImage(context, '${product.mainImage?.filePath}', 30),

              // circularImage(context,  "http://127.0.0.1:8000/storage/images/2/1747207436_alhadara_logo_green.png", 30),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      product.name,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text('العلامة التجارية: ${product.brand.name}'),
                    Text('السعة: ${product.capacity} كيلو واط'),
                    product.discountedPrice == 0
                        ? highlightedText(
                          "${product.salePrice} \$",
                          Colors.transparent,
                          Colors.green,
                        )
                        : Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Text(
                              "${product.salePrice} \$",
                              style: TextStyle(
                                color: Colors.red,
                                decoration: TextDecoration.lineThrough,
                              ),
                            ),
                            Icon(Icons.arrow_forward_rounded),
                            Text(
                              "${product.discountedPrice} \$",
                              style: TextStyle(
                                color: Colors.green,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    ),
  );
}

//
Widget productsBuilder(products, cubit, context, state) {
  return state is LoadingState
      ? productsLoadingShimmer(context)
      : ListView.builder(
        // itemCount: cubit.products.length,
        itemCount: products.length,
        itemBuilder: (context, index) {
          return productItem(products[index], context, cubit);
        },
      );
}

//
//
Widget setItem(set, context, cubit, {VoidCallback? onTap}) {
  return InkWell(
    onTap:
        onTap ??
        () {
          navigateTo(
            context,
            SetsDetailsView(id: set.id),
          ); // Use the actual set's ID
        },
    child: Card(
      child: Container(
        height: MediaQuery.of(context).size.height * 0.25,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
        child: Column(
          children: [
            Container(
              height: MediaQuery.of(context).size.height * 0.15,
              decoration: BoxDecoration(
                // color: Colors.black45,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(
                  color: ColorManager.greyTransparent,
                  width: 3,
                ),
              ),
              child:
                  // Image.asset(set.image),
                  (set.mainImage != null && set.mainImage.isNotEmpty)
                      ? Image.network(
                        '${baseUrl2}/storage/${set.mainImage?.filePath}',
                      )
                      : SizedBox(
                        height: 200,
                        width: 200,
                        child: Icon(Icons.image, size: 30, color: Colors.grey),
                      ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 3, right: 3, left: 3),
              child: Text(
                set.name,
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
                overflow: TextOverflow.ellipsis,
                maxLines: 1,
              ),
            ),
            Text('الاستطاعة: ${set.capacity} kw'),
            Divider(color: Colors.transparent),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Column(
                  children: [
                    Icon(
                      Icons.battery_charging_full_rounded,
                      color: ColorManager.blue,
                    ),
                    Text(
                      '${set.batteryNum}',
                      style: TextStyle(color: ColorManager.blue),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Icon(Icons.solar_power_rounded, color: ColorManager.yellow),
                    Text(
                      '${set.panelNum}',
                      style: TextStyle(color: ColorManager.yellow),
                    ),
                  ],
                ),
                Column(
                  children: [
                    Icon(
                      Icons.charging_station_rounded,
                      color: ColorManager.greyTransparent,
                    ),
                    Text(
                      '${set.inverterNum}',
                      style: TextStyle(color: ColorManager.greyTransparent),
                    ),
                  ],
                ),
              ],
            ),
            set.discountedPrice == 0
                ? highlightedText(
                  "${set.salePrice}\$",
                  Colors.transparent,
                  Colors.green,
                )
                : Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text(
                      "${set.salePrice}\$",
                      style: TextStyle(
                        color: Colors.red,
                        decoration: TextDecoration.lineThrough,
                      ),
                    ),
                    Icon(Icons.arrow_forward_rounded),
                    Text(
                      "${set.discountedPrice}\$",
                      style: TextStyle(
                        color: Colors.green,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ],
                ),
          ],
        ),
      ),
    ),
  );
}

Widget customDropDown({
  required BuildContext context,
  required String selectedValue,
  required List<String> items,
  required void Function(String?) onChanged,
}) {
  return Card(
    child: SizedBox(
      width: MediaQuery.of(context).size.width * 0.4,
      child: DropdownButton<String>(
        focusColor: CupertinoColors.transparent,
        value: selectedValue,
        isExpanded: true,
        underline: const SizedBox(),
        borderRadius: BorderRadius.circular(10),
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: Theme.of(context).textTheme.bodyLarge?.color,
        ),
        items:
            items.map<DropdownMenuItem<String>>((String item) {
              return DropdownMenuItem<String>(
                value: item,
                child: Text('  $item'),
              );
            }).toList(),
        onChanged: onChanged,
      ),
    ),
  );
}

Widget changeTheme(BuildContext context, bool isDarkMode) {
  return Card(
    child: Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        // color: Colors.grey,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListTile(
          // tileColor: const Color.fromARGB(255, 227, 227, 227),
          trailing: Icon(
            isDarkMode ? Icons.dark_mode : Icons.light_mode,
            color:
                isDarkMode ? ColorManager.greyTransparent : ColorManager.yellow,
            size: 30,
          ),
          title: smallTitle(isDarkMode ? 'الوضع الليلي' : 'الوضع النهاري'),
          leading: Switch(
            focusColor: ColorManager.greyTransparent,
            hoverColor: ColorManager.greyTransparent,

            value: isDarkMode,
            onChanged: (value) {
              context.read<ThemeCubit>().toggleTheme(value);
            },
          ),
        ),
      ),
    ),
  );
}

//
Widget changeLanguage(BuildContext context, bool isDarkMode) {
  return Card(
    child: Container(
      margin: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        // color: Colors.grey,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: ListTile(
          leading: Icon(Icons.language, color: ColorManager.blue, size: 30),

          title: smallTitle(isDarkMode ? 'English' : 'Arabic'),
          trailing: Switch(
            focusColor: ColorManager.greyTransparent,
            hoverColor: ColorManager.greyTransparent,

            value: isDarkMode,
            onChanged: (value) {
              context.read<ThemeCubit>().toggleTheme(value);
            },
          ),
        ),
      ),
    ),
  );
}

//
Widget logout(BuildContext context, cubit) {
  return ListTile(
    title: smallTitle("تسجيل الخروج"),
    onTap: () {
      // Show confirmation dialog before logging out
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('هل أنت متأكد'),
            content: Text('هل انت متأكد انك ترغب بتسجيل الخروج من التطبيق ؟'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close the dialog
                },
                child: Text('إلغاء'),
              ),
              TextButton(
                onPressed: () {
                  cubit.logout(context);
                  // Perform log out
                },
                child: Text('تسجيل الخروج'),
              ),
            ],
          );
        },
      );
    },
    trailing: Icon(Icons.arrow_forward_ios_rounded),
  );
}

//
Widget deleteAccount(BuildContext context, cubit) {
  return ListTile(
    title: smallTitle("حذف الحساب"),
    onTap: () {
      // Show confirmation dialog before logging out
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            title: Text('هل أنت متأكد'),
            content: Text('هل انت متأكد انك ترغب بحذف حسابك في التطبيق ؟'),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close the dialog
                },
                child: Text('إلغاء'),
              ),
              TextButton(
                onPressed: () {
                  cubit.deleteAccount(context);
                  // Perform log out
                },
                child: Text('حذف الحساب'),
              ),
            ],
          );
        },
      );
    },
    trailing: Icon(Icons.arrow_forward_ios_rounded),
  );
}

//needs to be changed for api
Widget ProfileHeader(context, profile) {
  return Stack(
    clipBehavior: Clip.none, // allows overflow
    children: [
      SizedBox(height: MediaQuery.of(context).size.height * 0.55),
      // Background container with image
      Container(
        height: MediaQuery.of(context).size.height * 0.4,
        width: double.infinity,
        decoration: BoxDecoration(
          color: ColorManager.blue,
          image: DecorationImage(
            image: AssetImage('assets/images/group_6.png'),
            // image: NetworkImage('${profile.photo}'),
            fit: BoxFit.contain,
          ),
        ),
      ),

      // Positioned Profile Image
      Positioned(
        top:
            MediaQuery.of(context).size.height * 0.4 -
            75, // 75 = half of profile image height
        left:
            MediaQuery.of(context).size.width * 0.5 -
            75, // 75 = half of profile image width
        child: Container(
          height: 150,
          width: 150,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            // border: Border.all(color: Colors.white, width: 4),
            color: ColorManager.blue,
          ),
          child: circularImage(context, '${profile.photo}', 40),
        ),
      ),
    ],
  );
}

//
Widget settings(context, cubit, state, bool isDarkMode) {
  return Column(
    children: [
      //theme switch
      changeTheme(context, isDarkMode),
      //
      Divider(color: Colors.transparent),
      //edit profile
      ListTile(
        title: smallTitle("تعديل الملف الشخصي"),
        trailing: const Icon(Icons.arrow_forward_ios_rounded),
        onTap: () async {
          final result = await Navigator.push(
            context,
            MaterialPageRoute(builder: (_) => const EditProfileView()),
          );

          if (result == true) {
            // Refresh profile after successful edit
            ProfileCubit.get(context).fetchProfile();
          }
        },
      ),

      Divider(color: Colors.transparent),
      // log out
      logout(context, cubit),
      //
      Divider(color: Colors.transparent),
      //
      deleteAccount(context, cubit),
      //
      Divider(color: Colors.transparent),
      //
    ],
  );
}

Widget buildSpecTile({
  required IconData icon,
  required String label,
  required String value,
}) {
  return Card(
    child: Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: Colors.orange, size: 28),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 14,
                  ),
                ),
                const SizedBox(height: 4),
                Text(value, style: const TextStyle(fontSize: 15)),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}

//
Widget buildComponentTile(dynamic comp) {
  return Card(
    margin: const EdgeInsets.symmetric(vertical: 6),
    child: ListTile(
      leading: Image.asset(comp.image, width: 40),
      title: Text(comp.name),
      subtitle: Text("Type: ${comp.type}"),
      trailing: Text("x${comp.quantity}"),
    ),
  );
}

Widget buildComparisonRow(String title, String value1, String value2) {
  return Padding(
    padding: const EdgeInsets.symmetric(vertical: 8.0),
    child: Row(
      children: [
        Expanded(
          flex: 3,
          child: Text(
            title + ':',
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
        ),
        Expanded(flex: 4, child: Text(value1)),
        const Text(
          " ⇌     ",
          style: TextStyle(fontSize: 18, color: Colors.grey),
        ),
        Expanded(flex: 4, child: Text(value2)),
      ],
    ),
  );
}

//
Widget buildComponentCountRow(
  String title,
  dynamic s1,
  dynamic s2,
  String? type, {
  bool skipKnown = false,
}) {
  final c1 = countComponents(s1, type, skipKnown);
  final c2 = countComponents(s2, type, skipKnown);
  return buildComparisonRow(
    title,
    "$c1 item${c1 == 1 ? '' : 's'}",
    "$c2 item${c2 == 1 ? '' : 's'}",
  );
}

//
int countComponents(dynamic set, String? type, bool skipKnown) {
  final known = {"Solar Panel", "Battery", "Inverter"};
  return set.components
      .where(
        (c) =>
            type != null
                ? c.type == type
                : skipKnown
                ? !known.contains(c.type)
                : true,
      )
      .map((c) => c.quantity)
      .fold(0, (a, b) => a + b);
}
