import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../widgets/constants.dart';
import '../grn/grnDetail/grn_detail_list.dart';
import '../grn/grnlist/grn_custom_list.dart';
import '../grn/grnlist/grn_list.dart';

import 'stock_out_grn_detail.dart';




class StockOutGrnList extends StatefulWidget {
  static String id = 'StockOutGrnList';

  @override
  State<StockOutGrnList> createState() => _StockOutGrnListState();
}

class _StockOutGrnListState extends State<StockOutGrnList> {
  final List<Map<String, dynamic>> mockItems = [
    {
      "sl_no": 1,
      "gdn_id": 37,
      "gdn_no": "GDN/APR/KOL01/3",
      "gdn_date": "20-04-2023 00:00:00",
      "vendor_id": 10115,
      "vendor_name": "(9)TEST INDIA COMPANY",
      "status_name": "Pending"
    },
    {
      "sl_no": 2,
      "gdn_id": 38,
      "gdn_no": "GDN/APR/KOL01/4",
      "gdn_date": "22-04-2023 00:00:00",
      "vendor_id": 10109,
      "vendor_name": "(6)ARB Investment",
      "status_name": "Pending"
    },
  ];

  String searchText = '';
  final TextEditingController _searchController = TextEditingController();

  List<Map<String, dynamic>> get filteredItems {
    if (searchText.isEmpty) return mockItems;
    return mockItems.where((item) => (item['gdn_no'] ?? '').toLowerCase().contains(searchText.toLowerCase())).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: true,
        iconTheme: IconThemeData(color: Colors.white),
        backgroundColor: Color.fromRGBO(0, 89, 130, 1.0),
        title: Text('Stock Out GDN List', style: TextStyle(color: Colors.white, fontSize: 22)),
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextField(
                    controller: _searchController,
                    decoration: InputDecoration(
                      labelText: 'Search by GDN No',
                      prefixIcon: Icon(Icons.search),
                      border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
                    ),
                    onChanged: (value) {
                      setState(() {
                        searchText = value;
                      });
                    },
                  ),
                ),
                SizedBox(width: 10),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      searchText = _searchController.text;
                    });
                  },
                  child: Text('Search'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color.fromRGBO(0, 89, 130, 1.0),
                    foregroundColor: Colors.white,
                  ),
                ),
              ],
            ),
            SizedBox(height: 24),
            Container(
              decoration: BoxDecoration(
                color: Colors.grey[200],
                borderRadius: BorderRadius.circular(8),
              ),
              child: SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: DataTable(
                  columnSpacing: 24,
                  headingRowColor: MaterialStateProperty.all(Color.fromRGBO(0, 89, 130, 0.1)),
                  columns: [
                    DataColumn(label: Text('GDN No', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Date', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Vendor Name', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Status', style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: filteredItems.map((item) {
                    return DataRow(
                      cells: [
                        DataCell(Text(item['gdn_no'] ?? '', style: TextStyle(fontSize: 15)),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => StockOutGrnDetail()),
                            );
                          },
                        ),
                        DataCell(Text(item['gdn_date'] ?? '', style: TextStyle(fontSize: 15)),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => StockOutGrnDetail()),
                            );
                          },
                        ),
                        DataCell(Text(item['vendor_name'] ?? '', style: TextStyle(fontSize: 15)),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => StockOutGrnDetail()),
                            );
                          },
                        ),
                        DataCell(Container(
                          padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                          decoration: BoxDecoration(
                            color: item['status_name'] == 'Pending' ? Colors.orange[300] : Colors.green[300],
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            item['status_name'] ?? '',
                            style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                          ),
                        ),
                          onTap: () {
                            Navigator.push(
                              context,
                              MaterialPageRoute(builder: (context) => StockOutGrnDetail()),
                            );
                          },
                        ),
                      ],
                    );
                  }).toList(),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
