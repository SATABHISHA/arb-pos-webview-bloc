
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../events/grn_event.dart';
import '../states/grn_state.dart';
import '../services/grn.dart';


class GrnBloc extends Bloc<GrnEvent, GrnState> {
  final GrnModel grnModel = GrnModel();

  GrnBloc() : super(GrnInitial()) {
    on<LoadGrnList>((event, emit) async {
      emit(GrnLoading());
      try {
        var record = {
          "corp_id": 'wrkplan-us',
          "branch_id": 2,
          "search_text": '',
          "rows_per_page": 8,
          "page_no": 1
        };
        var grnData = await grnModel.getGrnListOnPost(record: record);
        if (grnData['grn_list'] != null) {
          emit(GrnLoaded(grnData['grn_list']));
        } else {
          emit(GrnError('No GRN data found'));
        }
      } catch (e) {
        emit(GrnError('Error fetching GRN list: $e'));
      }
    });
  }
}
