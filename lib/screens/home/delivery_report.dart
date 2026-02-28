import 'package:delivery_person_app/screens/home/scheduled_delivery.dart';
import 'package:delivery_person_app/utils/custom_widgets.dart';
import 'package:flutter/material.dart';

class DeliveryReport extends StatefulWidget {
  const DeliveryReport({super.key});

  @override
  State<DeliveryReport> createState() => _DeliveryReportState();
}

class _DeliveryReportState extends State<DeliveryReport> {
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
      appBar: commonAppbar(() {
        Navigator.pop(context);
      }, "Delivery Report"),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                commonTitle("COMPLETED DELIVERIES"),
                ListView.builder(
                  padding: const EdgeInsets.all(0),
                  itemCount: deliveries.length,
                  shrinkWrap: true,
                  scrollDirection: Axis.vertical,
                  itemBuilder: (context, index) {
                    final delivery = deliveries[index];
                    return Card(
                      color: Color(0xB0FCD6A2),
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
                            Text(
                              delivery.address,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: FontWeight.w400,
                                fontFamily: "Poppins",
                                color: Colors.blueGrey,
                              ),
                            ),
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
                                  icon: Icon(
                                    Icons.location_on_outlined,
                                    color: Color(0xFF083663),
                                  ),
                                  onPressed: () {
                                    // _openMap(delivery.address);
                                  },
                                ),
                                IconButton(
                                  icon: Icon(
                                    Icons.call,
                                    color: Color(0xFF083663),
                                  ),
                                  onPressed: () {
                                    // _makePhoneCall(delivery.phoneNumber);
                                  },
                                ),
                                GestureDetector(
                                  onTap: () {
                                    // _openWhatsApp(delivery.phoneNumber);
                                  },
                                  child: Image.asset(
                                    "assets/images/whatsapplogo.png",
                                    height: 40,
                                    width: 40,
                                  ),
                                ),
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
                const SizedBox(height: 8),
                commonTitle("CANCELLED DELIVERIES"),
                ListView.builder(
                  padding: const EdgeInsets.all(0),
                  itemCount: deliveries.length,
                  shrinkWrap: true,
                  scrollDirection: Axis.vertical,
                  itemBuilder: (context, index) {
                    final delivery = deliveries[index];
                    return Card(
                      color: Color(0xB0A2FCD1),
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
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Text(
                                  "Reason",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: "Poppins",
                                    color: Colors.black,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text(
                                  "Not At Home",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    fontFamily: "Poppins",
                                    color: Colors.blueGrey,
                                  ),
                                ),
                              ],
                            ),

                            SizedBox(height: 4),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.start,
                              children: [
                                Text(
                                  "Total Cancelled",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: "Poppins",
                                    color: Colors.black,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text(
                                  "3",
                                  style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.w400,
                                    fontFamily: "Poppins",
                                    color: Colors.blueGrey,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 8),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
