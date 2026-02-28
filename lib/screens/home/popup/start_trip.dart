import 'package:delivery_person_app/screens/home/assigned_orders.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

import '../../../utils/custom_widgets.dart';
import '../new.dart';

class StartTrip extends StatefulWidget {
  const StartTrip({super.key});

  @override
  State<StartTrip> createState() => _StartTripState();
}

class _StartTripState extends State<StartTrip> {

  final odometerController = TextEditingController();


  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(left: 20,right: 20,),
      child: Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        insetPadding: EdgeInsets.zero,
        backgroundColor: Colors.white,
        child: Container(
          height: MediaQuery.of(context).size.height * 0.5,
          width: double.infinity,
           child: Padding(
             padding: const EdgeInsets.all(14.0),
             child: Column(
               children: [
                 commonTitle("START A NEW TRIP"),
                 SizedBox(
                   height: 8,
                 ),
                 Center(
                   child: Container(
                     height: MediaQuery.of(context).size.height * 0.24,
                     decoration: BoxDecoration(
                       color: Colors.white,
                       borderRadius: BorderRadius.circular(10),
                       border: Border.all(color: Color(0xFF083663),width: 2),
                     ),
                     child: ClipRRect(
                         borderRadius: BorderRadius.circular(8),
                         child: Image.asset("assets/images/vehicle.png",fit: BoxFit.cover,)),
                   ),
                 ),
                 SizedBox(
                   height: 12,
                 ),
                 Padding(
                   padding: const EdgeInsets.only(left: 10,right: 10),
                   child: commonTextField(
                       odometerController,
                       TextInputType.number,
                       false,
                           () {},
                       Icon(
                         Icons.speed,
                         color: Color(0xFF083663),
                         size: 22,
                       ),
                       null,
                       "Enter Odometer Readings"
                   ),
                 ),
                 SizedBox(
                   height: 20,
                 ),
                 Padding(
                   padding: const EdgeInsets.only(left: 30,right: 30),
                   child: navigatingButton(
                     context,
                         (){

                        Navigator.push(context, MaterialPageRoute(builder: (context){
                          return AssignedOrders();
                        }));

                     },
                       Text(
                         "Continue",
                         style: TextStyle(
                           fontSize: 15,
                           fontWeight: FontWeight.w500,
                           color: Colors.white,
                           fontFamily: "Poppins",
                         ),
                       ),
                   ),
                 ),
               ],
             ),
           ),
        ),
      ),
    );
  }
}