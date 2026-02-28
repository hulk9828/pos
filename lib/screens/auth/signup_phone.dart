// import 'package:delivery_person_app/screens/auth/signin_phone.dart';
// import 'package:delivery_person_app/screens/auth/verify_otp.dart';
// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
//
// import '../../utils/custom_widgets.dart';
// import '../home/homeoldscreen.dart';
//
// class SignUpPhone extends StatefulWidget {
//   const SignUpPhone({super.key});
//
//   @override
//   State<SignUpPhone> createState() => _SignUpPhoneState();
// }
//
// class _SignUpPhoneState extends State<SignUpPhone> {
//
//
//   final phoneController = TextEditingController();
//   final nameController = TextEditingController();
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
//                 "REGISTRATION",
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
//                 """Add your phone number,we'll send you a
//                 verification code""",
//                 style: TextStyle(
//                     fontSize: 13,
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
//                   "9831234567"
//               ),
//               SizedBox(
//                 height: 18,
//               ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 children: [commonText("User Name")],
//               ),
//               SizedBox(
//                 height: 10,
//               ),
//               commonTextField(
//                   nameController,
//                   TextInputType.text,
//                   false,
//                       () {},
//                   Icon(
//                     Icons.person_3_outlined,
//                     color: Color(0xFF083663),
//                     size: 22,
//                   ),
//                   null,
//                   "John Doe"
//               ),
//               SizedBox(
//                 height: MediaQuery.of(context).size.height / 12,
//               ),
//               navigatingButton(context, () {
//                 Navigator.push(context, MaterialPageRoute(builder: (context) {
//                   return VerifyOtp(source: 'phone',);
//                 }));
//               }, "Sign Up"),
//               SizedBox(
//                 height: 20,
//               ),
//               commonRichText(
//                 "Already have an account? ",
//                 "Sign In now",
//                 TapGestureRecognizer()
//                   ..onTap = () {
//                     Navigator.push(context,
//                         MaterialPageRoute(builder: (context) {
//                           return SignInPhone();
//                         }));
//                   },
//               ),
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
