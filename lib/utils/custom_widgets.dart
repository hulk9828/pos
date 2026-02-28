import 'package:flutter/cupertino.dart';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:fluttertoast/fluttertoast.dart';

Widget navigatingButton(
  BuildContext context,
  void Function()? onTap,
  Widget? child,
) {
  return GestureDetector(
    onTap: onTap,
    child: Container(
      height: MediaQuery.of(context).size.height / 16,
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        color: Color(0xFF083663),
      ),
      child: Center(
        child: child
      ),
    ),
  );
}

Widget commonButton(
    void Function()? onPressed,
    String? text,
    Color? backgroundColor,
    ){
  return  ElevatedButton(
    onPressed: onPressed,
    child: Text(
      text!,
      style: TextStyle(
        fontSize: 14,
        fontWeight: FontWeight.w500,
        fontFamily: "Poppins",
        color: Colors.white,
      ),
    ),
    style: ElevatedButton.styleFrom(
      backgroundColor: backgroundColor,
      foregroundColor:
      Colors
          .white, // Set text color to white (optional)
    ),
  );
}

Widget commonText(String? text) {
  return GestureDetector(
    child: Text(
      text!,
      style: TextStyle(
        fontSize: 15,
        fontWeight: FontWeight.w500,
        color: Color(0xFF083663),
        fontFamily: "Poppins",
      ),
    ),
  );
}

Widget commonTextField(
  TextEditingController? controller,
  TextInputType? keyboardType,
  bool obscureText,
  void Function()? onTap,
  Widget? prefixIcon,
  Widget? suffixIcon,
  String? hintText,
) {
  return TextFormField(
    controller: controller,
    keyboardType: keyboardType,
    cursorColor: Color(0xFF083663),
    obscureText: obscureText,
    onTap: onTap,
    style: TextStyle(
      fontSize: 14,
      fontFamily: "Poppins",
      fontWeight: FontWeight.w400,
      color: Colors.black,
    ),
    decoration: InputDecoration(
      contentPadding: const EdgeInsets.all(0),
      prefixIcon: prefixIcon,
      hintText: hintText,
      hintStyle: TextStyle(
        fontSize: 14,
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Colors.black45,
      ),
      prefixStyle: TextStyle(
        fontSize: 12,
        fontFamily: "Poppins",
        fontWeight: FontWeight.w500,
        color: Colors.black,
      ),
      suffixIcon: suffixIcon,
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFF083663)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFF083663)),
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: Color(0xFF083663)),
      ),
    ),
  );
}

Widget commonRichText(
  String? text1,
  String? text2,
  GestureRecognizer? recognizer,
) {
  return RichText(
    text: TextSpan(
      children: [
        TextSpan(
          text: text1,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Colors.black,
            fontFamily: "Poppins",
          ),
        ),
        TextSpan(
          recognizer: recognizer,
          text: text2,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Color(0xFF083663),
            fontFamily: "Poppins",
          ),
        ),
      ],
    ),
  );
}

Widget title(String? text) {
  return Text(
    text!,
    style: TextStyle(
      fontSize: 14,
      fontWeight: FontWeight.bold,
      color: Color(0xFF083663),
      fontFamily: "Poppins",
    ),
  );
}

Widget commonTitle(String? text) {
  return Text(
    text!,
    style: TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w800,
      fontFamily: "Poppins",
      color: Color(0xFF083663),
    ),
  );
}

PreferredSizeWidget commonAppbar(void Function()? onTap, String? text) {
  return AppBar(
    backgroundColor: Color(0xFF083663),
    leading: GestureDetector(
      onTap: onTap,
      child: Icon(Icons.arrow_back_ios_new_rounded, color: Colors.white),
    ),
    title: Text(
      text!,
      style: TextStyle(
        fontSize: 18,
        fontWeight: FontWeight.bold,
        fontFamily: "Poppins",
        color: Colors.white,
      ),
    ),
  );
}

showToast({
  BuildContext? context,
  required String message,
}){
  Fluttertoast.showToast(
    msg: message,
    toastLength: Toast.LENGTH_LONG,
    backgroundColor: Colors.black,
    textColor: Colors.white,
  );
}