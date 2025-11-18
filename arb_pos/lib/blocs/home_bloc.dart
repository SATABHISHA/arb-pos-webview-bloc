import 'package:flutter_bloc/flutter_bloc.dart';
import '../events/home_event.dart';
import '../states/home_state.dart';

class HomeBloc extends Bloc<HomeEvent, HomeState> {
  HomeBloc() : super(HomeInitial()) {
    on<ScanBarcode>((event, emit) async {
      emit(HomeLoading());
      // Simulate barcode scan
      await Future.delayed(Duration(seconds: 1));
      emit(BarcodeScanned(event.barcode));
    });
  }
}
