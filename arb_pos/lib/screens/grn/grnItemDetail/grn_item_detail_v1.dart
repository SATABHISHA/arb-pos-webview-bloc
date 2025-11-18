import 'package:arb_pos/screens/grn/grnlist/grn_list.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:arb_pos/services/barcode_scanner_stub.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../../widgets/constants.dart';
import '../../../widgets/reusable_custom_dialog_with_yes_no_popup.dart';
import '../grnDetail/grn_detail_list.dart';
import '../grnScan/scan_item_detail.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:intl/intl.dart';

class GrnItemDetailV1 extends StatefulWidget {
  static String id = 'GrnItemDetailV1';

  @override
  State<GrnItemDetailV1> createState() => _GrnItemDetailStateV1();
}

class _GrnItemDetailStateV1 extends State<GrnItemDetailV1> {
  String _scanBarcode = 'Unknown';
  String _scanItemBarcode = 'Unknown';
  List<Widget> customGrnDetailList = [];
  bool _isSkipButtonEnabled = false;
  int serialNumber = 1;
  int availableQuantity = 0;
  List<DocumentSnapshot> itemsList = [];
  int currentItemIndex = 0;
  String batch_sl_no = '';
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  late var barcodeLocationData = '';
  late bool isValidLocation = false;
  late bool isScanSuccess = false;
  bool isLoading = false; // To track loading state

  @override
  void initState() {
    super.initState();
    _quantityController.addListener(_checkQuantityInRealTime);
    fetchGrnItems();
  }


  Future<bool> validateLocation(String scannedLocation) async {
    try {
      // Fetch the document where item_id = "I-003" and location_id_bin matches the scanned location
      QuerySnapshot snapshot = await _firestore
          .collection('Locations')
          // .where('item_id', isEqualTo: GrnDetailList.item_id)
          .where('item_id', isEqualTo: itemsList[currentItemIndex]['item_id'])
          .where('batch_sl_no', isEqualTo: itemsList[currentItemIndex]['batch_sl_no'])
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

  Future<void> fetchGrnItems() async {
    try {
      FirebaseFirestore firestore = FirebaseFirestore.instance;
      QuerySnapshot querySnapshot = await firestore
          .collection('Items')
          .where('grn_no', isEqualTo: GrnList.grn_no)
          .get();

      itemsList = querySnapshot.docs;

      if (itemsList.isNotEmpty) {
        fetchGrnItemDetails(itemsList[currentItemIndex]);
        if (itemsList.length > 1) {
          setState(() {
            _isSkipButtonEnabled = true;
          });
        }
      }
    } catch (e) {
      print("Error fetching GRN items: $e");
    }
  }

  Future<void> fetchGrnItemDetails(DocumentSnapshot item) async {
    try {
      Map<String, dynamic> data = item.data() as Map<String, dynamic>;

      FirebaseFirestore firestore = FirebaseFirestore.instance;

      // Fetch available quantity for the current item
      setState(() {
        // availableQuantity = int.parse(data['available_qty'].toString());
        availableQuantity = int.parse(data['total_qty'].toString());  //---as per discussion, it should be total_qty
        batch_sl_no = data['batch_sl_no'].toString();
      });

      // Fetch location details for the current item
      QuerySnapshot querySnapshot = await firestore
          .collection('Locations')
          .where('item_id', isEqualTo: data['item_id'])
          .where('batch_sl_no', isEqualTo: data['batch_sl_no'])
          .get();

      bool shouldSkipItem = true;
      List<Widget> tempList = [];
      tempList.add(
        Container(
          padding: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
          decoration: BoxDecoration(
              color: Color.fromRGBO(222, 222, 222, 1.0), borderRadius: BorderRadius.circular(5)),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(child: Text('Bin', style: TextStyle(color: Color.fromRGBO(151, 151, 151, 1.0), fontWeight: FontWeight.bold))),
              Expanded(child: Text('Capacity', style: TextStyle(color: Color.fromRGBO(151, 151, 151, 1.0), fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
              Expanded(child: Text('Available Qty', style: TextStyle(color: Color.fromRGBO(151, 151, 151, 1.0), fontWeight: FontWeight.bold), textAlign: TextAlign.center)),
            ],
          ),
        ),
      );

      for (var doc in querySnapshot.docs) {
        Map<String, dynamic> locationData = doc.data() as Map<String, dynamic>;

        int availableQty = int.parse(locationData['location_available_qty']);
        int totalCapacity = int.parse(locationData['location_total_qty']);

        // Check if this location is already full
        if (availableQty < totalCapacity) {
          shouldSkipItem = false;
        }


        tempList.add(
          Container(
            color: Colors.white,
            padding: EdgeInsets.symmetric(vertical: 5, horizontal: 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(child: Text(locationData['location_id_bin'] , style: TextStyle(color: Color.fromRGBO(151, 151, 151, 1.0)))),
                Expanded(child: Text(locationData['location_total_qty'], style: TextStyle(color: Color.fromRGBO(151, 151, 151, 1.0)),textAlign: TextAlign.center,)),
                Expanded(child: Text(locationData['location_available_qty'].toString() , style: TextStyle(color: Color.fromRGBO(151, 151, 151, 1.0)), textAlign: TextAlign.center)),
              ],
            ),
          ),
        );
      }

      /*setState(() {
        customGrnDetailList = tempList;
      });*/ //---commented on 30-Aug-2024
      if (shouldSkipItem && currentItemIndex < itemsList.length - 1) {
        // Automatically move to the next item if all locations are full
        incrementSerialNumberAndFetchNextItem();
      } else {
        setState(() {
          customGrnDetailList = tempList;
        });
      }
    } catch (e) {
      print("Error fetching GRN item details: $e");
    }
  }

  void incrementSerialNumberAndFetchNextItem() {
    if(currentItemIndex == itemsList.length-1){
      setState(() {
        Navigator.pushNamed(context, GrnDetailList.id);
        _isSkipButtonEnabled = false; // Disable the skip button if there are no more items
      });

    }
    if (currentItemIndex < itemsList.length - 1) {
      setState(() {
        serialNumber++;
        currentItemIndex++;
      });
      fetchGrnItemDetails(itemsList[currentItemIndex]);
    } else {
      setState(() {
        _isSkipButtonEnabled = false; // Disable the skip button if there are no more items
      });
    }
  }



  final TextEditingController _quantityController = TextEditingController();
  /*void showLocationDetailPopup() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          contentPadding: EdgeInsets.all(20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                itemsList[currentItemIndex]['item_id'],
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
              ),
              Text(
                GrnList.item_name,
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
              ),
              Text(
                GrnList.item_details,
                style: TextStyle(fontSize: 16),
              ),
              SizedBox(height: 20),
              Container(
                padding: EdgeInsets.all(10),
                decoration: BoxDecoration(
                  border: Border.all(color: Colors.black),
                  borderRadius: BorderRadius.circular(5),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Center(
                      child: Text(
                        'Location Detail',
                        style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                    ),
                    SizedBox(height: 10),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Text(
                          barcodeLocationData,
                          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                        ),
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            *//*Text('Area: ${locationDetails['area']}'),
                            Text('Bay: ${locationDetails['bay']}'),
                            Text('Rack: ${locationDetails['rack']}'),
                            Text('Tray: ${locationDetails['tray']}'),*//*
                            Text('Area: 5'),
                            Text('Bay: 2'),
                            Text('Rack: 2B'),
                            Text('Tray: 10'),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              SizedBox(height: 20),
              Align(
                alignment: Alignment.center,
                child: ElevatedButton(
                  onPressed: () async{
                    // Navigator.pop(context);
                    String barcodeScanRes;
                    // Platform messages may fail, so we use a try/catch PlatformException.
                    try {
                      barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
                          '#ff6666', 'Cancel', true, ScanMode.BARCODE);
                      // pasteValue(_scanBarcode.toString());
                      print('testbarcode-=>$barcodeScanRes');
                      // isScanSuccess = true;
                      // Navigator.pushNamed(context, ScanItemDetail.id);

                    } on PlatformException {
                      barcodeScanRes = 'Failed to get platform version.';
                      // isScanSuccess = false;
                    }


                    // If the widget was removed from the tree while the asynchronous platform
                    // message was in flight, we want to discard the reply rather than calling
                    // setState to update our non-existent appearance.
                    if (!mounted) return;

                    setState(() {
                      _scanItemBarcode = barcodeScanRes;
                      // webViewController.runJavaScriptReturningResult('document.getElementById("txtBarcode").value = "test value";');
                      // pasteValue(_scanBarcode.toString());
                      print('testItembarcode-=>$_scanItemBarcode');
                      isScanSuccess = true;

                      Fluttertoast.showToast(
                        msg: "Item Scanned Successfully",
                        toastLength: Toast.LENGTH_SHORT,
                        gravity: ToastGravity.BOTTOM,
                        timeInSecForIosWeb: 1,
                        backgroundColor: Colors.green,
                        textColor: Colors.white,
                        fontSize: 16.0,
                      );
                    });
                  },
                  child: Text('Scan Item'),
                  style: ElevatedButton.styleFrom(
                    foregroundColor: Colors.black, backgroundColor: Colors.yellow[100],
                  ),
                ),
              ),
              SizedBox(height: 20,),
              isScanSuccess == true ? Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.check_circle, color: Colors.green, size: 40),
                  SizedBox(width: 10),
                  Text(
                    'Item Scanned Successfully',
                    style: TextStyle(color: Colors.green, fontSize: 18),
                  ),
                ],
              ) : Container(),



              SizedBox(height: 20,),
              Text('Enter Quantity', style: TextStyle(fontSize: 15, color: Color.fromRGBO(155, 155, 155, 1.0), fontFamily: 'Gilroy'),),
              Padding(
                padding: EdgeInsets.fromLTRB(0, 10, 20, 40),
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
                      },
                      style: TextStyle(color: Color.fromRGBO(155, 155, 155, 1.0), fontFamily: 'Gilroy',),
                      decoration: kTextFieldDecorationForMFA.copyWith(fillColor: Color.fromRGBO(
                          222, 222, 222, 1.0),hintText: '0'),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }*/

  // Complete item racking
  Future<void> completeItemRacking() async {
    if (!isValidLocation || _quantityController.text.isEmpty) {
      print('Invalid location or quantity.');
      return;
    }

    int scannedQty = int.parse(_quantityController.text);

    setState(() {
      isLoading = true;
    });

    try {
      // Insert into ScanItems collection
      await _firestore.collection('ScanItems').add({
        'grn_no': GrnList.grn_no,
        'item_id': itemsList[currentItemIndex]['item_id'],
        'batch_sl_no': itemsList[currentItemIndex]['batch_sl_no'],
        'location_id_bin': _scanBarcode,
        'scan_item_barcode_details': _scanItemBarcode,
        'scan_item_qty': _quantityController.text.toString(),
        'current_date_time': DateFormat('yyyy-MM-dd HH:mm:ss').format(
            DateTime.now()),
      });

      // Update location_available_qty in Locations collection
      QuerySnapshot snapshot = await _firestore
          .collection('Locations')
          .where('item_id', isEqualTo: itemsList[currentItemIndex]['item_id'])
          .where('batch_sl_no', isEqualTo: itemsList[currentItemIndex]['batch_sl_no'])
          .where('location_id_bin', isEqualTo: _scanBarcode)
          .get();

      if (snapshot.docs.isNotEmpty) {
        DocumentSnapshot locationDoc = snapshot.docs.first;
        int availableQty = int.parse(locationDoc['location_available_qty']);
        int updatedQty = availableQty + scannedQty;

        await _firestore.collection('Locations').doc(locationDoc.id).update({
          'location_available_qty': updatedQty.toString(),
        });
      }

      // Update available_qty in Items collection
      QuerySnapshot snapshotItems = await _firestore
          .collection('Items')
          .where('item_id', isEqualTo: itemsList[currentItemIndex]['item_id'])
          .where('batch_sl_no', isEqualTo: itemsList[currentItemIndex]['batch_sl_no'])
          .where('grn_no', isEqualTo: GrnList.grn_no)
          .get();

      if (snapshotItems.docs.isNotEmpty) {
        DocumentSnapshot itemsDoc = snapshotItems.docs.first;
        int availableQty = int.parse(itemsDoc['available_qty']);
        int totalQty = int.parse(itemsDoc['total_qty']);
        int updatedQty = availableQty + scannedQty;

        // Update available_qty
        await _firestore.collection('Items').doc(itemsDoc.id).update({
          'available_qty': updatedQty.toString(),
        });

        // Check if available_qty equals total_qty and update status if true
        if (updatedQty == totalQty) {
          await _firestore.collection('Items').doc(itemsDoc.id).update({
            'status': 'true',
          });
        }
      }

      // Show success dialog
      /*showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return ReusablePopUpWithYesNoCustomDialog(
            colorMessageBody: Colors.red,
            onPressedYes: () {
              Navigator.pop(context);
              incrementSerialNumberAndFetchNextItem();
            },
            onPressedNo: () {},
            alertTitle: 'Success',
            messageBody: 'Racking Completed Successfully',
          );
        },
      );*/
      // Show success dialog
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: Text(
              'Success',
              style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold),
            ),
            content: Text(
              'Item placed into BIN. Proceed for next item.',
              style: TextStyle(color: Colors.black),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context);
                  incrementSerialNumberAndFetchNextItem();
                },
                child: Text(
                  'OK',
                  style: TextStyle(color: Colors.green),
                ),
              ),
            ],
          );
        },
      );
    } catch (e) {
      print('Error during racking: $e');
      // Optionally show an error dialog or handle the error as needed
      /*showDialog(
        context: context,
        builder: (BuildContext context) {
          return ReusablePopUpWithYesNoCustomDialog(
            colorMessageBody: Colors.red,
            onPressedYes: () {
              Navigator.of(context).pop();
            },
            onPressedNo: () {},
            alertTitle: 'Error',
            messageBody: 'Error during racking: $e',
          );
        },
      );*/
      // Show error dialog
      showDialog(
        context: context,
        builder: (BuildContext context) {
          return AlertDialog(
            backgroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(15),
            ),
            title: Text(
              'Error',
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
            content: Text(
              'Error during racking: $e',
              style: TextStyle(color: Colors.black),
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                },
                child: Text(
                  'OK',
                  style: TextStyle(color: Colors.red),
                ),
              ),
            ],
          );
        },
      );
    } finally {
      setState(() {
        isLoading = false; // Hide loader
      });
    }
  }



  void showLocationDetailPopup() {
    isScanSuccess = false;
    int quantity = 0; // Initialize quantity variable

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext context) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          child: StatefulBuilder(
           builder: (BuildContext context, StateSetter setState) {
             return SingleChildScrollView(
               child: Padding(
                 padding: EdgeInsets.all(20),
                 child: Column(
                   mainAxisSize: MainAxisSize.min,
                   crossAxisAlignment: CrossAxisAlignment.start,
                   children: [
                     Text(
                       itemsList[currentItemIndex]['item_id'],
                       style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18),
                     ),
                     Text(
                       // GrnList.item_name,
                       itemsList[currentItemIndex]['item_name'],
                       style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
                     ),
                     Text(
                       GrnList.item_details,
                       style: TextStyle(fontSize: 16),
                     ),
                     SizedBox(height: 20),
                     Container(
                       padding: EdgeInsets.all(10),
                       decoration: BoxDecoration(
                         border: Border.all(color: Colors.black),
                         borderRadius: BorderRadius.circular(5),
                       ),
                       child: Column(
                         crossAxisAlignment: CrossAxisAlignment.start,
                         children: [
                           Center(
                             child: Text(
                               'Location Detail',
                               style: TextStyle(
                                   fontWeight: FontWeight.bold, fontSize: 18),
                             ),
                           ),
                           SizedBox(height: 10),
                           Row(
                             mainAxisAlignment: MainAxisAlignment.spaceBetween,
                             children: [
                               Text(
                                 barcodeLocationData,
                                 style: TextStyle(
                                     fontWeight: FontWeight.bold, fontSize: 16),
                               ),
                               Column(
                                 crossAxisAlignment: CrossAxisAlignment.start,
                                 children: [
                                   Text('Area: 5'),
                                   Text('Bay: 2'),
                                   Text('Rack: 2B'),
                                   Text('Tray: 10'),
                                 ],
                               ),
                             ],
                           ),
                         ],
                       ),
                     ),
                     SizedBox(height: 20),
                     Align(
                       alignment: Alignment.center,
                       child: ElevatedButton(
                         onPressed: () async {
                           String barcodeScanRes;
                           try {
                             barcodeScanRes = await FlutterBarcodeScanner.scanBarcode(
                                 '#ff6666', 'Cancel', true, ScanMode.BARCODE);
                             print('testbarcode-=>$barcodeScanRes');
                           } on PlatformException {
                             barcodeScanRes = 'Failed to get platform version.';
                           }

                           if (!mounted) return;

                           setState(() {
                             _scanItemBarcode = barcodeScanRes;
                             print('testItembarcode-=>$_scanItemBarcode');
                             isScanSuccess = true;

                             Fluttertoast.showToast(
                               msg: "Item Scanned Successfully",
                               toastLength: Toast.LENGTH_SHORT,
                               gravity: ToastGravity.BOTTOM,
                               timeInSecForIosWeb: 1,
                               backgroundColor: Colors.green,
                               textColor: Colors.white,
                               fontSize: 16.0,
                             );
                             _quantityController.clear(); //---added on 6th Sept 2024
                           });
                         },
                         child: Text('Scan Item'),
                         style: ElevatedButton.styleFrom(
                           foregroundColor: Colors.black,
                           backgroundColor: Colors.yellow[100],
                         ),
                       ),
                     ),
                     SizedBox(height: 20),
                    Row(
                       mainAxisAlignment: MainAxisAlignment.center,
                       children: [
                         isScanSuccess
                             ? Icon(Icons.check_circle,
                             color: Colors.green, size: 40) : SizedBox(width: 10, height: 10,),
                         SizedBox(width: 10),
                         isScanSuccess
                             ? Text(
                           'Item Scanned Successfully',
                           style: TextStyle(
                               color: Colors.green, fontSize: 18),
                         ) : Text(''),
                       ],
                     ),
                     SizedBox(height: 20),
                     isScanSuccess? Text(
                       'Enter Quantity',
                       style: TextStyle(
                           fontSize: 15,
                           color: Color.fromRGBO(155, 155, 155, 1.0),
                           fontFamily: 'Gilroy',),
                     ) : Text(''),
                     isScanSuccess? Padding(
                       padding: EdgeInsets.fromLTRB(0, 10, 20, 40),
                       child: Row(
                         mainAxisAlignment: MainAxisAlignment.center,
                         children: [
                           IconButton(
                             icon: Icon(Icons.remove_circle_outline),
                             color: Colors.red,
                             iconSize: 30,
                             onPressed: () {
                               if (isScanSuccess && quantity > 0) {
                                 setState(() {
                                   quantity--;
                                   _quantityController.text = quantity.toString();
                                 });
                               } else if (!isScanSuccess) {
                                 Fluttertoast.showToast(
                                   msg: "Please scan a valid item before adjusting quantity.",
                                   toastLength: Toast.LENGTH_SHORT,
                                   gravity: ToastGravity.BOTTOM,
                                   timeInSecForIosWeb: 1,
                                   backgroundColor: Colors.red,
                                   textColor: Colors.white,
                                   fontSize: 16.0,
                                 );
                               }
                             },
                           ),
                           Expanded(
                             child: SizedBox(
                               width: MediaQuery.of(context).size.width > 600
                                   ? 460
                                   : double.infinity,
                               height: 50,
                               child: Form(
                                 autovalidateMode: AutovalidateMode.always,
                                 child: TextFormField(
                                   controller: _quantityController,
                                   textAlign: TextAlign.center,
                                   keyboardType: TextInputType.number,
                                   onChanged: (value) {
                                     // Handle change
                                     //-----added on 28-Aug-2024, code starts
                                     if (!isScanSuccess) {
                                       Fluttertoast.showToast(
                                         msg:
                                         "Please scan a valid item before entering quantity.",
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
                                   style: TextStyle(
                                     color: Color.fromRGBO(121, 121, 121, 1.0),
                                     fontFamily: 'Gilroy',
                                   ),
                                   decoration: InputDecoration(
                                     fillColor: Color.fromRGBO(222, 222, 222, 1.0),
                                     hintText: '0',
                                     hintStyle: TextStyle(color: Color.fromRGBO(
                                         169, 169, 169, 1.0)),
                                     filled: true,
                                     border: OutlineInputBorder(
                                       borderRadius: BorderRadius.circular(5),
                                     ),
                                   ),
                                 ),
                               ),
                             ),
                           ),
                           IconButton(
                             icon: Icon(Icons.add_circle_outline),
                             color: Colors.green,
                             iconSize: 30,
                             onPressed: () {
                               if (isScanSuccess) {
                                 setState(() {
                                   quantity++;
                                   _quantityController.text = quantity.toString();
                                 });
                               } else {
                                 Fluttertoast.showToast(
                                   msg: "Please scan a valid item before adjusting quantity.",
                                   toastLength: Toast.LENGTH_SHORT,
                                   gravity: ToastGravity.BOTTOM,
                                   timeInSecForIosWeb: 1,
                                   backgroundColor: Colors.red,
                                   textColor: Colors.white,
                                   fontSize: 16.0,
                                 );
                               }
                             },
                           ),
                         ],
                       ),
                     ): Container(height: 60,) ,


                     isScanSuccess? Center(
                       child: MaterialButton(
                         onPressed: () async{
                           Navigator.pop(context);
                           await completeItemRacking();


                           // Logic to proceed to next item
                         },
                         child: Text(
                           'Proceed to Next Item',
                           style: TextStyle(color: Colors.black, fontSize: 16),
                         ),
                         color: Colors.yellow[100],
                         elevation: 5,
                         shape: RoundedRectangleBorder(
                           borderRadius: BorderRadius.circular(5),
                           side: BorderSide(color: Colors.black),
                         ),
                         padding: EdgeInsets.symmetric(horizontal: 20, vertical: 15),
                       ),
                     ): Container(height: 50,)

                   ],
                 ),
               ),
             );
           }

          ),
        );
      },
    );
  }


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
          .where('item_id', isEqualTo: itemsList[currentItemIndex]['item_id'])
          .where('batch_sl_no', isEqualTo: itemsList[currentItemIndex]['batch_sl_no'])
          .where('location_id_bin', isEqualTo: _scanBarcode)
          .get();

      if (snapshot.docs.isNotEmpty) {
        DocumentSnapshot locationDoc = snapshot.docs.first;
        int availableQty = int.parse(locationDoc['location_available_qty']);
        int totalCapacity = int.parse(locationDoc['location_total_qty']);
        int totalQtyAftrAddingEnteredQty = availableQty + enteredQty;

        setState(() {
          // if (enteredQty > availableQty) {
          if (totalQtyAftrAddingEnteredQty > totalCapacity) {
            // Show a toast message
            Fluttertoast.showToast(
              msg: "Entered quantity exceeds available quantity of ${totalCapacity - availableQty}",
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
  void dispose() {
    // Clean up the controller when the widget is disposed
    _quantityController.dispose();
    super.dispose();
  }
  //---added on 27-Aug-2024, code ends
  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: () async {
        Navigator.pushNamed(context, GrnDetailList.id);
        return true;
      },
      child: Scaffold(
        appBar: AppBar(
          automaticallyImplyLeading: true,
          iconTheme: IconThemeData(color: Colors.white),
          title: Text(
            'GRN Item Detail',
            style: TextStyle(color: Colors.white, fontSize: 22),
          ),
          backgroundColor: Color.fromRGBO(0, 89, 130, 1.0),
        ),
        body: Container(
          width: MediaQuery.of(context).size.width,
          child: Padding(
            padding: EdgeInsets.all(20),
            child: SingleChildScrollView(
              child: Container(
                decoration: BoxDecoration(
                    borderRadius: BorderRadius.all(Radius.circular(8.0)),
                    color: Color.fromRGBO(243, 243, 243, 1.0)),
                child: Padding(
                  padding: EdgeInsets.fromLTRB(20, 30, 20, 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (isLoading)
                        Center(
                          child: CircularProgressIndicator(),
                        ),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: Color.fromRGBO(100, 99, 99, 1.0),
                              borderRadius: BorderRadius.circular(5),
                              border: Border.all(color:Color.fromRGBO(
                                  68, 68, 68, 1.0)),
                            ),
                            child: Text(
                              serialNumber.toString(),
                              style: TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 18,
                                color: Colors.white
                              ),
                            ),
                          ),
                          SizedBox(width: 10,),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  itemsList.isNotEmpty
                                      ? itemsList[currentItemIndex]['item_id']
                                      : '',
                                  style: TextStyle(
                                      color: Color.fromRGBO(151, 151, 151, 1.0),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 18),
                                ),
                                Text(
                                  GrnList.item_name,
                                  style: TextStyle(
                                      color: Colors.blue,
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                                Text(
                                  GrnList.item_details,
                                  style: TextStyle(
                                      color: Color.fromRGBO(151, 151, 151, 1.0),
                                      fontWeight: FontWeight.bold,
                                      fontSize: 16),
                                ),
                                Text(
                                  'Batch No: $batch_sl_no', // Replace with actual batch number
                                  style: TextStyle(
                                      color: Color.fromRGBO(151, 151, 151, 1.0),
                                      fontWeight: FontWeight.normal,
                                      fontSize: 16),
                                ),
                              ],
                            ),
                          ),
                          Container(
                            padding: EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              border: Border.all(color: Colors.black),
                              borderRadius: BorderRadius.circular(5),
                            ),
                            child: Column(
                              children: [
                                Text(
                                  'To be Stored',
                                  style: TextStyle(
                                    color: Color.fromRGBO(151, 151, 151, 1.0),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 14,
                                  ),
                                ),
                                Text(
                                  '$availableQuantity Pcs',
                                  style: TextStyle(
                                    color: Color.fromRGBO(151, 151, 151, 1.0),
                                    fontWeight: FontWeight.bold,
                                    fontSize: 18,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      SizedBox(
                        height: 20,
                      ),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.end,
                        children: [
                          Text(
                            'Item Bin Location',
                            style: TextStyle(
                                color: Color.fromRGBO(155, 155, 155, 1.0),
                                fontSize: 18,
                                fontWeight: FontWeight.bold),
                          ),

                        ],
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Container(
                        decoration: BoxDecoration(
                            border: Border.all(
                                color: Color.fromRGBO(243, 243, 243, 1.0), width: 1),
                            borderRadius: BorderRadius.all(Radius.circular(5))),
                        child: ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(10)),
                          child: ListView(
                            padding: EdgeInsets.zero,
                            scrollDirection: Axis.vertical,
                            shrinkWrap: true,
                            children: customGrnDetailList,
                          ),
                        ),
                      ),
                      SizedBox(height: 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          ElevatedButton(
                            onPressed: _isSkipButtonEnabled
                                ? () {
                              incrementSerialNumberAndFetchNextItem();
                            }
                                : null,
                            style: ElevatedButton.styleFrom(
                                foregroundColor: Colors.red, backgroundColor: Colors.red[100]),
                            child: Text('Skip Item'),
                          ),
                          ElevatedButton(
                            onPressed: () async{
                              // Implement scan location logic here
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
                                barcodeLocationData = isValidLocation ? barcodeScanRes : 'Invalid Location';

                                // webViewController.runJavaScriptReturningResult('document.getElementById("txtBarcode").value = "test value";');
                                // pasteValue(_scanBarcode.toString());
                                print('testbarcode-=>$_scanBarcode');
                                if(!isValidLocation){
                                  Fluttertoast.showToast(
                                    msg: "Please scan a valid location",
                                    toastLength: Toast.LENGTH_SHORT,
                                    gravity: ToastGravity.BOTTOM,
                                    timeInSecForIosWeb: 1,
                                    backgroundColor: Colors.red,
                                    textColor: Colors.white,
                                    fontSize: 16.0,
                                  );
                                }
                                if(isValidLocation){
                                  showLocationDetailPopup();
                                }
                              });
                            },
                            style: ElevatedButton.styleFrom(
                                foregroundColor: Colors.yellow[100],
                                backgroundColor: Colors.black),
                            child: Text('Scan Location'),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
