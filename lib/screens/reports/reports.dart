import 'dart:io';

import 'package:delivery_person_app/utils/constants.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:http/http.dart' as http;
import 'package:intl/intl.dart';
import 'package:pdf/pdf.dart';
import 'dart:convert';
import 'dart:async';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';
import 'package:path_provider/path_provider.dart';
import 'package:pdf/pdf.dart' as pw; // Import for PdfPageFormat
import 'package:pdf/widgets.dart' as pw;
import 'package:share_plus/share_plus.dart';
import 'package:dropdown_search/dropdown_search.dart';

class Reports extends StatefulWidget {
  const Reports({super.key});

  @override
  State<Reports> createState() => _ReportsState();
}

class _ReportsState extends State<Reports> {
  final List<Map<String, dynamic>> reports = const [
    {'title': 'Ledger Report', 'icon': Icons.account_balance_wallet},
    {'title': 'Payment Report', 'icon': Icons.payment},
    {'title': 'Sales Report', 'icon': Icons.bar_chart},
    {'title': 'Empty Bottles Returned', 'icon': Icons.bubble_chart},
    {'title': 'Empty Bottles Pending', 'icon': Icons.warning},
    {'title': 'Client List', 'icon': Icons.people},
    {'title': 'Coupon Sale Report', 'icon': Icons.local_offer},
    {'title': 'Coupon Stock Report', 'icon': Icons.inventory},
    {'title': 'Coupon Consumption Report', 'icon': Icons.redeem},
    {'title': 'Daily Trip Summary', 'icon': Icons.directions_car},
    {'title': 'Pending Orders', 'icon': Icons.pending_actions},
    {'title': 'Bottle Damage Report', 'icon': Icons.broken_image},
    {'title': 'Performance Report', 'icon': Icons.trending_up},
    {'title': 'KM Driven Report', 'icon': Icons.speed},
    {'title': 'Warehouse Submission', 'icon': Icons.warehouse},
    {'title': 'Complaint Log', 'icon': Icons.feedback},
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reports Dashboard'),
        centerTitle: true,
      ),
      body: GridView.builder(
        padding: const EdgeInsets.all(16.0),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          crossAxisSpacing: 16.0,
          mainAxisSpacing: 16.0,
          childAspectRatio: 1.0,
        ),
        itemCount: reports.length,
        itemBuilder: (context, index) {
          return GestureDetector(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => ReportDetailScreen(
                    reportTitle: reports[index]['title'],
                  ),
                ),
              );
            },
            child: Card(
              elevation: 4.0,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(12.0),
              ),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    reports[index]['icon'],
                    size: 48.0,
                    color: Colors.blue,
                  ),
                  const SizedBox(height: 8.0),
                  Text(
                    reports[index]['title'],
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 16.0,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}

class ReportDetailScreen extends StatelessWidget {
  final String reportTitle;

  const ReportDetailScreen({super.key, required this.reportTitle});

  @override
  Widget build(BuildContext context) {
    if (reportTitle == 'Ledger Report') {
      return LedgerReportScreen();
    } else if (reportTitle == 'Payment Report') {
      return PaymentReportScreen();
    } else if (reportTitle == 'Sales Report') {
      return SalesReportScreen();
    } else if (reportTitle == 'Empty Bottles Returned') {
      return ReturnsReportScreen();
    } else if (reportTitle == 'Empty Bottles Pending') {
      return EmptyBottlesPendingReportScreen();
    } else if (reportTitle == 'Client List') {
      return ClientListReportScreen();
    } else if (reportTitle == 'Coupon Sale Report') {
      return CouponSaleReportScreen();
    } else if (reportTitle == 'Coupon Stock Report') {
      return CouponStockReportScreen();
    } else if (reportTitle == 'Coupon Consumption Report') {
      return CouponConsumptionReportScreen();
    }
    // Placeholder for other report screens
    return Scaffold(
      appBar: AppBar(
        title: Text(reportTitle),
      ),
      body: Center(
        child: Text('$reportTitle - Coming Soon'),
      ),
    );
  }
}

class LedgerReportScreen extends StatefulWidget {
  const LedgerReportScreen({super.key});

  @override
  _LedgerReportScreenState createState() => _LedgerReportScreenState();
}

class _LedgerReportScreenState extends State<LedgerReportScreen> {
  List<Map<String, dynamic>> customers = [];
  String? selectedCustomer;
  String? selectedCustomerId;
  DateTimeRange? selectedDateRange;
  bool isLoadingCustomers = true;
  bool isLoadingLedger = false;
  String? errorMessage;
  Map<String, dynamic> ledgerData = {
    'opening_balance': '0.00',
    'opening_balance_type': 'Cr',
    'transactions': [],
    'closing_balance': '0.00',
    'closing_balance_type': 'Cr',
  };

  final TextEditingController _customerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchCustomers();
    selectedDateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 30)),
      end: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _customerController.dispose();
    super.dispose();
  }

  Future<void> fetchCustomers() async {
    setState(() {
      isLoadingCustomers = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      print("Token");
      print(token);

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingCustomers = false;
        });
        debugPrint('Error: No token found in shared preferences');
        return;
      }

      final response = await http.get(
        Uri.parse(
            '${ApiConstants.baseUrl}/api/v1/vehicle_load/customers/by_driver'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        debugPrint('Raw API response: ${response.body}');
        final rawCustomers = data['data'] as List<dynamic>? ?? [];
        final List<Map<String, dynamic>> parsedCustomers = rawCustomers
            .asMap()
            .entries
            .where((entry) => entry.value is Map)
            .map((entry) {
              final item = entry.value as Map;
              final index = entry.key;
              try {
                return Map<String, dynamic>.from(item);
              } catch (e) {
                debugPrint('Error parsing customer at index $index: $e');
                return null;
              }
            })
            .whereType<Map<String, dynamic>>()
            .where((customer) {
              final hasValidFields =
                  customer['customer_id'] != null && customer['name'] != null;
              if (!hasValidFields) {
                debugPrint('Invalid customer data: $customer');
              }
              return hasValidFields;
            })
            .toList();

        setState(() {
          customers = parsedCustomers;
          if (customers.isNotEmpty) {
            selectedCustomer = customers[0]['name'];
            selectedCustomerId = customers[0]['customer_id'];
            _customerController.text = selectedCustomer!;
            fetchLedgerData(selectedCustomerId!);
          } else {
            errorMessage = 'No valid customers found for this driver.';
          }
          isLoadingCustomers = false;
        });
        debugPrint('Parsed customers: $parsedCustomers');
      } else {
        setState(() {
          errorMessage =
              'Failed to load customers: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingCustomers = false;
        });
        debugPrint(
            'Customer API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching customers: $e';
        isLoadingCustomers = false;
      });
      debugPrint('Customer API exception: $e');
    }
  }

  Future<void> fetchLedgerData(String customerId) async {
    setState(() {
      isLoadingLedger = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingLedger = false;
        });
        debugPrint(
            'Error: No token found in shared preferences for ledger API');
        return;
      }

      final dateFormat = DateFormat('dd-MM-yyyy');
      final dateRangeString = selectedDateRange != null
          ? '${dateFormat.format(selectedDateRange!.start)} ${dateFormat.format(selectedDateRange!.end)}'
          : '';

      final response = await http.get(
        Uri.parse(
            '${ApiConstants.baseUrl}/api/v1/reports/customers/$customerId/ledger${dateRangeString.isNotEmpty ? '?dateRange=$dateRangeString' : ''}'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        final data = responseData['data'];
        setState(() {
          ledgerData = {
            'opening_balance': data['opening_balance'] ?? '0.00',
            'opening_balance_type': data['opening_balance_type'] ?? 'Cr',
            'transactions': data['transactions'] ?? [],
            'closing_balance': data['closing_balance'] ?? '0.00',
            'closing_balance_type': data['closing_balance_type'] ?? 'Cr',
          };
          isLoadingLedger = false;
        });
        debugPrint('Ledger API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load ledger data: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingLedger = false;
        });
        debugPrint(
            'Ledger API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching ledger data: $e';
        isLoadingLedger = false;
      });
      debugPrint('Ledger API exception: $e');
    }
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: selectedDateRange,
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedDateRange) {
      setState(() {
        selectedDateRange = picked;
        if (selectedCustomerId != null) {
          fetchLedgerData(selectedCustomerId!);
        }
      });
    }
  }

  void _resetDateRange() {
    setState(() {
      selectedDateRange = null;
      if (selectedCustomerId != null) {
        fetchLedgerData(selectedCustomerId!);
      }
    });
  }

  Future<String> _generatePdf() async {
    try {
      // Load the font and PNG
      final arabicFontData = await rootBundle.load(
          'assets/fonts/Noto_Sans_Arabic/static/NotoSansArabic-Regular.ttf');
      final riyalPng = await rootBundle.load('assets/images/rs.png');
      debugPrint('Arabic font loaded: ${arabicFontData.lengthInBytes} bytes');
      debugPrint('Riyal PNG loaded: ${riyalPng.lengthInBytes} bytes');
      final arabicFont = pw.Font.ttf(arabicFontData);
      final riyalImage = pw.MemoryImage(riyalPng.buffer.asUint8List());

      final pdf = pw.Document();
      final textStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
      );
      final boldTextStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
        fontWeight: pw.FontWeight.bold,
      );

      pdf.addPage(
        pw.MultiPage(
          pageFormat: pw.PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(16.0),
          build: (pw.Context context) => [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Ledger Report for ${selectedCustomer ?? "Customer"}',
                style: boldTextStyle.copyWith(fontSize: 20),
              ),
            ),
            if (selectedDateRange != null)
              pw.Text(
                'Date Range: ${DateFormat('dd MMM yyyy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yyyy').format(selectedDateRange!.end)}',
                style: textStyle.copyWith(fontSize: 14),
              ),
            pw.SizedBox(height: 20),
            pw.Table(
              border: pw.TableBorder.all(),
              children: [
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('ID', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Type', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Date', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Amount', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Balance', style: boldTextStyle),
                    ),
                  ],
                ),
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text(''),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text(
                        'Opening Balance',
                        style: boldTextStyle,
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text(''),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text(''),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Row(
                        children: [
                          pw.Image(riyalImage, width: 10, height: 10),
                          pw.Text(
                            '${ledgerData['opening_balance']} ${ledgerData['opening_balance_type']}',
                            style: boldTextStyle,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                ...ledgerData['transactions'].map((tx) {
                  final isReceipt =
                      tx['type'] == 'Receipt' || tx['type'] == 'Bank Receipt';
                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(tx['id'], style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(tx['type'], style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(tx['date'], style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Row(
                          children: [
                            pw.Image(riyalImage, width: 10, height: 10),
                            pw.Text(
                              '${tx['amount']} ${tx['type'] == 'Sale' ? 'Dr' : 'Cr'}',
                              style: textStyle.copyWith(
                                color: isReceipt
                                    ? pw.PdfColor.fromHex('#FF0000')
                                    : pw.PdfColor.fromHex('#008000'),
                              ),
                            ),
                          ],
                        ),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Row(
                          children: [
                            pw.Image(riyalImage, width: 10, height: 10),
                            pw.Text(
                              '${tx['balance'].replaceAll('-', '')} ${tx['balanceType']}',
                              style: textStyle,
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text(''),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text(
                        'Closing Balance',
                        style: boldTextStyle,
                      ),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text(''),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text(''),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Row(
                        children: [
                          pw.Image(riyalImage, width: 10, height: 10),
                          pw.Text(
                            '${ledgerData['closing_balance'].replaceAll('-', '')} ${ledgerData['closing_balance_type']}',
                            style: boldTextStyle,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ],
        ),
      );

      final output = await getTemporaryDirectory();
      debugPrint('Temporary directory path: ${output.path}');
      final file = File('${output.path}/ledger_report.pdf');
      await file.writeAsBytes(await pdf.save());
      debugPrint('PDF saved at: ${file.path}');
      return file.path;
    } catch (e) {
      debugPrint('Error in _generatePdf: $e');
      rethrow;
    }
  }

  Future<void> _shareReport() async {
    try {
      final pdfPath = await _generatePdf();
      await Share.shareXFiles(
        [XFile(pdfPath)],
        text: 'Ledger Report for ${selectedCustomer ?? "Customer"}',
      );
    } catch (e) {
      setState(() {
        errorMessage = 'Error sharing report: $e';
      });
      debugPrint('Error sharing report: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Ledger Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: ledgerData['transactions'].isEmpty ? null : _shareReport,
            tooltip: 'Share Report',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: isLoadingCustomers
                          ? const Center(child: CircularProgressIndicator())
                          : errorMessage != null
                              ? Text(
                                  errorMessage!,
                                  style: const TextStyle(color: Colors.red),
                                )
                              : DropdownSearch<Map<String, dynamic>>(
                                  popupProps: PopupProps.menu(
                                    showSearchBox: true,
                                    searchFieldProps: TextFieldProps(
                                      controller: _customerController,
                                      decoration: const InputDecoration(
                                        labelText: 'Search Customer',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                    itemBuilder: (context, item, isSelected) {
                                      return ListTile(
                                        title: Text(item['name'] ?? 'Unknown'),
                                        subtitle:
                                            Text(item['code'] ?? 'No Code'),
                                        selected: isSelected,
                                      );
                                    },
                                    emptyBuilder: (context, searchEntry) =>
                                        const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Text('No customers found'),
                                    ),
                                  ),
                                  dropdownDecoratorProps:
                                      DropDownDecoratorProps(
                                    dropdownSearchDecoration: InputDecoration(
                                      labelText: 'Select Customer',
                                      border: const OutlineInputBorder(),
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          setState(() {
                                            _customerController.clear();
                                            selectedCustomer = null;
                                            selectedCustomerId = null;
                                            ledgerData = {
                                              'opening_balance': '0.00',
                                              'opening_balance_type': 'Cr',
                                              'transactions': [],
                                              'closing_balance': '0.00',
                                              'closing_balance_type': 'Cr',
                                            };
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  items: customers,
                                  selectedItem: customers.isNotEmpty
                                      ? customers[0]
                                      : null,
                                  itemAsString: (Map<String, dynamic> item) =>
                                      item['name'] ?? 'Unknown',
                                  filterFn: (item, query) {
                                    final name = item['name']
                                            ?.toString()
                                            .toLowerCase() ??
                                        '';
                                    final code = item['code']
                                            ?.toString()
                                            .toLowerCase() ??
                                        '';
                                    final q = query.toLowerCase();
                                    return name.contains(q) || code.contains(q);
                                  },
                                  onChanged: (Map<String, dynamic>? item) {
                                    if (item != null) {
                                      setState(() {
                                        selectedCustomer = item['name'];
                                        selectedCustomerId =
                                            item['customer_id'];
                                        _customerController.text =
                                            item['name'] ?? '';
                                        if (selectedCustomerId != null) {
                                          fetchLedgerData(selectedCustomerId!);
                                        } else {
                                          errorMessage =
                                              'Selected customer has no valid ID';
                                          ledgerData = {
                                            'opening_balance': '0.00',
                                            'opening_balance_type': 'Cr',
                                            'transactions': [],
                                            'closing_balance': '0.00',
                                            'closing_balance_type': 'Cr',
                                          };
                                        }
                                      });
                                    }
                                  },
                                ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _selectDateRange(context),
                        child: Text(
                          selectedDateRange == null
                              ? 'Select Date Range'
                              : '${DateFormat('dd MMM yy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yy').format(selectedDateRange!.end)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    ElevatedButton(
                      onPressed: _resetDateRange,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                      ),
                      child: const Text('Reset Date'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoadingLedger
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                    ? Center(
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    : ledgerData['transactions'].isEmpty
                        ? const Center(
                            child: Text(
                              'No ledger data available',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView(
                            children: [
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0, vertical: 8.0),
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Opening Balance',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    Row(
                                      children: [
                                        Image.asset(
                                          'assets/images/rs.png',
                                          width: 12,
                                          height: 12,
                                        ),
                                        Text(
                                          '${ledgerData['opening_balance']} ${ledgerData['opening_balance_type']}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                              ...ledgerData['transactions']
                                  .asMap()
                                  .entries
                                  .map((entry) {
                                final index = entry.key;
                                final tx = entry.value;
                                final isReceipt = tx['type'] == 'Receipt' ||
                                    tx['type'] == 'Bank Receipt';
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                      horizontal: 16.0, vertical: 8.0),
                                  color: index % 2 == 0
                                      ? Colors.grey[100]
                                      : Colors.white,
                                  child: Row(
                                    mainAxisAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    children: [
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            tx['id'],
                                            style: const TextStyle(
                                                fontWeight: FontWeight.bold),
                                          ),
                                          Text(tx['type']),
                                          Text(tx['date']),
                                        ],
                                      ),
                                      Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.end,
                                        children: [
                                          Row(
                                            children: [
                                              Image.asset(
                                                'assets/images/rs.png',
                                                width: 12,
                                                height: 12,
                                              ),
                                              Text(
                                                '${tx['amount']} ${tx['type'] == 'Sale' ? 'Dr' : 'Cr'}',
                                                style: TextStyle(
                                                  color: isReceipt
                                                      ? Colors.red
                                                      : Colors.green,
                                                ),
                                              ),
                                            ],
                                          ),
                                          Row(
                                            children: [
                                              Image.asset(
                                                'assets/images/rs.png',
                                                width: 12,
                                                height: 12,
                                              ),
                                              Text(
                                                '${tx['balance'].replaceAll('-', '')} ${tx['balanceType']}',
                                              ),
                                            ],
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                );
                              }).toList(),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0, vertical: 8.0),
                                color: Colors.grey[300],
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Closing Balance',
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold),
                                    ),
                                    Row(
                                      children: [
                                        Image.asset(
                                          'assets/images/rs.png',
                                          width: 12,
                                          height: 12,
                                        ),
                                        Text(
                                          '${ledgerData['closing_balance'].replaceAll('-', '')} ${ledgerData['closing_balance_type']}',
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
          ),
        ],
      ),
    );
  }
}

class PaymentReportScreen extends StatefulWidget {
  const PaymentReportScreen({super.key});

  @override
  _PaymentReportScreenState createState() => _PaymentReportScreenState();
}

class _PaymentReportScreenState extends State<PaymentReportScreen> {
  List<dynamic> customers = [];
  String? selectedCustomer;
  String? selectedCustomerId;
  DateTimeRange? selectedDateRange;
  bool isLoadingCustomers = true;
  bool isLoadingPayments = false;
  String? errorMessage;
  List<Map<String, dynamic>> paymentData = [];
  final TextEditingController _customerController =
      TextEditingController(); // Added controller

  @override
  void initState() {
    super.initState();
    fetchCustomers();
    selectedDateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 30)),
      end: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _customerController.dispose(); // Dispose controller
    super.dispose();
  }

  Future<void> fetchCustomers() async {
    setState(() {
      isLoadingCustomers = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingCustomers = false;
        });
        debugPrint('Error: No token found in shared preferences');
        return;
      }

      final response = await http.get(
        Uri.parse(
            '${ApiConstants.baseUrl}/api/v1/vehicle_load/customers/by_driver'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          customers = data['data'] ?? [];
          if (customers.isNotEmpty) {
            selectedCustomer = customers[0]['name'];
            selectedCustomerId = customers[0]['customer_id'];
            _customerController.text = selectedCustomer!; // Set initial text
            fetchPaymentData(selectedCustomerId!);
          } else {
            errorMessage = 'No customers found for this driver.';
          }
          isLoadingCustomers = false;
        });
        debugPrint('Customer API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load customers: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingCustomers = false;
        });
        debugPrint(
            'Customer API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching customers: $e';
        isLoadingCustomers = false;
      });
      debugPrint('Customer API exception: $e');
    }
  }

  Future<void> fetchPaymentData(String customerId) async {
    setState(() {
      isLoadingPayments = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingPayments = false;
        });
        debugPrint(
            'Error: No token found in shared preferences for payment API');
        return;
      }

      final dateFormat = DateFormat('dd-MM-yyyy');
      final dateRangeString = selectedDateRange != null
          ? '${dateFormat.format(selectedDateRange!.start)} ${dateFormat.format(selectedDateRange!.end)}'
          : '';

      final response = await http.get(
        Uri.parse(
            '${ApiConstants.baseUrl}/api/v1/reports/payments?customerId=$customerId${dateRangeString.isNotEmpty ? '&dateRange=$dateRangeString' : ''}'),
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        setState(() {
          paymentData =
              List<Map<String, dynamic>>.from(responseData['data'] ?? []);
          isLoadingPayments = false;
        });
        debugPrint('Payment API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load payment data: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingPayments = false;
        });
        debugPrint(
            'Payment API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching payment data: $e';
        isLoadingPayments = false;
      });
      debugPrint('Payment API exception: $e');
    }
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: selectedDateRange,
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null &&
        picked != selectedDateRange &&
        selectedCustomerId != null) {
      setState(() {
        selectedDateRange = picked;
        fetchPaymentData(selectedCustomerId!);
      });
    }
  }

  void _resetDateRange() {
    setState(() {
      selectedDateRange = null;
      if (selectedCustomerId != null) {
        fetchPaymentData(selectedCustomerId!);
      }
    });
  }

  Future<String> _generatePdf() async {
    try {
      final arabicFontData = await rootBundle.load(
          'assets/fonts/Noto_Sans_Arabic/static/NotoSansArabic-Regular.ttf');
      final riyalPng = await rootBundle.load('assets/images/rs.png');
      debugPrint('Arabic font loaded: ${arabicFontData.lengthInBytes} bytes');
      debugPrint('Riyal PNG loaded: ${riyalPng.lengthInBytes} bytes');
      final arabicFont = pw.Font.ttf(arabicFontData);
      final riyalImage = pw.MemoryImage(riyalPng.buffer.asUint8List());

      final pdf = pw.Document();
      final textStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
      );
      final boldTextStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
        fontWeight: pw.FontWeight.bold,
      );

      pdf.addPage(
        pw.MultiPage(
          pageFormat: pw.PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(16.0),
          build: (pw.Context context) => [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Payment Report for ${selectedCustomer ?? "Customer"}',
                style: boldTextStyle.copyWith(fontSize: 20),
              ),
            ),
            if (selectedDateRange != null)
              pw.Text(
                'Date Range: ${DateFormat('dd MMM yyyy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yyyy').format(selectedDateRange!.end)}',
                style: textStyle.copyWith(fontSize: 14),
              ),
            pw.SizedBox(height: 20),
            pw.Table(
              border: pw.TableBorder.all(),
              children: [
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('ID', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Type & Mode', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Date', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Amount', style: boldTextStyle),
                    ),
                  ],
                ),
                ...paymentData.map((tx) {
                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(tx['id'] ?? '', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text('${tx['type']} (${tx['paymentMode']})',
                            style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(tx['date'] ?? '', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Row(
                          children: [
                            pw.Image(riyalImage, width: 10, height: 10),
                            pw.Text(
                              '${tx['amount']} Cr',
                              style: textStyle.copyWith(
                                  color: pw.PdfColor.fromHex('#008000')),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ],
        ),
      );

      final output = await getTemporaryDirectory();
      debugPrint('Temporary directory path: ${output.path}');
      final file = File('${output.path}/payment_report.pdf');
      await file.writeAsBytes(await pdf.save());
      debugPrint('PDF saved at: ${file.path}');
      return file.path;
    } catch (e) {
      debugPrint('Error in _generatePdf: $e');
      rethrow;
    }
  }

  Future<void> _shareReport() async {
    try {
      final pdfPath = await _generatePdf();
      await Share.shareXFiles(
        [XFile(pdfPath)],
        text: 'Payment Report for ${selectedCustomer ?? "Customer"}',
      );
    } catch (e) {
      setState(() {
        errorMessage = 'Error sharing report: $e';
      });
      debugPrint('Error sharing report: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Payment Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: paymentData.isEmpty ? null : _shareReport,
            tooltip: 'Share Report',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: isLoadingCustomers
                          ? const Center(child: CircularProgressIndicator())
                          : errorMessage != null
                              ? Text(
                                  errorMessage!,
                                  style: const TextStyle(color: Colors.red),
                                )
                              : DropdownSearch<dynamic>(
                                  popupProps: PopupProps.menu(
                                    showSearchBox: true,
                                    searchFieldProps: TextFieldProps(
                                      controller: _customerController,
                                      decoration: const InputDecoration(
                                        labelText: 'Search Customer',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                    itemBuilder: (context, item, isSelected) {
                                      return ListTile(
                                        title: Text(item['name'] ?? 'Unknown'),
                                        subtitle:
                                            Text(item['code'] ?? 'No Code'),
                                        selected: isSelected,
                                      );
                                    },
                                    emptyBuilder: (context, searchEntry) =>
                                        const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Text('No customers found'),
                                    ),
                                  ),
                                  dropdownDecoratorProps:
                                      DropDownDecoratorProps(
                                    dropdownSearchDecoration: InputDecoration(
                                      labelText: 'Select Customer',
                                      border: const OutlineInputBorder(),
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          setState(() {
                                            _customerController.clear();
                                            selectedCustomer = null;
                                            selectedCustomerId = null;
                                            paymentData = [];
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  items: customers,
                                  selectedItem: customers.isNotEmpty
                                      ? customers[0]
                                      : null,
                                  itemAsString: (dynamic item) =>
                                      item['name'] ?? 'Unknown',
                                  filterFn: (item, query) {
                                    final name = item['name']
                                            ?.toString()
                                            .toLowerCase() ??
                                        '';
                                    final code = item['code']
                                            ?.toString()
                                            .toLowerCase() ??
                                        '';
                                    final q = query.toLowerCase();
                                    return name.contains(q) || code.contains(q);
                                  },
                                  onChanged: (dynamic item) {
                                    if (item != null) {
                                      setState(() {
                                        selectedCustomer = item['name'];
                                        selectedCustomerId =
                                            item['customer_id'];
                                        _customerController.text =
                                            item['name'] ?? '';
                                        if (selectedCustomerId != null) {
                                          fetchPaymentData(selectedCustomerId!);
                                        } else {
                                          errorMessage =
                                              'Selected customer has no valid ID';
                                          paymentData = [];
                                        }
                                      });
                                    }
                                  },
                                ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _selectDateRange(context),
                        child: Text(
                          selectedDateRange == null
                              ? 'Select Date Range'
                              : '${DateFormat('dd MMM yy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yy').format(selectedDateRange!.end)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    ElevatedButton(
                      onPressed: _resetDateRange,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                      ),
                      child: const Text('Reset Date'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoadingPayments
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                    ? Center(
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    : paymentData.isEmpty
                        ? const Center(
                            child: Text(
                              'No payment data available',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: paymentData.length,
                            itemBuilder: (context, index) {
                              final tx = paymentData[index];
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0, vertical: 8.0),
                                color: index % 2 == 0
                                    ? Colors.grey[100]
                                    : Colors.white,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tx['id'], // Timestamp as ID
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        Text(
                                            '${tx['type']} (${tx['paymentMode']})'),
                                        Text(tx['date']),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Row(
                                          children: [
                                            Image.asset(
                                              'assets/images/rs.png',
                                              width: 12,
                                              height: 12,
                                            ),
                                            Text(
                                              '${tx['amount']} Cr',
                                              style: const TextStyle(
                                                  color: Colors.green),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class SalesReportScreen extends StatefulWidget {
  const SalesReportScreen({super.key});

  @override
  _SalesReportScreenState createState() => _SalesReportScreenState();
}

class _SalesReportScreenState extends State<SalesReportScreen> {
  List<dynamic> customers = [];
  List<String> areas = [];
  List<String> products = ['PET', 'PC', 'Carton']; // Predefined product list
  String? selectedCustomer;
  String? selectedCustomerId;
  String? selectedArea;
  String? selectedProduct;
  String groupBy = 'daily'; // Default to daily grouping
  DateTimeRange? selectedDateRange;
  bool isLoadingCustomers = true;
  bool isLoadingSales = false;
  String? errorMessage;
  List<Map<String, dynamic>> salesData = [];
  final TextEditingController _customerController = TextEditingController();
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _productController = TextEditingController();
  final TextEditingController _groupByController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchCustomers();
    selectedDateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 30)),
      end: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _customerController.dispose();
    _areaController.dispose();
    _productController.dispose();
    _groupByController.dispose();
    super.dispose();
  }

  Future<void> fetchCustomers() async {
    setState(() {
      isLoadingCustomers = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingCustomers = false;
        });
        debugPrint('Error: No token found in shared preferences');
        return;
      }

      final response = await http.get(
        Uri.parse(
            '${ApiConstants.baseUrl}/api/v1/vehicle_load/customers/by_driver'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          customers = data['data'] ?? [];
          areas = customers
              .map((c) => c['area']?.toString())
              .where((area) => area != null)
              .toSet()
              .cast<String>()
              .toList();
          if (customers.isNotEmpty) {
            selectedCustomer = customers[0]['name'];
            selectedCustomerId = customers[0]['customer_id'];
            _customerController.text = selectedCustomer!;
            fetchSalesData();
          } else {
            errorMessage = 'No customers found for this driver.';
          }
          isLoadingCustomers = false;
        });
        debugPrint('Customer API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load customers: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingCustomers = false;
        });
        debugPrint(
            'Customer API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching customers: $e';
        isLoadingCustomers = false;
      });
      debugPrint('Customer API exception: $e');
    }
  }

  Future<void> fetchSalesData() async {
    setState(() {
      isLoadingSales = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingSales = false;
        });
        debugPrint('Error: No token found in shared preferences for sales API');
        return;
      }

      final queryParams = <String, String>{};
      if (selectedCustomerId != null) {
        queryParams['customerId'] = selectedCustomerId!;
      }
      if (selectedArea != null) {
        queryParams['area'] = selectedArea!;
      }
      if (selectedProduct != null) {
        queryParams['product'] = selectedProduct!;
      }
      if (selectedDateRange != null) {
        final dateFormat = DateFormat('dd-MM-yyyy');
        queryParams['dateRange'] =
            '${dateFormat.format(selectedDateRange!.start)} ${dateFormat.format(selectedDateRange!.end)}';
      }
      queryParams['groupBy'] = groupBy;

      final uri = Uri.parse('${ApiConstants.baseUrl}/api/v1/reports/sales')
          .replace(queryParameters: queryParams);
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        setState(() {
          salesData =
              List<Map<String, dynamic>>.from(responseData['data'] ?? []);
          isLoadingSales = false;
        });
        debugPrint('Sales API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load sales data: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingSales = false;
        });
        debugPrint(
            'Sales API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching sales data: $e';
        isLoadingSales = false;
      });
      debugPrint('Sales API exception: $e');
    }
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: selectedDateRange,
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedDateRange) {
      setState(() {
        selectedDateRange = picked;
        fetchSalesData();
      });
    }
  }

  void _resetDateRange() {
    setState(() {
      selectedDateRange = null;
      fetchSalesData();
    });
  }

  Future<String> _generatePdf() async {
    try {
      final arabicFontData = await rootBundle.load(
          'assets/fonts/Noto_Sans_Arabic/static/NotoSansArabic-Regular.ttf');
      final riyalPng = await rootBundle.load('assets/images/rs.png');
      debugPrint('Arabic font loaded: ${arabicFontData.lengthInBytes} bytes');
      debugPrint('Riyal PNG loaded: ${riyalPng.lengthInBytes} bytes');
      final arabicFont = pw.Font.ttf(arabicFontData);
      final riyalImage = pw.MemoryImage(riyalPng.buffer.asUint8List());

      final pdf = pw.Document();
      final textStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
      );
      final boldTextStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
        fontWeight: pw.FontWeight.bold,
      );

      pdf.addPage(
        pw.MultiPage(
          pageFormat: pw.PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(16.0),
          build: (pw.Context context) => [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Sales Report for ${selectedCustomer ?? "All Customers"}',
                style: boldTextStyle.copyWith(fontSize: 20),
              ),
            ),
            if (selectedDateRange != null)
              pw.Text(
                'Date Range: ${DateFormat('dd MMM yyyy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yyyy').format(selectedDateRange!.end)}',
                style: textStyle.copyWith(fontSize: 14),
              ),
            pw.SizedBox(height: 20),
            pw.Table(
              border: pw.TableBorder.all(),
              children: [
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('ID', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Product', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Date', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Quantity', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Amount', style: boldTextStyle),
                    ),
                  ],
                ),
                ...salesData.map((sale) {
                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(sale['id'] ?? '', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child:
                            pw.Text(sale['bottleName'] ?? '', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(sale['date'] ?? '', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text('${sale['quantity']} Bottles',
                            style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Row(
                          children: [
                            pw.Image(riyalImage, width: 10, height: 10),
                            pw.Text(
                              '${sale['amount']} Dr',
                              style: textStyle.copyWith(
                                  color: pw.PdfColor.fromHex('#008000')),
                            ),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ],
        ),
      );

      final output = await getTemporaryDirectory();
      debugPrint('Temporary directory path: ${output.path}');
      final file = File('${output.path}/sales_report.pdf');
      await file.writeAsBytes(await pdf.save());
      debugPrint('PDF saved at: ${file.path}');
      return file.path;
    } catch (e) {
      debugPrint('Error in _generatePdf: $e');
      rethrow;
    }
  }

  Future<void> _shareReport() async {
    try {
      final pdfPath = await _generatePdf();
      await Share.shareXFiles(
        [XFile(pdfPath)],
        text: 'Sales Report for ${selectedCustomer ?? "All Customers"}',
      );
    } catch (e) {
      setState(() {
        errorMessage = 'Error sharing report: $e';
      });
      debugPrint('Error sharing report: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sales Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: salesData.isEmpty ? null : _shareReport,
            tooltip: 'Share Report',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: isLoadingCustomers
                          ? const Center(child: CircularProgressIndicator())
                          : errorMessage != null
                              ? Text(
                                  errorMessage!,
                                  style: const TextStyle(color: Colors.red),
                                )
                              : DropdownSearch<dynamic>(
                                  popupProps: PopupProps.menu(
                                    showSearchBox: true,
                                    searchFieldProps: TextFieldProps(
                                      controller: _customerController,
                                      decoration: const InputDecoration(
                                        labelText: 'Search Customer',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                    itemBuilder: (context, item, isSelected) {
                                      return ListTile(
                                        title: Text(item['name'] ?? 'Unknown'),
                                        subtitle:
                                            Text(item['code'] ?? 'No Code'),
                                        selected: isSelected,
                                      );
                                    },
                                    emptyBuilder: (context, searchEntry) =>
                                        const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Text('No customers found'),
                                    ),
                                  ),
                                  dropdownDecoratorProps:
                                      DropDownDecoratorProps(
                                    dropdownSearchDecoration: InputDecoration(
                                      labelText: 'Select Customer',
                                      border: const OutlineInputBorder(),
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          setState(() {
                                            _customerController.clear();
                                            selectedCustomer = null;
                                            selectedCustomerId = null;
                                            fetchSalesData();
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  items: customers,
                                  selectedItem: customers.isNotEmpty
                                      ? customers[0]
                                      : null,
                                  itemAsString: (dynamic item) =>
                                      item['name'] ?? 'Unknown',
                                  filterFn: (item, query) {
                                    final name = item['name']
                                            ?.toString()
                                            .toLowerCase() ??
                                        '';
                                    final code = item['code']
                                            ?.toString()
                                            .toLowerCase() ??
                                        '';
                                    final q = query.toLowerCase();
                                    return name.contains(q) || code.contains(q);
                                  },
                                  onChanged: (dynamic value) {
                                    if (value != null) {
                                      setState(() {
                                        selectedCustomer = value['name'];
                                        selectedCustomerId =
                                            value['customer_id'];
                                        _customerController.text =
                                            selectedCustomer!;
                                        fetchSalesData();
                                      });
                                    } else {
                                      setState(() {
                                        selectedCustomer = null;
                                        selectedCustomerId = null;
                                        _customerController.clear();
                                        fetchSalesData();
                                      });
                                    }
                                  },
                                ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: DropdownSearch<String>(
                        popupProps: PopupProps.menu(
                          showSearchBox: true,
                          searchFieldProps: TextFieldProps(
                            controller: _areaController,
                            decoration: const InputDecoration(
                              labelText: 'Search Area',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          itemBuilder: (context, item, isSelected) {
                            return ListTile(
                              title: Text(item),
                              selected: isSelected,
                            );
                          },
                          emptyBuilder: (context, searchEntry) => const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('No areas found'),
                          ),
                        ),
                        dropdownDecoratorProps: DropDownDecoratorProps(
                          dropdownSearchDecoration: InputDecoration(
                            labelText: 'Select Area',
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _areaController.clear();
                                  selectedArea = null;
                                  fetchSalesData();
                                });
                              },
                            ),
                          ),
                        ),
                        items: ['', ...areas],
                        selectedItem: selectedArea,
                        itemAsString: (String? item) => item ?? 'All Areas',
                        filterFn: (item, query) {
                          if (item == '') return true;
                          final q = query.toLowerCase();
                          return item.toLowerCase().contains(q);
                        },
                        onChanged: (String? value) {
                          setState(() {
                            selectedArea = value;
                            _areaController.text = value ?? '';
                            fetchSalesData();
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: DropdownSearch<String>(
                        popupProps: PopupProps.menu(
                          showSearchBox: true,
                          searchFieldProps: TextFieldProps(
                            controller: _productController,
                            decoration: const InputDecoration(
                              labelText: 'Search Product',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          itemBuilder: (context, item, isSelected) {
                            return ListTile(
                              title: Text(item),
                              selected: isSelected,
                            );
                          },
                          emptyBuilder: (context, searchEntry) => const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('No products found'),
                          ),
                        ),
                        dropdownDecoratorProps: DropDownDecoratorProps(
                          dropdownSearchDecoration: InputDecoration(
                            labelText: 'Select Product',
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _productController.clear();
                                  selectedProduct = null;
                                  fetchSalesData();
                                });
                              },
                            ),
                          ),
                        ),
                        items: ['', ...products],
                        selectedItem: selectedProduct,
                        itemAsString: (String? item) => item ?? 'All Products',
                        filterFn: (item, query) {
                          if (item == '') return true;
                          final q = query.toLowerCase();
                          return item.toLowerCase().contains(q);
                        },
                        onChanged: (String? value) {
                          setState(() {
                            selectedProduct = value;
                            _productController.text = value ?? '';
                            fetchSalesData();
                          });
                        },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _selectDateRange(context),
                        child: Text(
                          selectedDateRange == null
                              ? 'Select Date Range'
                              : '${DateFormat('dd MMM yy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yy').format(selectedDateRange!.end)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    ElevatedButton(
                      onPressed: _resetDateRange,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                      ),
                      child: const Text('Reset Date'),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: DropdownSearch<String>(
                        popupProps: PopupProps.menu(
                          showSearchBox: true,
                          searchFieldProps: TextFieldProps(
                            controller: _groupByController,
                            decoration: const InputDecoration(
                              labelText: 'Search Grouping',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          itemBuilder: (context, item, isSelected) {
                            return ListTile(
                              title:
                                  Text(item == 'daily' ? 'Daily' : 'Monthly'),
                              selected: isSelected,
                            );
                          },
                          emptyBuilder: (context, searchEntry) => const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('No grouping options found'),
                          ),
                        ),
                        dropdownDecoratorProps: DropDownDecoratorProps(
                          dropdownSearchDecoration: InputDecoration(
                            labelText: 'Select Grouping',
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _groupByController.clear();
                                  groupBy = 'daily'; // Default back to daily
                                  fetchSalesData();
                                });
                              },
                            ),
                          ),
                        ),
                        items: const ['daily', 'monthly'],
                        selectedItem: groupBy,
                        itemAsString: (String item) =>
                            item == 'daily' ? 'Daily' : 'Monthly',
                        filterFn: (item, query) {
                          final q = query.toLowerCase();
                          return item.toLowerCase().contains(q);
                        },
                        onChanged: (String? value) {
                          if (value != null) {
                            setState(() {
                              groupBy = value;
                              _groupByController.text =
                                  value == 'daily' ? 'Daily' : 'Monthly';
                              fetchSalesData();
                            });
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoadingSales
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                    ? Center(
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    : salesData.isEmpty
                        ? const Center(
                            child: Text(
                              'No sales data available',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: salesData.length,
                            itemBuilder: (context, index) {
                              final sale = salesData[index];
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0, vertical: 8.0),
                                color: index % 2 == 0
                                    ? Colors.grey[100]
                                    : Colors.white,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          sale['id'],
                                          style: const TextStyle(
                                              fontWeight: FontWeight.bold),
                                        ),
                                        Text(sale['bottleName']),
                                        Text(sale['date']),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          '${sale['quantity']} Bottles',
                                          style: const TextStyle(
                                              color: Colors.black),
                                        ),
                                        Row(
                                          children: [
                                            Image.asset(
                                              'assets/images/rs.png',
                                              width: 12,
                                              height: 12,
                                            ),
                                            Text(
                                              '${sale['amount']} Dr',
                                              style: const TextStyle(
                                                  color: Colors.green),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class ReturnsReportScreen extends StatefulWidget {
  const ReturnsReportScreen({super.key});

  @override
  _ReturnsReportScreenState createState() => _ReturnsReportScreenState();
}

class _ReturnsReportScreenState extends State<ReturnsReportScreen> {
  List<dynamic> customers = [];
  List<Map<String, dynamic>> bottles = [];
  String? selectedCustomer;
  String? selectedCustomerId;
  String? selectedBottleType;
  String? selectedBottleId;
  DateTimeRange? selectedDateRange;
  bool isLoadingCustomers = true;
  bool isLoadingBottles = true;
  bool isLoadingReturns = false;
  String? errorMessage;
  List<Map<String, dynamic>> returnsData = [];
  final TextEditingController _customerController = TextEditingController();
  final TextEditingController _bottleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchCustomers();
    fetchBottles();
    selectedDateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 30)),
      end: DateTime.now(),
    );

  }

  @override
  void dispose() {
    _customerController.dispose();
    _bottleController.dispose();
    super.dispose();
  }

  Future<void> fetchCustomers() async {
    setState(() {
      isLoadingCustomers = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingCustomers = false;
        });
        debugPrint('Error: No token found in shared preferences');
        return;
      }

      final response = await http.get(
        Uri.parse(
            '${ApiConstants.baseUrl}/api/v1/vehicle_load/customers/by_driver'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          customers = data['data'] ?? [];
          if (customers.isNotEmpty) {
            selectedCustomer = customers[0]['name'];
            selectedCustomerId = customers[0]['customer_id'];
            _customerController.text = selectedCustomer!;
            fetchReturnsData();
          } else {
            errorMessage = 'No customers found for this driver.';
          }
          isLoadingCustomers = false;
        });
        debugPrint('Customer API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load customers: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingCustomers = false;
        });
        debugPrint(
            'Customer API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching customers: $e';
        isLoadingCustomers = false;
      });
      debugPrint('Customer API exception: $e');
    }
  }

  Future<void> fetchBottles() async {
    setState(() {
      isLoadingBottles = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingBottles = false;
        });
        debugPrint(
            'Error: No token found in shared preferences for bottles API');
        return;
      }

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/v1/bottles'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          bottles = List<Map<String, dynamic>>.from(data['data'] ?? []);
          isLoadingBottles = false;
        });
        debugPrint('Bottles API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load bottles: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingBottles = false;
        });
        debugPrint(
            'Bottles API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching bottles: $e';
        isLoadingBottles = false;
      });
      debugPrint('Bottles API exception: $e');
    }
  }

  Future<void> fetchReturnsData() async {
    setState(() {
      isLoadingReturns = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingReturns = false;
        });
        debugPrint(
            'Error: No token found in shared preferences for returns API');
        return;
      }

      final queryParams = <String, String>{};
      if (selectedCustomerId != null) {
        queryParams['customerId'] = selectedCustomerId!;
      }
      if (selectedBottleId != null) {
        queryParams['bottleId'] = selectedBottleId!;
      }
      if (selectedDateRange != null) {
        final dateFormat = DateFormat('dd-MM-yyyy');
        queryParams['dateRange'] =
            '${dateFormat.format(selectedDateRange!.start)} ${dateFormat.format(selectedDateRange!.end)}';
      }

      final uri = Uri.parse('${ApiConstants.baseUrl}/api/v1/reports/returns')
          .replace(queryParameters: queryParams);
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        setState(() {
          returnsData =
              List<Map<String, dynamic>>.from(responseData['data'] ?? []);
          isLoadingReturns = false;
        });
        debugPrint('Returns API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load returns data: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingReturns = false;
        });
        debugPrint(
            'Returns API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching returns data: $e';
        isLoadingReturns = false;
      });
      debugPrint('Returns API exception: $e');
    }
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: selectedDateRange,
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedDateRange) {
      setState(() {
        selectedDateRange = picked;
        fetchReturnsData();
      });
    }
  }

  void _resetDateRange() {
    setState(() {
      selectedDateRange = null;
      fetchReturnsData();
    });
  }

  Future<String> _generatePdf() async {
    try {
      final arabicFontData = await rootBundle.load(
          'assets/fonts/Noto_Sans_Arabic/static/NotoSansArabic-Regular.ttf');
      final riyalPng = await rootBundle.load('assets/images/rs.png');
      debugPrint('Arabic font loaded: ${arabicFontData.lengthInBytes} bytes');
      debugPrint('Riyal PNG loaded: ${riyalPng.lengthInBytes} bytes');
      final arabicFont = pw.Font.ttf(arabicFontData);
      final riyalImage = pw.MemoryImage(riyalPng.buffer.asUint8List());

      final pdf = pw.Document();
      final textStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
      );
      final boldTextStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
        fontWeight: pw.FontWeight.bold,
      );

      pdf.addPage(
        pw.MultiPage(
          pageFormat: pw.PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(16.0),
          build: (pw.Context context) => [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Empty Bottles Returned Report for ${selectedCustomer ?? "All Customers"}',
                style: boldTextStyle.copyWith(fontSize: 20),
              ),
            ),
            if (selectedDateRange != null)
              pw.Text(
                'Date Range: ${DateFormat('dd MMM yyyy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yyyy').format(selectedDateRange!.end)}',
                style: textStyle.copyWith(fontSize: 14),
              ),
            pw.SizedBox(height: 20),
            ...returnsData
                .map((customer) {
                  final totalBottles =
                      (customer['returns'] as List<dynamic>).fold<int>(
                    0,
                    (sum, returnItem) => (sum +
                        (returnItem['quantity'] is int
                            ? returnItem['quantity']
                            : int.tryParse(returnItem['quantity'].toString()) ??
                                0)) as int,
                  );
                  return [
                    pw.Text(
                      'Customer: ${customer['customer_name']}',
                      style: boldTextStyle,
                    ),
                    pw.Text(
                      'Total Bottles Returned: $totalBottles',
                      style: textStyle,
                    ),
                    pw.SizedBox(height: 10),
                    pw.Table(
                      border: pw.TableBorder.all(),
                      children: [
                        pw.TableRow(
                          children: [
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(8.0),
                              child: pw.Text('Timestamp', style: boldTextStyle),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(8.0),
                              child:
                                  pw.Text('Bottle Type', style: boldTextStyle),
                            ),
                            pw.Padding(
                              padding: const pw.EdgeInsets.all(8.0),
                              child: pw.Text('Quantity', style: boldTextStyle),
                            ),
                          ],
                        ),
                        ...customer['returns'].map((returnItem) {
                          final timestamp = returnItem['timestamp'] ??
                              DateFormat('yyyyMMddHHmmss')
                                  .format(DateTime.now());
                          return pw.TableRow(
                            children: [
                              pw.Padding(
                                padding: const pw.EdgeInsets.all(8.0),
                                child: pw.Text(timestamp, style: textStyle),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.all(8.0),
                                child: pw.Text(returnItem['bottle_type'] ?? '',
                                    style: textStyle),
                              ),
                              pw.Padding(
                                padding: const pw.EdgeInsets.all(8.0),
                                child: pw.Text(
                                    '${returnItem['quantity']} Bottles',
                                    style: textStyle),
                              ),
                            ],
                          );
                        }).toList(),
                      ],
                    ),
                    pw.SizedBox(height: 20),
                  ];
                })
                .expand((x) => x)
                .toList(),
          ],
        ),
      );

      final output = await getTemporaryDirectory();
      debugPrint('Temporary directory path: ${output.path}');
      final file = File('${output.path}/returns_report.pdf');
      await file.writeAsBytes(await pdf.save());
      debugPrint('PDF saved at: ${file.path}');
      return file.path;
    } catch (e) {
      debugPrint('Error in _generatePdf: $e');
      rethrow;
    }
  }

  Future<void> _shareReport() async {
    try {
      final pdfPath = await _generatePdf();
      await Share.shareXFiles(
        [XFile(pdfPath)],
        text:
            'Empty Bottles Returned Report for ${selectedCustomer ?? "All Customers"}',
      );
    } catch (e) {
      setState(() {
        errorMessage = 'Error sharing report: $e';
      });
      debugPrint('Error sharing report: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Empty Bottles Returned Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: returnsData.isEmpty ? null : _shareReport,
            tooltip: 'Share Report',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: isLoadingCustomers
                          ? const Center(child: CircularProgressIndicator())
                          : errorMessage != null
                              ? Text(
                                  errorMessage!,
                                  style: const TextStyle(color: Colors.red),
                                )
                              : DropdownSearch<dynamic>(
                                  popupProps: PopupProps.menu(
                                    showSearchBox: true,
                                    searchFieldProps: TextFieldProps(
                                      controller: _customerController,
                                      decoration: const InputDecoration(
                                        labelText: 'Search Customer',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                    itemBuilder: (context, item, isSelected) {
                                      return ListTile(
                                        title: Text(item['name'] ?? 'Unknown'),
                                        subtitle:
                                            Text(item['code'] ?? 'No Code'),
                                        selected: isSelected,
                                      );
                                    },
                                    emptyBuilder: (context, searchEntry) =>
                                        const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Text('No customers found'),
                                    ),
                                  ),
                                  dropdownDecoratorProps:
                                      DropDownDecoratorProps(
                                    dropdownSearchDecoration: InputDecoration(
                                      labelText: 'Select Customer',
                                      border: const OutlineInputBorder(),
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          setState(() {
                                            _customerController.clear();
                                            selectedCustomer = null;
                                            selectedCustomerId = null;
                                            fetchReturnsData();
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  items: customers,
                                  selectedItem: customers.isNotEmpty
                                      ? customers[0]
                                      : null,
                                  itemAsString: (dynamic item) =>
                                      item['name'] ?? 'Unknown',
                                  filterFn: (item, query) {
                                    final name = item['name']
                                            ?.toString()
                                            .toLowerCase() ??
                                        '';
                                    final code = item['code']
                                            ?.toString()
                                            .toLowerCase() ??
                                        '';
                                    final q = query.toLowerCase();
                                    return name.contains(q) || code.contains(q);
                                  },
                                  onChanged: (dynamic value) {
                                    if (value != null) {
                                      setState(() {
                                        selectedCustomer = value['name'];
                                        selectedCustomerId =
                                            value['customer_id'];
                                        _customerController.text =
                                            selectedCustomer!;
                                        fetchReturnsData();
                                      });
                                    } else {
                                      setState(() {
                                        selectedCustomer = null;
                                        selectedCustomerId = null;
                                        _customerController.clear();
                                        fetchReturnsData();
                                      });
                                    }
                                  },
                                ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: isLoadingBottles
                          ? const Center(child: CircularProgressIndicator())
                          : errorMessage != null
                              ? Text(
                                  errorMessage!,
                                  style: const TextStyle(color: Colors.red),
                                )
                              : DropdownSearch<Map<String, dynamic>>(
                                  popupProps: PopupProps.menu(
                                    showSearchBox: true,
                                    searchFieldProps: TextFieldProps(
                                      controller: _bottleController,
                                      decoration: const InputDecoration(
                                        labelText: 'Search Bottle Type',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                    itemBuilder: (context, item, isSelected) {
                                      return ListTile(
                                        title: Text(
                                            item['bottle_name'] ?? 'Unknown'),
                                        selected: isSelected,
                                      );
                                    },
                                    emptyBuilder: (context, searchEntry) =>
                                        const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Text('No bottles found'),
                                    ),
                                  ),
                                  dropdownDecoratorProps:
                                      DropDownDecoratorProps(
                                    dropdownSearchDecoration: InputDecoration(
                                      labelText: 'Select Bottle Type',
                                      border: const OutlineInputBorder(),
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          setState(() {
                                            _bottleController.clear();
                                            selectedBottleType = null;
                                            selectedBottleId = null;
                                            fetchReturnsData();
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  items: bottles,
                                  selectedItem: bottles.isNotEmpty &&
                                          selectedBottleType != null
                                      ? bottles.firstWhere(
                                          (bottle) =>
                                              bottle['bottle_name'] ==
                                              selectedBottleType,
                                          orElse: () => {'bottle_id': null})
                                      : null,
                                  itemAsString: (Map<String, dynamic>? item) =>
                                      item?['bottle_name'] ?? 'Unknown',
                                  filterFn: (item, query) {
                                    final name = item['bottle_name']
                                            ?.toString()
                                            .toLowerCase() ??
                                        '';
                                    final q = query.toLowerCase();
                                    return name.contains(q);
                                  },
                                  onChanged: (Map<String, dynamic>? value) {
                                    if (value != null) {
                                      setState(() {
                                        selectedBottleType =
                                            value['bottle_name'];
                                        selectedBottleId = value['bottle_id'];
                                        _bottleController.text =
                                            selectedBottleType!;
                                        fetchReturnsData();
                                      });
                                    } else {
                                      setState(() {
                                        selectedBottleType = null;
                                        selectedBottleId = null;
                                        _bottleController.clear();
                                        fetchReturnsData();
                                      });
                                    }
                                  },
                                ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _selectDateRange(context),
                        child: Text(
                          selectedDateRange == null
                              ? 'Select Date Range'
                              : '${DateFormat('dd MMM yy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yy').format(selectedDateRange!.end)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    ElevatedButton(
                      onPressed: _resetDateRange,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                      ),
                      child: const Text('Reset Date'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoadingReturns
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                    ? Center(
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    : returnsData.isEmpty
                        ? const Center(
                            child: Text(
                              'No returns data available',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: returnsData.length,
                            itemBuilder: (context, index) {
                              final customer = returnsData[index];
                              final totalBottles =
                                  (customer['returns'] as List<dynamic>)
                                      .fold<int>(
                                0,
                                (sum, returnItem) {
                                  final quantity = returnItem['quantity'];
                                  return sum +
                                      (quantity is int
                                          ? quantity
                                          : int.tryParse(quantity.toString()) ??
                                              0);
                                },
                              );
                              return ExpansionTile(
                                title: Text(
                                  customer['customer_name'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF083663),
                                  ),
                                ),
                                subtitle: Text(
                                  'Total Bottles Returned: $totalBottles',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                children: customer['returns']
                                    .asMap()
                                    .entries
                                    .map<Widget>((entry) {
                                  final returnItem = entry.value;
                                  final idx = entry.key;
                                  final timestamp = returnItem['timestamp'] ??
                                      DateFormat('yyyyMMddHHmmss')
                                          .format(DateTime.now());
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16.0, vertical: 8.0),
                                    color: idx % 2 == 0
                                        ? Colors.grey[100]
                                        : Colors.white,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              timestamp,
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            Text(returnItem['bottle_type']),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              '${returnItem['quantity']} Bottles',
                                              style: const TextStyle(
                                                  color: Colors.black),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class EmptyBottlesPendingReportScreen extends StatefulWidget {
  const EmptyBottlesPendingReportScreen({super.key});

  @override
  _EmptyBottlesPendingReportScreenState createState() =>
      _EmptyBottlesPendingReportScreenState();
}

class _EmptyBottlesPendingReportScreenState
    extends State<EmptyBottlesPendingReportScreen> {
  List<dynamic> customers = [];
  List<Map<String, dynamic>> bottles = [];
  String? selectedCustomer;
  String? selectedCustomerId;
  String? selectedBottleType;
  DateTimeRange? selectedDateRange;
  bool isLoadingCustomers = true;
  bool isLoadingBottles = true;
  bool isLoadingPending = false;
  String? errorMessage;
  List<Map<String, dynamic>> pendingData = [];
  final TextEditingController _customerController = TextEditingController();
  final TextEditingController _bottleController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchCustomers();
    fetchBottles();
    selectedDateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 30)),
      end: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _customerController.dispose();
    _bottleController.dispose();
    super.dispose();
  }

  Future<void> fetchCustomers() async {
    setState(() {
      isLoadingCustomers = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingCustomers = false;
        });
        debugPrint('Error: No token found in shared preferences');
        return;
      }

      final response = await http.get(
        Uri.parse(
            '${ApiConstants.baseUrl}/api/v1/vehicle_load/customers/by_driver'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          customers = data['data'] ?? [];
          if (customers.isNotEmpty) {
            selectedCustomer = customers[0]['name'];
            selectedCustomerId = customers[0]['customer_id'];
            _customerController.text = selectedCustomer!;
            fetchPendingData();
          } else {
            errorMessage = 'No customers found for this driver.';
          }
          isLoadingCustomers = false;
        });
        debugPrint('Customer API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load customers: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingCustomers = false;
        });
        debugPrint(
            'Customer API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching customers: $e';
        isLoadingCustomers = false;
      });
      debugPrint('Customer API exception: $e');
    }
  }

  Future<void> fetchBottles() async {
    setState(() {
      isLoadingBottles = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingBottles = false;
        });
        debugPrint(
            'Error: No token found in shared preferences for bottles API');
        return;
      }

      final response = await http.get(
        Uri.parse('${ApiConstants.baseUrl}/api/v1/bottles'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          bottles = List<Map<String, dynamic>>.from(data['data'] ?? []);
          isLoadingBottles = false;
        });
        debugPrint('Bottles API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load bottles: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingBottles = false;
        });
        debugPrint(
            'Bottles API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching bottles: $e';
        isLoadingBottles = false;
      });
      debugPrint('Bottles API exception: $e');
    }
  }

  Future<void> fetchPendingData() async {
    setState(() {
      isLoadingPending = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingPending = false;
        });
        debugPrint(
            'Error: No token found in shared preferences for pending API');
        return;
      }

      final queryParams = <String, String>{};
      if (selectedCustomerId != null) {
        queryParams['customerId'] = selectedCustomerId!;
      }
      if (selectedBottleType != null) {
        queryParams['bottleType'] = selectedBottleType!;
      }
      if (selectedDateRange != null) {
        final dateFormat = DateFormat('dd-MM-yyyy');
        queryParams['dateRange'] =
            '${dateFormat.format(selectedDateRange!.start)} ${dateFormat.format(selectedDateRange!.end)}';
      }

      final uri = Uri.parse(
              '${ApiConstants.baseUrl}/api/v1/reports/empty-bottles-pending')
          .replace(queryParameters: queryParams);
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        setState(() {
          pendingData =
              List<Map<String, dynamic>>.from(responseData['data'] ?? []);
          isLoadingPending = false;
        });
        debugPrint('Pending API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load pending data: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingPending = false;
        });
        debugPrint(
            'Pending API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching pending data: $e';
        isLoadingPending = false;
      });
      debugPrint('Pending API exception: $e');
    }
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: selectedDateRange,
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedDateRange) {
      setState(() {
        selectedDateRange = picked;
        fetchPendingData();
      });
    }
  }

  void _resetDateRange() {
    setState(() {
      selectedDateRange = null;
      fetchPendingData();
    });
  }

  Future<String> _generatePdf() async {
    try {
      final arabicFontData = await rootBundle.load('assets/fonts/Noto_Sans_Arabic/static/NotoSansArabic-Regular.ttf');
      final riyalPng = await rootBundle.load('assets/images/rs.png');
      debugPrint('Arabic font loaded: ${arabicFontData.lengthInBytes} bytes');
      debugPrint('Riyal PNG loaded: ${riyalPng.lengthInBytes} bytes');
      final arabicFont = pw.Font.ttf(arabicFontData);
      final riyalImage = pw.MemoryImage(riyalPng.buffer.asUint8List());

      final pdf = pw.Document();
      final textStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
      );
      final boldTextStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
        fontWeight: pw.FontWeight.bold,
      );

      pdf.addPage(
        pw.MultiPage(
          pageFormat: pw.PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(16.0),
          build: (pw.Context context) => [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Empty Bottles Pending Report for ${selectedCustomer ?? "All Customers"}',
                style: boldTextStyle.copyWith(fontSize: 20),
              ),
            ),
            if (selectedDateRange != null)
              pw.Text(
                'Date Range: ${DateFormat('dd MMM yyyy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yyyy').format(selectedDateRange!.end)}',
                style: textStyle.copyWith(fontSize: 14),
              ),
            pw.SizedBox(height: 20),
            ...pendingData.map((customer) {
              final totalPending = (customer['pending_bottles'] as List<dynamic>).fold<int>(
                0,
                (sum, bottle) => (sum + (bottle['pending_count'] is int ? bottle['pending_count'] : int.tryParse(bottle['pending_count'].toString()) ?? 0)) as int,
              );
              return [
                pw.Text(
                  'Customer: ${customer['customer_name']}',
                  style: boldTextStyle,
                ),
                pw.Text(
                  'Pending: $totalPending bottles, Overdue: ${customer['overdue_days']} days',
                  style: textStyle,
                ),
                pw.SizedBox(height: 10),
                pw.Table(
                  border: pw.TableBorder.all(),
                  children: [
                    pw.TableRow(
                      children: [
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8.0),
                          child: pw.Text('Last Delivery Timestamp', style: boldTextStyle),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8.0),
                          child: pw.Text('Bottle Type', style: boldTextStyle),
                        ),
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8.0),
                          child: pw.Text('Pending Count', style: boldTextStyle),
                        ),
                      ],
                    ),
                    ...customer['pending_bottles'].map((bottle) {
                      return pw.TableRow(
                        children: [
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8.0),
                            child: pw.Text(bottle['last_delivery_timestamp'] ?? '', style: textStyle),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8.0),
                            child: pw.Text(bottle['bottle_name'] ?? '', style: textStyle),
                          ),
                          pw.Padding(
                            padding: const pw.EdgeInsets.all(8.0),
                            child: pw.Text('${bottle['pending_count']} Bottles', style: textStyle),
                          ),
                        ],
                      );
                    }).toList(),
                  ],
                ),
                pw.SizedBox(height: 20),
              ];
            }).expand((x) => x).toList(),
          ],
        ),
      );

      final output = await getTemporaryDirectory();
      debugPrint('Temporary directory path: ${output.path}');
      final file = File('${output.path}/pending_report.pdf');
      await file.writeAsBytes(await pdf.save());
      debugPrint('PDF saved at: ${file.path}');
      return file.path;
    } catch (e) {
      debugPrint('Error in _generatePdf: $e');
      rethrow;
    }
  }

  Future<void> _shareReport() async {
    try {
      final pdfPath = await _generatePdf();
      await Share.shareXFiles(
        [XFile(pdfPath)],
        text: 'Empty Bottles Pending Report for ${selectedCustomer ?? "All Customers"}',
      );
    } catch (e) {
      setState(() {
        errorMessage = 'Error sharing report: $e';
      });
      debugPrint('Error sharing report: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Empty Bottles Pending Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: pendingData.isEmpty ? null : _shareReport,
            tooltip: 'Share Report',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: isLoadingCustomers
                          ? const Center(child: CircularProgressIndicator())
                          : errorMessage != null
                              ? Text(
                                  errorMessage!,
                                  style: const TextStyle(color: Colors.red),
                                )
                              : DropdownSearch<dynamic>(
                                  popupProps: PopupProps.menu(
                                    showSearchBox: true,
                                    searchFieldProps: TextFieldProps(
                                      controller: _customerController,
                                      decoration: const InputDecoration(
                                        labelText: 'Search Customer',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                    itemBuilder: (context, item, isSelected) {
                                      return ListTile(
                                        title: Text(item['name'] ?? 'Unknown'),
                                        subtitle: Text(item['code'] ?? 'No Code'),
                                        selected: isSelected,
                                      );
                                    },
                                    emptyBuilder: (context, searchEntry) => const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Text('No customers found'),
                                    ),
                                  ),
                                  dropdownDecoratorProps: DropDownDecoratorProps(
                                    dropdownSearchDecoration: InputDecoration(
                                      labelText: 'Select Customer',
                                      border: const OutlineInputBorder(),
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          setState(() {
                                            _customerController.clear();
                                            selectedCustomer = null;
                                            selectedCustomerId = null;
                                            fetchPendingData();
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  items: customers,
                                  selectedItem: customers.isNotEmpty ? customers[0] : null,
                                  itemAsString: (dynamic item) => item['name'] ?? 'Unknown',
                                  filterFn: (item, query) {
                                    final name = item['name']?.toString().toLowerCase() ?? '';
                                    final code = item['code']?.toString().toLowerCase() ?? '';
                                    final q = query.toLowerCase();
                                    return name.contains(q) || code.contains(q);
                                  },
                                  onChanged: (dynamic value) {
                                    if (value != null) {
                                      setState(() {
                                        selectedCustomer = value['name'];
                                        selectedCustomerId = value['customer_id'];
                                        _customerController.text = selectedCustomer!;
                                        fetchPendingData();
                                      });
                                    } else {
                                      setState(() {
                                        selectedCustomer = null;
                                        selectedCustomerId = null;
                                        _customerController.clear();
                                        fetchPendingData();
                                      });
                                    }
                                  },
                                ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: isLoadingBottles
                          ? const Center(child: CircularProgressIndicator())
                          : errorMessage != null
                              ? Text(
                                  errorMessage!,
                                  style: const TextStyle(color: Colors.red),
                                )
                              : DropdownSearch<Map<String, dynamic>>(
                                  popupProps: PopupProps.menu(
                                    showSearchBox: true,
                                    searchFieldProps: TextFieldProps(
                                      controller: _bottleController,
                                      decoration: const InputDecoration(
                                        labelText: 'Search Bottle Type',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                    itemBuilder: (context, item, isSelected) {
                                      return ListTile(
                                        title: Text(item['bottle_name'] ?? 'Unknown'),
                                        selected: isSelected,
                                      );
                                    },
                                    emptyBuilder: (context, searchEntry) => const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Text('No bottles found'),
                                    ),
                                  ),
                                  dropdownDecoratorProps: DropDownDecoratorProps(
                                    dropdownSearchDecoration: InputDecoration(
                                      labelText: 'Select Bottle Type',
                                      border: const OutlineInputBorder(),
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          setState(() {
                                            _bottleController.clear();
                                            selectedBottleType = null;
                                            fetchPendingData();
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  items: bottles,
                                  selectedItem: bottles.isNotEmpty && selectedBottleType != null
                                      ? bottles.firstWhere((bottle) => bottle['bottle_name'] == selectedBottleType, orElse: () => {'bottle_name': null})
                                      : null,
                                  itemAsString: (Map<String, dynamic>? item) => item?['bottle_name'] ?? 'Unknown',
                                  filterFn: (item, query) {
                                    final name = item['bottle_name']?.toString().toLowerCase() ?? '';
                                    final q = query.toLowerCase();
                                    return name.contains(q);
                                  },
                                  onChanged: (Map<String, dynamic>? value) {
                                    if (value != null) {
                                      setState(() {
                                        selectedBottleType = value['bottle_name'];
                                        _bottleController.text = selectedBottleType!;
                                        fetchPendingData();
                                      });
                                    } else {
                                      setState(() {
                                        selectedBottleType = null;
                                        _bottleController.clear();
                                        fetchPendingData();
                                      });
                                    }
                                  },
                                ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _selectDateRange(context),
                        child: Text(
                          selectedDateRange == null
                              ? 'Select Date Range'
                              : '${DateFormat('dd MMM yy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yy').format(selectedDateRange!.end)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    ElevatedButton(
                      onPressed: _resetDateRange,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                      ),
                      child: const Text('Reset Date'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoadingPending
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                    ? Center(
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    : pendingData.isEmpty
                        ? const Center(
                            child: Text(
                              'No pending bottles data available',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: pendingData.length,
                            itemBuilder: (context, index) {
                              final customer = pendingData[index];
                              final totalPending = (customer['pending_bottles'] as List<dynamic>).fold<int>(
                                0,
                                (sum, bottle) => (sum + (bottle['pending_count'] is int ? bottle['pending_count'] : int.tryParse(bottle['pending_count'].toString()) ?? 0)) as int,
                              );
                              return ExpansionTile(
                                title: Text(
                                  customer['customer_name'],
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF083663),
                                  ),
                                ),
                                subtitle: Text(
                                  'Pending: $totalPending bottles, Overdue: ${customer['overdue_days']} days',
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                children: customer['pending_bottles']
                                    .asMap()
                                    .entries
                                    .map<Widget>((entry) {
                                  final bottle = entry.value;
                                  final idx = entry.key;
                                  return Container(
                                    padding: const EdgeInsets.symmetric(
                                        horizontal: 16.0, vertical: 8.0),
                                    color: idx % 2 == 0
                                        ? Colors.grey[100]
                                        : Colors.white,
                                    child: Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              bottle['last_delivery_timestamp'],
                                              style: const TextStyle(
                                                  fontWeight: FontWeight.bold),
                                            ),
                                            Text(bottle['bottle_name']),
                                          ],
                                        ),
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.end,
                                          children: [
                                            Text(
                                              '${bottle['pending_count']} Bottles',
                                              style: const TextStyle(
                                                  color: Colors.black),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  );
                                }).toList(),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class ClientListReportScreen extends StatefulWidget {
  const ClientListReportScreen({super.key});

  @override
  _ClientListReportScreenState createState() => _ClientListReportScreenState();
}

class _ClientListReportScreenState extends State<ClientListReportScreen> {
  List<dynamic> customers = [];
  List<String> areas = [];
  String? selectedArea;
  String? selectedStatus;
  bool isLoadingCustomers = true;
  bool isLoadingClients = false;
  bool hasAreaField = false;
  String? errorMessage;
  List<Map<String, dynamic>> clientData = [];
  final TextEditingController _areaController = TextEditingController();
  final TextEditingController _statusController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchCustomersAndAreas();
  }

  Future<void> fetchCustomersAndAreas() async {
    setState(() {
      isLoadingCustomers = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingCustomers = false;
        });
        debugPrint('Error: No token found in shared preferences');
        return;
      }

      final response = await http.get(
        Uri.parse(
            '${ApiConstants.baseUrl}/api/v1/vehicle_load/customers/by_driver'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          customers = data['data'] ?? [];
          if (customers.isNotEmpty && customers[0].containsKey('area')) {
            areas = customers
                .map((customer) => customer['area']?.toString() ?? 'Unknown')
                .toSet()
                .toList();
            areas.sort();
          } else {
            areas = [];
          }
          if (customers.isNotEmpty) {
            fetchClientData();
          } else {
            errorMessage = 'No customers found for this driver.';
          }
          isLoadingCustomers = false;
        });
        debugPrint('Customer API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load customers: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingCustomers = false;
        });
        debugPrint(
            'Customer API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching customers: $e';
        isLoadingCustomers = false;
      });
      debugPrint('Customer API exception: $e');
    }
  }

  Future<void> fetchClientData() async {
    setState(() {
      isLoadingClients = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingClients = false;
        });
        debugPrint(
            'Error: No token found in shared preferences for client list API');
        return;
      }

      final queryParams = <String, String>{};
      if (hasAreaField && selectedArea != null && selectedArea != 'All Areas') {
        queryParams['area'] = selectedArea!;
      }
      if (selectedStatus != null && selectedStatus != 'All Statuses') {
        queryParams['status'] = selectedStatus!;
      }

      final uri =
          Uri.parse('${ApiConstants.baseUrl}/api/v1/reports/client-list')
              .replace(queryParameters: queryParams);
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        setState(() {
          clientData =
              List<Map<String, dynamic>>.from(responseData['data'] ?? []);
          hasAreaField = responseData['has_area_field'] ?? false;
          isLoadingClients = false;
        });
        debugPrint('Client List API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load client list: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingClients = false;
        });
        debugPrint(
            'Client List API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching client list: $e';
        isLoadingClients = false;
      });
      debugPrint('Client List API exception: $e');
    }
  }

  Future<void> _makePhoneCall(String phoneNumber) async {
    final Uri launchUri = Uri(
      scheme: 'tel',
      path: phoneNumber,
    );
    if (await canLaunchUrl(launchUri)) {
      await launchUrl(launchUri);
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not launch dialer for $phoneNumber')),
      );
    }
  }

  Future<String> _generatePdf() async {
    try {
      final arabicFontData = await rootBundle.load('assets/fonts/Noto_Sans_Arabic/static/NotoSansArabic-Regular.ttf');
      final riyalPng = await rootBundle.load('assets/images/rs.png');
      debugPrint('Arabic font loaded: ${arabicFontData.lengthInBytes} bytes');
      debugPrint('Riyal PNG loaded: ${riyalPng.lengthInBytes} bytes');
      final arabicFont = pw.Font.ttf(arabicFontData);
      final riyalImage = pw.MemoryImage(riyalPng.buffer.asUint8List());

      final pdf = pw.Document();
      final textStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
      );
      final boldTextStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
        fontWeight: pw.FontWeight.bold,
      );

      pdf.addPage(
        pw.MultiPage(
          pageFormat: pw.PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(16.0),
          build: (pw.Context context) => [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Client List Report',
                style: boldTextStyle.copyWith(fontSize: 20),
              ),
            ),
            pw.SizedBox(height: 20),
            pw.Table(
              border: pw.TableBorder.all(),
              children: [
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Customer Name', style: boldTextStyle),
                    ),
                    if (hasAreaField)
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text('Area', style: boldTextStyle),
                      ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Mobile', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Last Delivery', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Status', style: boldTextStyle),
                    ),
                  ],
                ),
                ...clientData.map((client) {
                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(client['customer_name'] ?? '', style: textStyle),
                      ),
                      if (hasAreaField)
                        pw.Padding(
                          padding: const pw.EdgeInsets.all(8.0),
                          child: pw.Text(client['area'] ?? 'Unknown', style: textStyle),
                        ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(client['mobile'] ?? 'N/A', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(client['last_delivery_date'] ?? '', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(
                          client['status'] ?? '',
                          style: textStyle.copyWith(
                            color: client['status'] == 'Active' ? pw.PdfColor.fromHex('#008000') : pw.PdfColor.fromHex('#FF0000'),
                          ),
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ],
        ),
      );

      final output = await getTemporaryDirectory();
      debugPrint('Temporary directory path: ${output.path}');
      final file = File('${output.path}/client_list_report.pdf');
      await file.writeAsBytes(await pdf.save());
      debugPrint('PDF saved at: ${file.path}');
      return file.path;
    } catch (e) {
      debugPrint('Error in _generatePdf: $e');
      rethrow;
    }
  }

  Future<void> _shareReport() async {
    try {
      final pdfPath = await _generatePdf();
      await Share.shareXFiles(
        [XFile(pdfPath)],
        text: 'Client List Report',
      );
    } catch (e) {
      setState(() {
        errorMessage = 'Error sharing report: $e';
      });
      debugPrint('Error sharing report: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Client List Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: clientData.isEmpty ? null : _shareReport,
            tooltip: 'Share Report',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                if (hasAreaField)
                  Row(
                    children: [
                      Expanded(
                        child: isLoadingCustomers
                            ? const Center(child: CircularProgressIndicator())
                            : errorMessage != null
                                ? Text(
                                    errorMessage!,
                                    style: const TextStyle(color: Colors.red),
                                  )
                                : DropdownSearch<String>(
                                    popupProps: PopupProps.menu(
                                      showSearchBox: true,
                                      searchFieldProps: TextFieldProps(
                                        controller: _areaController,
                                        decoration: const InputDecoration(
                                          labelText: 'Search Area',
                                          border: OutlineInputBorder(),
                                        ),
                                      ),
                                      itemBuilder: (context, item, isSelected) {
                                        return ListTile(
                                          title: Text(item),
                                          selected: isSelected,
                                        );
                                      },
                                      emptyBuilder: (context, searchEntry) => const Padding(
                                        padding: EdgeInsets.all(8.0),
                                        child: Text('No areas found'),
                                      ),
                                    ),
                                    dropdownDecoratorProps: DropDownDecoratorProps(
                                      dropdownSearchDecoration: InputDecoration(
                                        labelText: 'Select Area',
                                        border: const OutlineInputBorder(),
                                        suffixIcon: IconButton(
                                          icon: const Icon(Icons.clear),
                                          onPressed: () {
                                            setState(() {
                                              _areaController.clear();
                                              selectedArea = null;
                                              fetchClientData();
                                            });
                                          },
                                        ),
                                      ),
                                    ),
                                    items: ['', ...areas],
                                    selectedItem: selectedArea,
                                    itemAsString: (String? item) => item ?? 'All Areas',
                                    filterFn: (item, query) {
                                      if (item == '') return true;
                                      final q = query.toLowerCase();
                                      return item.toLowerCase().contains(q);
                                    },
                                    onChanged: (String? value) {
                                      setState(() {
                                        selectedArea = value;
                                        _areaController.text = value ?? '';
                                        fetchClientData();
                                      });
                                    },
                                  ),
                      ),
                    ],
                  ),
                if (hasAreaField) const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: DropdownSearch<String>(
                        popupProps: PopupProps.menu(
                          showSearchBox: true,
                          searchFieldProps: TextFieldProps(
                            controller: _statusController,
                            decoration: const InputDecoration(
                              labelText: 'Search Status',
                              border: OutlineInputBorder(),
                            ),
                          ),
                          itemBuilder: (context, item, isSelected) {
                            return ListTile(
                              title: Text(item ?? 'All Statuses'),
                              selected: isSelected,
                            );
                          },
                          emptyBuilder: (context, searchEntry) => const Padding(
                            padding: EdgeInsets.all(8.0),
                            child: Text('No status options found'),
                          ),
                        ),
                        dropdownDecoratorProps: DropDownDecoratorProps(
                          dropdownSearchDecoration: InputDecoration(
                            labelText: 'Select Status',
                            border: const OutlineInputBorder(),
                            suffixIcon: IconButton(
                              icon: const Icon(Icons.clear),
                              onPressed: () {
                                setState(() {
                                  _statusController.clear();
                                  selectedStatus = null;
                                  fetchClientData();
                                });
                              },
                            ),
                          ),
                        ),
                        items: ['', 'Active', 'Inactive'],
                        selectedItem: selectedStatus,
                        itemAsString: (String? item) => item ?? 'All Statuses',
                        filterFn: (item, query) {
                          if (item == '') return true;
                          final q = query.toLowerCase();
                          return item.toLowerCase().contains(q);
                        },
                        onChanged: (String? value) {
                          setState(() {
                            selectedStatus = value;
                            _statusController.text = value ?? '';
                            fetchClientData();
                          });
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoadingClients
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                    ? Center(
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    : clientData.isEmpty
                        ? const Center(
                            child: Text(
                              'No clients found',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: clientData.length,
                            itemBuilder: (context, index) {
                              final client = clientData[index];
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0, vertical: 8.0),
                                color: index % 2 == 0
                                    ? Colors.grey[100]
                                    : Colors.white,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          client['customer_name'],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF083663),
                                          ),
                                        ),
                                        if (hasAreaField)
                                          Text(
                                              'Area: ${client['area'] ?? 'Unknown'}'),
                                        Row(
                                          children: [
                                            Text('Mobile: ${client['mobile']}'),
                                            const SizedBox(width: 8.0),
                                            if (client['mobile'] != 'N/A')
                                              GestureDetector(
                                                onTap: () => _makePhoneCall(
                                                    client['mobile']),
                                                child: const Icon(
                                                  Icons.phone,
                                                  color: Colors.blue,
                                                  size: 20,
                                                ),
                                              ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'Last Delivery: ${client['last_delivery_date']}',
                                          style: const TextStyle(
                                              color: Colors.black),
                                        ),
                                        Text(
                                          'Status: ${client['status']}',
                                          style: TextStyle(
                                            color: client['status'] == 'Active'
                                                ? Colors.green
                                                : Colors.red,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class CouponSaleReportScreen extends StatefulWidget {
  const CouponSaleReportScreen({super.key});

  @override
  _CouponSaleReportScreenState createState() => _CouponSaleReportScreenState();
}

class _CouponSaleReportScreenState extends State<CouponSaleReportScreen> {
  List<dynamic> customers = [];
  String? selectedCustomer;
  String? selectedCustomerId;
  DateTimeRange? selectedDateRange;
  bool isLoadingCustomers = true;
  bool isLoadingReport = false;
  String? errorMessage;
  List<Map<String, dynamic>> reportData = [];
  final TextEditingController _customerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchCustomers();
    selectedDateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 30)),
      end: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _customerController.dispose();
    super.dispose();
  }

  Future<void> fetchCustomers() async {
    setState(() {
      isLoadingCustomers = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingCustomers = false;
        });
        debugPrint('Error: No token found in shared preferences');
        return;
      }

      final response = await http.get(
        Uri.parse(
            '${ApiConstants.baseUrl}/api/v1/vehicle_load/customers/by_driver'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          customers = data['data'] ?? [];
          if (customers.isNotEmpty) {
            selectedCustomer = customers[0]['name'];
            selectedCustomerId = customers[0]['customer_id'];
            _customerController.text = selectedCustomer!;
            fetchReportData();
          } else {
            errorMessage = 'No customers found for this driver.';
          }
          isLoadingCustomers = false;
        });
        debugPrint('Customer API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load customers: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingCustomers = false;
        });
        debugPrint(
            'Customer API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching customers: $e';
        isLoadingCustomers = false;
      });
      debugPrint('Customer API exception: $e');
    }
  }

  Future<void> fetchReportData() async {
    setState(() {
      isLoadingReport = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingReport = false;
        });
        debugPrint(
            'Error: No token found in shared preferences for report API');
        return;
      }

      final queryParams = <String, String>{};
      if (selectedCustomerId != null) {
        queryParams['customerId'] = selectedCustomerId!;
      }
      if (selectedDateRange != null) {
        final dateFormat = DateFormat('dd-MM-yyyy');
        queryParams['dateRange'] =
            '${dateFormat.format(selectedDateRange!.start)} ${dateFormat.format(selectedDateRange!.end)}';
      }

      final uri =
          Uri.parse('${ApiConstants.baseUrl}/api/v1/reports/coupon-sale')
              .replace(queryParameters: queryParams);
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        setState(() {
          reportData =
              List<Map<String, dynamic>>.from(responseData['data'] ?? []);
          isLoadingReport = false;
        });
        debugPrint('Coupon Sale Report API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load coupon sale report: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingReport = false;
        });
        debugPrint(
            'Coupon Sale Report API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching coupon sale report: $e';
        isLoadingReport = false;
      });
      debugPrint('Coupon Sale Report API exception: $e');
    }
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: selectedDateRange,
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedDateRange) {
      setState(() {
        selectedDateRange = picked;
        fetchReportData();
      });
    }
  }

  void _resetDateRange() {
    setState(() {
      selectedDateRange = null;
      fetchReportData();
    });
  }

  Future<String> _generatePdf() async {
    try {
      final arabicFontData = await rootBundle.load('assets/fonts/Noto_Sans_Arabic/static/NotoSansArabic-Regular.ttf');
      final riyalPng = await rootBundle.load('assets/images/rs.png');
      debugPrint('Arabic font loaded: ${arabicFontData.lengthInBytes} bytes');
      debugPrint('Riyal PNG loaded: ${riyalPng.lengthInBytes} bytes');
      final arabicFont = pw.Font.ttf(arabicFontData);
      final riyalImage = pw.MemoryImage(riyalPng.buffer.asUint8List());

      final pdf = pw.Document();
      final textStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
      );
      final boldTextStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
        fontWeight: pw.FontWeight.bold,
      );

      pdf.addPage(
        pw.MultiPage(
          pageFormat: pw.PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(16.0),
          build: (pw.Context context) => [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Coupon Sale Report for ${selectedCustomer ?? "All Clients"}',
                style: boldTextStyle.copyWith(fontSize: 20),
              ),
            ),
            if (selectedDateRange != null)
              pw.Text(
                'Date Range: ${DateFormat('dd MMM yyyy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yyyy').format(selectedDateRange!.end)}',
                style: textStyle.copyWith(fontSize: 14),
              ),
            pw.SizedBox(height: 20),
            pw.Table(
              border: pw.TableBorder.all(),
              children: [
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Name', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Book ID', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Sale Date', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Coupons', style: boldTextStyle),
                    ),
                  ],
                ),
                ...reportData.map((sale) {
                  final shortBookId = sale['book_id']?.toString().substring(0, 8) ?? '';
                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(sale['client_name'] ?? '', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(shortBookId, style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(sale['sale_date'] ?? '', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(sale['number_of_coupons']?.toString() ?? '0', style: textStyle),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ],
        ),
      );

      final output = await getTemporaryDirectory();
      debugPrint('Temporary directory path: ${output.path}');
      final file = File('${output.path}/coupon_sale_report.pdf');
      await file.writeAsBytes(await pdf.save());
      debugPrint('PDF saved at: ${file.path}');
      return file.path;
    } catch (e) {
      debugPrint('Error in _generatePdf: $e');
      rethrow;
    }
  }

  Future<void> _shareReport() async {
    try {
      final pdfPath = await _generatePdf();
      await Share.shareXFiles(
        [XFile(pdfPath)],
        text: 'Coupon Sale Report for ${selectedCustomer ?? "All Clients"}',
      );
    } catch (e) {
      setState(() {
        errorMessage = 'Error sharing report: $e';
      });
      debugPrint('Error sharing report: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coupon Sale Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: reportData.isEmpty ? null : _shareReport,
            tooltip: 'Share Report',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: isLoadingCustomers
                          ? const Center(child: CircularProgressIndicator())
                          : errorMessage != null
                              ? Text(
                                  errorMessage!,
                                  style: const TextStyle(color: Colors.red),
                                )
                              : DropdownSearch<dynamic>(
                                  popupProps: PopupProps.menu(
                                    showSearchBox: true,
                                    searchFieldProps: TextFieldProps(
                                      controller: _customerController,
                                      decoration: const InputDecoration(
                                        labelText: 'Search Client',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                    itemBuilder: (context, item, isSelected) {
                                      return ListTile(
                                        title: Text(item['name'] ?? 'Unknown'),
                                        subtitle: Text(item['code'] ?? 'No Code'),
                                        selected: isSelected,
                                      );
                                    },
                                    emptyBuilder: (context, searchEntry) => const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Text('No clients found'),
                                    ),
                                  ),
                                  dropdownDecoratorProps: DropDownDecoratorProps(
                                    dropdownSearchDecoration: InputDecoration(
                                      labelText: 'Select Client',
                                      border: const OutlineInputBorder(),
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          setState(() {
                                            _customerController.clear();
                                            selectedCustomer = null;
                                            selectedCustomerId = null;
                                            fetchReportData();
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  items: customers,
                                  selectedItem: customers.isNotEmpty ? customers[0] : null,
                                  itemAsString: (dynamic item) => item['name'] ?? 'Unknown',
                                  filterFn: (item, query) {
                                    final name = item['name']?.toString().toLowerCase() ?? '';
                                    final code = item['code']?.toString().toLowerCase() ?? '';
                                    final q = query.toLowerCase();
                                    return name.contains(q) || code.contains(q);
                                  },
                                  onChanged: (dynamic value) {
                                    if (value != null) {
                                      setState(() {
                                        selectedCustomer = value['name'];
                                        selectedCustomerId = value['customer_id'];
                                        _customerController.text = selectedCustomer!;
                                        fetchReportData();
                                      });
                                    } else {
                                      setState(() {
                                        selectedCustomer = null;
                                        selectedCustomerId = null;
                                        _customerController.clear();
                                        fetchReportData();
                                      });
                                    }
                                  },
                                ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _selectDateRange(context),
                        child: Text(
                          selectedDateRange == null
                              ? 'Select Date Range'
                              : '${DateFormat('dd MMM yy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yy').format(selectedDateRange!.end)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    ElevatedButton(
                      onPressed: _resetDateRange,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                      ),
                      child: const Text('Reset Date'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoadingReport
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                    ? Center(
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    : reportData.isEmpty
                        ? const Center(
                            child: Text(
                              'No coupon sales found',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: reportData.length,
                            itemBuilder: (context, index) {
                              final sale = reportData[index];
                              final shortBookId = sale['book_id']?.toString().substring(0, 8) ?? '';
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0, vertical: 8.0),
                                color: index % 2 == 0
                                    ? Colors.grey[100]
                                    : Colors.white,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          sale['client_name'],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF083663),
                                          ),
                                        ),
                                        Text('Book ID: $shortBookId'),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'Sale Date: ${sale['sale_date']}',
                                          style: const TextStyle(
                                              color: Colors.black),
                                        ),
                                        Text(
                                          'Coupons: ${sale['number_of_coupons']}',
                                          style: const TextStyle(
                                              color: Colors.black),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class CouponStockReportScreen extends StatefulWidget {
  const CouponStockReportScreen({super.key});

  @override
  _CouponStockReportScreenState createState() =>
      _CouponStockReportScreenState();
}

class _CouponStockReportScreenState extends State<CouponStockReportScreen> {
  List<dynamic> customers = [];
  String? selectedCustomer;
  String? selectedCustomerId;
  DateTimeRange? selectedDateRange;
  bool isLoadingCustomers = true;
  bool isLoadingReport = false;
  String? errorMessage;
  List<Map<String, dynamic>> reportData = [];
  final TextEditingController _customerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchCustomers();
    selectedDateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 30)),
      end: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _customerController.dispose();
    super.dispose();
  }

  Future<void> fetchCustomers() async {
    setState(() {
      isLoadingCustomers = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingCustomers = false;
        });
        debugPrint('Error: No token found in shared preferences');
        return;
      }

      final response = await http.get(
        Uri.parse(
            '${ApiConstants.baseUrl}/api/v1/vehicle_load/customers/by_driver'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          customers = data['data'] ?? [];
          if (customers.isNotEmpty) {
            selectedCustomer = customers[0]['name'];
            selectedCustomerId = customers[0]['customer_id'];
            _customerController.text = selectedCustomer!;
            fetchReportData();
          } else {
            errorMessage = 'No customers found for this driver.';
          }
          isLoadingCustomers = false;
        });
        debugPrint('Customer API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load customers: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingCustomers = false;
        });
        debugPrint(
            'Customer API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching customers: $e';
        isLoadingCustomers = false;
      });
      debugPrint('Customer API exception: $e');
    }
  }

  Future<void> fetchReportData() async {
    setState(() {
      isLoadingReport = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingReport = false;
        });
        debugPrint(
            'Error: No token found in shared preferences for report API');
        return;
      }

      final queryParams = <String, String>{};
      if (selectedCustomerId != null) {
        queryParams['customerId'] = selectedCustomerId!;
      }
      if (selectedDateRange != null) {
        final dateFormat = DateFormat('dd-MM-yyyy');
        queryParams['dateRange'] =
            '${dateFormat.format(selectedDateRange!.start)} ${dateFormat.format(selectedDateRange!.end)}';
      }

      final uri =
          Uri.parse('${ApiConstants.baseUrl}/api/v1/reports/coupon-stock')
              .replace(queryParameters: queryParams);
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        setState(() {
          reportData =
              List<Map<String, dynamic>>.from(responseData['data'] ?? []);
          isLoadingReport = false;
        });
        debugPrint('Coupon Stock Report API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load coupon stock report: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingReport = false;
        });
        debugPrint(
            'Coupon Stock Report API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching coupon stock report: $e';
        isLoadingReport = false;
      });
      debugPrint('Coupon Stock Report API exception: $e');
    }
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: selectedDateRange,
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedDateRange) {
      setState(() {
        selectedDateRange = picked;
        fetchReportData();
      });
    }
  }

  void _resetDateRange() {
    setState(() {
      selectedDateRange = null;
      fetchReportData();
    });
  }

  Future<String> _generatePdf() async {
    try {
      final arabicFontData = await rootBundle.load('assets/fonts/Noto_Sans_Arabic/static/NotoSansArabic-Regular.ttf');
      final riyalPng = await rootBundle.load('assets/images/rs.png');
      debugPrint('Arabic font loaded: ${arabicFontData.lengthInBytes} bytes');
      debugPrint('Riyal PNG loaded: ${riyalPng.lengthInBytes} bytes');
      final arabicFont = pw.Font.ttf(arabicFontData);
      final riyalImage = pw.MemoryImage(riyalPng.buffer.asUint8List());

      final pdf = pw.Document();
      final textStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
      );
      final boldTextStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
        fontWeight: pw.FontWeight.bold,
      );

      pdf.addPage(
        pw.MultiPage(
          pageFormat: pw.PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(16.0),
          build: (pw.Context context) => [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Coupon Stock Report for ${selectedCustomer ?? "All Clients"}',
                style: boldTextStyle.copyWith(fontSize: 20),
              ),
            ),
            if (selectedDateRange != null)
              pw.Text(
                'Date Range: ${DateFormat('dd MMM yyyy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yyyy').format(selectedDateRange!.end)}',
                style: textStyle.copyWith(fontSize: 14),
              ),
            pw.SizedBox(height: 20),
            pw.Table(
              border: pw.TableBorder.all(),
              children: [
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Name', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Book ID', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Range', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Sale Date', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Total', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Redeemed', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('In Stock', style: boldTextStyle),
                    ),
                  ],
                ),
                ...reportData.map((entry) {
                  final shortBookId = entry['book_id']?.toString().substring(0, 8) ?? '';
                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(entry['client_name'] ?? '', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(shortBookId, style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(entry['coupon_range'] ?? '', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(entry['sale_date'] ?? '', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(entry['total_coupons']?.toString() ?? '0', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(entry['redeemed_coupons']?.toString() ?? '0', style: textStyle.copyWith(color: pw.PdfColor.fromHex('#FF0000'))),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(entry['in_stock']?.toString() ?? '0', style: textStyle.copyWith(color: pw.PdfColor.fromHex('#008000'))),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ],
        ),
      );

      final output = await getTemporaryDirectory();
      debugPrint('Temporary directory path: ${output.path}');
      final file = File('${output.path}/coupon_stock_report.pdf');
      await file.writeAsBytes(await pdf.save());
      debugPrint('PDF saved at: ${file.path}');
      return file.path;
    } catch (e) {
      debugPrint('Error in _generatePdf: $e');
      rethrow;
    }
  }

  Future<void> _shareReport() async {
    try {
      final pdfPath = await _generatePdf();
      await Share.shareXFiles(
        [XFile(pdfPath)],
        text: 'Coupon Stock Report for ${selectedCustomer ?? "All Clients"}',
      );
    } catch (e) {
      setState(() {
        errorMessage = 'Error sharing report: $e';
      });
      debugPrint('Error sharing report: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coupon Stock Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: reportData.isEmpty ? null : _shareReport,
            tooltip: 'Share Report',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: isLoadingCustomers
                          ? const Center(child: CircularProgressIndicator())
                          : errorMessage != null
                              ? Text(
                                  errorMessage!,
                                  style: const TextStyle(color: Colors.red),
                                )
                              : DropdownSearch<dynamic>(
                                  popupProps: PopupProps.menu(
                                    showSearchBox: true,
                                    searchFieldProps: TextFieldProps(
                                      controller: _customerController,
                                      decoration: const InputDecoration(
                                        labelText: 'Search Client',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                    itemBuilder: (context, item, isSelected) {
                                      return ListTile(
                                        title: Text(item['name'] ?? 'Unknown'),
                                        subtitle: Text(item['code'] ?? 'No Code'),
                                        selected: isSelected,
                                      );
                                    },
                                    emptyBuilder: (context, searchEntry) => const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Text('No clients found'),
                                    ),
                                  ),
                                  dropdownDecoratorProps: DropDownDecoratorProps(
                                    dropdownSearchDecoration: InputDecoration(
                                      labelText: 'Select Client',
                                      border: const OutlineInputBorder(),
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          setState(() {
                                            _customerController.clear();
                                            selectedCustomer = null;
                                            selectedCustomerId = null;
                                            fetchReportData();
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  items: customers,
                                  selectedItem: customers.isNotEmpty ? customers[0] : null,
                                  itemAsString: (dynamic item) => item['name'] ?? 'Unknown',
                                  filterFn: (item, query) {
                                    final name = item['name']?.toString().toLowerCase() ?? '';
                                    final code = item['code']?.toString().toLowerCase() ?? '';
                                    final q = query.toLowerCase();
                                    return name.contains(q) || code.contains(q);
                                  },
                                  onChanged: (dynamic value) {
                                    if (value != null) {
                                      setState(() {
                                        selectedCustomer = value['name'];
                                        selectedCustomerId = value['customer_id'];
                                        _customerController.text = selectedCustomer!;
                                        fetchReportData();
                                      });
                                    } else {
                                      setState(() {
                                        selectedCustomer = null;
                                        selectedCustomerId = null;
                                        _customerController.clear();
                                        fetchReportData();
                                      });
                                    }
                                  },
                                ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _selectDateRange(context),
                        child: Text(
                          selectedDateRange == null
                              ? 'Select Date Range'
                              : '${DateFormat('dd MMM yy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yy').format(selectedDateRange!.end)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    ElevatedButton(
                      onPressed: _resetDateRange,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                      ),
                      child: const Text('Reset Date'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoadingReport
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                    ? Center(
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    : reportData.isEmpty
                        ? const Center(
                            child: Text(
                              'No coupon stock data found',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: reportData.length,
                            itemBuilder: (context, index) {
                              final entry = reportData[index];
                              final shortBookId = entry['book_id']?.toString().substring(0, 8) ?? '';
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0, vertical: 8.0),
                                color: index % 2 == 0
                                    ? Colors.grey[100]
                                    : Colors.white,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          entry['client_name'],
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF083663),
                                          ),
                                        ),
                                        Text('Book ID: $shortBookId'),
                                        Text('Range: ${entry['coupon_range']}'),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'Sale Date: ${entry['sale_date']}',
                                          style: const TextStyle(
                                              color: Colors.black),
                                        ),
                                        Text(
                                          'Total: ${entry['total_coupons']}',
                                          style: const TextStyle(
                                              color: Colors.black),
                                        ),
                                        Text(
                                          'Redeemed: ${entry['redeemed_coupons']}',
                                          style: const TextStyle(
                                              color: Colors.red),
                                        ),
                                        Text(
                                          'In Stock: ${entry['in_stock']}',
                                          style: const TextStyle(
                                              color: Colors.green),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}

class CouponConsumptionReportScreen extends StatefulWidget {
  const CouponConsumptionReportScreen({super.key});

  @override
  _CouponConsumptionReportScreenState createState() =>
      _CouponConsumptionReportScreenState();
}

class _CouponConsumptionReportScreenState
    extends State<CouponConsumptionReportScreen> {
  List<dynamic> customers = [];
  String? selectedCustomer;
  String? selectedCustomerId;
  DateTimeRange? selectedDateRange;
  bool isLoadingCustomers = true;
  bool isLoadingReport = false;
  String? errorMessage;
  List<Map<String, dynamic>> reportData = [];
  final TextEditingController _customerController = TextEditingController();

  @override
  void initState() {
    super.initState();
    fetchCustomers();
    selectedDateRange = DateTimeRange(
      start: DateTime.now().subtract(const Duration(days: 30)),
      end: DateTime.now(),
    );
  }

  @override
  void dispose() {
    _customerController.dispose();
    super.dispose();
  }

  Future<void> fetchCustomers() async {
    setState(() {
      isLoadingCustomers = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingCustomers = false;
        });
        debugPrint('Error: No token found in shared preferences');
        return;
      }

      final response = await http.get(
        Uri.parse(
            '${ApiConstants.baseUrl}/api/v1/vehicle_load/customers/by_driver'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          customers = data['data'] ?? [];
          if (customers.isNotEmpty) {
            selectedCustomer = customers[0]['name'];
            selectedCustomerId = customers[0]['customer_id'];
            _customerController.text = selectedCustomer!;
            fetchReportData();
          } else {
            errorMessage = 'No customers found for this driver.';
          }
          isLoadingCustomers = false;
        });
        debugPrint('Customer API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load customers: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingCustomers = false;
        });
        debugPrint(
            'Customer API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching customers: $e';
        isLoadingCustomers = false;
      });
      debugPrint('Customer API exception: $e');
    }
  }

  Future<void> fetchReportData() async {
    setState(() {
      isLoadingReport = true;
      errorMessage = null;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final String? token = prefs.getString('token');

      if (token == null) {
        setState(() {
          errorMessage =
              'No token found in shared preferences. Please log in again.';
          isLoadingReport = false;
        });
        debugPrint(
            'Error: No token found in shared preferences for report API');
        return;
      }

      final queryParams = <String, String>{};
      if (selectedCustomerId != null) {
        queryParams['customerId'] = selectedCustomerId!;
      }
      if (selectedDateRange != null) {
        final dateFormat = DateFormat('dd-MM-yyyy');
        queryParams['dateRange'] =
            '${dateFormat.format(selectedDateRange!.start)} ${dateFormat.format(selectedDateRange!.end)}';
      }

      final uri =
          Uri.parse('${ApiConstants.baseUrl}/api/v1/reports/coupon-consumption')
              .replace(queryParameters: queryParams);
      final response = await http.get(
        uri,
        headers: {
          'Authorization': 'Bearer $token',
        },
      ).timeout(
        const Duration(seconds: 10),
        onTimeout: () {
          throw Exception('Request timed out');
        },
      );

      if (response.statusCode == 200) {
        final responseData = jsonDecode(response.body);
        setState(() {
          reportData =
              List<Map<String, dynamic>>.from(responseData['data'] ?? []);
          isLoadingReport = false;
        });
        debugPrint('Coupon Consumption Report API response: ${response.body}');
      } else {
        setState(() {
          errorMessage =
              'Failed to load coupon consumption report: ${response.statusCode} - ${response.reasonPhrase}';
          isLoadingReport = false;
        });
        debugPrint(
            'Coupon Consumption Report API error: ${response.statusCode} - ${response.body}');
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error fetching coupon consumption report: $e';
        isLoadingReport = false;
      });
      debugPrint('Coupon Consumption Report API exception: $e');
    }
  }

  Future<void> _selectDateRange(BuildContext context) async {
    final DateTimeRange? picked = await showDateRangePicker(
      context: context,
      initialDateRange: selectedDateRange,
      firstDate: DateTime(2000),
      lastDate: DateTime(2030),
      builder: (context, child) {
        return Theme(
          data: ThemeData.light().copyWith(
            colorScheme: const ColorScheme.light(
              primary: Colors.blue,
              onPrimary: Colors.white,
              surface: Colors.white,
              onSurface: Colors.black,
            ),
            dialogBackgroundColor: Colors.white,
          ),
          child: child!,
        );
      },
    );

    if (picked != null && picked != selectedDateRange) {
      setState(() {
        selectedDateRange = picked;
        fetchReportData();
      });
    }
  }

  void _resetDateRange() {
    setState(() {
      selectedDateRange = null;
      fetchReportData();
    });
  }

  Future<String> _generatePdf() async {
    try {
      final arabicFontData = await rootBundle.load('assets/fonts/Noto_Sans_Arabic/static/NotoSansArabic-Regular.ttf');
      final riyalPng = await rootBundle.load('assets/images/rs.png');
      debugPrint('Arabic font loaded: ${arabicFontData.lengthInBytes} bytes');
      debugPrint('Riyal PNG loaded: ${riyalPng.lengthInBytes} bytes');
      final arabicFont = pw.Font.ttf(arabicFontData);
      final riyalImage = pw.MemoryImage(riyalPng.buffer.asUint8List());

      final pdf = pw.Document();
      final textStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
      );
      final boldTextStyle = pw.TextStyle(
        font: arabicFont,
        fontFallback: [arabicFont],
        fontSize: 12,
        fontWeight: pw.FontWeight.bold,
      );

      pdf.addPage(
        pw.MultiPage(
          pageFormat: pw.PdfPageFormat.a4,
          margin: const pw.EdgeInsets.all(16.0),
          build: (pw.Context context) => [
            pw.Header(
              level: 0,
              child: pw.Text(
                'Coupon Consumption Report for ${selectedCustomer ?? "All Customers"}',
                style: boldTextStyle.copyWith(fontSize: 20),
              ),
            ),
            if (selectedDateRange != null)
              pw.Text(
                'Date Range: ${DateFormat('dd MMM yyyy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yyyy').format(selectedDateRange!.end)}',
                style: textStyle.copyWith(fontSize: 14),
              ),
            pw.SizedBox(height: 20),
            pw.Table(
              border: pw.TableBorder.all(),
              children: [
                pw.TableRow(
                  children: [
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Customer Name (Code)', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Coupon ID', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Range', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Date', style: boldTextStyle),
                    ),
                    pw.Padding(
                      padding: const pw.EdgeInsets.all(8.0),
                      child: pw.Text('Value', style: boldTextStyle),
                    ),
                  ],
                ),
                ...reportData.map((entry) {
                  final shortCouponId = entry['coupon_id']?.toString().substring(0, 8) ?? '';
                  return pw.TableRow(
                    children: [
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text('${entry['customer_name'] ?? ''} (${entry['customer_code'] ?? ''})', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(shortCouponId, style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(entry['coupon_range'] ?? '', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Text(entry['redemption_date'] ?? '', style: textStyle),
                      ),
                      pw.Padding(
                        padding: const pw.EdgeInsets.all(8.0),
                        child: pw.Row(
                          mainAxisAlignment: pw.MainAxisAlignment.end,
                          children: [
                            pw.Image(riyalImage, width: 10, height: 10),
                            pw.SizedBox(width: 2),
                            pw.Text(entry['value']?.toString() ?? '0', style: textStyle.copyWith(color: pw.PdfColor.fromHex('#008000'))),
                          ],
                        ),
                      ),
                    ],
                  );
                }).toList(),
              ],
            ),
          ],
        ),
      );

      final output = await getTemporaryDirectory();
      debugPrint('Temporary directory path: ${output.path}');
      final file = File('${output.path}/coupon_consumption_report.pdf');
      await file.writeAsBytes(await pdf.save());
      debugPrint('PDF saved at: ${file.path}');
      return file.path;
    } catch (e) {
      debugPrint('Error in _generatePdf: $e');
      rethrow;
    }
  }

  Future<void> _shareReport() async {
    try {
      final pdfPath = await _generatePdf();
      await Share.shareXFiles(
        [XFile(pdfPath)],
        text: 'Coupon Consumption Report for ${selectedCustomer ?? "All Customers"}',
      );
    } catch (e) {
      setState(() {
        errorMessage = 'Error sharing report: $e';
      });
      debugPrint('Error sharing report: $e');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Coupon Consumption Report'),
        actions: [
          IconButton(
            icon: const Icon(Icons.share),
            onPressed: reportData.isEmpty ? null : _shareReport,
            tooltip: 'Share Report',
          ),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
          ),
        ],
      ),
      body: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                Row(
                  children: [
                    Expanded(
                      child: isLoadingCustomers
                          ? const Center(child: CircularProgressIndicator())
                          : errorMessage != null
                              ? Text(
                                  errorMessage!,
                                  style: const TextStyle(color: Colors.red),
                                )
                              : DropdownSearch<dynamic>(
                                  popupProps: PopupProps.menu(
                                    showSearchBox: true,
                                    searchFieldProps: TextFieldProps(
                                      controller: _customerController,
                                      decoration: const InputDecoration(
                                        labelText: 'Search Customer',
                                        border: OutlineInputBorder(),
                                      ),
                                    ),
                                    itemBuilder: (context, item, isSelected) {
                                      return ListTile(
                                        title: Text(item['name'] ?? 'Unknown'),
                                        subtitle: Text(item['code'] ?? 'No Code'),
                                        selected: isSelected,
                                      );
                                    },
                                    emptyBuilder: (context, searchEntry) => const Padding(
                                      padding: EdgeInsets.all(8.0),
                                      child: Text('No customers found'),
                                    ),
                                  ),
                                  dropdownDecoratorProps: DropDownDecoratorProps(
                                    dropdownSearchDecoration: InputDecoration(
                                      labelText: 'Select Customer',
                                      border: const OutlineInputBorder(),
                                      suffixIcon: IconButton(
                                        icon: const Icon(Icons.clear),
                                        onPressed: () {
                                          setState(() {
                                            _customerController.clear();
                                            selectedCustomer = null;
                                            selectedCustomerId = null;
                                            fetchReportData();
                                          });
                                        },
                                      ),
                                    ),
                                  ),
                                  items: customers,
                                  selectedItem: customers.isNotEmpty ? customers[0] : null,
                                  itemAsString: (dynamic item) => item['name'] ?? 'Unknown',
                                  filterFn: (item, query) {
                                    final name = item['name']?.toString().toLowerCase() ?? '';
                                    final code = item['code']?.toString().toLowerCase() ?? '';
                                    final q = query.toLowerCase();
                                    return name.contains(q) || code.contains(q);
                                  },
                                  onChanged: (dynamic value) {
                                    if (value != null) {
                                      setState(() {
                                        selectedCustomer = value['name'];
                                        selectedCustomerId = value['customer_id'];
                                        _customerController.text = selectedCustomer!;
                                        fetchReportData();
                                      });
                                    } else {
                                      setState(() {
                                        selectedCustomer = null;
                                        selectedCustomerId = null;
                                        _customerController.clear();
                                        fetchReportData();
                                      });
                                    }
                                  },
                                ),
                    ),
                  ],
                ),
                const SizedBox(height: 8.0),
                Row(
                  children: [
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () => _selectDateRange(context),
                        child: Text(
                          selectedDateRange == null
                              ? 'Select Date Range'
                              : '${DateFormat('dd MMM yy').format(selectedDateRange!.start)} - ${DateFormat('dd MMM yy').format(selectedDateRange!.end)}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8.0),
                    ElevatedButton(
                      onPressed: _resetDateRange,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey,
                      ),
                      child: const Text('Reset Date'),
                    ),
                  ],
                ),
              ],
            ),
          ),
          Expanded(
            child: isLoadingReport
                ? const Center(child: CircularProgressIndicator())
                : errorMessage != null
                    ? Center(
                        child: Text(
                          errorMessage!,
                          style: const TextStyle(color: Colors.red),
                        ),
                      )
                    : reportData.isEmpty
                        ? const Center(
                            child: Text(
                              'No redeemed coupons found',
                              style: TextStyle(color: Colors.grey),
                            ),
                          )
                        : ListView.builder(
                            itemCount: reportData.length,
                            itemBuilder: (context, index) {
                              final entry = reportData[index];
                              final shortCouponId = entry['coupon_id']?.toString().substring(0, 8) ?? '';
                              return Container(
                                padding: const EdgeInsets.symmetric(
                                    horizontal: 16.0, vertical: 8.0),
                                color: index % 2 == 0
                                    ? Colors.grey[100]
                                    : Colors.white,
                                child: Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          '${entry['customer_name']} (${entry['customer_code']})',
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: Color(0xFF083663),
                                          ),
                                        ),
                                        Text(
                                            'Coupon ID: $shortCouponId'),
                                        Text('Range: ${entry['coupon_range']}'),
                                      ],
                                    ),
                                    Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.end,
                                      children: [
                                        Text(
                                          'Date: ${entry['redemption_date']}',
                                          style: const TextStyle(
                                              color: Colors.black),
                                        ),
                                        Row(
                                          mainAxisAlignment: MainAxisAlignment.end,
                                          children: [
                                            Image.asset('assets/images/rs.png', width: 10, height: 10),
                                            const SizedBox(width: 2),
                                            Text(
                                              '${entry['value']}',
                                              style: const TextStyle(
                                                  color: Colors.green),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              );
                            },
                          ),
          ),
        ],
      ),
    );
  }
}
