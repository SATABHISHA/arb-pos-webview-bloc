import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../widgets/constants.dart';
import '../../home/user_Dashboard.dart';
import '../../../blocs/grn_bloc.dart';
import '../../../events/grn_event.dart';
import '../../../states/grn_state.dart';
import 'grn_custom_list.dart';
import '../grnDetail/grn_detail_list.dart';


class GrnList extends StatelessWidget {
  static String id = 'GrnList';
  static String grn_no = "", grn_date = "", item_name = "", item_details = "";
  static var grn_status;
  static var grn_id;

  final TextEditingController searchControllerOnPage = TextEditingController();

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => GrnBloc()..add(LoadGrnList()),
      child: WillPopScope(
        onWillPop: () async {
          Navigator.pushNamed(context, HomeScreen.id);
          return true;
        },
        child: Scaffold(
          appBar: AppBar(
            automaticallyImplyLeading: true,
            iconTheme: IconThemeData(color: Colors.white),
            backgroundColor: Color.fromRGBO(0, 89, 130, 1.0),
            title: Text('Item(s) to move IN Stock', style: TextStyle(color: Colors.white, fontSize: 22)),
          ),
          body: BlocBuilder<GrnBloc, GrnState>(
            builder: (context, state) {
              if (state is GrnLoading) {
                return Center(child: CircularProgressIndicator());
              } else if (state is GrnLoaded) {
                return Padding(
                  padding: EdgeInsets.fromLTRB(20, 30, 20, 30),
                  child: Container(
                    width: MediaQuery.of(context).size.width,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.all(Radius.circular(8.0)),
                      color: Color.fromRGBO(243, 243, 243, 1.0),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Padding(
                          padding: EdgeInsets.fromLTRB(20, 20, 20, 0),
                          child: Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('GRN List', style: TextStyle(color: Color.fromRGBO(155, 155, 155, 1.0), fontWeight: FontWeight.bold, fontSize: 18)),
                              Expanded(
                                child: Padding(
                                  padding: EdgeInsets.fromLTRB(10, 10, 10, 0),
                                  child: SizedBox(
                                    height: 50,
                                    child: Form(
                                      autovalidateMode: AutovalidateMode.always,
                                      child: TextFormField(
                                        controller: searchControllerOnPage,
                                        textAlign: TextAlign.left,
                                        style: TextStyle(color: Color.fromRGBO(155, 155, 155, 1.0), fontFamily: 'Gilroy'),
                                        decoration: kTextFieldDecorationForMFA.copyWith(
                                          fillColor: Color.fromRGBO(222, 222, 222, 1.0),
                                          hintText: 'Search by GRN No',
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                              MaterialButton(
                                onPressed: () {
                                  // Implement search logic with BLoC if needed
                                },
                                child: Text('View', style: TextStyle(color: Colors.black, fontSize: 14)),
                                color: Color.fromRGBO(252, 242, 204, 1.0),
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.fromLTRB(20, 10, 20, 20),
                            child: Container(
                              clipBehavior: Clip.hardEdge,
                              decoration: BoxDecoration(
                                border: Border.all(color: Color.fromRGBO(243, 243, 243, 1.0), width: 1),
                                borderRadius: BorderRadius.all(Radius.circular(10)),
                              ),
                              child: ClipRRect(
                                borderRadius: BorderRadius.all(Radius.circular(10)),
                                child: ListView(
                                  scrollDirection: Axis.vertical,
                                  physics: AlwaysScrollableScrollPhysics(),
                                  children: state.grnItems.map<Widget>((item) {
                                    // You may need to convert your GRN item to GrnListTile or similar widget
                                    return GrnListTile(
                                      text_size: 13.0,
                                      customFontWeight: FontWeight.normal,
                                      customGrnNoTextColor: Color.fromRGBO(151, 151, 151, 1.0),
                                      customGrnDateTextColor: Color.fromRGBO(151, 151, 151, 1.0),
                                      isStatusContainerVisible: true,
                                      customStatusTextColor: Colors.white,
                                      isDelimeterVisible: true,
                                      customColor: Color.fromRGBO(255, 255, 255, 1.0),
                                      grn_no: item['grn_no'] ?? '',
                                      grn_date: item['grn_date'] ?? '',
                                      grn_status: item['status'] == 2 ? 'Pending' : 'Completed',
                                      isBorderLineVisible: true,
                                      onPressed: () {
                                        GrnList.grn_no = item['grn_no'];
                                        GrnList.grn_date = item['grn_date'];
                                        GrnList.grn_id = item['grn_id'];
                                        GrnList.grn_status = item['status'];
                                        Navigator.pushNamed(context, GrnDetailList.id);
                                      },
                                      isTapEnabled: true,
                                    );
                                  }).toList(),
                                  padding: EdgeInsets.zero,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                );
              } else if (state is GrnError) {
                return Center(child: Text('Error: ${state.error}'));
              } else {
                return Center(child: Text('No data'));
              }
            },
          ),
        ),
      ),
    );
  }
}
