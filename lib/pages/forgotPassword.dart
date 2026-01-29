import 'package:chat_app/pages/signUp.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

class forgotPassword extends StatefulWidget{
  @override
  State<StatefulWidget> createState() {
    return _forgotPasswordState();
  }

}

class _forgotPasswordState extends State<forgotPassword>{

  String email = "";
  final _formkey = GlobalKey<FormState>();

  TextEditingController usermailController = new TextEditingController();

  resetPassword() async{
    try{
      await FirebaseAuth.instance.sendPasswordResetEmail(email: email);
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("Password Reset Email has been sent", style: TextStyle(fontSize: 18),)));
    }
    on FirebaseAuthException catch(e){
      if(e.code == "user-not-found"){
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text("No user found for that Email", style: TextStyle(fontSize: 18),)));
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
                      child: Text('Password Recovery', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold),)
                  ),
                  Center(
                    child: Text('Enter your E-mail', style: TextStyle(color: Color(0xFFbbb0ff), fontSize: 18, fontWeight: FontWeight.w500),),
                  ),
                  Container(
                    margin: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                    child: Material(
                      elevation: 5,
                      borderRadius: BorderRadius.circular(10),
                      child: Container(
                        padding: EdgeInsets.symmetric(vertical: 50, horizontal: 10),
                        height: MediaQuery.of(context).size.height/3,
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
                                  controller: usermailController,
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
                                height: 50,
                              ),
                              GestureDetector(
                                onTap: (){
                                  if(_formkey.currentState!.validate()){
                                    setState(() {
                                      email = usermailController.text;
                                    });
                                    resetPassword();
                                  }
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
                                        child: Center(child: Text('Send Email', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),)),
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
                      GestureDetector(
                        onTap: (){
                          Navigator.push(context, MaterialPageRoute(builder: (context) => signUp()));
                        },
                          child: Text('SignUp now!', style: TextStyle(color: Color(0xFF764ba2), fontWeight: FontWeight.w500, fontSize: 16),))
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