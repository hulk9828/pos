//
// import 'package:delivery_person_app/screens/home/popup/popup_screen.dart';
// import 'package:delivery_person_app/screens/auth/signup_phone.dart';
// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
//
// import '../../utils/custom_widgets.dart';
// import '../home/homeoldscreen.dart';
//
// class SignInPhone extends StatefulWidget {
//   const SignInPhone({super.key});
//
//   @override
//   State<SignInPhone> createState() => _SignInPhoneState();
// }
//
// class _SignInPhoneState extends State<SignInPhone> {
//
//
//   final phoneController = TextEditingController();
//   final formKey = GlobalKey<FormState>();
//
//   bool passwordVisible = false;
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.only(
//             left: 14,
//             right: 14,
//           ),
//           child: Column(
//             crossAxisAlignment: CrossAxisAlignment.center,
//             children: [
//               SizedBox(
//                 height: MediaQuery.of(context).size.height / 10,
//               ),
//               Center(
//                   child: Image.asset(
//                     "assets/images/drop.png",
//                     height: 120,
//                     width: 120,
//                   )),
//               Text(
//                 "Welcome Back!",
//                 style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xFF083663),
//                     fontFamily: "Poppins"),
//               ),
//               SizedBox(
//                 height: 4,
//               ),
//               Text(
//                 "Login To Continue",
//                 style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w500,
//                     color: Colors.black,
//                     fontFamily: "Poppins"),
//               ),
//               SizedBox(
//                 height: MediaQuery.of(context).size.height/18,
//               ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 children: [
//                   // Text(
//                   //   "Email Address",style: TextStyle(
//                   //     fontSize: 15,
//                   //     fontWeight: FontWeight.w500,
//                   //     color: Color(0xFF083663),
//                   //     fontFamily: "Poppins"
//                   // ),
//                   // ),
//                   commonText("Phone"),
//                 ],
//               ),
//               SizedBox(
//                 height: 10,
//               ),
//               commonTextField(
//                   phoneController,
//                   TextInputType.number,
//                   false,
//                       () {},
//                   Icon(
//                     Icons.phone_in_talk_outlined,
//                     color: Color(0xFF083663),
//                     size: 22,
//                   ),
//                   null,
//                   "9833456789"),
//
//               SizedBox(
//                 height: MediaQuery.of(context).size.height / 12,
//               ),
//               navigatingButton(context, () {
//                 showDialog(
//                   context: context,
//                   barrierDismissible: false,
//                   builder: (context) => const DriverNoticePopup(),
//                 );
//               }, "Sign In"),
//
//               SizedBox(
//                 height: 20,
//               ),
//               commonRichText(
//                 "Don't have an account? ",
//                 "Sign Up now",
//                 TapGestureRecognizer()
//                   ..onTap = () {
//                     Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context){
//                       return SignUpPhone();
//                     }), (route)=> false);
//                   },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
