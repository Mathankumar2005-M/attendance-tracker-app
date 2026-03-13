class AttendanceModel {
  final int id;
  final int classId;
  final int studentId;
  final String studentName;
  final String status; // 'present' or 'absent'
  final String markedTime;

  AttendanceModel({
    required this.id,
    required this.classId,
    required this.studentId,
    required this.studentName,
    required this.status,
    required this.markedTime,
  });

  factory AttendanceModel.fromJson(Map<String, dynamic> json) {
    return AttendanceModel(
      id: json['id'],
      classId: json['class_id'],
      studentId: json['student_id'],
      studentName: json['student_name'],
      status: json['status'],
      markedTime: json['marked_time'],
    );
  }
}