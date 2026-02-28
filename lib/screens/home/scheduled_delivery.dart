

import 'package:delivery_person_app/utils/custom_widgets.dart';
import 'package:flutter/material.dart';

class ScheduledDeliveries extends StatefulWidget {
  @override
  State<ScheduledDeliveries> createState() => _ScheduledDeliveriesState();
}

class _ScheduledDeliveriesState extends State<ScheduledDeliveries> {
  final List<UserDelivery> deliveries = [
    UserDelivery(
      name: 'John Doe',
      code: 'C001',
      address: '123 Main Street, Delhi',
      orderSummary: '3 PET, 2 PC, 1 White',
      phoneNumber: '+911234567890',
    ),
    // Add more UserDelivery instances as needed
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: commonAppbar(
              (){
                Navigator.pop(context);
              },
              "Scheduled Deliveries"),
      body: ListView.builder(
        itemCount: deliveries.length,
        itemBuilder: (context, index) {
          final delivery = deliveries[index];
          return Card(
            margin: EdgeInsets.all(8.0),
            child: Padding(
              padding: EdgeInsets.all(12.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '${delivery.name} (${delivery.code})',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      fontFamily: "Poppins",
                      color: Color(0xFF083663),
                    ),
                  ),
                  SizedBox(height: 4),
                  Text(delivery.address,style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w400,
                    fontFamily: "Poppins",
                    color: Colors.blueGrey,
                  ),),
                  SizedBox(height: 4),
                  Text(
                    'Order: ${delivery.orderSummary}',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w400,
                      fontFamily: "Poppins",
                      color: Colors.blueGrey,
                    ),
                  ),
                  SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      IconButton(
                        icon: Icon(Icons.location_on_outlined,color: Color(0xFF083663),),
                        onPressed: () {
                          _openMap(delivery.address);
                        },
                      ),
                      IconButton(
                        icon: Icon(Icons.call,color: Color(0xFF083663),),
                        onPressed: () {
                          _makePhoneCall(delivery.phoneNumber);
                        },
                      ),
                      GestureDetector(
                          onTap: (){
                            _openWhatsApp(delivery.phoneNumber);
                          },
                          child: Image.asset("assets/images/whatsapplogo.png",height: 40,width: 40,)),
                      // IconButton(
                      //   icon: Icon(Icons.message),
                      //   onPressed: () {
                      //     _openWhatsApp(delivery.phoneNumber);
                      //   },
                      // ),
                    ],
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  void _openMap(String address) async {
    final query = Uri.encodeComponent(address);
    final googleMapsUrl =
        'https://www.google.com/maps/search/?api=1&query=$query';
    // if (await canLaunch(googleMapsUrl)) {
    //   await launch(googleMapsUrl);
    // } else {
    //   // Handle the error
    // }
  }

  void _makePhoneCall(String phoneNumber) async {
    final telUrl = 'tel:$phoneNumber';
    // if (await canLaunch(telUrl)) {
    //   await launch(telUrl);
    // } else {
    //   // Handle the error
    // }
  }

  void _openWhatsApp(String phoneNumber) async {
    final whatsappUrl = 'https://wa.me/${phoneNumber.replaceAll('+', '')}';
    // if (await canLaunch(whatsappUrl)) {
    //   await launch(whatsappUrl);
    // } else {
    //   // Handle the error
    // }
  }
}

class UserDelivery {
  final String name;
  final String code;
  final String address;
  final String orderSummary;
  final String phoneNumber;

  UserDelivery({
    required this.name,
    required this.code,
    required this.address,
    required this.orderSummary,
    required this.phoneNumber,
  });
}
