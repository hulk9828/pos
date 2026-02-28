import 'package:delivery_person_app/utils/custom_widgets.dart';
import 'package:flutter/material.dart';

class Delivery extends StatefulWidget {
  const Delivery({super.key});

  @override
  State<Delivery> createState() => _DeliveryState();
}

class _DeliveryState extends State<Delivery> {
  final List<Map<String, dynamic>> bottles = [
    {'type': 'PC', 'quantity': '', 'amount': '', 'total': '0'},
    {'type': 'PET', 'quantity': '', 'amount': '', 'total': '0'},
    {'type': 'White', 'quantity': '', 'amount': '', 'total': '0'},
    {'type': 'Blue', 'quantity': '', 'amount': '', 'total': '0'},
    {'type': '330 ML Shrink', 'quantity': '', 'amount': '', 'total': '0'},
    {'type': '330 ML Carton', 'quantity': '', 'amount': '', 'total': '0'},
  ];

  void _updateTotal(int index) {
    final qty = int.tryParse(bottles[index]['quantity']) ?? 0;
    final amt = double.tryParse(bottles[index]['amount']) ?? 0.0;
    final total = qty * amt;

    setState(() {
      bottles[index]['total'] = total.toStringAsFixed(2);
    });
  }

  final List<Map<String, dynamic>> returnItems = [
    {'type': 'PC', 'toBeCollected': ''},
    {'type': 'PET', 'toBeCollected': ''},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: commonAppbar(
              (){
                Navigator.pop(context);
              },
          "Delivery"),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                commonTitle("BOTTLE DELIVERY"),
                ListView.builder(
                  shrinkWrap: true,
                  scrollDirection: Axis.vertical,
                  physics: NeverScrollableScrollPhysics(),
                  itemCount: bottles.length,
                  itemBuilder: (context, index) {
                    final item = bottles[index];
                    return Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Card(
                        margin: EdgeInsets.symmetric(vertical: 8),
                        elevation: 3,
                        color: Color(0xB0FCD6A2),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Bottle Type: ${item['type']}',
                                style: TextStyle(
                                  fontFamily: "Poppins",
                                  color: Color(0xFF083663),
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              SizedBox(height: 8),
                              Row(
                                children: [
                                  Expanded(
                                    child: TextField(
                                      decoration: InputDecoration(
                                        hintStyle: TextStyle(
                                          fontSize: 14,
                                          fontFamily: "Poppins",
                                          fontWeight: FontWeight.w400,
                                          color: Colors.black,
                                        ),
                                        hintText: "Quantity",
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide(
                                            color: Color(0xFF083663),
                                            width: 2
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide(
                                            color: Color(0xFF083663),
                                            width: 2
                                          ),
                                        ),
                                      ),

                                      keyboardType: TextInputType.number,
                                      onChanged: (val) {
                                        item['quantity'] = val;
                                        _updateTotal(index);
                                      },
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child:  TextField(
                                      decoration: InputDecoration(
                                        hintStyle: TextStyle(
                                          fontSize: 14,
                                          fontFamily: "Poppins",
                                          fontWeight: FontWeight.w400,
                                          color: Colors.black,
                                        ),
                                        hintText: "Amount",
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide(
                                              color: Color(0xFF083663),
                                              width: 2
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide(
                                              color: Color(0xFF083663),
                                              width: 2
                                          ),
                                        ),
                                      ),

                                      keyboardType: TextInputType.number,
                                      onChanged: (val) {
                                        item['quantity'] = val;
                                        _updateTotal(index);
                                      },
                                    ),
                                  ),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child:  TextField(
                                      decoration: InputDecoration(
                                        hintStyle: TextStyle(
                                          fontSize: 14,
                                          fontFamily: "Poppins",
                                          fontWeight: FontWeight.w400,
                                          color: Colors.black,
                                        ),
                                        hintText: "Total",
                                        enabledBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide(
                                              color: Color(0xFF083663),
                                              width: 2
                                          ),
                                        ),
                                        focusedBorder: OutlineInputBorder(
                                          borderRadius: BorderRadius.circular(12),
                                          borderSide: BorderSide(
                                              color: Color(0xFF083663),
                                              width: 2
                                          ),
                                        ),
                                      ),

                                      keyboardType: TextInputType.number,
                                      onChanged: (val) {
                                        item['quantity'] = val;
                                        _updateTotal(index);
                                      },
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
                commonTitle("RETURNS"),
                ListView.builder(
                  itemCount: returnItems.length,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  scrollDirection: Axis.vertical,
                  itemBuilder: (context,index){
                    final item = returnItems[index];
                    return Card(
                      color: Color(0xB0A2D5FC),
                      margin: EdgeInsets.symmetric(vertical: 8),
                      elevation: 3,
                      child: Padding(
                        padding: const EdgeInsets.all(12.0),
                        child: Row(
                          children: [
                            Expanded(
                              flex: 2,
                              child: Text(
                                'Type: ${item['type']}',
                                style: TextStyle(fontSize: 16, fontFamily: "Poppins",fontWeight: FontWeight.bold,color: Color(0xFF083663)),
                              ),
                            ),
                            Expanded(
                              flex: 3,
                              child: TextField(
                                decoration: InputDecoration(
                                  hintStyle: TextStyle(
                                    fontSize: 14,
                                    fontFamily: "Poppins",
                                    fontWeight: FontWeight.w400,
                                    color: Colors.black,
                                  ),
                                  hintText: "To Be Collected",
                                  enabledBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                        color: Color(0xFF083663),
                                        width: 2
                                    ),
                                  ),
                                  focusedBorder: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                    borderSide: BorderSide(
                                        color: Color(0xFF083663),
                                        width: 2
                                    ),
                                  ),
                                ),

                                keyboardType: TextInputType.number,
                                onChanged: (val) {
                                  item['quantity'] = val;
                                  _updateTotal(index);
                                },
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
                const SizedBox(
                  height: 10,
                ),
                commonTitle("COLLECTION"),
                Card(
                  shadowColor: Colors.blueGrey,
                  elevation: 8,
                  child: Container(
                    height: MediaQuery.of(context).size.height * 0.6,
                    width: double.infinity,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(12),
                      color: Color(0xFF083663),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.only(
                        top: 10,
                        right: 15,
                        left: 15,
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Padding(
                                padding: const EdgeInsets.only(left: 4),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      "Total Collected: ",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.w500,
                                        fontFamily: "Poppins",
                                        color: Colors.white,
                                      ),
                                    ),
                                    Text(
                                      "1900/-",
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        fontFamily: "Poppins",
                                        color: Colors.white,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 10),
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: Padding(
                              padding: const EdgeInsets.all(20.0),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [

                                  TextField(
                                    decoration: InputDecoration(
                                      hintStyle: TextStyle(
                                        fontSize: 14,
                                        fontFamily: "Poppins",
                                        fontWeight: FontWeight.w400,
                                        color: Colors.black,
                                      ),
                                      hintText: "Cash",
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: Color(0xFF083663),
                                            width: 2
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: Color(0xFF083663),
                                            width: 2
                                        ),
                                      ),
                                    ),

                                    keyboardType: TextInputType.number,
                                    onChanged: (val) {

                                    },
                                  ),
                                  SizedBox(height: 10),
                                  TextField(
                                    decoration: InputDecoration(
                                      hintStyle: TextStyle(
                                        fontSize: 14,
                                        fontFamily: "Poppins",
                                        fontWeight: FontWeight.w400,
                                        color: Colors.black,
                                      ),
                                      hintText: "POS",
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: Color(0xFF083663),
                                            width: 2
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: Color(0xFF083663),
                                            width: 2
                                        ),
                                      ),
                                    ),

                                    keyboardType: TextInputType.number,
                                    onChanged: (val) {

                                    },
                                  ),
                                  SizedBox(height: 10),
                                  TextField(
                                    decoration: InputDecoration(
                                      hintStyle: TextStyle(
                                        fontSize: 14,
                                        fontFamily: "Poppins",
                                        fontWeight: FontWeight.w400,
                                        color: Colors.black,
                                      ),
                                      hintText: "Bank",
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: Color(0xFF083663),
                                            width: 2
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: Color(0xFF083663),
                                            width: 2
                                        ),
                                      ),
                                    ),

                                    keyboardType: TextInputType.number,
                                    onChanged: (val) {

                                    },
                                  ),
                                  SizedBox(height: 10),
                                  TextField(
                                    decoration: InputDecoration(
                                      hintStyle: TextStyle(
                                        fontSize: 14,
                                        fontFamily: "Poppins",
                                        fontWeight: FontWeight.w400,
                                        color: Colors.black,
                                      ),
                                      hintText: "Credit",
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: Color(0xFF083663),
                                            width: 2
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: Color(0xFF083663),
                                            width: 2
                                        ),
                                      ),
                                    ),

                                    keyboardType: TextInputType.number,
                                    onChanged: (val) {

                                    },
                                  ),
                                  SizedBox(height: 10),
                                  TextField(
                                    decoration: InputDecoration(
                                      hintStyle: TextStyle(
                                        fontSize: 14,
                                        fontFamily: "Poppins",
                                        fontWeight: FontWeight.w400,
                                        color: Colors.black,
                                      ),
                                      hintText: "Coupons Redeemed",
                                      enabledBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: Color(0xFF083663),
                                            width: 2
                                        ),
                                      ),
                                      focusedBorder: OutlineInputBorder(
                                        borderRadius: BorderRadius.circular(12),
                                        borderSide: BorderSide(
                                            color: Color(0xFF083663),
                                            width: 2
                                        ),
                                      ),
                                    ),

                                    keyboardType: TextInputType.number,
                                    onChanged: (val) {

                                    },
                                  ),
                                  SizedBox(height: 10),

                                ],
                              ),
                            ),
                          ),
                          SizedBox(height: 8),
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
