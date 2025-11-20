import 'networking.dart';

class GrnModel{
  Future<dynamic> getGrnListOnPost({required var record}) async {

    var urlValue = '$baseURL/grn-storage-pending-list';
    // print('Url-=>$urlValue');
    NetworkHelper networkHelper = NetworkHelper(urlValue);
    var grnData = await networkHelper.getDataOnPostMethod(record);

    print('GrnData-=>$grnData');
    return grnData;
  }

  Future<dynamic> getGrnDetailListOnPost({required var grnDetails}) async{
    var urlValue = '$baseURL/grn-item-list';
    NetworkHelper networkHelper = NetworkHelper(urlValue);
    var grnDetailsData = await networkHelper.getDataOnPostMethod(grnDetails);

    print('GrnDetailsData-=>$grnDetailsData');
    return grnDetailsData;

  }
}