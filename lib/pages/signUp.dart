import 'package:chat_app/pages/home.dart';
import 'package:chat_app/service/database.dart';
import 'package:chat_app/service/shared_pref.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:random_string/random_string.dart';


class signUp extends StatefulWidget{
  @override
  State<StatefulWidget> createState() {
    return _signUpState();
  }

}

class _signUpState extends State<signUp>{

  String email = '', password = '', name = '', confirmPassword = '';
  TextEditingController mailController = new TextEditingController();
  TextEditingController passwordController = new TextEditingController();
  TextEditingController nameController = new TextEditingController();
  TextEditingController confirmPasswordController = new TextEditingController();

  final _formKey = GlobalKey<FormState>();

  registration() async{
    if(password != null && password == confirmPassword){
      try{
        UserCredential userCredential =
        await FirebaseAuth.instance.createUserWithEmailAndPassword(
          email: email,
          password: password,
        );

        String Id = randomAlphaNumeric(10);
        String user = mailController.text.replaceAll("@gmail.com", "");
        String updateusername = user.replaceFirst(user[0], user[0].toUpperCase());
        String firstletter = user.substring(0,1).toUpperCase();

        Map<String, dynamic>userInfoMap = {
          "Name" : nameController.text,
          "E-mail" : mailController.text,
          "username" : updateusername.toUpperCase(),
          "SearchKey" : firstletter,
          "Id" : Id,
          "Photo" : "https://www.google.com/search?sca_esv=f845591e1947aef4&sxsrf=ANbL-n6kkB0Hom_Pb1auhm5SuuXohNY5Kg:1769589903140&udm=2&fbs=ADc_l-aN0CWEZBOHjofHoaMMDiKpaEWjvZ2Py1XXV8d8KvlI3p-ML-906rRL_m6h4jR-tdCeKIwp94h-QiJ4lJfObsqU79yRFgWBtc5FGpXu1cRl7WMsuLbm9eXF2miyzQA_QJ-KLUyb79IO5IlA-PPacG7YkvHaSyBe-dy6hthtWjStMQiZ2RD9OtPsgS3IsqZY70yeSJQNP8JwOLf8cwuCDIzkjkYbxQ&q=user+image&sa=X&ved=2ahUKEwiEocyM7K2SAxWdm68BHbi7KeEQtKgLegQIFBAB&biw=1536&bih=695&dpr=1.25&aic=0#sv=CAMSVhoyKhBlLVNCVWxnbDJGV0ZGcFFNMg5TQlVsZ2wyRldGRnBRTToOd0V6UHN0cFRnUTVWb00gBCocCgZtb3NhaWMSEGUtU0JVbGdsMkZXRkZwUU0YADABGAcgtqSG3w8wAkoKCAEQAhgCIAIoAg"
        };

        await databaseMethods().addUserDetails(userInfoMap, Id);
        await sharedPreferenceHelper().saveUserId(Id);
        await sharedPreferenceHelper().saveUserDisplayName(nameController.text);
        await sharedPreferenceHelper().saveUserEmail(mailController.text);
        await sharedPreferenceHelper().saveUserPic("https://www.google.com/search?sca_esv=f845591e1947aef4&sxsrf=ANbL-n6kkB0Hom_Pb1auhm5SuuXohNY5Kg:1769589903140&udm=2&fbs=ADc_l-aN0CWEZBOHjofHoaMMDiKpaEWjvZ2Py1XXV8d8KvlI3p-ML-906rRL_m6h4jR-tdCeKIwp94h-QiJ4lJfObsqU79yRFgWBtc5FGpXu1cRl7WMsuLbm9eXF2miyzQA_QJ-KLUyb79IO5IlA-PPacG7YkvHaSyBe-dy6hthtWjStMQiZ2RD9OtPsgS3IsqZY70yeSJQNP8JwOLf8cwuCDIzkjkYbxQ&q=user+image&sa=X&ved=2ahUKEwiEocyM7K2SAxWdm68BHbi7KeEQtKgLegQIFBAB&biw=1536&bih=695&dpr=1.25&aic=0#sv=CAMSVhoyKhBlLVNCVWxnbDJGV0ZGcFFNMg5TQlVsZ2wyRldGRnBRTToOd0V6UHN0cFRnUTVWb00gBCocCgZtb3NhaWMSEGUtU0JVbGdsMkZXRkZwUU0YADABGAcgtqSG3w8wAkoKCAEQAhgCIAIoAg");
        await sharedPreferenceHelper().saveUserName(updateusername.toUpperCase());

        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            content: Text("Registered Successfully", style: TextStyle(fontSize: 20),)));
        Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => home()));
      }
      on FirebaseAuthException catch(e){
        if(e.code == 'weak-password'){
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            backgroundColor: Colors.orangeAccent,
              content: Text("Password Provided is too Weak", style: TextStyle(fontSize: 18),
          )));
        }
        else if(e.code == 'email-already-in-use'){
          ScaffoldMessenger.of(context).showSnackBar(SnackBar(
            backgroundColor: Colors.orangeAccent,
              content: Text("Account Already Exists", style: TextStyle(fontSize: 18),
          )));
        }
      }
    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      resizeToAvoidBottomInset: true,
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
              child: SingleChildScrollView(
                padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
                child: Column(
                  children: [
                    Center(
                        child: Text('SignUp', style: TextStyle(color: Colors.white, fontSize: 25, fontWeight: FontWeight.bold),)
                    ),
                    Center(
                      child: Text('Create a new Account', style: TextStyle(color: Color(0xFFbbb0ff), fontSize: 18, fontWeight: FontWeight.w500),),
                    ),
                    Container(
                      margin: EdgeInsets.symmetric(vertical: 20, horizontal: 20),
                      child: Material(
                        elevation: 5,
                        borderRadius: BorderRadius.circular(10),
                        child: Container(
                          padding: EdgeInsets.symmetric(vertical: 30, horizontal: 10),
                          //height: MediaQuery.of(context).size.height/1.6,
                          width: MediaQuery.of(context).size.width,
                          decoration: BoxDecoration(
                              color: Colors.white, borderRadius: BorderRadius.circular(10)
                          ),
                          child: Form(
                            key: _formKey,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Name',  style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w500),),
                                SizedBox(
                                  height: 5,
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(width: 1, color: Colors.black38)
                                  ),
                                  child: TextFormField(
                                    controller: nameController,
                                    validator: (value){
                                      if(value == null || value.isEmpty){
                                        return "Please enter Name";
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      border: InputBorder.none,
                                      prefixIcon: Icon(Icons.person, color: Color(0xFF764ba2),)
                                    ),
                                  ),
                                ),
                                SizedBox(
                                  height: 20,
                                ),
                                Text('Email', style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w500),),
                                SizedBox(
                                  height: 5,
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                      border: Border.all(width: 1, color: Colors.black38)
                                  ),
                                  child: TextFormField(
                                    controller: mailController,
                                    validator: (value){
                                      if(value == null || value.isEmpty){
                                        return 'Please Enter E-mail';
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
                                  height: 5,
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                      border: Border.all(width: 1, color: Colors.black38)
                                  ),
                                  child: TextFormField(
                                    controller: passwordController,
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
                                  height: 20,
                                ),
                                Text('Confirm Password', style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w500),),
                                SizedBox(
                                  height: 5,
                                ),
                                Container(
                                  decoration: BoxDecoration(
                                    border: Border.all(width: 1, color: Colors.black38)
                                  ),
                                  child: TextFormField(
                                    controller: confirmPasswordController,
                                    validator: (value){
                                      if(value == null || value.isEmpty){
                                        return "Please enter Confirm Password";
                                      }
                                      return null;
                                    },
                                    decoration: InputDecoration(
                                      border: InputBorder.none,
                                      prefixIcon: Icon(Icons.password_rounded, color: Color(0xFF764ba2),)
                                    ),
                                    obscureText: true,
                                  ),
                                ),
                                SizedBox(
                                  height: 50,
                                ),
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.center,
                                  children: [
                                    Text("Don't have an account? ", style: TextStyle(color: Colors.black, fontSize: 16),
                                    ),
                                    Text('SignUp now!', style: TextStyle(color: Color(0xFF764ba2), fontWeight: FontWeight.w500, fontSize: 16),
                                    ),


                                  ],


                                )
                              ],
                            ),

                          ),


                        ),
                      ),
                    ),
                    SizedBox(
                      height: 10,
                    ),
                    GestureDetector(
                      onTap: (){
                        if(_formKey.currentState!.validate()){
                          setState(() {
                            email = mailController.text;
                            name = nameController.text;
                            password = passwordController.text;
                            confirmPassword = confirmPasswordController.text;
                          });
                        }
                        registration();
                      },
                      child: Center(
                        child: Container(
                          margin: EdgeInsets.symmetric(horizontal: 20),
                          width: MediaQuery.of(context).size.width,
                          child: Material(
                            elevation: 5,
                            borderRadius: BorderRadius.circular(10),
                            child: Container(
                              padding: EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                  color: Color(0xFF764ba2),
                                  borderRadius: BorderRadius.circular(10)
                              ),
                              child: Center(child: Text('SignUp', style: TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.bold),)),
                            ),
                          ),
                        ),
                
                      ),
                    ),
                  ],
                ),
              ),
            )
          ],
        ),
      ),
    );
  }

}