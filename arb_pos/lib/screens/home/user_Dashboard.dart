import 'package:arb_pos/screens/login/user_login.dart';
import 'package:flutter/material.dart';

import '../grn/grnlist/grn_list.dart';
import '../stockout/stock_out_grn_list.dart';

class HomeScreen extends StatelessWidget {
  static String id = 'HomeScreen';

  @override
  Widget build(BuildContext context) {
    double screenWidth = MediaQuery.of(context).size.width;
    bool isTablet = screenWidth >= 600;


    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        title: Text('Stock Management', style: TextStyle(color: Colors.white, fontSize: 22)),
        backgroundColor: Color.fromRGBO(0, 89, 130, 1.0),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white,),
            onPressed: () {
              // Handle logout action
              // For example, you could navigate to the login screen or show a confirmation dialog.
              // Navigator.pop(context); // Example action to navigate back to the login screen
              Navigator.pushNamed(context, UserLogin.id);
            },
          ),
        ],
      ),
      body: Center(
        child: isTablet
            ? Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            buildStockButton(
              context,
              'Stock In',
              'images/import.png',
                  () => Navigator.pushNamed(context, GrnList.id),
            ),
            SizedBox(width: 100), // Space between the buttons
            buildStockButton(
              context,
              'Stock Out',
              'images/warehouse.png',
                  () => Navigator.pushNamed(context, StockOutGrnList.id),
            ),
          ],
        )
            : Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            buildStockButton(
              context,
              'Stock In',
              'images/import.png',
                  () => Navigator.pushNamed(context, GrnList.id)
            ),
            SizedBox(height: 20), // Space between the buttons
            buildStockButton(
              context,
              'Stock Out',
              'images/warehouse.png',
                  () => Navigator.pushNamed(context, StockOutGrnList.id),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildStockButton(BuildContext context, String label, String imagePath, VoidCallback onPressed) {
    return GestureDetector(
      onTap: onPressed,
      child: Container(
        width: 150,
        height: 150,
        decoration: BoxDecoration(
          color: Colors.lightBlue,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              imagePath,
              width: 80,
              height: 80,
            ),
            SizedBox(height: 10),
            Text(
              label,
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: Colors.black,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

