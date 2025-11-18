abstract class HomeState {}
class HomeInitial extends HomeState {}
class HomeLoading extends HomeState {}
class BarcodeScanned extends HomeState {
  final String barcode;
  BarcodeScanned(this.barcode);
}
