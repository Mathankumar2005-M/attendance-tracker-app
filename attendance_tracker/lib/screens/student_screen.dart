import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:http/http.dart' as http;
import 'package:provider/provider.dart';
import '../constants/app_constants.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';

class StudentScreen extends StatefulWidget {
  @override
  _StudentScreenState createState() => _StudentScreenState();
}

class _StudentScreenState extends State<StudentScreen> {
  Map<String, dynamic>? attendanceData;
  List<dynamic> attendanceHistory = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    fetchData();
  }

  Future<void> fetchData() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final studentId = auth.user!.id;

    try {
      final percentResponse = await http.get(
        Uri.parse('${AppConstants.baseUrl}/attendance/percentage/$studentId'),
      );
      final historyResponse = await http.get(
        Uri.parse('${AppConstants.baseUrl}/attendance/student/$studentId'),
      );

      if (percentResponse.statusCode == 200) {
        setState(() {
          attendanceData = jsonDecode(percentResponse.body);
          attendanceHistory = jsonDecode(historyResponse.body);
          isLoading = false;
        });
      }
    } catch (e) {
      print('Fetch error: $e');
      setState(() => isLoading = false);
    }
  }

  Future<void> markAttendance(int classId) async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    try {
      final response = await http.post(
        Uri.parse('${AppConstants.baseUrl}/attendance/mark'),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'class_id': classId,
          'student_id': auth.user!.id,
          'student_name': auth.user!.name,
        }),
      );
      final data = jsonDecode(response.body);
      if (response.statusCode == 200) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.green,
            content: Row(children: [
              Icon(Icons.check_circle, color: Colors.white),
              SizedBox(width: 8),
              Text('Attendance Marked! ✅',
                style: GoogleFonts.poppins(color: Colors.white)),
            ]),
          ),
        );
        fetchData();
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            backgroundColor: Colors.red,
            content: Text(data['detail'] ?? 'Error!',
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

  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      backgroundColor: Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: Color(0xFF6C63FF),
        elevation: 0,
        title: Text('Student Dashboard',
          style: GoogleFonts.poppins(
            color: Colors.white, fontWeight: FontWeight.w600)),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh, color: Colors.white),
            onPressed: fetchData,
          ),
          IconButton(
            icon: Icon(Icons.logout, color: Colors.white),
            onPressed: () {
              auth.logout();
              Navigator.pushReplacement(context,
                MaterialPageRoute(builder: (_) => LoginScreen()));
            },
          ),
        ],
      ),
      body: isLoading
        ? Center(child: CircularProgressIndicator(
            color: Color(0xFF6C63FF)))
        : SingleChildScrollView(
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
                      Text('Welcome back! 👋',
                        style: GoogleFonts.poppins(
                          color: Colors.white70, fontSize: 14)),
                      Text(auth.user?.name ?? 'Student',
                        style: GoogleFonts.poppins(
                          color: Colors.white,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        )),
                      SizedBox(height: 4),
                      Text(auth.user?.email ?? '',
                        style: GoogleFonts.poppins(
                          color: Colors.white70, fontSize: 13)),
                    ],
                  ),
                ),

                SizedBox(height: 20),

                // Attendance Card
                Text('My Attendance',
                  style: GoogleFonts.poppins(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF2D3142),
                  )),

                SizedBox(height: 12),

                attendanceData != null
                  ? Container(
                      padding: EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        border: (attendanceData!['is_low'] == true)
                          ? Border.all(color: Colors.red.shade300, width: 2)
                          : null,
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black.withOpacity(0.05),
                            blurRadius: 8,
                          )
                        ],
                      ),
                      child: Column(
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            children: [
                              Text('Overall %',
                                style: GoogleFonts.poppins(
                                  fontWeight: FontWeight.w600,
                                  fontSize: 16,
                                )),
                              Container(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 16, vertical: 6),
                                decoration: BoxDecoration(
                                  color: (attendanceData!['is_low'] == true)
                                    ? Colors.red.shade50
                                    : Colors.green.shade50,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  '${attendanceData!['percentage']}%',
                                  style: GoogleFonts.poppins(
                                    color: (attendanceData!['is_low'] == true)
                                      ? Colors.red : Colors.green,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 20,
                                  )),
                              ),
                            ],
                          ),
                          SizedBox(height: 16),
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: LinearProgressIndicator(
                              value: (attendanceData!['percentage'] as num) / 100,
                              minHeight: 14,
                              backgroundColor: Colors.grey.shade200,
                              valueColor: AlwaysStoppedAnimation<Color>(
                                (attendanceData!['is_low'] == true)
                                  ? Colors.red : Color(0xFF6C63FF),
                              ),
                            ),
                          ),
                          SizedBox(height: 16),
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceAround,
                            children: [
                              _statBox('Attended',
                                '${attendanceData!['attended']}', Colors.green),
                              _statBox('Total',
                                '${attendanceData!['total']}', Colors.blue),
                              _statBox('Absent',
                                '${(attendanceData!['total'] as int) - (attendanceData!['attended'] as int)}',
                                Colors.red),
                            ],
                          ),
                          if (attendanceData!['is_low'] == true) ...[
                            SizedBox(height: 16),
                            Container(
                              padding: EdgeInsets.all(12),
                              decoration: BoxDecoration(
                                color: Colors.red.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Row(
                                children: [
                                  Icon(Icons.warning_amber_rounded,
                                    color: Colors.red),
                                  SizedBox(width: 8),
                                  Expanded(
                                    child: Text(
                                      '⚠️ Below 75%! You may be detained!',
                                      style: GoogleFonts.poppins(
                                        color: Colors.red,
                                        fontWeight: FontWeight.w600,
                                        fontSize: 13,
                                      )),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ],
                      ),
                    )
                  : Container(
                      padding: EdgeInsets.all(30),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.info_outline,
                              size: 50, color: Colors.grey),
                            SizedBox(height: 8),
                            Text('No attendance data yet!',
                              style: GoogleFonts.poppins(color: Colors.grey)),
                            Text('Mark attendance after class starts',
                              style: GoogleFonts.poppins(
                                color: Colors.grey, fontSize: 12)),
                          ],
                        ),
                      ),
                    ),

                SizedBox(height: 20),

                // History
                if (attendanceHistory.isNotEmpty) ...[
                  Text('Attendance History',
                    style: GoogleFonts.poppins(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF2D3142),
                    )),
                  SizedBox(height: 12),
                  ListView.builder(
                    shrinkWrap: true,
                    physics: NeverScrollableScrollPhysics(),
                    itemCount: attendanceHistory.length,
                    itemBuilder: (context, index) {
                      final record = attendanceHistory[index];
                      return Container(
                        margin: EdgeInsets.only(bottom: 8),
                        padding: EdgeInsets.all(14),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(10),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.04),
                              blurRadius: 4,
                            )
                          ],
                        ),
                        child: Row(
                          children: [
                            Container(
                              padding: EdgeInsets.all(8),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Icon(Icons.check_circle,
                                color: Colors.green, size: 20),
                            ),
                            SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text('Class ID: ${record['class_id']}',
                                    style: GoogleFonts.poppins(
                                      fontWeight: FontWeight.w600,
                                      fontSize: 14,
                                    )),
                                  Text(
                                    record['marked_time'].toString().substring(0, 16),
                                    style: GoogleFonts.poppins(
                                      color: Colors.grey, fontSize: 12)),
                                ],
                              ),
                            ),
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: Colors.green.shade50,
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: Text('Present',
                                style: GoogleFonts.poppins(
                                  color: Colors.green,
                                  fontWeight: FontWeight.w600,
                                  fontSize: 12,
                                )),
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ],

                SizedBox(height: 80),
              ],
            ),
          ),

      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: Color(0xFF6C63FF),
        icon: Icon(Icons.how_to_reg, color: Colors.white),
        label: Text('Mark Attendance',
          style: GoogleFonts.poppins(
            color: Colors.white, fontWeight: FontWeight.w600)),
        onPressed: () => _showMarkDialog(context),
      ),
    );
  }

  Widget _statBox(String label, String value, Color color) {
    return Column(
      children: [
        Text(value,
          style: GoogleFonts.poppins(
            fontSize: 24, fontWeight: FontWeight.bold, color: color)),
        Text(label,
          style: GoogleFonts.poppins(fontSize: 11, color: Colors.grey)),
      ],
    );
  }

  void _showMarkDialog(BuildContext context) {
    final classIdController = TextEditingController();
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16)),
        title: Text('Mark Attendance',
          style: GoogleFonts.poppins(fontWeight: FontWeight.bold)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.how_to_reg, color: Color(0xFF6C63FF), size: 50),
            SizedBox(height: 12),
            Text('Professor solra Class ID enter pannu',
              style: GoogleFonts.poppins(color: Colors.grey, fontSize: 13),
              textAlign: TextAlign.center),
            SizedBox(height: 16),
            TextField(
              controller: classIdController,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(
                labelText: 'Class ID',
                hintText: 'Ex: 1',
                prefixIcon: Icon(Icons.tag),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(10)),
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancel',
              style: GoogleFonts.poppins(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Color(0xFF6C63FF),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () {
              final classId = int.tryParse(classIdController.text.trim());
              if (classId != null) {
                Navigator.pop(context);
                markAttendance(classId);
              }
            },
            child: Text('Mark Present',
              style: GoogleFonts.poppins(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}