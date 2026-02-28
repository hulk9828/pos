import 'package:flutter/material.dart';
import 'package:fl_chart/fl_chart.dart';

class Performance extends StatefulWidget {
  const Performance({super.key});

  @override
  State<Performance> createState() => _PerformanceState();
}

class _PerformanceState extends State<Performance> {
  DateTime? fromDate;
  DateTime? toDate;

  Future<void> _selectDate(BuildContext context, bool isFromDate) async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        if (isFromDate) {
          fromDate = picked;
          if (toDate != null && toDate!.isBefore(fromDate!)) {
            toDate = null;
          }
        } else {
          toDate = picked;
        }
      });
    }
  }

  String _formatDate(DateTime? date) {
    if (date == null) return "Select Date";
    return "${date.day}/${date.month}/${date.year}";
  }

  // Hardcoded data
  final List<Map<String, dynamic>> reportData = [
    {"sn": 1, "item": "PC", "qty": 7000, "price": 5, "amount": 35000},
    {"sn": 2, "item": "PC2", "qty": 500, "price": 5.5, "amount": 2750},
    {"sn": 3, "item": "PC3", "qty": 1000, "price": 6, "amount": 6000},
    {"sn": 4, "item": "PET", "qty": 6500, "price": 6.5, "amount": 42250},
    {"sn": 5, "item": "White", "qty": 500, "price": 4.5, "amount": 2250},
    {"sn": 6, "item": "Blue", "qty": 35, "price": 5, "amount": 175},
    {"sn": 7, "item": "Shiri", "qty": 30, "price": 6, "amount": 180},
    {"sn": 8, "item": "Carton", "qty": 20, "price": 10, "amount": 200},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Activity'),
        centerTitle: true,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // Date Pickers
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectDate(context, true),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("From: ${_formatDate(fromDate)}"),
                          const Icon(Icons.calendar_today, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: GestureDetector(
                    onTap: () => _selectDate(context, false),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 10),
                      decoration: BoxDecoration(
                        border: Border.all(color: Colors.grey),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text("To: ${_formatDate(toDate)}"),
                          const Icon(Icons.calendar_today, size: 18),
                        ],
                      ),
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 20),

            // Table Header
            Container(
              color: Colors.grey[200],
              padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: const [
                  Expanded(flex: 1, child: Text("SN", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 3, child: Text("Item Name", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text("QTY", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text("Price", style: TextStyle(fontWeight: FontWeight.bold))),
                  Expanded(flex: 2, child: Text("Amount", style: TextStyle(fontWeight: FontWeight.bold))),
                ],
              ),
            ),

            const SizedBox(height: 5),

            // Table
            Expanded(
              flex: 2,
              child: ListView.builder(
                itemCount: reportData.length,
                itemBuilder: (context, index) {
                  final item = reportData[index];
                  return Container(
                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 8),
                    decoration: BoxDecoration(
                      border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(flex: 1, child: Text("${item['sn']}")),
                        Expanded(flex: 3, child: Text("${item['item']}")),
                        Expanded(flex: 2, child: Text("${item['qty']}")),
                        Expanded(flex: 2, child: Text("${item['price']}")),
                        Expanded(flex: 2, child: Text("${item['amount']}")),
                      ],
                    ),
                  );
                },
              ),
            ),

            const SizedBox(height: 10),

            // Bar Chart
            // Bar Chart
            Expanded(
              flex: 2,
              child: Card(
                elevation: 3,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                child: Padding(
                  padding: const EdgeInsets.all(5),
                  child: SingleChildScrollView( // enables horizontal scroll for long text or many bars
                    scrollDirection: Axis.horizontal,
                    child: SizedBox(
                      width: reportData.length * 45, // dynamically adjusts width based on items
                      child: BarChart(
                        BarChartData(
                          alignment: BarChartAlignment.spaceBetween,
                          borderData: FlBorderData(show: false),
                          gridData: const FlGridData(show: false),
                          titlesData: FlTitlesData(
                            leftTitles: AxisTitles(
                              sideTitles: SideTitles(showTitles: true, reservedSize: 40),
                            ),
                            bottomTitles: AxisTitles(
                              sideTitles: SideTitles(
                                showTitles: true,
                                reservedSize: 22, // extra space for multi-line text
                                getTitlesWidget: (value, meta) {
                                  int index = value.toInt();
                                  if (index < 0 || index >= reportData.length) return const SizedBox();
                                  final label = reportData[index]['item'].toString();

                                  // Split text if too long
                                  final wrappedLabel = label.length > 6
                                      ? label.replaceAll(' ', '\n') // split words into new lines
                                      : label;

                                  return Padding(
                                    padding: const EdgeInsets.only(top: 6.0),
                                    child: Text(
                                      wrappedLabel,
                                      style: const TextStyle(fontSize: 10),
                                      textAlign: TextAlign.center,
                                    ),
                                  );
                                },
                              ),
                            ),
                            rightTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                            topTitles: const AxisTitles(sideTitles: SideTitles(showTitles: false)),
                          ),
                          barGroups: reportData.asMap().entries.map((entry) {
                            final i = entry.key;
                            final data = entry.value;
                            return BarChartGroupData(
                              x: i,
                              barRods: [
                                BarChartRodData(
                                  toY: (data['amount'] as num).toDouble(),
                                  color: Colors.blueAccent,
                                  width: 10,
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ],
                            );
                          }).toList(),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),

          ],
        ),
      ),
    );
  }
}
