
import 'package:delivery_person_app/utils/custom_widgets.dart';
import 'package:flutter/material.dart';

class AssignedOrders extends StatefulWidget {
  const AssignedOrders({super.key});

  @override
  State<AssignedOrders> createState() => _AssignedOrdersState();
}

class _AssignedOrdersState extends State<AssignedOrders> {

  String dropdownValue = "Delivered";
  final List<String> items = ["Upcoming", "Current", "Delivered"];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xFFAECCE4),
      appBar: AppBar(
        backgroundColor: Color(0xFFAECCE4),
        automaticallyImplyLeading: false,
        title:  commonTitle("ASSIGNED ORDERS"),
        centerTitle: true,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.only(left: 10,right: 10,),
            child: Column(
              children: [
                SizedBox(
                  height: 10,
                ),
                ListView.builder(
                    itemCount: 7,
                    shrinkWrap: true,
                    scrollDirection: Axis.vertical,
                    physics: NeverScrollableScrollPhysics(),
                    itemBuilder: (context,index){
                  return Padding(
                    padding: const EdgeInsets.all(4.0),
                    child: Card(
                      shadowColor: Colors.blueGrey,
                      elevation: 4,
                      child: Container(
                          height: MediaQuery.of(context).size.height * 0.23,
                          width: double.infinity,
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(12),
                            color: Colors.white,
                          ),
                          child:  Padding(
                            padding: const EdgeInsets.all(12.0),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text("John Doe",style: TextStyle(
                                    fontSize: 16,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: "Poppins",
                                    color: Color(0xFF083663)
                                ),),
                                Flexible(
                                  child: Text("ABC Colony,Sector-123,XYZ City",style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w400,
                                      fontFamily: "Poppins",
                                      color: Colors.blueGrey
                                  ),),
                                ),
                                SizedBox(
                                  height: 12,
                                ),
                                Text("20 Bottles",style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: "Poppins",
                                    color: Colors.black
                                ),),
                                Text("0 Empty Bottles Returns",style: TextStyle(
                                    fontSize: 14,
                                    fontWeight: FontWeight.bold,
                                    fontFamily: "Poppins",
                                    color: Colors.black
                                ),),
                                SizedBox(height: 12,),
                                DropdownButton<String>(
                                  value: dropdownValue,
                                  isExpanded: true,
                                  underline: SizedBox(), // Remove default underline
                                  icon: Icon(Icons.arrow_drop_down, color: Colors.green),
                                  style: TextStyle(
                                    fontSize: 15,
                                    fontWeight: FontWeight.w500,
                                    fontFamily: "Poppins",
                                    color: Colors.green,
                                  ),
                                  items: items.map((String item) {
                                    return DropdownMenuItem<String>(
                                      value: item,
                                      child: Text(item),
                                    );
                                  }).toList(),
                                  onChanged: (String? newValue) {
                                    setState(() {
                                      dropdownValue = newValue!;
                                    });
                                  },
                                ),

                                // GestureDetector(
                                //  onTap: (){},
                                //   child: Container(
                                //     height: 36,
                                //     width: 200,
                                //     decoration: BoxDecoration(
                                //         border: Border.all(
                                //             color: Colors.green,
                                //             width: 2
                                //         ),
                                //         borderRadius: BorderRadius.circular(20)
                                //     ),
                                //     child: Center(child: Text("Delivered",style: TextStyle(
                                //       fontSize: 15,
                                //       fontWeight: FontWeight.w500,
                                //       fontFamily: "Poppins",
                                //       color: Colors.green,
                                //     ),),),
                                //   ),
                                // ),
                              ],
                            ),
                          )
                      ),
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

