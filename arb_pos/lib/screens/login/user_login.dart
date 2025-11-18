

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:arb_pos/widgets/constants.dart';
import 'package:arb_pos/widgets/rounded_button.dart';
import 'package:fluttertoast/fluttertoast.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../blocs/login_bloc.dart';
import '../../events/login_event.dart';
import '../../states/login_state.dart';
import 'package:arb_pos/screens/home/user_home.dart';
import 'package:arb_pos/screens/home/user_Dashboard.dart'; // HomeScreen



class UserLogin extends StatefulWidget {
  static String id = 'UserLogin';
  static var employeeJsonData;

  @override
  State<UserLogin> createState() => _UserLoginState();
}

class _UserLoginState extends State<UserLogin> {
  final TextEditingController _controller_corp_id = TextEditingController();
  final TextEditingController _controller_user_name = TextEditingController();
  final TextEditingController _controller_pwd = TextEditingController();
  bool _rememberMe = false;

  @override
  void initState() {
    super.initState();
    _loadSavedCredentials();
  }

  Future<void> _loadSavedCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _rememberMe = prefs.getBool('remember_me') ?? false;
      if (_rememberMe) {
        _controller_corp_id.text = prefs.getString('corp_id') ?? '';
        _controller_user_name.text = prefs.getString('username') ?? '';
        _controller_pwd.text = prefs.getString('password') ?? '';
      }
    });
  }

  Future<void> _saveCredentials() async {
    final prefs = await SharedPreferences.getInstance();
    if (_rememberMe) {
      await prefs.setBool('remember_me', true);
      await prefs.setString('corp_id', _controller_corp_id.text.trim());
      await prefs.setString('username', _controller_user_name.text.trim());
      await prefs.setString('password', _controller_pwd.text.trim());
    } else {
      await prefs.setBool('remember_me', false);
      await prefs.remove('corp_id');
      await prefs.remove('username');
      await prefs.remove('password');
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => LoginBloc(),
      child: WillPopScope(
        onWillPop: () async => false,
        child: Scaffold(
          body: Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topRight,
                end: Alignment.bottomLeft,
                colors: [
                  Color.fromRGBO(222, 235, 255, 1.0),
                  Color.fromRGBO(222, 235, 255, 1.0),
                  Color.fromRGBO(23, 42, 70, 1.0),
                ],
              ),
            ),
            child: Stack(
              children: [
                Center(
                  child: ListView(
                    shrinkWrap: true,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.center,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Padding(
                            padding: EdgeInsets.fromLTRB(0, 24, 0, 0),
                            child: Center(child: Image.asset('images/wrkplanlogo.png')),
                          ),
                          SizedBox(height: 15),
                          SizedBox(height: 0),
                          Padding(
                            padding: EdgeInsets.fromLTRB(20, 10, 20, 0),
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width > 600 ? 460 : double.infinity,
                              height: 50,
                              child: TextFormField(
                                controller: _controller_corp_id,
                                textAlign: TextAlign.left,
                                keyboardType: TextInputType.text,
                                style: TextStyle(color: Colors.white, fontFamily: 'Gilroy'),
                                decoration: kTextFieldDecorationForMFA.copyWith(
                                  fillColor: Color.fromRGBO(59, 86, 126, 1.0),
                                  hintText: 'CORPORATE ID',
                                  prefixIcon: Padding(
                                    padding: EdgeInsets.fromLTRB(0, 0, 10, 0),
                                    child: Container(
                                      width: 50,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(10.0),
                                          bottomLeft: Radius.circular(10.0),
                                        ),
                                        color: Color.fromRGBO(10, 25, 47, 1.0),
                                      ),
                                      child: Image.asset('images/corporateid.png'),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 15),
                          Padding(
                            padding: EdgeInsets.fromLTRB(20, 10, 20, 0),
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width > 600 ? 460 : double.infinity,
                              height: 40,
                              child: TextFormField(
                                controller: _controller_user_name,
                                textAlign: TextAlign.left,
                                keyboardType: TextInputType.text,
                                style: TextStyle(color: Colors.black, fontFamily: 'Gilroy'),
                                decoration: kTextFieldDecorationForMFA.copyWith(
                                  fillColor: Color.fromRGBO(59, 86, 126, 1.0),
                                  hintText: 'USER NAME',
                                  prefixIcon: Padding(
                                    padding: EdgeInsets.fromLTRB(0, 0, 10, 0),
                                    child: Container(
                                      width: 50,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(10.0),
                                          bottomLeft: Radius.circular(10.0),
                                        ),
                                        color: Color.fromRGBO(10, 25, 47, 1.0),
                                      ),
                                      child: Image.asset('images/userid.png'),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          SizedBox(height: 15),
                          Padding(
                            padding: EdgeInsets.fromLTRB(20, 10, 20, 0),
                            child: SizedBox(
                              width: MediaQuery.of(context).size.width > 600 ? 460 : double.infinity,
                              height: 40,
                              child: TextField(
                                controller: _controller_pwd,
                                textAlign: TextAlign.left,
                                keyboardType: TextInputType.visiblePassword,
                                obscureText: true,
                                maxLines: 1,
                                style: TextStyle(color: Colors.black, fontFamily: 'Gilroy'),
                                decoration: kTextFieldDecorationForMFA.copyWith(
                                  fillColor: Color.fromRGBO(59, 86, 126, 1.0),
                                  hintText: 'PASSWORD',
                                  prefixIcon: Padding(
                                    padding: EdgeInsets.fromLTRB(0, 0, 10, 0),
                                    child: Container(
                                      width: 50,
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.only(
                                          topLeft: Radius.circular(10.0),
                                          bottomLeft: Radius.circular(10.0),
                                        ),
                                        color: Color.fromRGBO(10, 25, 47, 1.0),
                                      ),
                                      child: Image.asset('images/password.png'),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                          ),
                          // SizedBox(height: 10),
 
                          SizedBox(height: 10),
                          BlocBuilder<LoginBloc, LoginState>(
                            builder: (context, state) {
                              if (state is LoginLoading) {
                                return Container(
                                  width: MediaQuery.of(context).size.width > 600 ? 460 : double.infinity,
                                  height: 80,
                                  child: Center(child: CircularProgressIndicator()),
                                );
                              } else {
                                return Container(
                                  width: MediaQuery.of(context).size.width > 600 ? 460 : double.infinity,
                                  height: 80,
                                  child: Padding(
                                    padding: MediaQuery.of(context).size.width > 600
                                        ? EdgeInsets.fromLTRB(0, 0, 0, 0)
                                        : EdgeInsets.fromLTRB(20, 0, 20, 0),
                                    child: RoundedButton(
                                      colour: Color.fromRGBO(10, 25, 47, 1.0),
                                      title: 'LOGIN  >',
                                      title_color: Color.fromRGBO(85, 213, 190, 1.0),
                                      onPressed: () async {
                                        final corpId = _controller_corp_id.text.trim();
                                        final userName = _controller_user_name.text.trim();
                                        final password = _controller_pwd.text.trim();
                                        if (corpId.isEmpty) {
                                          Fluttertoast.showToast(
                                            msg: "Please enter Corporate ID",
                                            toastLength: Toast.LENGTH_SHORT,
                                            gravity: ToastGravity.BOTTOM,
                                            backgroundColor: Colors.red,
                                            textColor: Colors.white,
                                            fontSize: 16.0,
                                          );
                                          return;
                                        }
                                        if (userName.isEmpty) {
                                          Fluttertoast.showToast(
                                            msg: "Please enter Username",
                                            toastLength: Toast.LENGTH_SHORT,
                                            gravity: ToastGravity.BOTTOM,
                                            backgroundColor: Colors.red,
                                            textColor: Colors.white,
                                            fontSize: 16.0,
                                          );
                                          return;
                                        }
                                        if (password.isEmpty) {
                                          Fluttertoast.showToast(
                                            msg: "Please enter Password",
                                            toastLength: Toast.LENGTH_SHORT,
                                            gravity: ToastGravity.BOTTOM,
                                            backgroundColor: Colors.red,
                                            textColor: Colors.white,
                                            fontSize: 16.0,
                                          );
                                          return;
                                        }
                                        await _saveCredentials();
                                        BlocProvider.of<LoginBloc>(context).add(
                                          LoginSubmitted(corpId, userName, password),
                                        );
                                      },
                                    ),
                                  ),
                                );
                              }
                            },
                          ),
                          BlocListener<LoginBloc, LoginState>(
                            listener: (context, state) {
                              if (state is LoginSuccess) {
                                Fluttertoast.showToast(
                                  msg: "Login successful",
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.BOTTOM,
                                  backgroundColor: Colors.greenAccent,
                                  textColor: Colors.white,
                                  fontSize: 16.0,
                                );
                                Navigator.pushNamed(context, HomeScreen.id);
                              } else if (state is LoginFailure) {
                                Fluttertoast.showToast(
                                  msg: state.error,
                                  toastLength: Toast.LENGTH_SHORT,
                                  gravity: ToastGravity.BOTTOM,
                                  backgroundColor: Colors.red,
                                  textColor: Colors.white,
                                  fontSize: 16.0,
                                );
                              }
                            },
                            child: SizedBox.shrink(),
                          ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(0, 10, 0, 20),
                            child: Center(
                              child: Row(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                                           Padding(
                            padding: EdgeInsets.symmetric(horizontal: 20),
                            child: Row(
                              children: [
                                Checkbox(
                                  value: _rememberMe,
                                  onChanged: (value) {
                                    setState(() {
                                      _rememberMe = value ?? false;
                                    });
                                  },
                                  activeColor: Color.fromRGBO(10, 25, 47, 1.0),
                                ),
                                GestureDetector(
                                  onTap: () {
                                    setState(() {
                                      _rememberMe = !_rememberMe;
                                    });
                                  },
                                  child: Text('Remember Me', style: TextStyle(color: Color.fromRGBO(0, 70, 164, 1.0), fontWeight: FontWeight.w600)),
                                ),
                              ],
                            ),
                          ),
                                  Text('New User?', style: TextStyle(color: Color.fromRGBO(0, 70, 164, 1.0))),
                                  MaterialButton(
                                    onPressed: () {},
                                    child: Text('Register Now', style: TextStyle(color: Color.fromRGBO(0, 70, 164, 1.0))),
                                  ),
                                ],
                              ),
                            ),
                          ),
                          Padding(
                            padding: EdgeInsets.fromLTRB(0, 0, 0, 20),
                            child: Center(
                              child: Text('Terms & Conditions | Privacy Policy', style: TextStyle(color: Color.fromRGBO(0, 70, 164, 1.0))),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
