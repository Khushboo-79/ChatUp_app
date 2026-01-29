import 'package:chat_app/pages/chatPage.dart';
import 'package:chat_app/service/database.dart';
import 'package:chat_app/service/shared_pref.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class home extends StatefulWidget{
  @override
  State<StatefulWidget> createState() {
    return _homeState();
  }

}

class _homeState extends State<home>{

  bool search = false;

  String? myName, myProfilePic, myUserName, myEmail;
  Stream? chatRoomsStream;

  getthesharedperf() async{
    myName = await sharedPreferenceHelper().getUserDisplayName();
    myProfilePic = await sharedPreferenceHelper().getUserPic();
    myUserName = await sharedPreferenceHelper().getUserName();
    myEmail = await sharedPreferenceHelper().getUserEmail();
    setState(() {

    });
  }

  ontheload() async{
    await getthesharedperf();
    chatRoomsStream = await databaseMethods().getChatRooms();
    setState(() {

    });
  }

  Widget ChatRoomList(){
    return StreamBuilder(
        stream: chatRoomsStream,
        builder: (context, AsyncSnapshot snapshot){
          return snapshot.hasData? ListView.separated(
            padding: EdgeInsets.only(top: 10),
              itemCount: snapshot.data.docs.length,
              separatorBuilder: (context, index) => Divider(
                height: 1,
                color: Colors.grey.shade300,
              ),
              //shrinkWrap: true,
              itemBuilder: (context, index){
            DocumentSnapshot ds= snapshot.data.docs[index];
            return ChatRoomListTile(
              chatRoomId: ds.id,
              lastMessage: ds["lastMessage"],
              myUsername: myUserName!,
              time: ds["lastMessageSendTs"],
              unreadCount: ds.data().toString().contains("unread_${myUserName}")
                    ? ds["unread_${myUserName}"]
                    : 0,

            );

              })
              : Center(
            child: CircularProgressIndicator(),
          );
        });
  }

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


  /* getChatRoomIdbyUsername(String a, String b){
    if(a.substring(0, 1).codeUnitAt(0) > b.substring(0, 1).codeUnitAt(0)){
      return "$b\_$a";
    }
    else{
      return "$a\_$b";
    }
  }
*/
  var queryResultSet = [];
  var tempSearchStore = [];

  initiateSearch(value){
    if(value.length == 0){
      setState(() {
        queryResultSet = [];
        tempSearchStore = [];
      });
    }
    setState(() {
      search = true;
    });
    var capitalizedValue = value.substring(0,1).toUpperCase()+value.substring(1);
    if(queryResultSet.isEmpty && value.length == 1){
      databaseMethods().Search(value).then((QuerySnapshot docs){
        for(int i=0; i<docs.docs.length; ++i){
          queryResultSet.add(docs.docs[i].data());
        }
        setState(() {
          tempSearchStore = queryResultSet;
        });
      });
    }
    else{
      tempSearchStore = [];
      queryResultSet.forEach((element){
        if(element['username'].startsWith(capitalizedValue)){
          setState(() {
            tempSearchStore.add(element);
          });
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Color(0xff553370),
      body: Container(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 20, right: 20, top: 50, bottom: 20),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  search ? Expanded(child: TextField(
                    onChanged: (value){
                      initiateSearch(value);
                    },
                    decoration: InputDecoration(
                      border: InputBorder.none,
                      hintText: 'Search User',
                      hintStyle: TextStyle(color: Colors.black, fontSize: 20, fontWeight: FontWeight.w500)
                    ),
                    style: TextStyle(color: Color(0xffc199cd), fontSize: 18, fontWeight: FontWeight.w500),
                  ))
                  : Text('ChatUp', style: TextStyle(color: Color(0xffc199cd), fontSize: 22, fontWeight: FontWeight.bold),
                  ),
                  GestureDetector(
                    onTap: (){
                      search = true;
                      setState(() {

                      });
                    },
                    child: Container(
                      padding: EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: Color(0xFF3a2144),
                        borderRadius: BorderRadius.circular(20)
                      ),
                        child: search ? GestureDetector(
                          onTap: (){
                            search = false;
                            setState(() {

                            });
                          },
                            child: Icon(Icons.close, color: Color(0xffc199cd))) : Icon(Icons.search, color: Color(0xffc199cd),)
                    ),
                  )
                ],
              ),
            ),
            Expanded(
              child: Container(
                padding: EdgeInsets.symmetric(vertical: 30, horizontal: 20),
                //height: search ? MediaQuery.of(context).size.height/1.19 : MediaQuery.of(context).size.height/1.14,
                width: MediaQuery.of(context).size.width,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.only(topLeft: Radius.circular(20), topRight: Radius.circular(20))
                ),
                child:
                    search ? ListView(
                      padding: EdgeInsets.symmetric(horizontal: 10),
                      // primary: false,
                      // shrinkWrap: true,
                      children: tempSearchStore.map((element){
                        return buildResultCard(element);
                      }).toList()
                    )
                    : ChatRoomList()

                      ),
                    ),

      ]))
     );

  }

  Widget buildResultCard(data){
    return GestureDetector(
      onTap: () async{
        search = false;
        setState(() {

        });
        var chatRoomId = getChatRoomIdbyUsername(myUserName!, data["username"]);
        Map<String, dynamic>chatRoomInfoMap = {
          "users" : [myUserName, data["username"]],
        };

        await databaseMethods().createChatRoom(chatRoomId, chatRoomInfoMap);
        
        Navigator.push(context, MaterialPageRoute(builder: (context) => chatPage(name: data["Name"], profileurl: data["Photo"], username: data["username"])));
      },
      child: Container(
        margin: EdgeInsets.symmetric(vertical: 8),
        child: Material(
          elevation: 5,
          borderRadius: BorderRadius.circular(10),
          child: Container(
            padding: EdgeInsets.all(18),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(10)
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(60),
                    child: Image.network(data["Photo"], height: 70, width: 70, fit: BoxFit.cover, errorBuilder: (context, error, stackTrace) {
                      return Image.asset(
                        "images/user.png",
                        height: 70,
                        width: 70,
                        fit: BoxFit.cover,
                      );
                    },)),
                SizedBox(
                  width: 10,
                ),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(data["Name"], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.black, fontWeight: FontWeight.bold, fontSize: 18),
                      ),
                      SizedBox(
                        height: 10,
                      ),
                      Text(data["username"], maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(color: Colors.black, fontWeight: FontWeight.w500, fontSize: 15),)
                    ],
                  ),
                )
              ],
            ),
          ),
        ),
      ),
    );
  }

}



class ChatRoomListTile extends StatefulWidget{

  final String lastMessage, chatRoomId, myUsername, time;
  final int unreadCount;

  ChatRoomListTile({
    required this.chatRoomId,
    required this.lastMessage,
    required this.myUsername,
    required this.time,
    required this.unreadCount,
  });


  @override
  State<StatefulWidget> createState() {
    return _ChatRoomListTile();
  }

}

class _ChatRoomListTile extends State<ChatRoomListTile>{

  String profilePicUrl = "", name = "", username = "", id = "";

  getthisUserInfo() async{
    username = widget.chatRoomId.replaceAll("_", "").replaceAll(widget.myUsername, "");
    QuerySnapshot querySnapshot = await databaseMethods().getUserInfo(username.toUpperCase());
    name = "${querySnapshot.docs[0]["Name"]}";
    profilePicUrl = "${querySnapshot.docs[0]["Photo"]}";
    id = "${querySnapshot.docs[0]["Id"]}";
    setState(() {

    });
  }

  @override
  void initState() {
    getthisUserInfo();
    super.initState();
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        child: GestureDetector(
          onTap: (){
            Navigator.push(context,
                MaterialPageRoute(
                    builder: (context) => chatPage(name: name,
                        profileurl: profilePicUrl, username: username)));
          },
          child: Card(
            elevation: 2,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(14),
            ),
                child: Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              profilePicUrl == "" ? CircularProgressIndicator() :
              ClipRRect(
                borderRadius: BorderRadius.circular(60),
                child: Image.network(profilePicUrl, height: 70, width: 70, fit: BoxFit.cover, errorBuilder: (context, error, stackTree){
                  return Image.asset("images/user.png", height: 70, width: 70, fit: BoxFit.cover,);
                },),
              ),
              SizedBox(
                width: 20,
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SizedBox(
                      height: 10,
                    ),
                    Text(name,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(color: Colors.black, fontSize: 22, fontWeight: FontWeight.w500),),

                    Container(
                      //width: MediaQuery.of(context).size.width/2,
                        child: Text(widget.lastMessage,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(color: Colors.black45, fontSize: 20, fontWeight: FontWeight.w500),))
                  ],
                ),
              ),
              SizedBox(width: 8),
              Column(
                children: [
                  Text(
                    widget.time,
                    style: TextStyle(color: Colors.black45, fontSize: 12),
                  ),
                  SizedBox(height: 6),

                  if (widget.unreadCount > 0)
                    Container(
                      padding: EdgeInsets.all(6),
                      decoration: BoxDecoration(
                        color: Color(0xff553370),
                        shape: BoxShape.circle,
                      ),
                      child: Text(
                        widget.unreadCount.toString(),
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                ],
              )

            ],
          ),
                ),
              ),
        ));
  }

}