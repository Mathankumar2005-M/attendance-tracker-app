import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import 'package:web_socket_channel/web_socket_channel.dart';
import '../constants/app_constants.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';

class ProfessorScreen extends StatefulWidget {
  @override
  _ProfessorScreenState createState() => _ProfessorScreenState();
}

class _ProfessorScreenState extends State<ProfessorScreen> {
  int? activeClassId;
  String activeSubject = '';
  List<Map<String, dynamic>> presentStudents = [];
  WebSocketChannel? channel;
  bool classStarted = false;

  final subjects = [
    'Mathematics', 'Physics', 'Chemistry',
    'English', 'Computer Science'
  ];

  // WebSocket connect
  void connectWebSocket(int classId) {
    channel = WebSocketChannel.connect(
      Uri.parse('${AppConstants.wsUrl}/ws/$classId'),
    );

    channel!.stream.listen((message) {
      final data = jsonDecode(message);
      if (data['type'] == 'STUDENT_MARKED') {
        setState(() {
          presentStudents.add({
            'name': data['student_name'] ?? 'Student',
            'time': DateTime.now().toString().substring(11, 16),
          });
        });
      }
    });
  }

  // Start Class
  Future<void> startClass(String subject) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/class/start'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'subject': subject,
          'professor_id': auth.user!.id,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        setState(() {
          activeClassId = data['class_id'];
          activeSubject = subject;
          classStarted = true;
          presentStudents = [];
        });

        connectWebSocket(activeClassId!);

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Text('$subject Class Started! 🚀',
              style: GoogleFonts.poppins(color: Colors.white)),
          ),
        );
      }
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Server connect aagala!')),
      );
    }
  }

  // Stop Class
  Future<void> stopClass() async {
    if (activeClassId == null) return;

    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/class/stop/$activeClassId'),
      );

      if (response.statusCode == 200) {
        channel?.sink.close();
        setState(() {
          classStarted = false;
          activeClassId = null;
          activeSubject = '';
        });

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.orange,
            content: Text('Class Ended! ✅',
              style: GoogleFonts.poppins(color: Colors.white)),
          ),
        );
      }
    } catch (e) {
      print('Stop class error: $e');
    }
  }

  @override
  void dispose() {
    channel?.sink.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Color(0xFF6C63FF),
        elevation: 0,
        title: Text('Professor Dashboard',
          style: GoogleFonts.poppins(
            color: Colors.white,
            fontWeight: FontWeight.w600,
          )),
        actions: [
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              auth.logout();
              channel?.sink.close();
              Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => LoginScreen()));
            },
          )
        ],
      ),
      body: SingleChildScrollView(
        padding: EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [

            // Welcome Card
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF6C63FF), Color(0xFF9C8FFF)],
                ),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Welcome back! 👨‍🏫',
                    style: GoogleFonts.poppins(
                      color: Colors.white70, fontSize: 14)),
                  Text(auth.user?.name ?? 'Professor',
                    style: GoogleFonts.poppins(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.bold,
                    )),
                  SizedBox(height: 8),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white24,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      classStarted
                        ? '🟢 Class Active: $activeSubject'
                        : '🔴 No Active Class',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontSize: 13,
                      )),
                  ),
                ],
              ),
            ),

            SizedBox(height: 24),

            // Start Class Section
            if (!classStarted) ...[
              Text('Start a Class',
                style: GoogleFonts.poppins(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF2D3142),
                )),
              SizedBox(height: 12),

              // Subject Grid
              GridView.builder(
                shrinkWrap: true,
                physics: NeverScrollableScrollPhysics(),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 12,
                  mainAxisSpacing: 12,
                  childAspectRatio: 2.5,
                ),
                itemCount: subjects.length,
                itemBuilder: (context, index) {
                  return ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: Color(0xFF6C63FF),
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                        side: BorderSide(
                          color: Color(0xFF6C63FF), width: 1.5),
                      ),
                    ),
                    onPressed: () => startClass(subjects[index]),
                    child: Text(subjects[index],
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.w600,
                        fontSize: 12,
                      ),
                      textAlign: TextAlign.center,
                    ),
                  );
                },
              ),
            ],

            // Active Class Section
            if (classStarted) ...[
              // Class Info Card
              Container(
                width: double.infinity,
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.green.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.green.shade300),
                ),
                child: Row(
                  children: [
                    Icon(Icons.cast_for_education,
                      color: Colors.green, size: 30),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(activeSubject,
                            style: GoogleFonts.poppins(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                            )),
                          Text('Class ID: $activeClassId',
                            style: GoogleFonts.poppins(
                              color: Colors.grey,
                              fontSize: 12,
                            )),
                        ],
                      ),
                    ),
                    // Stop Button
                    ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8)),
                      ),
                      onPressed: stopClass,
                      child: Text('End Class',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                        )),
                    ),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Share Class ID
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.blue.shade50,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: Colors.blue.shade200),
                ),
                child: Row(
                  children: [
                    Icon(Icons.info_outline, color: Colors.blue),
                    SizedBox(width: 8),
                    Text('Students ku Class ID sollu: ',
                      style: GoogleFonts.poppins(fontSize: 13)),
                    Text('$activeClassId',
                      style: GoogleFonts.poppins(
                        fontWeight: FontWeight.bold,
                        fontSize: 18,
                        color: Colors.blue,
                      )),
                  ],
                ),
              ),

              SizedBox(height: 20),

              // Present Students List
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Present Students',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3142),
                    )),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                    decoration: BoxDecoration(
                      color: Color(0xFF6C63FF),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text('${presentStudents.length}',
                      style: GoogleFonts.poppins(
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      )),
                  ),
                ],
              ),

              SizedBox(height: 12),

              presentStudents.isEmpty
                ? Container(
                    padding: EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Center(
                      child: Column(
                        children: [
                          Icon(Icons.people_outline,
                            size: 50, color: Colors.grey),
                          SizedBox(height: 8),
                          Text('Waiting for students...',
                            style: GoogleFonts.poppins(
                              color: Colors.grey)),
                        ],
                      ),
                    ),
                  )
                : ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: presentStudents.length,
                    itemBuilder: (context, index) {
                      final student = presentStudents[index];
                      return Container(
                        margin: EdgeInsets.only(bottom: 8),
                        padding: EdgeInsets.all(12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 4,
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            CircleAvatar(
                              backgroundColor: Color(0xFF6C63FF),
                              child: Text(
                                student['name'][0].toUpperCase(),
                                style: TextStyle(color: Colors.white),
                              ),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Text(student['name'],
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600)),
                            ),
                            Row(
                              children: [
                                Icon(Icons.check_circle,
                                  color: Colors.green, size: 16),
                                SizedBox(width: 4),
                                Text(student['time'],
                                  style: GoogleFonts.poppins(
                                    color: Colors.grey,
                                    fontSize: 12,
                                  )),
                              ],
                            ),
                          ],
                        ),
                      );
                    },
                  ),
            ],
          ],
        ),
      ),
    );
  }
}