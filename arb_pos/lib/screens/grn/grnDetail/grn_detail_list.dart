import 'package:arb_pos/screens/grn/grnDetail/grn_detail_custom_list.dart';
import 'package:arb_pos/screens/grn/grnItemDetail/grn_item_detail.dart';
import 'package:arb_pos/screens/grn/grnItemDetail/grn_item_detail_single_click_v1.dart';
import 'package:arb_pos/screens/grn/grnItemDetail/grn_item_detail_v1.dart';
import 'package:arb_pos/screens/grn/grnlist/grn_custom_list.dart';
import 'package:arb_pos/services/grn.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:auto_size_text/auto_size_text.dart';
import 'package:fluttertoast/fluttertoast.dart';

import '../grnlist/grn_list.dart';

class GrnDetailList extends StatefulWidget {
  // const GrnDetailList({Key? key}) : super(key: key);
  static String id = 'GrnDetail';
  static String item_id = '';
  static String item_name = '';
  static String batch_sl_no = '';
  static String serial_no = '';


  @override
  State<GrnDetailList> createState() => _GrnDetailListState();
}

class _GrnDetailListState extends State<GrnDetailList> {
  List<Widget> customGrnDetailList = [];
  bool isButtonDisabled = false;
  //--added on 30th Aug, code starts
  bool isStartButtonDisabled = false;
  bool isCompleteButtonVisible = false;
  //--added on 30th Aug, code ends

  //---added on 4th Sept, code starts
  bool isLoading = false; // To track loading state
  //---added on 4th Sept, code ends

  GrnModel grnModel = GrnModel(); //---added on 18th Sept24


  @override
  void initState() {
    super.initState();
    // fetchGrnDetails();
    fetchGrnDetailsList();
  }


  Future<void> fetchGrnDetailsList() async{
    try{
      var grnList = {
        "corp_id": 'wrkplan-us',
        "grn_id": GrnList.grn_id,
      };
      final grnDetailList = await grnModel.getGrnDetailListOnPost(grnDetails: grnList);

      if (grnDetailList.containsKey("response") &&
          grnDetailList["response"].containsKey('status')) {
        var status = grnDetailList["response"]['status'];
        print('status-=>$status');
        print('grnDetailListData-=>$grnDetailList');


        bool allItemsTrue = true; // Assume all items are true initially
        int trueItemCount = 0; //---added on 30th aug 2024
        int serialNo = 1;
        List<Widget> tempList = [];
        tempList.add(GrnDetailTileCustomList(
          item_name: 'Item\'s Name',
          fontSize: 15.0,
          customFontWeight: FontWeight.bold,
          customTextColor: Color.fromRGBO(151, 151, 151, 1.0),
          isDelimeterVisible: false,
          customColor: Color.fromRGBO(222, 222, 222, 1.0),
          serial_no: 'Sr No',
          item: 'Item(s)',
          batch_sl_no: 'Batch/SLNo',
          qty: 'Qty',
          isTapEnabled: false,
          onPressed: () {},
          isBorderLineVisible: true,
          isCheckImageVisible: false,
        ));


        setState(() {
          if(status == 'true'){
            for(var grnDetails in grnDetailList['item_list']){

              // Ensure these values are treated as doubles
              double qtyOrdered = grnDetails['qty_ordered'];
              double qtyReceived = grnDetails['qty_received'];

              if (qtyOrdered == qtyReceived) {
                trueItemCount++;
              } else {
                allItemsTrue = false;
              }
              final currentSerialNo = serialNo;
              var item_id = grnDetails['item_id'];
              var grn_detail_id = grnDetails['grn_detail_id'];

              tempList.add(GrnDetailTileCustomList(
                fontSize: 13.0,
                customFontWeight: FontWeight.normal,
                customTextColor: Color.fromRGBO(151, 151, 151, 1.0),
                isDelimeterVisible: true,
                customColor: Color.fromRGBO(255, 255, 255, 1.0),
                item: item_id.toString(),
                item_name: grnDetails['item_name'],
                batch_sl_no: grn_detail_id.toString(),
                qty: qtyOrdered.toString(), // Convert double to string for display
                serial_no: currentSerialNo.toString(),
                isTapEnabled: true,
                onPressed: () {
                  if(qtyOrdered != qtyReceived) {
                    GrnDetailList.item_id = item_id.toString();
                    GrnDetailList.batch_sl_no = grn_detail_id.toString();
                    GrnDetailList.item_name = grnDetails['item_name'];
                    GrnDetailList.serial_no = currentSerialNo.toString();
                    print('test serial_no=>$currentSerialNo');
                    // Navigator.pushNamed(context, GrnItemDetail.id);
                    Navigator.pushNamed(context, GrnItemDetailSingleClickV1.id);
                  }
                },

                isBorderLineVisible: true,
                isCheckImageVisible: qtyOrdered == qtyReceived,
              ));
              serialNo ++;
            }


            isStartButtonDisabled = (trueItemCount == 1 && tempList.length>1) || allItemsTrue;

            // Determine if the Complete Process button should be visible
            isCompleteButtonVisible = allItemsTrue && GrnList.grn_status == 2;

            setState(() {
              // isButtonDisabled = !allItemsTrue; //---commenting on 30-Aug-2024
              customGrnDetailList = tempList;
            });

            }

        });
      }
    }catch (e) {
      print("Error fetching GRN details: $e");
    }
  }


  Future<void> fetchGrnDetails() async {
    try {
      FirebaseFirestore firestore = FirebaseFirestore.instance;
      QuerySnapshot querySnapshot = await firestore
          .collection('Items')
          .where('grn_no', isEqualTo: GrnList.grn_no)
          .get();

      bool allItemsTrue = true; // Assume all items are true initially
      int trueItemCount = 0; //---added on 30th aug 2024
      int serialNo = 1;
      List<Widget> tempList = [];
      tempList.add(GrnDetailTileCustomList(
        item_name: 'Item\'s Name',
        fontSize: 15.0,
        customFontWeight: FontWeight.bold,
        customTextColor: Color.fromRGBO(151, 151, 151, 1.0),
        isDelimeterVisible: false,
        customColor: Color.fromRGBO(222, 222, 222, 1.0),
        serial_no: 'Sr No',
        item: 'Item(s)',
        batch_sl_no: 'Batch/SLNo',
        qty: 'Qty',
        isTapEnabled: false,
        onPressed: () {},
        isBorderLineVisible: true,
        isCheckImageVisible: false,
      ));

      for (var doc in querySnapshot.docs) {
        Map<String, dynamic> data = doc.data() as Map<String, dynamic>;
        bool isCompleted = int.parse(data['available_qty']) == int.parse(data['total_qty']);

        /*if (data['status'] != 'true') {
          allItemsTrue = false; // If any item is not true, set the flag to false
        }*/ //---commented on 30th Aug

        //---added on 30th Aug 2024, code starts
        if (data['status'] == 'true') {
          trueItemCount++;
        } else {
          allItemsTrue = false;
        }
        //---added on 30th Aug 2024, code ends


        print('testItemsStatus: ${data['status']}');

        final currentSerialNo = serialNo;
        tempList.add(GrnDetailTileCustomList(
          fontSize: 13.0,
          customFontWeight: FontWeight.normal,
          customTextColor: Color.fromRGBO(151, 151, 151, 1.0),
          isDelimeterVisible: true,
          customColor: Color.fromRGBO(255, 255, 255, 1.0),
          item: data['item_id'],
          item_name: data['item_name'],
          batch_sl_no: data['batch_sl_no'],
          qty: data['total_qty'],
          serial_no: currentSerialNo.toString(),
          isTapEnabled: true,
          onPressed: () {
            if(data['status'] == 'false') {
              GrnDetailList.item_id = data['item_id'];
              GrnDetailList.batch_sl_no = data['batch_sl_no'];
              GrnDetailList.item_name = data['item_name'];
              GrnDetailList.serial_no = currentSerialNo.toString();
              print('test serial_no=>$currentSerialNo');
              // Navigator.pushNamed(context, GrnItemDetail.id);
              Navigator.pushNamed(context, GrnItemDetailSingleClickV1.id);
            }
          },

          isBorderLineVisible: true,
          isCheckImageVisible: int.parse(data['available_qty']) == int.parse(data['total_qty']),
        ));
        serialNo ++;
      }
      // Disable the button if all items are false and GRN status is Completed
      // if (allItemsFalse || GrnList.grn_status == 'Completed') {
      /*if (allItemsFalse ) {
        setState(() {
          isButtonDisabled = true;
        });
      }*/
      // Enable the button only if all items have status 'true'

      //---added on 30-Aug-2024, code starts
      // Determine if the Start Process button should be disabled
      isStartButtonDisabled = (trueItemCount == 1 && querySnapshot.docs.length == 1) || allItemsTrue;

      // Fetch GrnDetails collection
      QuerySnapshot grnDetailsSnapshot = await firestore
          .collection('GrnDetails')
          .where('grn_no', isEqualTo: GrnList.grn_no)
          .where('status', isEqualTo: 'Pending')
          .get();

      // Determine if the Complete Process button should be visible
      isCompleteButtonVisible = allItemsTrue && grnDetailsSnapshot.docs.isNotEmpty;
      //---added on 30-Aug-2024, code ends
      setState(() {
        // isButtonDisabled = !allItemsTrue; //---commenting on 30-Aug-2024
        customGrnDetailList = tempList;
      });
      /*setState(() {
        customGrnDetailList = tempList;
      });*/
    } catch (e) {
      print("Error fetching GRN details: $e");
    }
  }


  @override
  Widget build(BuildContext context) {

/*
    customGrnDetailList.add(new GrnDetailTileCustomList(fontSize: 15.0, customFontWeight: FontWeight.bold, customTextColor: Color.fromRGBO(151, 151, 151, 1.0), isDelimeterVisible: false, customColor: Color.fromRGBO(222, 222, 222, 1.0), item: 'Item(s)', batch_sl_no: 'Batch/SLNo', qty: 'Qty', isTapEnabled: false, onPressed: (){},isBorderLineVisible: true,isCheckImageVisible: false),);
    customGrnDetailList.add(new GrnDetailTileCustomList(fontSize: 13.0, customFontWeight: FontWeight.normal, customTextColor: Color.fromRGBO(151, 151, 151, 1.0), isDelimeterVisible: true, customColor: Color.fromRGBO(255, 255, 255, 1.0), item: 'I-001', batch_sl_no: 'B-2024', qty: '200', isTapEnabled: true, onPressed: (){Navigator.pushNamed(context, GrnItemDetail.id);},isBorderLineVisible: true,isCheckImageVisible: true),);
    customGrnDetailList.add(new GrnDetailTileCustomList(fontSize: 13.0, customFontWeight: FontWeight.normal, customTextColor: Color.fromRGBO(151, 151, 151, 1.0), isDelimeterVisible: true, customColor: Color.fromRGBO(255, 255, 255, 1.0), item: 'I-0012', batch_sl_no: 'B-2023', qty: '200', isTapEnabled: true, onPressed: (){Navigator.pushNamed(context, GrnItemDetail.id);},isBorderLineVisible: true,isCheckImageVisible: false),);
*/


    return WillPopScope(
        onWillPop: () async {
          Navigator.pushNamed(context, GrnList.id);
          return true;
        },
      child: Scaffold(
        appBar: AppBar(
            automaticallyImplyLeading: true,
            iconTheme: IconThemeData(color: Colors.white),
            // backgroundColor: Color.fromRGBO(85, 99, 224, 1.0),
            backgroundColor: Color.fromRGBO(0, 89, 130, 1.0),
            title: Text('GRN Details', style: TextStyle(color: Colors.white, fontSize: 22),)
        ),
        body: Container(
          child: Padding(
            padding: EdgeInsets.fromLTRB(20, 30, 20, 30),
            child: SingleChildScrollView(
              child: Container(
                decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(8.0)), color: Color.fromRGBO(243, 243, 243, 1.0),),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          // Text('GRN Detail', style: TextStyle(color: Colors.black, fontSize: 17)),
                          Padding(
                            padding: EdgeInsets.fromLTRB(0, 0, 20, 0),
                            child: Row(
                              children: [
                                Container(
                                    width: 100,
                                    child: Text('GRN No', style: TextStyle(color: Color.fromRGBO(151, 151, 151, 1.0), fontSize: 18, fontWeight: FontWeight.bold))),
                                Container(
                                    child: Text(GrnList.grn_no, style: TextStyle(color: Color.fromRGBO(151, 151, 151, 1.0), fontSize: 18, fontWeight: FontWeight.bold))),
                              ],
                            ),
                          ),
                          GrnList.grn_status == 'Pending' ? Container(
                              decoration: BoxDecoration(borderRadius: BorderRadius.circular(8.0), color: Color.fromRGBO(
                                  244, 80, 49, 1.0),),
                              child: Padding(
                                padding: const EdgeInsets.all(7.0),
                                child: Text('Pending', style: TextStyle(color: Colors.white, fontSize: 14)),
                              )
                          ) : Container(),
                        ],
                      ),
                    ),

                    Padding(
                      padding: EdgeInsets.fromLTRB(20, 0, 20, 0),
                      child: Row(
                        children: [
                          Container(
                              width: 100,
                              child: Text('GRN Date', style: TextStyle(color: Color.fromRGBO(151, 151, 151, 1.0), fontSize: 18, fontWeight: FontWeight.bold))),
                          Container(
                              child: Text(GrnList.grn_date, style: TextStyle(color: Color.fromRGBO(151, 151, 151, 1.0), fontSize: 18, fontWeight: FontWeight.bold))),
                        ],
                      ),
                    ),

                    Padding(
                      padding: EdgeInsets.fromLTRB(20, 10, 20, 20),
                      child: Container(
                        // height: MediaQuery.of(context).size.height,
                        clipBehavior: Clip.hardEdge,
                        decoration: BoxDecoration(border: Border.all(color: Color.fromRGBO(243, 243, 243, 1.0), width: 1), borderRadius: BorderRadius.all(Radius.circular(5))),
                        child: ClipRRect(
                          borderRadius: BorderRadius.all(Radius.circular(5.0)),
                          child: ListView(
                            padding: EdgeInsets.zero,
                            scrollDirection: Axis.vertical,
                            shrinkWrap: true,
                            children: customGrnDetailList,
                          ),
                        ),
                      ),
                    ),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        //---Cancel button, code starts
                        Padding(
                          padding: EdgeInsets.fromLTRB(0, 0, 0, 20),
                          child: Container(
                            width: MediaQuery.of(context).size.width/5,
                            height: 45,
                            decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(5.0))),
                            clipBehavior: Clip.hardEdge,
                            child: MaterialButton(onPressed: (){
                              Navigator.pushNamed(context, GrnList.id);
                            },
                                color: Color.fromRGBO(
                                255, 155, 152, 1.0), child: Text('Cancel', style: TextStyle(color: Colors.white, fontSize: 14),)),
                          ),
                        ),
                        //---Cancel button, code ends

                        //----Complete button, code starts
                        isLoading ? Center(
                          child: CircularProgressIndicator(),
                        ): _buildCompleteButton(context),
                        //----Complete button, code ends

                        //-----Start Process Code starts
                        _buildStartButton(context),
                        //---Cancel button, code ends
                        //-----Start Process Code ends
                      ],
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

  Padding _buildStartButton(BuildContext context) {
    return Padding(
                        padding: EdgeInsets.fromLTRB(0, 0, 0, 20),
                        child: Container(
                          width: MediaQuery.of(context).size.width/5,
                          height: 45,
                          decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(5.0))),
                          clipBehavior: Clip.hardEdge,
                          child: MaterialButton(onPressed: isStartButtonDisabled ? (){} :(){

                            if(GrnList.grn_status == 'Pending') {
                              Navigator.pushNamed(context, GrnItemDetailV1.id);
                            }

                          },
                              // color: GrnList.grn_status == 'Pending' ? Color.fromARGB(255, 250, 213, 25) : Color.fromARGB(
                              color: isStartButtonDisabled ?  Color.fromARGB(
                                  255, 205, 205, 205) : Color.fromARGB(255, 250, 213, 25),
                              child: AutoSizeText(
                            'Start\nProcess',
                            style: TextStyle(color: Colors.white, fontSize: 14),
                            textAlign: TextAlign.center,
                            maxLines: 2,
                            minFontSize: 10, // Minimum font size for the text to shrink
                            stepGranularity: 1, // The granularity by which the font size decreases
                          )
                          ),
                        ),
                      );
  }


  Padding _buildCompleteButton(BuildContext context) {
    return Padding(
                        padding: EdgeInsets.fromLTRB(0, 0, 0, 20),
                        child: Container(
                          width: MediaQuery.of(context).size.width/2,
                          height: 45,
                          decoration: BoxDecoration(borderRadius: BorderRadius.all(Radius.circular(5.0))),
                          clipBehavior: Clip.hardEdge,
                          child: MaterialButton(onPressed: !isCompleteButtonVisible ? (){} :() async{
                            setState(() {
                              isLoading = true;
                            });
                            /*Fluttertoast.showToast(
                              msg: "Stock-In Process Completed Successfully",
                              toastLength: Toast.LENGTH_SHORT,
                              gravity: ToastGravity.BOTTOM,
                              timeInSecForIosWeb: 1,
                              backgroundColor: Colors.green,
                              textColor: Colors.white,
                              fontSize: 16.0,
                            );*/

                            //---added on 29-Aug-2024, code starts
                            try {
                              // Firestore instance
                              FirebaseFirestore firestore = FirebaseFirestore.instance;

                              // Fetch all items with the current GRN number
                              QuerySnapshot querySnapshot = await firestore
                                  .collection('Items')
                                  .where('grn_no', isEqualTo: GrnList.grn_no)
                                  .get();

                              bool allItemsCompleted = true;

                              // Iterate through the fetched documents
                              for (var doc in querySnapshot.docs) {
                                Map<String, dynamic> data = doc.data() as Map<String, dynamic>;

                                // Check if available_qty equals total_qty
                                if (int.parse(data['available_qty']) == int.parse(data['total_qty'])) {
                                  // Update the status to true
                                  await firestore
                                      .collection('Items')
                                      .doc(doc.id)
                                      .update({'status': 'true'});
                                }

                                // Check if any item status is still false
                                if (data['status'] != 'true') {
                                  allItemsCompleted = false;
                                }
                              }

                              // If all items are completed, update the GRN status in GrnDetails collection
                              if (allItemsCompleted) {
                                await firestore
                                    .collection('GrnDetails')
                                    .where('grn_no', isEqualTo: GrnList.grn_no)
                                    .get()
                                    .then((grnDetailsSnapshot) {
                                  for (var doc in grnDetailsSnapshot.docs) {
                                    firestore.collection('GrnDetails').doc(doc.id).update({'status': 'Completed'});
                                  }
                                });

                                // Update the local GRN status
                                setState(() {
                                  GrnList.grn_status = 'Completed';
                                });

                                Navigator.pushNamed(context, GrnList.id);

                                // Show success message for GRN completion
                                Fluttertoast.showToast(
                                  msg: "Item Racking Process Completed Successfully",
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.BOTTOM,
                                  timeInSecForIosWeb: 1,
                                  backgroundColor: Colors.green,
                                  textColor: Colors.white,
                                  fontSize: 16.0,
                                );
                              } else {
                                // Show success message for item completion
                                Fluttertoast.showToast(
                                  // msg: "Stock-In Process Completed Successfully",
                                  msg: "Item Racking Process Completed Successfully",
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.BOTTOM,
                                  timeInSecForIosWeb: 1,
                                  backgroundColor: Colors.green,
                                  textColor: Colors.white,
                                  fontSize: 16.0,
                                );
                              }
                            } catch (e) {
                              Fluttertoast.showToast(
                                msg: "Error completing Stock-In Process: $e",
                                toastLength: Toast.LENGTH_LONG,
                                gravity: ToastGravity.BOTTOM,
                                timeInSecForIosWeb: 1,
                                backgroundColor: Colors.red,
                                textColor: Colors.white,
                                fontSize: 16.0,
                              );
                            }finally{
                              setState(() {
                                isLoading = false;
                              });
                            }
                            //---added on 29-Aug-2024, code ends
                          },
                              color: !isCompleteButtonVisible ?
                              Color.fromARGB(255, 205, 205, 205) :
                              Color.fromRGBO(1, 154, 54, 1.0), child: Text('Complete Stock-In Process', style: TextStyle(color: Colors.white, fontSize: 13), textAlign: TextAlign.center,)),
                        ),
                      );
  }
}
