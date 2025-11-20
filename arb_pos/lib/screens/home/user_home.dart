// Import for Android features.
// import 'dart:html';

// import 'dart:ffi';

import 'package:flutter/services.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:webview_flutter/webview_flutter.dart';
import '../../blocs/home_bloc.dart';
import '../../events/home_event.dart';
import '../../states/home_state.dart';


class UserHome extends StatelessWidget {
  static String id = 'UserHome';

  final WebViewController webViewController = WebViewController()
    ..setJavaScriptMode(JavaScriptMode.unrestricted)
    ..setBackgroundColor(const Color(0x00000000))
    ..setNavigationDelegate(
      NavigationDelegate(
        onProgress: (int progress) {},
        onPageStarted: (String url) {},
        onPageFinished: (String url) {},
        onWebResourceError: (WebResourceError error) {},
        onNavigationRequest: (NavigationRequest request) {
          if (request.url.startsWith('https://www.youtube.com/')) {
            return NavigationDecision.prevent;
          }
          return NavigationDecision.navigate;
        },
      ),
    )
    ..loadRequest(Uri.parse('http://14.99.211.60:9016/test-barcode-input.html'));

  void pasteValue(String valueBarCode) {
    webViewController.runJavaScriptReturningResult('document.getElementById("txtBarcode").value = "$valueBarCode";');
  }


  void showBarcodeScanner(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          contentPadding: EdgeInsets.zero,
          content: Container(
            width: 300,
            height: 400,
            child: MobileScanner(
              onDetect: (barcodeCapture) {
                final barcodes = barcodeCapture.barcodes;
                if (barcodes.isNotEmpty && barcodes.first.rawValue != null) {
                  Navigator.of(context).pop();
                  BlocProvider.of<HomeBloc>(context).add(ScanBarcode(barcodes.first.rawValue!));
                }
              },
            ),
          ),
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => HomeBloc(),
      child: MaterialApp(
        title: 'Flutter Demo',
        theme: ThemeData(primarySwatch: Colors.blue),
        home: Scaffold(
          appBar: AppBar(title: Text("Wrkplan Payroll POS")),
          body: Center(
            child: BlocBuilder<HomeBloc, HomeState>(
              builder: (context, state) {
                String barcode = 'Unknown';
                if (state is BarcodeScanned) {
                  barcode = state.barcode;
                  pasteValue(barcode);
                }
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      child: MaterialButton(
                        onPressed: () {
                          pasteValue('test');
                        },
                        child: Text('Click Now', style: TextStyle(color: Color.fromRGBO(0, 70, 164, 1.0))),
                      ),
                    ),
                    ElevatedButton(
                      onPressed: () {
                        showBarcodeScanner(context);
                      },
                      child: Text('Start barcode scan'),
                    ),
                    Text(barcode, style: TextStyle(color: Colors.black, fontSize: 14, fontWeight: FontWeight.bold)),
                    Expanded(child: WebViewWidget(controller: webViewController)),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
