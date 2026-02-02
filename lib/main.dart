import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';

void main() async {
  // 1. ตรวจสอบการเชื่อมต่อกับ Flutter Engine
  WidgetsFlutterBinding.ensureInitialized();

  // 2. Initialize Firebase ให้เรียบร้อยก่อนรัน App
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false, // ปิดแถบ Debug มุมขวา
      title: 'Flutter Firebase Demo',
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.orange,
          primary: Colors.orange.shade800,
        ),
        // ตกแต่ง TextField โทนสีส้ม
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.orange.withOpacity(0.1),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
          focusedBorder: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide(color: Colors.orange.shade800, width: 2)),
        ),
      ),
      home: const MyHomePage(title: '🧡 My opoun Playlist'),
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

  final _songNameCtrl = TextEditingController();  //ควบคุุมTextfildคอนโหลเก็บค่าชื่อเพลง
  final _nameCtrl = TextEditingController();
  final _songTypeCtrl = TextEditingController();

  void addSong() async {   //voidฟังชั่นไม่คืนค่า //ฟั่งชั่นบันทึก

    String _songName = _songNameCtrl.text; //ดึงค่าช่องกรอก.textเอาแค่text
    String _name = _nameCtrl.text;
    String _songtype = _songTypeCtrl.text;


    print("ค่าที่เก็์บ $_songName | $_name | $_songtype");

    try{ //ถ้าแอดเพลงแล้วไม่ได้ให้ตัดจบ //คัตเอ้าส์
      await FirebaseFirestore.instance.collection("songs").add({
        "songName" : _songName,
        "artis" : _name,
        "songtype" : _songtype,
      });
      _songNameCtrl.clear();
      _nameCtrl.clear();
      _songTypeCtrl.clear(); //เคลียร์ช่องว่างหลังบันทึก

    }catch(e){ //e แทนerrorเก็บค่าerrorไว้ที่e e
      print("เกิดข้อผิดพลาด : $e");

    }
  }


  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        centerTitle: true,
        backgroundColor: Colors.orange.shade800,
        foregroundColor: Colors.white,
        title: Text(widget.title, style: const TextStyle(fontWeight: FontWeight.bold),),
      ),
      body: Container(
        decoration: BoxDecoration(
          color: Colors.orange.shade50.withOpacity(0.5),
        ),
        child: Padding(
          padding: const EdgeInsets.all(16.0),
          child: Column(
            children: [
              Card(
                elevation: 4,
                shadowColor: Colors.orange.withOpacity(0.2),
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      TextField(decoration: InputDecoration(labelText: "ชื่อเพลง", prefixIcon: Icon(Icons.music_note, color: Colors.orange.shade800)),
                        controller: _songNameCtrl,),                    //ผูกคอนโทลเลอร์เพื่อเก๋็บค่า
                      const SizedBox(height: 12),
                      TextField(decoration: InputDecoration(labelText: "ชื่อศิลปิน", prefixIcon: Icon(Icons.person, color: Colors.orange.shade800)),
                        controller: _nameCtrl,),
                      const SizedBox(height: 12),
                      TextField(decoration: InputDecoration(labelText: "แนวเพลง", prefixIcon: Icon(Icons.theater_comedy, color: Colors.orange.shade800)),
                        controller: _songTypeCtrl,),
                      const SizedBox(height: 20),
                      SizedBox(
                        width: double.infinity,
                        height: 50,
                        child: ElevatedButton.icon(
                          onPressed: addSong,
                          icon: const Icon(Icons.add_circle),
                          label: const Text("เพิ่มเพลงโปรด", style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.orange.shade800,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 20),

              Expanded(child: StreamBuilder(stream: FirebaseFirestore.instance.collection("songs").snapshots(), builder: (context, snapshot){ //อะไรที่อยูั่ในนี้จะสั่งให้ขยายออก snapshots สั่งให้ไปดึงออกมา //ดึงข้อมูลมาเก็บ docs
                if(snapshot.connectionState == ConnectionState.waiting){  //ฟั่งชั่นเช็ค error
                  return Center(child: CircularProgressIndicator(color: Colors.orange.shade800),);
                }
                if(snapshot.hasError){
                  return Center(child: Text(snapshot.error.toString()),);
                }

                final docs = snapshot.data!.docs;

                return GridView.builder(
                    itemCount: docs.length,
                    gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(  //config gridDelegate ระยะหาง คอลั้ม mainแนวตั้ง crossแนวนอน
                      crossAxisCount: 2,
                      crossAxisSpacing: 12,
                      mainAxisSpacing: 12,
                      childAspectRatio: 1.0,
                    ),
                    itemBuilder: (context, index){
                      final songs = docs[index];
                      final s = songs.data(); //s คือข้อมูลของเพลง1เพลง

                      return InkWell(
                        onTap: () {
                          Navigator.push(context, MaterialPageRoute(builder: (_) =>
                              SongDetail(song: s)));
                        },
                        child: Container(
                          decoration: BoxDecoration(
                              gradient: LinearGradient(
                                colors: [Colors.orange.shade400, Colors.deepOrange.shade600],
                                begin: Alignment.topLeft,
                                end: Alignment.bottomRight,
                              ),
                              borderRadius: BorderRadius.circular(20),
                              boxShadow: [
                                BoxShadow(color: Colors.orange.withOpacity(0.3), blurRadius: 8, offset: const Offset(0, 4))
                              ]
                          ),
                          child: Card(
                              color: Colors.transparent,
                              elevation: 0,
                              child: Center(
                                  child: Column(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      const Icon(Icons.play_circle_fill, color: Colors.white, size: 45),
                                      const SizedBox(height: 8),
                                      Padding(
                                        padding: const EdgeInsets.symmetric(horizontal: 8),
                                        child: Text(
                                          s["songName"],
                                          style: const TextStyle(color: Colors.white, fontWeight: FontWeight.bold, fontSize: 16),
                                          textAlign: TextAlign.center,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                        ),
                                      ),
                                      Text(
                                        s["artis"],
                                        style: const TextStyle(color: Colors.white70, fontSize: 13),
                                      ),
                                    ],
                                  )
                              )
                          ),
                        ),
                      );//InkWell เอาไปใส่ แล้วทำให้คลิกได้
                    }
                );
              }))
            ],
          ),
        ),
      ),
    );
  }
}

class SongDetail extends StatelessWidget{

  final song;

  const SongDetail({super.key, required this.song});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("ข้อมูลเพลง"),
        backgroundColor: Colors.orange.shade800,
        foregroundColor: Colors.white,
      ),
      body: Column(
        children: [
          Container(
            height: 200,
            width: double.infinity,
            decoration: BoxDecoration(
              color: Colors.orange.shade800,
              borderRadius: const BorderRadius.only(bottomLeft: Radius.circular(40), bottomRight: Radius.circular(40)),
            ),
            child: const Icon(Icons.music_note, size: 100, color: Colors.white),
          ),
          const SizedBox(height: 30),
          Padding(
            padding: const EdgeInsets.all(20.0),
            child: Column(
              children: [
                _detailTile(Icons.audiotrack, "ชื่อเพลง", song["songName"]),
                _detailTile(Icons.person, "ศิลปิน", song["artis"]),
                _detailTile(Icons.category, "แนวเพลง", song["songtype"]),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _detailTile(IconData icon, String title, String value) {
    return Card(
      elevation: 2,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: ListTile(
        leading: CircleAvatar(backgroundColor: Colors.orange.shade100, child: Icon(icon, color: Colors.orange.shade900)),
        title: Text(title, style: const TextStyle(fontSize: 12, color: Colors.grey)),
        subtitle: Text(value, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Colors.black87)),
      ),
    );
  }
}