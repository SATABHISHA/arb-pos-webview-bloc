
import 'package:flutter/material.dart';
import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:arb_pos/screens/grn/grnDetail/grn_detail_list.dart';
import 'package:arb_pos/screens/grn/grnItemDetail/grn_item_detail.dart';
import 'package:arb_pos/screens/grn/grnItemDetail/grn_item_detail_single_click_v1.dart';
import 'package:arb_pos/screens/grn/grnItemDetail/grn_item_detail_v1.dart';
import 'package:arb_pos/screens/grn/grnScan/scan_item_detail.dart';
import 'package:arb_pos/screens/grn/grnlist/grn_list.dart';
import 'package:arb_pos/screens/home/user_Dashboard.dart'; // HomeScreen
import 'package:arb_pos/screens/home/user_home.dart';
import 'package:arb_pos/screens/login/user_login.dart';
import 'package:arb_pos/screens/stockout/stock_out_grn_list.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'blocs/login_bloc.dart';
import 'blocs/grn_bloc.dart';
import 'blocs/stockout_bloc.dart';
import 'blocs/home_bloc.dart';


String? deviceId;
String? deviceName;


Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await Firebase.initializeApp(); //---for mobile
  /*await Firebase.initializeApp(
    options: FirebaseOptions(
      apiKey: "AIzaSyB-lF4HxBzZwzhECy5cnF3-mzNPljcTGhg", // Your apiKey
      appId: "1:560587086801:web:f2fafcd46fe9b3166f9ef0", // Your appId
      messagingSenderId: "560587086801", // Your messagingSenderId
      projectId: "inventory-c6f51", // Your projectId
    ),
  );*/ //---for web
  runApp(const MyApp());
}


class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<LoginBloc>(create: (_) => LoginBloc()),
        BlocProvider<GrnBloc>(create: (_) => GrnBloc()),
        BlocProvider<StockoutBloc>(create: (_) => StockoutBloc()),
        BlocProvider<HomeBloc>(create: (_) => HomeBloc()),
      ],
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: UserLogin(),
        initialRoute: UserLogin.id,
        routes: {
          UserLogin.id: (context) => UserLogin(),
          UserHome.id: (context) => UserHome(),
          HomeScreen.id: (context) => HomeScreen(),
          StockOutGrnList.id: (context) => StockOutGrnList(),
          GrnList.id: (context) => GrnList(),
          GrnDetailList.id: (context) => GrnDetailList(),
          GrnItemDetail.id: (context) => GrnItemDetail(),
          ScanItemDetail.id: (context) => ScanItemDetail(),
          GrnItemDetailV1.id: (context) => GrnItemDetailV1(),
          GrnItemDetailSingleClickV1.id: (context) => GrnItemDetailSingleClickV1(),
        },
      ),
    );
  }
}


