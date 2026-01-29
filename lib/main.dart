import 'package:chat_app/pages/chatPage.dart';
import 'package:chat_app/pages/forgotPassword.dart';
import 'package:chat_app/pages/home.dart';
import 'package:chat_app/pages/signUp.dart';
import 'package:chat_app/pages/signin.dart';
import 'package:chat_app/service/auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

void main() async{

  WidgetsFlutterBinding.ensureInitialized();

  if(kIsWeb){
    await Firebase.initializeApp(options: const FirebaseOptions(
        apiKey: "AIzaSyByAT2-evinU8Z5oTvq-tTDC5JquBdCy-c",
        authDomain: "chatapp-da4ec.firebaseapp.com",
        projectId: "chatapp-da4ec",
        storageBucket: "chatapp-da4ec.firebasestorage.app",
        messagingSenderId: "355500236184",
        appId: "1:355500236184:web:4aa9ba3f8368c524219fed",
        measurementId: "G-MW5R3WTQNZ"));
  }
  else{
    await Firebase.initializeApp();
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Flutter Demo',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: .fromSeed(seedColor: Colors.deepPurple),
      ),
      home: FutureBuilder(
          future: AuthMethods().getcurrentUser(),
          builder: (context, AsyncSnapshot<dynamic> snapshot){
        if(snapshot.hasData){
          return home();
        }
        else{
          return signUp();
        }
      }),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          children: [
            const Text('You have pushed the button this many times:'),
          ],
        ),
      ),
    );
  }
}
