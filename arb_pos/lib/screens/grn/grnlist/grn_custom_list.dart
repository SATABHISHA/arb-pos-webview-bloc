import 'dart:ui';

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class GrnListTile extends StatelessWidget {
  // const GrnListTile({Key? key}) : super(key: key);

  FontWeight customFontWeight;
  VoidCallback onPressed;
  var grn_no, grn_date, grn_status, text_size;
  bool isBorderLineVisible, isTapEnabled, isDelimeterVisible, isStatusContainerVisible;
  Color customColor, customStatusTextColor, customGrnNoTextColor, customGrnDateTextColor;

  GrnListTile(
      {
      required this.text_size,
      required this.customFontWeight,
      required this.customGrnNoTextColor,
      required this.customGrnDateTextColor,
      required this.isStatusContainerVisible,
      required this.customStatusTextColor,
      required this.isDelimeterVisible,
      required this.customColor,
      required this.grn_no,
      required this.grn_date,
      required this.grn_status,
      required this.isBorderLineVisible,
      required this.onPressed,
      required this.isTapEnabled
      });
  @override
  Widget build(BuildContext context) {
    return Container(
      width: MediaQuery.of(context).size.width,
      color: customColor,
      child: Column(
        children: [
          InkWell(
            onTap: isTapEnabled ? onPressed : null,
            child: IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                      child: Container(
                          width: 100,
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(5, 10, 0, 10),
                            child: Center(
                                child: Text(
                              grn_no,
                              style:
                                  TextStyle(color: customGrnNoTextColor, fontSize: text_size, fontWeight: customFontWeight),
                            )),
                          ))),
                  Visibility(
                    visible: isDelimeterVisible,
                    child: Container(
                      width: 2,
                      // height: double.infinity,
                      color: Color.fromRGBO(243, 243, 243, 1.0),
                    ),
                  ),
                  Expanded(
                      child: Container(
                    width: 100,
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(0, 10, 5, 10),
                      child: Center(
                        child: Text(
                          grn_date,
                          style: TextStyle(color: customGrnDateTextColor, fontSize: text_size, fontWeight: customFontWeight),
                        ),
                      ),
                    ),
                  )),
                  Visibility(
                    visible: isDelimeterVisible,
                    child: Container(
                      width: 2,
                      // height: double.infinity,
                      color: Color.fromRGBO(243, 243, 243, 1.0),
                    ),
                  ),
                  Expanded(
                      child: Container(
                          width: 100,
                          child: Center(
                              child: Padding(
                                padding: EdgeInsets.fromLTRB(0, 10, 0, 10),
                                child: isStatusContainerVisible == true ?  Container(
                                    decoration: BoxDecoration(
                                        color: Color.fromRGBO(255, 155, 64, 1.0),
                                        borderRadius:
                                            BorderRadius.all(Radius.circular(5))),
                                    child: Padding(
                                      padding: EdgeInsets.fromLTRB(7, 3, 7, 3),
                                      child: Text(
                                        grn_status,
                                        style: TextStyle(
                                            color: customStatusTextColor, fontSize: text_size, fontWeight: customFontWeight),
                                      ),
                                    )) : Expanded(flex:1, child: Container(width: 30, height: 30, child: Image.asset('images/check.png'),)),
                              )))),
                ],
              ),
            ),
          ),
          Visibility(
            visible: isBorderLineVisible,
            child: Container(
              width: MediaQuery.of(context).size.width,
              height: 2,
              color: Color.fromRGBO(243, 243, 243, 1.0),
            ),
          )
        ],
      ),
    );
  }
}
