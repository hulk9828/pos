//
//
// import 'package:delivery_person_app/screens/auth/sign_in.dart';
// import 'package:delivery_person_app/screens/auth/verify_otp.dart';
// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
//
// import '../../utils/custom_widgets.dart';
//
// class SignUp extends StatefulWidget {
//   const SignUp({super.key});
//
//   @override
//   State<SignUp> createState() => _SignUpState();
// }
//
// class _SignUpState extends State<SignUp> {
//   final nameController = TextEditingController();
//   final emailController = TextEditingController();
//   final passwordController = TextEditingController();
//   final confirmController = TextEditingController();
//
//   bool passwordVisible1 = false;
//   bool passwordVisible2 = false;
//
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
//                 height: MediaQuery.of(context).size.height / 16,
//               ),
//               Center(
//                   child: Image.asset(
//                     "assets/images/drop.png",
//                     height: 120,
//                     width: 120,
//                   )),
//               Text(
//                 "SIGN UP",
//                 style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.bold,
//                     color: Color(0xFF083663),
//                     fontFamily: "Poppins"),
//               ),
//
//               SizedBox(
//                 height: 20,
//               ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 children: [
//                   commonText("Name"),
//                 ],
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
//                     Icons.perm_identity,
//                     color: Color(0xFF083663),
//                     size: 22,
//                   ),
//                   null,
//                   "John Doe"
//               ),
//               SizedBox(
//                 height: 18,
//               ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 children: [commonText("Email Address")],
//               ),
//               SizedBox(
//                 height: 10,
//               ),
//               commonTextField(
//                   emailController,
//                   TextInputType.text,
//                   false,
//                       () {},
//                   Icon(
//                     Icons.email_outlined,
//                     color: Color(0xFF083663),
//                     size: 22,
//                   ),
//                   null,
//                   "abc@mail.com"
//               ),
//               SizedBox(
//                 height: 18,
//               ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 children: [commonText("Password")],
//               ),
//               SizedBox(
//                 height: 10,
//               ),
//               commonTextField(
//                 passwordController,
//                 TextInputType.text,
//                 !passwordVisible1,
//                     () {
//                   setState(() {
//                     passwordVisible1 = !passwordVisible1;
//                   });
//                 },
//                 Icon(
//                   Icons.lock_outline_rounded,
//                   color: Color(0xFF083663),
//                   size: 22,
//                 ),
//                 passwordVisible1 == true
//                     ? Icon(
//                   Icons.remove_red_eye_outlined,
//                   color: Colors.black,
//                   size: 22,
//                 )
//                     : Padding(
//                   padding: const EdgeInsets.all(13.0),
//                   child: Image.asset(
//                     "assets/images/eyeclose.png",
//                     height: 12,
//                     width: 12,
//                   ),
//                 ),
//                 "Abc@123",
//               ),
//               SizedBox(
//                 height: 18,
//               ),
//               Row(
//                 mainAxisAlignment: MainAxisAlignment.start,
//                 children: [commonText("Confirm Password")],
//               ),
//               SizedBox(
//                 height: 10,
//               ),
//               commonTextField(
//                 confirmController,
//                 TextInputType.text,
//                 !passwordVisible2,
//                     () {
//                   setState(() {
//                     passwordVisible2 = !passwordVisible2;
//                   });
//                 },
//                 Icon(
//                   Icons.lock_outline_rounded,
//                   color: Color(0xFF083663),
//                   size: 22,
//                 ),
//                 passwordVisible2 == true
//                     ? Icon(
//                   Icons.remove_red_eye_outlined,
//                   color: Colors.black,
//                   size: 22,
//                 )
//                     : Padding(
//                   padding: const EdgeInsets.all(13.0),
//                   child: Image.asset(
//                     "assets/images/eyeclose.png",
//                     height: 12,
//                     width: 12,
//                   ),
//                 ),
//                 "Abc@123",
//               ),
//
//               SizedBox(
//                 height: MediaQuery.of(context).size.height / 12,
//               ),
//
//               navigatingButton(context, () {
//                 Navigator.push(context, MaterialPageRoute(builder: (context) {
//                   return VerifyOtp(source: 'email',);
//                 }));
//               }, "Sign Up"),
//               SizedBox(
//                 height: 20,
//               ),
//               commonRichText("Already have an account? ", "Sign in now",
//                 TapGestureRecognizer()..onTap = (){
//                   Navigator.push(context, MaterialPageRoute(builder: (context){
//                     return SignIn();
//                   }));
//
//                 },
//               )
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
