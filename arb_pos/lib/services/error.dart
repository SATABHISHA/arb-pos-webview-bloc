

import 'networking.dart';

class ErrorModel {
  Future<dynamic> getErrorDetailsOnPost({required var record}) async {
    /*latitude = location.latitude;
    longitude = location.longitude;*/ //---no more req

    // var urlValue = '$baseURL/login/$url'; //---commented on 30th Sept
    var urlValue = 'http://192.168.14.175:9008/api/crash_report/save'; //--dynamic base urlvalue(added on 30th Sept)
    // print('Url-=>$urlValue');
    // NetworkHelper networkHelper = NetworkHelper('$baseURL/login/$url');
    NetworkHelper networkHelper = NetworkHelper(urlValue);
    var errorResponseData = await networkHelper.getDataOnPostMethod(record);

    print('ErrorDataResponse-=>$errorResponseData');
    return errorResponseData;
  }
}