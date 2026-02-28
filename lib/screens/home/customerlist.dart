import 'dart:convert';
import 'package:flutter/material.dart';

import '../../logic/models/nearestcustomer.dart';

// ✅ Rename this to avoid conflict with model class
class CustomerListScreen extends StatefulWidget {
  final List<CustomerList> customerList;

  CustomerListScreen({super.key, required this.customerList});

  @override
  State<CustomerListScreen> createState() => _CustomerListScreenState();
}

class _CustomerListScreenState extends State<CustomerListScreen> {

  @override
  void initState() {
    super.initState();
    print("Customer List");
    print(jsonEncode(widget.customerList));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Customer List")),
      body: Padding(
        padding: const EdgeInsets.all(15.0),
        child: ListView.builder(
          itemCount: widget.customerList.length,
          itemBuilder: (context, index) {
            final customer = widget.customerList[index];

            return Card(
              elevation: 3,
              margin: const EdgeInsets.only(bottom: 12),
              child: Padding(
                padding: const EdgeInsets.all(12.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    buildDetailRow("Name :", customer.name),
                    const SizedBox(height: 10),
                    buildDetailRow("Mobile No. :", customer.mobile),
                    // const SizedBox(height: 10),
                    // buildDetailRow("Email Id :", customer.email),
                    const SizedBox(height: 10),
                    buildDetailRow("Distance :", customer.distanceKm.toString()),
                    const SizedBox(height: 10),
                    buildDetailRow("Status :", customer.deliveryStatus),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  Widget buildDetailRow(String label, String? value) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14)),
        const SizedBox(width: 8),
        Expanded(
          child: Text(value ?? "N/A", style: const TextStyle(fontSize: 14)),
        ),
      ],
    );
  }
}
