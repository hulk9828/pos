import 'package:delivery_person_app/utils/custom_widgets.dart';
import 'package:flutter/material.dart';

class Returns extends StatefulWidget {
  const Returns({super.key});

  @override
  State<Returns> createState() => _ReturnsState();
}

class _ReturnsState extends State<Returns> {
  final List<Map<String, dynamic>> pendingReturns = [
    {
      'type': 'PC',
      'toBeReturned': 2,
      'returnedQty': '',
      'color': Color(0xFFDB8919),
    },
    {
      'type': 'PET',
      'toBeReturned': 1,
      'returnedQty': '',
      'color': Color(0xFFDB197A),
    },
  ];
  //
  // final List<Map<String, dynamic>> returnHistory = [
  //   {
  //     'type': 'PC',
  //     'qty': "2",
  //     'time': '11:15 A.M',
  //     'color': Color(0xFFDB8919),
  //   },
  //   {
  //     'type': 'PET',
  //     'Qty Returned': "1",
  //     'Time': '11:20 A.M',
  //     'color': Color(0xFFDB197A),
  //   },
  // ];

  final returnController = TextEditingController();

  final _formKey = GlobalKey<FormState>();

  void _submitReturn(int index) {
    final returned = pendingReturns[index]['returnedQty'];
    if (returned.isEmpty || int.tryParse(returned) == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Enter a valid quantity for ${pendingReturns[index]['type']}',
          ),
        ),
      );
      return;
    }
    // Do something with the data (e.g., send to server)
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Submitted return for ${pendingReturns[index]['type']}'),
      ),
    );
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: commonAppbar((){
        Navigator.pop(context);
      },
        "Returns"
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                commonTitle("PENDING RETURNS"),
                ListView.builder(
                  padding: EdgeInsets.zero,
                  itemCount: pendingReturns.length,
                  shrinkWrap: true,
                  scrollDirection: Axis.vertical,
                  physics: NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final item = pendingReturns[index];
                    return Container(
                      decoration: BoxDecoration(
                        color: Color(0xB0A2D5FC),
                        borderRadius: BorderRadius.circular(12),
                        border: Border.all(
                            color: Color(0xFF083663),
                            width: 2
                        ),
                      ),

                      margin: const EdgeInsets.symmetric(vertical: 8),
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Container(
                              decoration: BoxDecoration(
                                color: Colors.white,
                                border: Border.all(
                                  color: Color(0xFF083663),
                                  width: 1,
                                ),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Padding(
                                padding: const EdgeInsets.all(10.0),
                                child: Column(
                                  children: [
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'Type',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            fontFamily: "Poppins",
                                            color: Colors.black,
                                          ),
                                        ),
                                        Text(
                                          '${item['type']}',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            fontFamily: "Poppins",
                                            color: Color(0xFF083663),
                                          ),
                                        ),
                                      ],
                                    ),
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          'To be Returned',
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.w600,
                                            fontFamily: "Poppins",
                                            color: Colors.black,
                                          ),
                                        ),
                                        Text(
                                          '${item['toBeReturned']}',
                                          style: TextStyle(
                                            fontSize: 14,
                                            fontWeight: FontWeight.w500,
                                            fontFamily: "Poppins",
                                            color: Color(0xFF083663),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ),
                            SizedBox(height: 10),
                            Padding(
                              padding: const EdgeInsets.only(
                                left: 10,
                                right: 10,
                              ),
                              child: commonTextField(
                                returnController,
                                TextInputType.number,
                                false,
                                () {},
                                Icon(
                                  Icons.inventory,
                                  color: Color(0xFF083663),
                                  size: 22,
                                ),
                                null,
                                "Enter Returned Quantity",
                              ),
                            ),
                            SizedBox(height: 8),
                            Align(
                              alignment: Alignment.centerRight,
                              child: commonButton((){
                                _submitReturn(index);
                              }, "Submit", Color(0xFF083663)),

                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 4),

                Row(
                  mainAxisAlignment: MainAxisAlignment.start,
                  children: [
                    Text(
                      'Total Returned',
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        fontFamily: "Poppins",
                        color: Colors.black,
                      ),
                    ),
                    SizedBox(width: 12,),
                    Text(
                      '3 Bottles',
                      style: TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w500,
                        fontFamily: "Poppins",
                        color: Color(0xFF083663),
                      ),
                    ),
                  ],
                ),
               const SizedBox(height: 4,),
               commonTitle('RETURN HISTORY'),
                Card(
                  shadowColor: Colors.blueGrey,
                  elevation: 3,
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.48,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Color(0xB0A2D5FC),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: 10,
                        right: 15,
                        left: 15,
                      ),
                      child: Column(
                        children: [
                          const SizedBox(height: 10),
                          Padding(
                            padding: const EdgeInsets.only(left: 4, bottom: 4),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,

                            ),
                          ),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                children: [
                                  ListView.builder(
                                      itemCount: 2,
                                      shrinkWrap: true,
                                      scrollDirection: Axis.vertical,
                                      itemBuilder: (context,index){
                                    return Padding(
                                      padding: const EdgeInsets.all(8.0),
                                      child: Container(
                                        decoration: BoxDecoration(
                                          color: Colors.white,
                                          border: Border.all(
                                            color: Color(0xFF083663),
                                            width: 1,
                                          ),
                                          borderRadius: BorderRadius.circular(12),
                                        ),
                                        child: Padding(
                                          padding: const EdgeInsets.all(10.0),
                                          child: Column(
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    "Type",
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w600,
                                                      fontFamily: "Poppins",
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                  Text(
                                                    "PC",
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w500,
                                                      fontFamily: "Poppins",
                                                      color: Color(0xFF083663),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    'Qty Returned',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w600,
                                                      fontFamily: "Poppins",
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                  Text(
                                                  "2",
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w500,
                                                      fontFamily: "Poppins",
                                                      color: Color(0xFF083663),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                              Row(
                                                mainAxisAlignment:
                                                MainAxisAlignment.spaceBetween,
                                                children: [
                                                  Text(
                                                    'Time',
                                                    style: TextStyle(
                                                      fontSize: 16,
                                                      fontWeight: FontWeight.w600,
                                                      fontFamily: "Poppins",
                                                      color: Colors.black,
                                                    ),
                                                  ),
                                                  Text(
                                                    "11:15 A.M",
                                                    style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight: FontWeight.w500,
                                                      fontFamily: "Poppins",
                                                      color: Color(0xFF083663),
                                                    ),
                                                  ),
                                                ],
                                              ),
                                            ],
                                          ),
                                        ),
                                      ),
                                    );
                                  }),
                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.end,
                            children: [
                              commonButton((){}, "Submit All", Color(0xFF083663)),
                              SizedBox(width: 10,),
                              commonButton((){}, "Clear", Colors.red)
                            ],
                          ),
                        ],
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
