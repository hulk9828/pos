import 'package:delivery_person_app/logic/cubits/delivery_person_cubit.dart';
import 'package:delivery_person_app/logic/models/signin_response.dart';
import 'package:delivery_person_app/logic/states/delivery_person_state.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../utils/custom_widgets.dart';
import '../../utils/preference_manager.dart';
import '../bottomNavigation/bottom_navigation_bar.dart';

class SignIn extends StatefulWidget {
  const SignIn({super.key});

  @override
  State<SignIn> createState() => _SignInState();
}

class _SignInState extends State<SignIn> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();
  final confirmPasswordController = TextEditingController();
  final formKey = GlobalKey<FormState>();

  bool passwordVisible = false;

  bool isLoading = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      body: SingleChildScrollView(
        child: Padding(
          padding: const EdgeInsets.only(
            left: 14,
            right: 14,
          ),
          child: BlocConsumer<DeliveryPersonCubit, DeliveryPersonState>(
            listener: (context, state) {
              if (state.status == DeliveryPersonStatus.signInLoading) {
                setState(() {
                  isLoading = true;
                });
              }
              if (state.status == DeliveryPersonStatus.signInSuccess) {
                setState(() {
                  isLoading = false;
                });
                print("signInSuccess");
                SignInResponse signInResponse =
                    state.responseData?.responseData;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content:
                        Text(signInResponse.message ?? "Sign-in successful"),
                    backgroundColor: Colors.green,
                    duration: Duration(seconds: 3),
                  ),
                );
                var token = signInResponse.token.toString();
                print(token);
                PreferenceManager.insertValue(
                    key: "token", value: signInResponse.token.toString());
                PreferenceManager.insertValue(
                    key: "current_load_id",
                    value:
                        signInResponse.driver?.vehicle_load_info_id.toString());
                PreferenceManager.insertValue(key: "loggedIn", value: true);
                PreferenceManager.insertValue(
                    key: "driverId",
                    value: signInResponse.driver?.driverId.toString());

                Navigator.pushAndRemoveUntil(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return Bottombar(
                        loadId: "",
                      );
                    },
                  ),
                  (route) => false,
                );
                // showDialog(
                //   context: context,
                //   barrierDismissible: false,
                //   builder: (context) =>
                //       BottomAppBar(),
                //       // DriverNoticePopup(token: signInResponse.token.toString()),
                // );
              }
              if (state.status == DeliveryPersonStatus.signInError) {
                setState(() {
                  isLoading = false;
                });
                print("signinError");
                print(state.errorStatus?.message);
                String message = state.errorStatus?.message ??
                    state.error ??
                    "An error occurred";
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(message),
                    backgroundColor: Colors.red,
                    duration: Duration(seconds: 3),
                  ),
                );
              }
            },
            builder: (context, state) {
              return Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  SizedBox(
                    height: MediaQuery.of(context).size.height / 10,
                  ),
                  Center(
                      child: Image.asset(
                    "assets/images/drop.png",
                    height: 120,
                    width: 120,
                  )),
                  Text(
                    "Welcome Back!",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: Color(0xFF083663),
                        fontFamily: "Poppins"),
                  ),
                  SizedBox(
                    height: 4,
                  ),
                  Text(
                    "Login To Continue",
                    style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                        fontFamily: "Poppins"),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [
                      commonText("Email Address"),
                    ],
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  commonTextField(
                      emailController,
                      TextInputType.text,
                      false,
                      () {},
                      Icon(
                        Icons.email_outlined,
                        color: Color(0xFF083663),
                        size: 22,
                      ),
                      null,
                      "abc@mail.com"),
                  SizedBox(
                    height: 18,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.start,
                    children: [commonText("Password")],
                  ),
                  SizedBox(
                    height: 10,
                  ),
                  commonTextField(
                    passwordController,
                    TextInputType.text,
                    !passwordVisible,
                    () {
                      setState(() {
                        passwordVisible = !passwordVisible;
                      });
                    },
                    Icon(
                      Icons.lock_outline_rounded,
                      color: Color(0xFF083663),
                      size: 22,
                    ),
                    passwordVisible == true
                        ? Icon(
                            Icons.remove_red_eye_outlined,
                            color: Colors.black,
                            size: 22,
                          )
                        : Padding(
                            padding: const EdgeInsets.all(13.0),
                            child: Image.asset(
                              "assets/images/eyeclose.png",
                              height: 12,
                              width: 12,
                            ),
                          ),
                    "Abc@123",
                  ),
                  SizedBox(
                    height: MediaQuery.of(context).size.height / 12,
                  ),
                  navigatingButton(
                    context,
                    () {
                      // showDialog(
                      //   context: context,
                      //   barrierDismissible: false,
                      //   builder: (context) => const DriverNoticePopup(),
                      // );

                      if (emailController.text.isEmpty) {
                        showToast(message: "Please Enter Email Id");
                      } else if (passwordController.text.isEmpty) {
                        showToast(message: "Please Enter Password");
                      } else {
                        Map<String, dynamic> signInDetails = {
                          "driver_email": emailController.text.toString(),
                          "password": passwordController.text.toString(),
                        };

                        BlocProvider.of<DeliveryPersonCubit>(context)
                            .signIn(signInDetails);
                      }

                      // isInternetConnected().then((value){
                      //   if(value == true){
                      //     BlocProvider.of<DeliveryPersonCubit>(context).signIn(signInDetails);
                      //   }
                      //   else{
                      //     showToast(message: "Not Connected");
                      //   }
                      // });
                    },
                    isLoading == true
                        ? SizedBox(
                            width: 20, // Adjust size as needed
                            height: 20,
                            child: CircularProgressIndicator(
                              valueColor: AlwaysStoppedAnimation<Color>(
                                  Colors.white), // Customize color
                            ),
                          )
                        : Text(
                            "Sign In",
                            style: TextStyle(
                              fontSize: 15,
                              fontWeight: FontWeight.w500,
                              color: Colors.white,
                              fontFamily: "Poppins",
                            ),
                          ),
                  ),
                  SizedBox(
                    height: 20,
                  ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }
}
