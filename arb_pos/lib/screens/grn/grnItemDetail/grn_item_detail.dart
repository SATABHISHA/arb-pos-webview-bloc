import 'package:arb_pos/screens/grn/grnDetail/grn_detail_list.dart';
import 'package:arb_pos/screens/grn/grnItemDetail/grn_item_detail_custom_list.dart';
import 'package:arb_pos/screens/grn/grnScan/scan_item_detail.dart';
import 'package:arb_pos/screens/grn/grnlist/grn_list.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:arb_pos/services/barcode_scanner_stub.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../grnlist/grn_custom_list.dart';

class GrnItemDetail extends StatefulWidget {
  // const GrnItemDetail({Key? key}) : super(key: key);
  static String id = 'GrnItemDetail';

  @override
  State<GrnItemDetail> createState() => _GrnItemDetailState();
}

class _GrnItemDetailState extends State<GrnItemDetail> {
  String _scanBarcode = 'Unknown';
  List<Widget> customGrnDetailList = [];

  @override
  void initState() {
    super.initState();
    fetchGrnItemDetails();
  }

  //---added on 19-Aug-2024, code starts
  Future<void> fetchGrnItemDetails() async {
    try {
      FirebaseFirestore firestore = FirebaseFirestore.instance;
      QuerySnapshot querySnapshot = await firestore
          .collection('Locations')
          .where('item_id', isEqualTo: GrnDetailList.item_id)
          .get();

      List<Widget> tempList = [];
      tempList.add(GrnItemDetailTile(isDelimeterVisible: false, customColor: Color.fromRGBO(222, 222, 222, 1.0), customTextColor: Color.fromRGBO(151, 151, 151, 1.0), customFontWeight: FontWeight.bold, fontSize: 14.0, bin: 'Bin', available_qty: 'Available Qty', isBorderLineVisible: false, onPressed: (){}, isTapEnabled: false));


      for (var doc in querySnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

        tempList.add(GrnItemDetailTile(isDelimeterVisible: true, customFontWeight: FontWeight.normal, fontSize: 13.0, customColor: Color.fromRGBO(255, 255, 255, 1.0), customTextColor: Color.fromRGBO(151, 151, 151, 1.0), bin: data['location_id_bin'], available_qty: data['location_available_qty'], isBorderLineVisible: true, onPressed: (){}, isTapEnabled: true));

      }

      setState(() {
        customGrnDetailList = tempList;
      });
    } catch (e) {
      print("Error fetching GRN details: $e");
    }
  }
  //---added on 19-Aug-2024, code ends


  @override
  Widget build(BuildContext context) {
    // List<Widget> customGrnDetailList = [];
    /*customGrnDetailList.add(new GrnItemDetailTile(isDelimeterVisible: false, customColor: Color.fromRGBO(222, 222, 222, 1.0), customTextColor: Color.fromRGBO(151, 151, 151, 1.0), customFontWeight: FontWeight.bold, fontSize: 14.0, bin: 'Bin', available_qty: 'Available Qty', isBorderLineVisible: false, onPressed: (){}, isTapEnabled: false));
    customGrnDetailList.add(new GrnItemDetailTile(isDelimeterVisible: true, customColor: Color.fromRGBO(255, 255, 255, 1.0), customTextColor: Color.fromRGBO(151, 151, 151, 1.0), customFontWeight: FontWeight.normal, fontSize: 13.0, bin: 'Loc-01 ', available_qty: ' 140', isBorderLineVisible: true, onPressed: (){}, isTapEnabled: true));
    customGrnDetailList.add(new GrnItemDetailTile(isDelimeterVisible: true, customColor: Color.fromRGBO(255, 255, 255, 1.0), customTextColor: Color.fromRGBO(151, 151, 151, 1.0), customFontWeight: FontWeight.normal, fontSize: 13.0, bin: 'Loc-90 ', available_qty: ' 70', isBorderLineVisible: true, onPressed: (){}, isTapEnabled: true));*/
    return Scaffold(
      appBar: AppBar(
        title: Text('Grn Item Detail', style: TextStyle(color: Colors.white, fontSize: 22),),
        backgroundColor: Color.fromRGBO(0, 89, 130, 1.0),
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 20),
          child: SingleChildScrollView(
            child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(8.0)), color: Color.fromRGBO(
                  243, 243, 243, 1.0)),
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 30, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(GrnDetailList.item_id, style: TextStyle(color: Color.fromRGBO(155, 155, 155, 1.0), fontWeight: FontWeight.bold, fontSize: 18),),
                    Text(GrnList.item_name, style: TextStyle(color: Color.fromRGBO(155, 155, 155, 1.0), fontWeight: FontWeight.w400, fontSize: 18),),
                    Text(GrnList.item_details, style: TextStyle(color: Color.fromRGBO(155, 155, 155, 1.0), fontWeight: FontWeight.bold, fontSize: 18),),
                    SizedBox(height: 20,),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      crossAxisAlignment: CrossAxisAlignment.end,
                      children: [
                        Text('Item Bin Location', style: TextStyle(color: Color.fromRGBO(155, 155, 155, 1.0), fontSize: 18, fontWeight: FontWeight.bold),),
                        MaterialButton(onPressed: () async {

                          Navigator.pushNamed(context, ScanItemDetail.id); //---for temporary
                          String barcodeScanRes;
                          // Platform messages may fail, so we use a try/catch PlatformException.
                          try {
                            barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
                                '#ff6666', 'Cancel', true, ScanMode.BARCODE);
                            // pasteValue(_scanBarcode.toString());
                            print('testbarcode-=>$barcodeScanRes');
                            Navigator.pushNamed(context, ScanItemDetail.id);

                          } on PlatformException {
                            barcodeScanRes = 'Failed to get platform version.';
                          }


                          // If the widget was removed from the tree while the asynchronous platform
                          // message was in flight, we want to discard the reply rather than calling
                          // setState to update our non-existent appearance.
                          if (!mounted) return;

                          setState(() {
                            _scanBarcode = barcodeScanRes;
                            // webViewController.runJavaScriptReturningResult('document.getElementById("txtBarcode").value = "test value";');
                            // pasteValue(_scanBarcode.toString());
                            print('testbarcode-=>$_scanBarcode');
                          });
                        },child: Text('Scan Item', style: TextStyle(color: Colors.black, fontSize: 14),),color: Color.fromRGBO(
                            252, 242, 204, 1.0),),

                      ],
                    ),
                    SizedBox(height: 10,),
                    Container(
                      // height: MediaQuery.of(context).size.height,
                      decoration: BoxDecoration(border: Border.all(color: Color.fromRGBO(243, 243, 243, 1.0), width: 1), borderRadius: BorderRadius.all(Radius.circular(5))),
                      child: ClipRRect(
                        borderRadius: BorderRadius.all(Radius.circular(10)),
                        child: ListView(
                          padding: EdgeInsets.zero,
                          scrollDirection: Axis.vertical,
                          shrinkWrap: true,
                          children: customGrnDetailList,
                        ),
                      ),
                    )

                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
