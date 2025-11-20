abstract class HomeEvent {}
class ScanBarcode extends HomeEvent {
  final String barcode;
  ScanBarcode(this.barcode);
}
