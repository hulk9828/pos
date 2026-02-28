import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';


class New extends StatefulWidget {
  @override
  _NewState createState() => _NewState();
}

class _NewState extends State<New> {
  // Mock order data
  List<Map<String, dynamic>> orders = [
    {
      "customer": "John Doe",
      "address": "123 Lakeview Street",
      "bottles": 5,
      "status": "Upcoming"
    },
    {
      "customer": "Emily Smith",
      "address": "456 Hilltop Road",
      "bottles": 3,
      "status": "Current"
    },
    {
      "customer": "Robert Lee",
      "address": "789 Waterfall Ave",
      "bottles": 6,
      "status": "Delivered"
    },
  ];

  List<String> statuses = ["Upcoming", "Current", "Delivered"];

  void updateStatus(int index, String newStatus) {
    setState(() {
      orders[index]["status"] = newStatus;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text("Assigned Orders"),
        centerTitle: true,
      ),
      body: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: orders.length,
        itemBuilder: (context, index) {
          final order = orders[index];
          return Card(
            margin: EdgeInsets.only(bottom: 16),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            elevation: 4,
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order["customer"],
                    style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  SizedBox(height: 8),
                  Text(order["address"]),
                  SizedBox(height: 8),
                  Text("Bottles: ${order["bottles"]}"),
                  SizedBox(height: 12),
                  Row(
                    children: [
                      Text("Status: "),
                      DropdownButton<String>(
                        value: order["status"],
                        items: statuses.map((status) {
                          return DropdownMenuItem(
                            value: status,
                            child: Text(status),
                          );
                        }).toList(),
                        onChanged: (newStatus) {
                          if (newStatus != null) {
                            updateStatus(index, newStatus);
                          }
                        },
                      ),
                      Spacer(),
                      ElevatedButton(
                        onPressed: order["status"] == "Delivered"
                            ? null
                            : () {
                          updateStatus(index, "Delivered");
                        },
                        child: Text("Mark Delivered"),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: order["status"] == "Delivered" ? Colors.grey : Colors.green,
                        ),
                      )
                    ],
                  )
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}