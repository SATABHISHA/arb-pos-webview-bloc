import 'package:arb_pos/services/networking.dart';

class LoginModel {
  Future<dynamic> getLoginDetails({var url}) async {
    /*latitude = location.latitude;
    longitude = location.longitude;*/ //---no more req

    // var urlValue = '$baseURL/login/$url'; //---commented on 30th Sept
    var urlValue = '$baseURL/login/$url'; //--dynamic base urlvalue(added on 30th Sept)
    // print('Url-=>$urlValue');
    // NetworkHelper networkHelper = NetworkHelper('$baseURL/login/$url');
    NetworkHelper networkHelper = NetworkHelper(urlValue);
    var loginData = await networkHelper.getData();

    // print('Data-=>$loginData');
    return loginData;
  }


  Future<dynamic> getLoginDetailsOnPost({required var record}) async {
    /*latitude = location.latitude;
    longitude = location.longitude;*/ //---no more req

    // var urlValue = '$baseURL/login/$url'; //---commented on 30th Sept
    var urlValue = '$baseURL/login'; //--dynamic base urlvalue(added on 30th Sept)
    // print('Url-=>$urlValue');
    // NetworkHelper networkHelper = NetworkHelper('$baseURL/login/$url');
    NetworkHelper networkHelper = NetworkHelper(urlValue);
    var loginData = await networkHelper.getDataOnPostMethod(record);

    print('Data-=>$loginData');
    return loginData;
  }

}
