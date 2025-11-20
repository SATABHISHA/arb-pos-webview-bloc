
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../events/login_event.dart';
import '../states/login_state.dart';
import '../services/login.dart';
import 'dart:convert';


class LoginBloc extends Bloc<LoginEvent, LoginState> {
  final LoginModel loginModel = LoginModel();

  LoginBloc() : super(LoginInitial()) {
    on<LoginSubmitted>((event, emit) async {
      emit(LoginLoading());
      try {
        // Encode password to base64 as in original code
        List<int> bytes = utf8.encode(event.password);
        String base64PwdString = base64Encode(bytes);
        var record = {
          "corp_id": event.corpId,
          "username": event.username,
          "password": event.password,
        //   "password": base64PwdString
        };
        var loginDetails = await loginModel.getLoginDetailsOnPost(record: record);
        if (loginDetails['response'] != null && (loginDetails['response']['status'] == true || loginDetails['response']['status'] == "true")) {
          emit(LoginSuccess());
        } else {
          emit(LoginFailure('Incorrect Login'));
        }
      } catch (e) {
        emit(LoginFailure('Error during login: $e'));
      }
    });
  }
}
