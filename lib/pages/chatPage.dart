import 'package:chat_app/pages/home.dart';
import 'package:chat_app/service/database.dart';
import 'package:chat_app/service/shared_pref.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:random_string/random_string.dart';



class chatPage extends StatefulWidget{

  String name, profileurl, username;

  chatPage({required this.name, required this.profileurl, required this.username});

  @override
  State<StatefulWidget> createState() {
    return _chatPageState();
  }
}

class _chatPageState extends State<chatPage>{

  TextEditingController messagecontroller = new TextEditingController();
  String? myUserName, myProfilePic, myName, myEmail, messageId, chatRoomId;
  Stream? messageStream;

  getthesharedpref() async{
    myUserName = await sharedPreferenceHelper().getUserName();
    myProfilePic = await sharedPreferenceHelper().getUserPic();
    myName = await sharedPreferenceHelper().getUserDisplayName();
    myEmail = await sharedPreferenceHelper().getUserEmail();

    chatRoomId = getChatRoomIdbyUsername(widget.username, myUserName!);

    setState(() {

    });
  }


  ontheload() async {
    myUserName = await sharedPreferenceHelper().getUserName();

    chatRoomId = getChatRoomIdbyUsername(
        myUserName!, widget.username);

    // 🔥 YAHI PE RESET HOGA
    await databaseMethods()
        .resetUnreadCount(chatRoomId!, myUserName!);

    messageStream = await databaseMethods()
        .getChatRoomMessages(chatRoomId!);

    setState(() {});
  }



/*  ontheload() async{
    await getthesharedpref();
    await getAndSetMessages();
    databaseMethods().resetUnreadCount(chatRoomId!, myUserName!);
    setState(() {

    });
  }
*/
  @override
  void initState() {
    // TODO: implement initState
    super.initState();
    ontheload();
  }


  String getChatRoomIdbyUsername(String a, String b) {
    if (a.compareTo(b) > 0) {
      return "$b\_$a";
    } else {
      return "$a\_$b";
    }
  }


  /*getChatRoomIdbyUsername(String a, String b){
    if(a.substring(0, 1).codeUnitAt(0) > b.substring(0, 1).codeUnitAt(0)){
      return "$b\_$a";
    }
    else{
      return "$a\_$b";
    }
  }
*/
  Widget chatMessageTile(String message, bool sendByMe){
    return Row(
      mainAxisAlignment: sendByMe?MainAxisAlignment.end:MainAxisAlignment.start,
      children: [
        Flexible(
          child: Container(
            padding: EdgeInsets.all(16),
            margin: EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(topLeft: Radius.circular(24), bottomRight: sendByMe? Radius.circular(0) : Radius.circular(24), topRight: Radius.circular(24), bottomLeft: sendByMe? Radius.circular(24) : Radius.circular(0)),
              color: sendByMe ? Color(0xffd2d2da) : Color(0xffcacaef)
            ),
            child: Text(message, style: TextStyle(color: Colors.black, fontSize: 18, fontWeight: FontWeight.w500),),
          ),
        )
      ],
    );
  }

  Widget chatMessage(){
    return StreamBuilder<QuerySnapshot>(
      stream: messageStream as Stream<QuerySnapshot>?,
      builder: (context, snapshot){

        if(snapshot.connectionState == ConnectionState.waiting){
          return Center(child: CircularProgressIndicator());
        }

        if(!snapshot.hasData || snapshot.data == null){
          return Center(child: Text("No messages"));
        }

        return ListView.builder(
          padding: EdgeInsets.only(bottom: 90, top: 130),
          itemCount: snapshot.data!.docs.length,
          reverse: true,
          itemBuilder: (context, index){
            var ds = snapshot.data!.docs[index];
            return chatMessageTile(
              ds["message"],
              myUserName == ds["sendBy"],
            );
          },
        );
      },
    );
  }



  /*Widget chatMessage(){
    return StreamBuilder(
        stream: messageStream,
        builder: (context, AsyncSnapshot snapshot){
          return snapshot.hasData? ListView.builder(
              padding: EdgeInsets.only(bottom: 90, top: 130),
              itemCount: snapshot.data.docs.length,
              reverse: true,
              itemBuilder: (context, index){
                DocumentSnapshot ds = snapshot.data.docs[index];
                return chatMessageTile(ds["message"], myUserName == ds["sendBy"]);
              })
              : Center(
            child: CircularProgressIndicator(),
          );
        });
  }
*/
  addMessage(bool sendClicked){
    if(messagecontroller.text != ""){
      String message = messagecontroller.text;
      messagecontroller.text = "";

      DateTime now = DateTime.now();
      String formattedDate = DateFormat('h:mma').format(now);
      Map<String, dynamic>messageInfoMap = {
        "message" : message,
        "sendBy" : myUserName,
        "ts" : formattedDate,
        "time" : FieldValue.serverTimestamp(),
        "imgUrl" : myProfilePic
      };
      messageId ??= randomAlphaNumeric(10);

      databaseMethods().addMessage(chatRoomId!, messageId!, messageInfoMap).then((value) {
        Map<String, dynamic> lastMessageInfoMap = {
          "lastMessage" : message,
          "lastMessageSendTs" : formattedDate,
          "time" : FieldValue.serverTimestamp(),
          "lastMessageSendBy" : myUserName,
        };

        databaseMethods().updateLastMessageSend(chatRoomId!, {
          "lastMessage": message,
          "lastMessageSendTs": formattedDate,
          "time": FieldValue.serverTimestamp(),
          "lastMessageSendBy": myUserName,
          "unread_${widget.username}": FieldValue.increment(1),
        });
        if(sendClicked){
          messageId = null;
        }
      });
    }
  }

  getAndSetMessages() async{
    messageStream = await databaseMethods().getChatRoomMessages(chatRoomId);
    setState(() {

    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xff553370),
      body: Container(
        padding: EdgeInsets.only(top: 60),
        child: Stack(
          children: [
            Container(
              margin: EdgeInsets.only(top: 50),
              width: MediaQuery.of(context).size.width,
                height: MediaQuery.of(context).size.height/1.12,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(30), topRight: Radius.circular(30))
                ),
                child: chatMessage()),
            Padding(
              padding: const EdgeInsets.only(left: 10),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: (){
                      Navigator.pushReplacement(context, MaterialPageRoute(builder: (context) => home()));
                    },
                      child: Icon(Icons.arrow_back_ios_new_outlined, color: Color(0xffc199cd),)),
                  SizedBox(
                    width: 110,
                  ),
                  Text(widget.name,
                    style: TextStyle(color: Color(0xffc199cd), fontSize: 22, fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ),


                  Container(
                    margin: EdgeInsets.only(left: 20, right: 20, bottom: 20),
                    alignment: Alignment.bottomCenter,
                    child: Material(
                      elevation: 5,
                      borderRadius: BorderRadius.circular(30),
                      child: Container(
                        padding: EdgeInsets.all(10),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(30)
                        ),
                        child: TextField(
                                controller: messagecontroller,
                                decoration: InputDecoration(
                                  border: InputBorder.none,
                                  hintText: 'Type a message...',
                                  hintStyle: TextStyle(color: Colors.black45),
                                  suffixIcon: GestureDetector(
                                    onTap: (){
                                      addMessage(true);
                                    },
                                      child: Icon(Icons.send_rounded))
                                ),
                              ),
                            ),


                        ),
                      ),


                ],
              ),
            )


    );
  }

}