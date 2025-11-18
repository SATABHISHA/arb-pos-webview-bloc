import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';


class GrnDetailTileCustomList extends StatelessWidget {
  // const GrnDetailTileCustomList({Key? key}) : super(key: key);
  VoidCallback onPressed;
  FontWeight customFontWeight;
  var item, batch_sl_no, qty, fontSize, serial_no, item_name;
  bool isBorderLineVisible, isTapEnabled, isCheckImageVisible, isDelimeterVisible;
  Color customColor, customTextColor;
  GrnDetailTileCustomList({required this.item_name, required this.serial_no, required this.fontSize, required this.customFontWeight, required this.customTextColor, required this.isDelimeterVisible, required this.customColor, required this.item, required this.batch_sl_no, required this.qty, required this.isBorderLineVisible, required this.onPressed, required this.isTapEnabled, required this.isCheckImageVisible});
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
                crossAxisAlignment: CrossAxisAlignment.center,
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [

                  //---added on 29-Aug-2024, code starts
                  Expanded(flex:2, child: Padding(
                    padding: EdgeInsets.fromLTRB(10, 10, 0, 10),
                    child: Container(width: 100, child: Text(serial_no, style: TextStyle(color: customTextColor, fontSize: fontSize, fontWeight: customFontWeight ),)),
                  )),
                  Visibility(
                    visible: isDelimeterVisible,
                    child: Container(
                      width: 2,
                      // height: double.infinity,
                      color: Color.fromRGBO(243, 243, 243, 1.0),
                    ),
                  ),
                  //---added on 29-Aug-2024, code ends
                  Expanded(flex:2, child: Padding(
                    padding: EdgeInsets.fromLTRB(10, 10, 0, 10),
                    child: Container(width: 100, child: Text(item, style: TextStyle(color: customTextColor, fontSize: fontSize, fontWeight: customFontWeight ),)),
                  )),
                  Visibility(
                    visible: isDelimeterVisible,
                    child: Container(
                      width: 2,
                      // height: double.infinity,
                      color: Color.fromRGBO(243, 243, 243, 1.0),
                    ),
                  ),

                  //---Item(s) Name, code starts
                  Expanded(flex:2, child: Padding(
                    padding: EdgeInsets.fromLTRB(10, 10, 0, 10),
                    child: Container(width: 100, child: Text(item_name, style: TextStyle(color: customTextColor, fontSize: fontSize, fontWeight: customFontWeight ),)),
                  )),
                  Visibility(
                    visible: isDelimeterVisible,
                    child: Container(
                      width: 2,
                      // height: double.infinity,
                      color: Color.fromRGBO(243, 243, 243, 1.0),
                    ),
                  ),
                  //---Item(s) Name, code ends
                  Expanded(flex:2, child: Padding(
                    padding: EdgeInsets.fromLTRB(5, 10, 0, 10),
                    child: Container(width: 100, child: Text(batch_sl_no, style: TextStyle(color: customTextColor, fontSize: fontSize, fontWeight: customFontWeight),)),
                  )),
                  Visibility(
                    visible: isDelimeterVisible,
                    child: Container(
                      width: 2,
                      // height: double.infinity,
                      color: Color.fromRGBO(243, 243, 243, 1.0),
                    ),
                  ),

                  Expanded(flex:2, child: Padding(
                    padding: EdgeInsets.fromLTRB(5, 10, 0, 10),
                    child: Container(width: 100, child: Text(qty, style: TextStyle(color: customTextColor, fontSize: fontSize, fontWeight: customFontWeight), textAlign: TextAlign.center,)),
                  )),
                  isCheckImageVisible == true ? Expanded(flex:1, child: Container(width: 30, height: 30, child: Image.asset('images/check.png'),)) : Expanded(flex:1, child: Container(width: 30, height: 30,)),
                ],
              ),
            ),
          ),
          Visibility(
            visible: isBorderLineVisible,
            child: Container(width: MediaQuery.of(context).size.width, height: 2, color: Color.fromRGBO(
                243, 243, 243, 1.0),),
          )
        ],
      ),
    );
  }
}
