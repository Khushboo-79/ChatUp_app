import 'dart:math';

import 'package:chat_app/pages/home.dart';
import 'package:chat_app/service/shared_pref.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:chat_app/service/database.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class signIn extends StatefulWidget{
  @override
  State<StatefulWidget> createState() {
    return _signInState();
  }

}

class _signInState extends State<signIn>{

  String email = "", password = "", name ="", pic = "", username = "", id ="";
  TextEditingController userMailController = new TextEditingController();
  TextEditingController userpasswordController = new TextEditingController();

  final _formkey = GlobalKey<FormState>();

  userLogin() async{
    try{
      await FirebaseAuth.instance.signInWithEmailAndPassword(email: email, password: password);

      QuerySnapshot querySnapshot = await databaseMethods().getUserbyEmail(email);

      name = "${querySnapshot.docs[0]["Name"]}";
      username = "${querySnapshot.docs[0]["username"]}";
      pic = "${querySnapshot.docs[0]["Photo"]}";
      id = querySnapshot.docs[0].id;

      await sharedPreferenceHelper().saveUserDisplayName(name);
      await sharedPreferenceHelper().saveUserName(username);
      await sharedPreferenceHelper().saveUserPic(pic);
      await sharedPreferenceHelper().saveUserId(id);

      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => home()));
    }
    on FirebaseAuthException catch(e){
      if(e.code == 'user-not-found'){
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: Colors.orangeAccent,
            content: Text('No user found for that Email', style: TextStyle(fontSize: 18, color: Colors.black),)));
      }
      else if(e.code == 'wrong-password'){
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          backgroundColor: Colors.orangeAccent,
            content: Text('Wrong password provided by the user', style: TextStyle(color: Colors.black, fontSize: 18),)));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        child: Stack(
          children: [
            Container(
              height: MediaQuery.of(context).size.height/4.0,
              width: MediaQuery.of(context).size.width,
              decoration: BoxDecoration(
                gradient: LinearGradient(colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight),
                borderRadius: BorderRadius.vertical(bottom: Radius.elliptical(MediaQuery.of(context).size.width, 105.0))
              ),
            ),
            Padding(
              padding: const EdgeInsets.only(top: 70),
              child: Column(
                children: [
                  Center(
                      child: Text('SignIn', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold),)
                  ),
                  Center(
                    child: Text('Login to your account', style: TextStyle(color: Color(0xFFbbb0ff), fontSize: 18, fontWeight: FontWeight.w500),),
                  ),
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                    child: Material(
                      elevation: 5,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 30, horizontal: 10),
                        height: MediaQuery.of(context).size.height/2,
                        width: MediaQuery.of(context).size.width,
                        decoration: BoxDecoration(
                          color: Colors.white, borderRadius: BorderRadius.circular(10)
                        ),
                        child: Form(
                          key: _formkey,
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('Email', style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w500),),
                              SizedBox(
                                height: 10,
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(width: 1, color: Colors.black38)
                                ),
                                child: TextFormField(
                                  controller: userMailController,
                                  validator: (value){
                                    if(value == null || value.isEmpty){
                                      return "Please enter E-mail";
                                    }
                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    prefixIcon: Icon(Icons.mail_outlined, color: Color(0xFF764ba2),)
                                  ),
                                ),
                              ),
                              SizedBox(
                                height: 20,
                              ),
                              Text('Password', style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w500),),
                              SizedBox(
                                height: 10,
                              ),
                              Container(
                                decoration: BoxDecoration(
                                  border: Border.all(width: 1, color: Colors.black38)
                                ),
                                child: TextFormField(
                                  controller: userpasswordController,
                                  validator: (value){
                                    if(value == null || value.isEmpty){
                                      return "Please enter Password";
                                    }
                                    return null;
                                  },
                                  decoration: InputDecoration(
                                    border: InputBorder.none,
                                    prefixIcon: Icon(Icons.password_outlined, color: Color(0xFF764ba2),)
                                  ),
                                  obscureText: true,
                                ),
                              ),
                              SizedBox(
                                height: 3,
                              ),
                              Container(
                                  alignment: Alignment.bottomRight,
                                  child: Text('Forgot Password ?', style: TextStyle(color: Colors.black, fontSize: 16),)
                              ),
                              SizedBox(
                                height: 25,
                              ),
                              GestureDetector(
                                onTap: (){
                                  if(_formkey.currentState!.validate()){
                                    setState(() {
                                      email = userMailController.text;
                                      password = userpasswordController.text;
                                    });
                                  }
                                  userLogin();
                                },
                                child: Center(
                                  child: Container(
                                    width: 120,
                                    child: Material(
                                      elevation: 5,
                                      borderRadius: BorderRadius.circular(10),
                                      child: Container(
                                          padding: EdgeInsets.all(10),
                                          decoration: BoxDecoration(
                                            color: Color(0xFF764ba2),
                                            borderRadius: BorderRadius.circular(10)
                                          ),
                                          child: Center(child: Text('SignIn', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),)),
                                        ),
                                      ),
                                    ),

                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: 40,
                  ),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text("Don't have an account? ", style: TextStyle(color: Colors.black, fontSize: 16),
                      ),
                      Text('SignUp now!', style: TextStyle(color: Color(0xFF764ba2), fontWeight: FontWeight.w500, fontSize: 16),)
                    ],
                  )
                ],
              ),
            )
          ],
        ),
      ),
    );
  }

}