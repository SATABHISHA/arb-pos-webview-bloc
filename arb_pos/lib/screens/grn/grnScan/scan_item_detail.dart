import 'package:arb_pos/screens/grn/grnDetail/grn_detail_list.dart';
import 'package:arb_pos/screens/grn/grnlist/grn_list.dart';
import 'package:arb_pos/widgets/reusable_custom_dialog_with_yes_no_popup.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../widgets/constants.dart';
import 'package:arb_pos/services/barcode_scanner_stub.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'package:fluttertoast/fluttertoast.dart';


class ScanItemDetail extends StatefulWidget {
  // const ScanItemDetail({Key? key}) : super(key: key);
  static String id = 'ScanItemDetail';
  @override
  State<ScanItemDetail> createState() => _ScanItemDetailState();
}

class _ScanItemDetailState extends State<ScanItemDetail> {
  String _scanBarcode = 'Unknown';
  late var barcodeLocationData = '';
  late bool isValidLocation = false;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final TextEditingController _quantityController = TextEditingController();
  bool isLoading = false; // To track loading state




  //---added on 27-Aug-2024, code starts
  void _checkQuantityInRealTime() async {
    if (_quantityController.text.isEmpty) {
      // If the text field is empty, reset any previous error or state
      setState(() {
        // You can add state changes here if needed
      });
      return;
    }

    int enteredQty = int.tryParse(_quantityController.text) ?? 0;
    try {
      QuerySnapshot snapshot = await _firestore
          .collection('Locations')
          .where('item_id', isEqualTo: GrnDetailList.item_id)
          .where('location_id_bin', isEqualTo: _scanBarcode)
          .get();

      if (snapshot.docs.isNotEmpty) {
        DocumentSnapshot locationDoc = snapshot.docs.first;
        int availableQty = int.parse(locationDoc['location_available_qty']);

        setState(() {
          if (enteredQty > availableQty) {
            // Show a toast message
            Fluttertoast.showToast(
              msg: "Entered quantity exceeds available quantity of $availableQty",
              toastLength: Toast.LENGTH_SHORT,
              gravity: ToastGravity.BOTTOM,
              timeInSecForIosWeb: 1,
              backgroundColor: Colors.red,
              textColor: Colors.white,
              fontSize: 16.0,
            );

            // Optionally clear the field if the input is invalid
            _quantityController.clear();
          }
        });
      }
    } catch (e) {
      print('Error checking quantity: $e');
      // Optionally handle the error
    }
  }


  @override
  void initState() {
    super.initState();

    // Add a listener to the quantity controller to check the quantity in real-time
    _quantityController.addListener(_checkQuantityInRealTime);
  }

  @override
  void dispose() {
    // Clean up the controller when the widget is disposed
    _quantityController.dispose();
    super.dispose();
  }
  //---added on 27-Aug-2024, code ends

  //---added on 21-Aug-2024, code starts
  Future<bool> validateLocation(String scannedLocation) async {
    try {
      // Fetch the document where item_id = "I-003" and location_id_bin matches the scanned location
      QuerySnapshot snapshot = await _firestore
          .collection('Locations')
          .where('item_id', isEqualTo: GrnDetailList.item_id)
          .where('location_id_bin', isEqualTo: scannedLocation)
          .get();

      if (snapshot.docs.isNotEmpty) {
        // Location is valid
        return true;
      } else {
        // Location is not valid
        return false;
      }
    } catch (e) {
      print('Error validating location: $e');
      return false;
    }
  }


  // Complete item racking
  Future<void> completeItemRacking() async {
    if (!isValidLocation || _quantityController.text.isEmpty) {
      print('Invalid location or quantity.');
      return;
    }

    int scannedQty = int.parse(_quantityController.text);

    setState(() {
      isLoading = true; // Show loader
    });

    try {
      // Insert into ScanItems collection
      await _firestore.collection('ScanItems').add({
        'grn_no': GrnList.grn_no,
        'item_id': GrnDetailList.item_id,
        'location_id_bin': _scanBarcode,
        'scan_item_barcode_details': barcodeLocationData,
        'scan_item_qty': _quantityController.text.toString(),
        'current_date_time': DateFormat('yyyy-MM-dd HH:mm:ss').format(
            DateTime.now()),
      });

      // Update location_available_qty in Locations collection
      QuerySnapshot snapshot = await _firestore
          .collection('Locations')
          .where('item_id', isEqualTo: GrnDetailList.item_id)
          .where('location_id_bin', isEqualTo: _scanBarcode)
          .get();

      if (snapshot.docs.isNotEmpty) {
        DocumentSnapshot locationDoc = snapshot.docs.first;
        int availableQty = int.parse(locationDoc['location_available_qty']);
        int updatedQty = availableQty - scannedQty;

        await _firestore.collection('Locations').doc(locationDoc.id).update({
          'location_available_qty': updatedQty.toString(),
        });
      }

      // Navigate back to GrnList screen
      // Navigator.pushNamed(context, GrnList.id);

      // Update available_qty in Items collection, code starts
      QuerySnapshot snapshotItems = await _firestore
          .collection('Items')
          .where('item_id', isEqualTo: GrnDetailList.item_id)
          .get();

      if (snapshot.docs.isNotEmpty) {
        DocumentSnapshot itemsDoc = snapshotItems.docs.first;
        int availableQty = int.parse(itemsDoc['available_qty']);
        int updatedQty = availableQty - scannedQty;

        await _firestore.collection('Items').doc(itemsDoc.id).update({
          'available_qty': updatedQty.toString(),
        });
      }
      // Update available_qty in Items collection, code ends

      // Check if all locations for the given grn_no have location_available_qty == 0
      QuerySnapshot allLocationsSnapshot = await _firestore
          .collection('Locations')
          .where('grn_no', isEqualTo: GrnList.grn_no)
          .get();

      bool allLocationsZero = allLocationsSnapshot.docs.every((doc) {
        return int.parse(doc['location_available_qty']) == 0;
      });

      if (allLocationsZero) {
        // Update the GrnDetails collection to set status = "Completed"
        QuerySnapshot grnDetailsSnapshot = await _firestore
            .collection('GrnDetails')
            .where('grn_no', isEqualTo: GrnList.grn_no)
            .get();

        if (grnDetailsSnapshot.docs.isNotEmpty) {
          DocumentSnapshot grnDetailDoc = grnDetailsSnapshot.docs.first;
          await _firestore.collection('GrnDetails').doc(grnDetailDoc.id).update({
            'status': 'Completed',
          });
        }
      }
      // Show success dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          /*return AlertDialog(
            title: Text('Success'),
            content: Text('Racking Completed Successfully'),
            actions: <Widget>[
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop(); // Close the dialog
                  Navigator.pushNamed(
                      context, GrnList.id); // Navigate to GrnList.id
                },
                child: Text('OK'),
              ),
            ],
          );*/
          return ReusablePopUpWithYesNoCustomDialog(colorMessageBody: Colors.red, onPressedYes: (){Navigator.pushNamed(
              context, GrnList.id);}, onPressedNo: (){}, alertTitle: 'Success', messageBody: 'Racking Completed Successfully');
        },
      );
    }catch (e) {
      print('Error during racking: $e');
      // Optionally show an error dialog or handle the error as needed
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return ReusablePopUpWithYesNoCustomDialog(colorMessageBody: Colors.red,
              onPressedYes: (){
            Navigator.of(context).pop();
            }, onPressedNo: (){},
              alertTitle: 'Error',
              messageBody: 'Error during racking: $e');
        },
      );
    } finally {
      setState(() {
        isLoading = false; // Hide loader
      });
    }
  }

  //---added on 21-Aug-2024, code ends


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Scan Item Detail', style: TextStyle(color: Colors.white, fontSize: 22),),
        backgroundColor: Color.fromRGBO(0, 89, 130, 1.0),
      ),
      body: Container(
        width: MediaQuery.of(context).size.width,
        child: Padding(
          padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
          child: SingleChildScrollView(
            child: Container(
              decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(8.0)), color: Color.fromRGBO(
                  243, 243, 243, 1.0)),
              child: Padding(
                padding: EdgeInsets.fromLTRB(20, 30, 20, 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(GrnDetailList.item_id, style: TextStyle(color: Color.fromRGBO(155, 155, 155, 1.0), fontWeight: FontWeight.bold, fontSize: 16, fontFamily: 'Gilroy'),),
                    Text(GrnList.item_name, style: TextStyle(color: Color.fromRGBO(155, 155, 155, 1.0), fontSize: 18, fontWeight: FontWeight.normal, fontFamily: 'Gilroy'),),
                    Text(GrnList.item_details, style: TextStyle(color: Color.fromRGBO(155, 155, 155, 1.0), fontSize: 16, fontWeight: FontWeight.bold, fontFamily: 'Gilroy'),),
                    SizedBox(
                      height: 20,
                    ),
                    Center(
                      child: Container(
                        width: MediaQuery.of(context).size.width > 600 ? 500 : double.infinity,
                        decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(7)), color: Colors.white),
                        child: Column(
                          children: [
                            SizedBox(height: 20,),
                            Text('Enter Quantity', style: TextStyle(fontSize: 15, color: Color.fromRGBO(155, 155, 155, 1.0), fontFamily: 'Gilroy'),),
                            Padding(
                              padding: EdgeInsets.fromLTRB(20, 10, 20, 0),
                              child: SizedBox(
                                width: MediaQuery.of(context).size.width > 600 ? 460 : double.infinity,
                                height: 50,
                                child: Form(
                                  autovalidateMode: AutovalidateMode.always,
                                  child: TextFormField(
                                    // controller: _controller_user_id,
                                    // validator: validateEmail,
                                    controller: _quantityController,
                                    textAlign: TextAlign.left,
                                    keyboardType: TextInputType.number,
                                    onChanged: (value){
                                      // userId = value;
                                      //-----added on 28-Aug-2024, code starts
                                      if (!isValidLocation) {
                                        Fluttertoast.showToast(
                                          msg:
                                          "Please scan a valid location before entering quantity.",
                                          toastLength: Toast.LENGTH_SHORT,
                                          gravity: ToastGravity.BOTTOM,
                                          timeInSecForIosWeb: 1,
                                          backgroundColor: Colors.red,
                                          textColor: Colors.white,
                                          fontSize: 16.0,
                                        );
                                        _quantityController.clear();
                                      }
                                      //-----added on 28-Aug-2024, code ends
                                    },
                                    style: TextStyle(color: Color.fromRGBO(155, 155, 155, 1.0), fontFamily: 'Gilroy',),
                                    decoration: kTextFieldDecorationForMFA.copyWith(fillColor: Color.fromRGBO(
                                        222, 222, 222, 1.0),hintText: 'Enter Quantity'),
                                  ),
                                ),
                              ),
                            ),


                            Padding(
                              padding: EdgeInsets.fromLTRB(20, 0, 0, 20),
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Location : ', style: TextStyle(fontSize: 15, color:  Color.fromRGBO(155, 155, 155, 1.0) , fontFamily: 'Gilroy'),),
                                  Expanded(child: Text(barcodeLocationData, style: TextStyle(fontSize: 15, color: isValidLocation ? Color.fromRGBO(155, 155, 155, 1.0) : Color.fromRGBO(
                                      255, 34, 0, 1.0), fontFamily: 'Gilroy'),)),
                                  SizedBox(width: 20,),
                                  Container(
                                    // width: MediaQuery.of(context).size.width > 600 ? 100 : 50,
                                    // height: 25,
                                    decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(5.0))),
                                    clipBehavior: Clip.hardEdge,
                                    child: MaterialButton(onPressed: () async{
                                      String barcodeScanRes;
                                      // Platform messages may fail, so we use a try/catch PlatformException.
                                      try {
                                        barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
                                            '#ff6666', 'Cancel', true, ScanMode.BARCODE);
                                        // pasteValue(_scanBarcode.toString());
                                        print('testbarcode-=>$barcodeScanRes');
                                        // Navigator.pushNamed(context, GrnList.id);

                                      } on PlatformException {
                                        barcodeScanRes = 'Failed to get platform version.';
                                      }

                                      // If the widget was removed from the tree while the asynchronous platform
                                      // message was in flight, we want to discard the reply rather than calling
                                      // setState to update our non-existent appearance.
                                      if (!mounted) return;

                                      isValidLocation = await validateLocation(barcodeScanRes);
                                      setState(() {
                                        _scanBarcode = barcodeScanRes;
                                        // barcodeLocationData = barcodeScanRes;
                                        barcodeLocationData = isValidLocation ? barcodeScanRes : 'Invalid Location';;
                                        // webViewController.runJavaScriptReturningResult('document.getElementById("txtBarcode").value = "test value";');
                                        // pasteValue(_scanBarcode.toString());
                                        print('testbarcode-=>$_scanBarcode');
                                      });
                                    }, color: Color.fromRGBO(0, 89, 130, 1.0), child: Text('Scan Location', style: TextStyle(color: Colors.white, fontSize: MediaQuery.of(context).size.width > 600 ? 13 : 10),)),
                                  )
                                ],
                              ),
                            ),

                          ],
                        ),
                      ),
                    ),
                    isLoading ? Center(child: CircularProgressIndicator()) : Padding(
                      padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Container(
                        width: MediaQuery.of(context).size.width,
                        height: 50,
                        decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(5.0))),
                        clipBehavior: Clip.hardEdge,
                        child: MaterialButton(
                            onPressed: isLoading ? null : () async{
                               await completeItemRacking();
                             // Navigator.pushNamed(context, GrnList.id);
                          }, color: Color.fromRGBO(0, 89, 130, 1.0), child: Text('Complete Item Racking', style: TextStyle(color: Colors.white, fontSize: 17),)),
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
