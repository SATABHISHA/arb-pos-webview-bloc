import 'package:flutter/material.dart';

class StockOutGrnDetail extends StatelessWidget {
  static String id = 'StockOutGrnDetail';

  final List<Map<String, dynamic>> mockDetailItems = [
    {
      "sl_no": 1,
      "gdn_id": 2510,
      "gdn_detail_id": 5970,
      "item_id": 32274,
      "item_name": "TE17011 RUBBER BUSHING 1",
      "item_code": "32274",
      "item_hsn": "84314990",
      "item_uom": "PCS",
      "item_qty": 1
    },
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('GDN Item Details', style: TextStyle(color: Colors.white)),
        backgroundColor: Color.fromRGBO(0, 89, 130, 1.0),
        iconTheme: IconThemeData(color: Colors.white),
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        padding: EdgeInsets.symmetric(horizontal: 16, vertical: 24),
        child: Column(
          children: [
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
                    DataColumn(label: Text('Item Code', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Item Name', style: TextStyle(fontWeight: FontWeight.bold))),
                    DataColumn(label: Text('Quantity', style: TextStyle(fontWeight: FontWeight.bold))),
                  ],
                  rows: mockDetailItems.map((item) {
                    return DataRow(
                      cells: [
                        DataCell(Text(item['item_code'] ?? '', style: TextStyle(fontSize: 15))),
                        DataCell(Text(item['item_name'] ?? '', style: TextStyle(fontSize: 15))),
                        DataCell(Text(item['item_qty'].toString(), style: TextStyle(fontSize: 15))),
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
