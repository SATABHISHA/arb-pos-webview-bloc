import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/widgets.dart';

class GrnItemDetailTile extends StatelessWidget {
  // const GrnItemDetailTile({Key? key}) : super(key: key);
  VoidCallback onPressed;
  FontWeight customFontWeight;
  var bin, available_qty, fontSize;
  bool isBorderLineVisible, isTapEnabled, isDelimeterVisible;
  Color customColor, customTextColor;
  GrnItemDetailTile({required this.isDelimeterVisible, required this.customFontWeight, required this.fontSize, required this.customColor, required this.customTextColor, required this.bin, required this.available_qty, required this.isBorderLineVisible, required this.onPressed, required this.isTapEnabled});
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
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(7, 10, 0, 10),
                      child: Container(
                        width: 100,
                        child: Text(bin, style: TextStyle(color: customTextColor, fontSize: fontSize, fontWeight: customFontWeight), textAlign: TextAlign.start),
                      ),
                    ),
                  ),
                  Visibility(
                    visible: isDelimeterVisible,
                    child: Container(
                      width: 2,
                      // height: double.infinity,
                      color: Color.fromRGBO(243, 243, 243, 1.0),
                    ),
                  ),
                  Expanded(
                    child: Padding(
                      padding: EdgeInsets.fromLTRB(0, 10, 7, 10),
                      child: Container(
                        width: 100,
                        child: Text(available_qty, style: TextStyle(color: customTextColor, fontSize: fontSize, fontWeight: customFontWeight), textAlign: TextAlign.end,),
                      ),
                    ),
                  ),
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
