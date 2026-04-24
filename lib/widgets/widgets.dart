import 'package:final_project_user/modules/drawer/nfc_end_task/view_nfc.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:url_launcher/url_launcher.dart';
import '../modules/buying/cart/cart_view.dart';
import '../modules/drawer/faq/faq_view.dart';
import '../filler/filler_page.dart';
import '../modules/drawer/gemini/gemini_view.dart';
import '../modules/buying/orders/orders_view.dart';
import '../modules/workshops/qr_scan/qr_view.dart';
import '../modules/workshops/requested_workshops/requested_workshops_view.dart';
import '../modules/products/saves/saves_view.dart';
import '../resources/color_manager.dart';

PreferredSizeWidget myAppBar(
  BuildContext context,
  String title,
  bool searchVisible, {
  double? imageHeight,
  Color backArrowColor = ColorManager.blue,
  String imagePath = 'assets/images/group_4.png',
}) {
  return AppBar(
    shadowColor: Colors.transparent,
    foregroundColor: Colors.transparent,
    surfaceTintColor: Colors.transparent,
    backgroundColor: Colors.transparent,
    elevation: 0,
    automaticallyImplyLeading: true, // drawer icon appears on left
    iconTheme: IconThemeData(color: backArrowColor),
    title: Center(
      child: Image.asset(imagePath, height: imageHeight ?? kToolbarHeight),
    ),
    leading:
        searchVisible
            ? IconButton(
              icon: const Icon(Icons.search, color: ColorManager.blue),
              onPressed: () {
                // navigateTo(context, SearchView());
              },
            )
            : null,
  );
}

//
Widget myDrawer(BuildContext context) {
  return Drawer(
    shape: Border(),
    child: ListView(
      padding: EdgeInsets.zero,
      children: [
        const DrawerHeader(
          decoration: BoxDecoration(color: ColorManager.blue),
          child: Text('', style: TextStyle(color: Colors.white, fontSize: 24)),
        ),
        ListTile(
          leading: Icon(Icons.abc, color: ColorManager.greyTransparent),
          title: const Text(
            'filler',
            style: TextStyle(color: ColorManager.blue),
          ),
          onTap: () => navigateTo(context, FillerView()),
        ),
        
        ListTile(
          leading: Icon(
            Icons.nfc_sharp,
            color: ColorManager.greyTransparent,
          ),
          title: const Text(
            'إنهاء الورشة',
            style: TextStyle(color: ColorManager.blue),
          ),
          onTap: () => navigateTo(context, NfcReaderView()),
        ),
        ListTile(
          leading: Icon(
            Icons.qr_code_2_outlined,
            color: ColorManager.greyTransparent,
          ),
          title: const Text(
            'إنهاء الورشة',
            style: TextStyle(color: ColorManager.blue),
          ),
          onTap: () => navigateTo(context, QrScannerScreen()),
        ),
        ListTile(
          leading: Icon(
            Icons.shopping_bag_outlined,
            color: ColorManager.greyTransparent,
          ),
          title: const Text(
            'طلباتي',
            style: TextStyle(color: ColorManager.blue),
          ),
          onTap: () => navigateTo(context, OrdersView()),
        ),
        ListTile(
          leading: Icon(
            Icons.build_outlined,
            color: ColorManager.greyTransparent,
          ),
          title: const Text(
            'الورشات المطلوبة',
            style: TextStyle(color: ColorManager.blue),
          ),
          onTap: () => navigateTo(context, RequestedWorkshopsView()),
        ),

        ListTile(
          leading: Icon(
            Icons.bookmark_border_rounded,
            color: ColorManager.greyTransparent,
          ),
          title: const Text(
            'المحفوظات',
            style: TextStyle(color: ColorManager.blue),
          ),
          onTap: () => navigateTo(context, SavesView()),
        ),

        ListTile(
          leading: Icon(
            Icons.help_outline_rounded,
            color: ColorManager.greyTransparent,
          ),
          title: const Text(
            'المساعد الشخصي',
            style: TextStyle(color: ColorManager.blue),
          ),
          onTap: () => navigateTo(context, GeminiView()),
        ),
        ListTile(
          leading: Icon(
            Icons.shopping_cart_outlined,
            color: ColorManager.greyTransparent,
          ),
          title: const Text(
            'العربة',
            style: TextStyle(color: ColorManager.blue),
          ),
          onTap: () => navigateTo(context, CartView()),
        ),
        ListTile(
          leading: Icon(
            Icons.comment_outlined,
            color: ColorManager.greyTransparent,
          ),
          title: const Text(
            'الأسئلة الشائعة',
            style: TextStyle(color: ColorManager.blue),
          ),
          onTap: () => navigateTo(context, FaqView()),
        ),

        whatsapp(),
        telegram(),
      ],
    ),
  );
}

//
Widget highlightedText(String text, Color background, Color textColor) {
  return Container(
    // margin: const EdgeInsets.symmetric(horizontal: 5),
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(10),
    ),
    child: Text(text, style: TextStyle(color: textColor)),
  );
}

//
Widget highlightedIcon(
  Color background,
  Color iconColor,
  IconData icon,
  double size,
) {
  return Container(
    margin: const EdgeInsets.symmetric(horizontal: 5),
    padding: const EdgeInsets.all(5),
    decoration: BoxDecoration(
      color: background,
      borderRadius: BorderRadius.circular(200),
    ),
    child: Icon(icon, color: iconColor, size: size),
  );
}

//
Widget smallTitle(String title) {
  return Text(title, style: const TextStyle(fontWeight: FontWeight.bold));
}

//functions
void navigateTo(context, widget) =>
    Navigator.push(context, MaterialPageRoute(builder: (context) => widget));
//
Widget titleAndTextUnder(context, String title, String description) {
  return Column(
    children: [
      ListTile(
        title: Text(title, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(description),
      ),
    ],
  );
}

Widget circularImage(BuildContext context, String? imageUrl, double radius) {
  return Card(
    color: Colors.white,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(200)),
    elevation: 0,
    child: CircleAvatar(
      backgroundColor: Colors.white,
      radius: radius,
      backgroundImage:
          (imageUrl != null && imageUrl.isNotEmpty)
              ? NetworkImage(imageUrl)
              : null,
      child:
          (imageUrl == null || imageUrl.isEmpty)
              ? Icon(Icons.image, size: radius, color: Colors.grey)
              : null,
    ),
  );
}

// Toast Color Picker
Color chooseToastColor(ToastStates state) {
  switch (state) {
    case ToastStates.SUCCESS:
      return Colors.green;
    case ToastStates.ERROR:
      return Colors.red;
    case ToastStates.WARNING:
      return Colors.amber;
  }
}

//
Color statusColor(String status) {
  switch (status.toLowerCase()) {
    case "pending":
      return ColorManager.pending;
    case "accepted":
      return ColorManager.success;
    case "rejected":
      return ColorManager.error;
    default:
      return ColorManager.grey;
  }
}

// Toast States Enum
enum ToastStates { SUCCESS, ERROR, WARNING }

// Show Toast Function
void showToast({required String text, required ToastStates state}) {
  Fluttertoast.showToast(
    msg: text,
    toastLength: Toast.LENGTH_SHORT,
    gravity: ToastGravity.BOTTOM,
    backgroundColor: chooseToastColor(state),
    textColor: Colors.white,
    fontSize: 16.0,
  );
}

//buttons
Widget myButton(
  BuildContext context,
  String buttonText,
  VoidCallback onPressed,
  Color textColor,
  Color backgroundColor,
  double width,
) {
  return MaterialButton(
    splashColor: Colors.transparent,
    onPressed: onPressed,
    child: Container(
      width: width,
      margin: const EdgeInsets.all(20),
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: backgroundColor,
      ),
      child: Text(
        buttonText,
        textAlign: TextAlign.center,
        style: TextStyle(color: textColor),
      ),
    ),
  );
}

//
Widget squareButton(context, List<String> items, Function(String) onSelected) {
  return Positioned(
    bottom: 5,
    right: 5,
    child: FloatingActionButton(
      onPressed: () {},
      child: PopupMenuButton<String>(
        offset: const Offset(0, -100),
        onSelected: onSelected,
        itemBuilder: (BuildContext context) {
          return items.map((String item) {
            return PopupMenuItem<String>(value: item, child: Text(item));
          }).toList();
        },
      ),
    ),
  );
}

//
Widget backButtonrounded(BuildContext context) {
  return InkWell(
    onTap: () {
      Navigator.pop(context);
    },
    child: Padding(
      padding: const EdgeInsets.all(5.0),
      child: highlightedIcon(
        Colors.transparent,
        Theme.of(context).primaryColor,
        Icons.arrow_back,
        25,
      ),
    ),
  );
}

//
Widget coloredBar(Color color, BuildContext context) {
  return Padding(
    padding: const EdgeInsets.all(5),
    child: Container(
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      height: 5,
      width: MediaQuery.of(context).size.width * 0.25,
    ),
  );
}

Widget colorBar(BuildContext context) {
  return Row(
    mainAxisAlignment: MainAxisAlignment.spaceAround,
    children: [
      coloredBar(Color(0xD25D7B85), context),
      coloredBar(Color(0xFFFACD02), context),
      coloredBar(Color(0xFF00B9AD), context),
    ],
  );
}

Widget toggleView(context, cubit, String text1, String text2) {
  return SizedBox(
    height: MediaQuery.of(context).size.height * 0.07,
    child: Card(
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(10),
          // color: Colors.grey.shade200,
        ),
        child: Row(
          children: [
            Expanded(
              child: GestureDetector(
                onTap: () => cubit.toggleView(false),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color:
                        !cubit.showtext1
                            ? ColorManager.greyTransparent
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    text1,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,
                      color: !cubit.showtext1 ? Colors.black : Colors.grey,
                    ),
                  ),
                ),
              ),
            ),
            Expanded(
              child: GestureDetector(
                onTap: () => cubit.toggleView(true),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 10),
                  decoration: BoxDecoration(
                    color:
                        cubit.showtext1
                            ? ColorManager.greyTransparent
                            : Colors.transparent,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  alignment: Alignment.center,
                  child: Text(
                    text2,
                    style: TextStyle(
                      fontWeight: FontWeight.bold,

                      color: cubit.showtext1 ? Colors.black : Colors.grey,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}

Future<bool?> showBaseConfirmationDialog({
  required BuildContext context,
  required String title,
  required String message,
  String confirmText = 'تأكيد',
  String cancelText = 'إلغاء',
}) {
  return showDialog<bool>(
    context: context,
    builder:
        (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: Text(cancelText),
            ),
            TextButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: Text(confirmText),
            ),
          ],
        ),
  );
}

Future<void> showConfirmationDialog({
  required BuildContext context,
  required String title,
  required String message,
  required VoidCallback onConfirm,
}) async {
  final confirmed = await showBaseConfirmationDialog(
    context: context,
    title: title,
    message: message,
  );

  if (confirmed == true) {
    onConfirm();
  }
}

Future<void> showQuantityDialog({
  required BuildContext context,
  required int initialQuantity,
  required void Function(int quantity) onConfirm,
}) async {
  int quantity = initialQuantity;

  await showDialog(
    context: context,
    builder: (context) {
      return AlertDialog(
        title: const Text("Enter Quantity"),
        content: StatefulBuilder(
          builder: (context, setState) {
            return Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text("Quantity:"),
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.remove),
                          onPressed: () {
                            if (quantity > 1) {
                              setState(() => quantity--);
                            }
                          },
                        ),
                        Text(quantity.toString()),
                        IconButton(
                          icon: const Icon(Icons.add),
                          onPressed: () {
                            setState(() => quantity++);
                          },
                        ),
                      ],
                    ),
                  ],
                ),
              ],
            );
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel"),
          ),
          ElevatedButton(
            onPressed: () {
              if (quantity > 0) {
                Navigator.pop(context);
                onConfirm(
                  quantity,
                ); // Run the callback with the selected quantity
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text("Please enter a valid quantity"),
                  ),
                );
              }
            },
            child: const Text("Confirm"),
          ),
        ],
      );
    },
  );
}

class TelegramButton extends StatelessWidget {
  // final String username = 'Aliajuve'; // Your Telegram username
  final String username = 'ranim1236'; // Your Telegram username

  Future<void> openTelegramChat() async {
    final Uri telegramUrl = Uri.parse('https://t.me/$username');

    if (await canLaunchUrl(telegramUrl)) {
      await launchUrl(telegramUrl, mode: LaunchMode.externalApplication);
    } else {
      throw Exception('Could not launch Telegram');
    }
  }

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: openTelegramChat,
      child: Container(
        height: 30,
        width: 30,
        decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
        child: Image.asset('assets/images/telegram_square.png'),
      ),
    );
  }
}

Widget links() {
  final Uri phoneNumber = Uri.parse('tel:=963-959-248-703');
  final Uri whatsapp = Uri.parse('https://wa.me/$phoneNumber');
  return Column(
    children: [
      ElevatedButton(
        onPressed: () async {
          launchUrl(whatsapp);
        },
        child: Text('whatsapp'),
      ),
      //    ElevatedButton(onPressed: () {
      // print(canLaunchUrl(phoneNumber));
      // }, child: Text('call')),
    ],
  );
}

Widget whatsapp() {
  final Uri phoneNumber = Uri.parse('tel:=963-959-248-703');
  final Uri whatsapp = Uri.parse('https://wa.me/$phoneNumber');
  return ListTile(
    leading: Container(
      height: 24,
      width: 24,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
      child: Image.asset('assets/images/whatsapp_normal.png'),
    ),
    // const Icon(Icons.phone, color: ColorManager.greyTransparent),
    title: const Text(
      'عبر الواتساب',
      style: TextStyle(color: ColorManager.blue),
    ),
    onTap: () async {
      launchUrl(whatsapp);
    },
  );
}

Widget telegram() {
  // final Uri phoneNumber = Uri.parse('tel:=963-959-248-703');
  // final Uri whatsapp = Uri.parse('https://wa.me/$phoneNumber');
  return ListTile(
    leading: Container(
      height: 24,
      width: 24,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(20)),
      child: Image.asset('assets/images/telegram_normal.png'),
    ),
    // const Icon(Icons.phone, color: ColorManager.greyTransparent),
    title: const Text(
      'عبر التلغرام',
      style: TextStyle(color: ColorManager.blue),
    ),
    onTap: () async {
      // launchUrl(whatsapp);
    },
  );
}
