
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../events/stockout_event.dart';
import '../states/stockout_state.dart';
import '../services/grn.dart';


class StockoutBloc extends Bloc<StockoutEvent, StockoutState> {
  final GrnModel grnModel = GrnModel();

  StockoutBloc() : super(StockoutInitial()) {
    on<LoadStockoutList>((event, emit) async {
      emit(StockoutLoading());
      try {
        var grnDetails = {
          // Add required parameters for GRN details API
          "corp_id": 'wrkplan-us',
          "branch_id": 2,
          // Add more if needed
        };
        var grnDetailsData = await grnModel.getGrnDetailListOnPost(grnDetails: grnDetails);
        if (grnDetailsData['grn_item_list'] != null) {
          emit(StockoutLoaded(grnDetailsData['grn_item_list']));
        } else {
          emit(StockoutError('No stockout data found'));
        }
      } catch (e) {
        emit(StockoutError('Error fetching stockout list: $e'));
      }
    });
  }
}
