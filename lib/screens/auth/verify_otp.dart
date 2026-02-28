//
//
// import 'package:delivery_person_app/screens/auth/signin_phone.dart';
// import 'package:flutter/gestures.dart';
// import 'package:flutter/material.dart';
// import 'package:pin_code_fields/pin_code_fields.dart';
//
// import '../../utils/custom_widgets.dart';
//
// class VerifyOtp extends StatefulWidget {
//   final String source;
//   const VerifyOtp({super.key, required this.source});
//
//
//   @override
//   State<VerifyOtp> createState() => _VerifyOtpState();
// }
//
// class _VerifyOtpState extends State<VerifyOtp> {
//
//   final otpController = TextEditingController();
//   final formKey =GlobalKey<FormState>();
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.white,
//       body: SingleChildScrollView(
//         child: Padding(
//           padding: const EdgeInsets.only(left: 14,right: 14),
//           child: Column(
//             children: [
//               SizedBox(
//                 height: MediaQuery.of(context).size.height / 18,
//               ),
//               Center(
//                 child: Image.asset(
//                   "assets/images/drop.png",
//                   height: 120,
//                   width: 120,
//                 ),
//               ),
//               SizedBox(
//                 height: 20,
//               ),
//               title("VERIFICATION"),
//               SizedBox(
//                 height: 12,
//               ),
//               Text(
//                 "Enter your OTP code number",
//                 style: TextStyle(
//                     fontSize: 14,
//                     fontWeight: FontWeight.w500,
//                     color: Colors.black,
//                     fontFamily: "Poppins"),
//               ),
//               SizedBox(
//                 height: MediaQuery.of(context).size.height/20,
//               ),
//               Form(
//                 key: formKey,
//                 child: Padding(
//                   padding: const EdgeInsets.symmetric(
//                     vertical: 20.0,
//                     horizontal: 30,
//                   ),
//                   child: PinCodeTextField(
//                     appContext: context,
//                     pastedTextStyle: TextStyle(
//                       color: Color(0xFF083663),
//                       fontWeight: FontWeight.bold,
//                     ),
//                     length: 4,
//                     obscureText: true,
//                     obscuringCharacter: '●',
//                     // obscuringWidget: const FlutterLogo(
//                     //   size: 24,
//                     // ),
//                     blinkWhenObscuring: true,
//                     animationType: AnimationType.fade,
//                     // validator: (v) {
//                     //   if (v!.length < 3) {
//                     //     return "I'm from validator";
//                     //   } else {
//                     //     return null;
//                     //   }
//                     // },
//
//                     pinTheme: PinTheme(
//                       activeColor: Color(0xFF083663),
//                       inactiveColor: Color(0xFF083663),
//                       selectedColor: Color(0xFF083663),
//                       shape: PinCodeFieldShape.box,
//                       borderRadius: BorderRadius.circular(8),
//                       fieldHeight: 55,
//                       fieldWidth: 55,
//                       activeFillColor: Colors.white,
//                     ),
//                     cursorColor: Colors.black,
//                     animationDuration: const Duration(milliseconds: 300),
//                     enableActiveFill: false,
//                     controller: otpController,
//                     keyboardType: TextInputType.number,
//                     boxShadows: const [
//                       BoxShadow(
//                         offset: Offset(0, 1),
//                         color: Colors.black12,
//                         blurRadius: 10,
//                       )
//                     ],
//                     onCompleted: (v) {
//                       debugPrint("Completed");
//                     },
//                     // onTap: () {
//                     //   print("Pressed");
//                     // },
//                     onChanged: (value) {},
//                   ),
//                 ),
//               ),
//               SizedBox(
//                 height: MediaQuery.of(context).size.height/20,
//               ),
//               navigatingButton(context, (){
//
//                 // if(widget.source == "email"){
//                 //   Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context){
//                 //     return SignIn();
//                 //   }), (route)=> false);
//                 // }
//                 // else if(widget.source == "phone"){
//                 //   Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context){
//                 //     return SignInPhone();
//                 //   }), (route)=> false);
//                 // }
//
//                 Navigator.pushAndRemoveUntil(context, MaterialPageRoute(builder: (context){
//                   return SignInPhone();
//                 }), (route)=> false);
//
//               },
//                   "Verify"),
//               SizedBox(
//                 height: MediaQuery.of(context).size.height/17,
//               ),
//               commonRichText("Didn't recieve any code? ", "Resend",  TapGestureRecognizer()..onTap = (){}
//               ),
//
//             ],
//           ),
//         ),
//       ),
//     );
//   }
// }
