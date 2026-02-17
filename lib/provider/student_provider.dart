import 'package:flutter/material.dart';
import '../core/database_helper.dart';

class StudentProvider extends ChangeNotifier {
  List<Map<String, dynamic>> students = [];
  bool isLoading = false;
  String errorMessage = "";

  DatabaseHelper dbHelper = DatabaseHelper();

  Future<void> loadStudents(int classroomId) async {
    isLoading = true;
    errorMessage = "";
    notifyListeners();

    try {
      students = await dbHelper.getStudentsByClassroom(classroomId);
    } catch (e) {
      errorMessage = "Failed to load students";
    }

    isLoading = false;
    notifyListeners();
  }

  Future<bool> addStudent({
    required int classroomId,
    required String name,
    required String rollNumber,
    required String email,
    required String phone,
    required String dateOfAdmission,
  }) async {

    // Empty check
    if (name.isEmpty || rollNumber.isEmpty || email.isEmpty ||
        phone.isEmpty || dateOfAdmission.isEmpty) {
      errorMessage = "All fields are required";
      notifyListeners();
      return false;
    }

    // Email validation
    if (!email.contains("@") || !email.contains(".")) {
      errorMessage = "Enter valid email";
      notifyListeners();
      return false;
    }

    // Phone validation
    if (phone.length < 10) {
      errorMessage = "Enter valid phone number";
      notifyListeners();
      return false;
    }

    // Duplicate roll number check
    bool exists = await dbHelper.isRollNumberExists(classroomId, rollNumber);
    if (exists) {
      errorMessage = "Roll number already exists in this classroom";
      notifyListeners();
      return false;
    }

    try {
      await dbHelper.addStudent({
        "classroomId": classroomId,
        "name": name.trim(),
        "rollNumber": rollNumber.trim(),
        "email": email.trim(),
        "phone": phone.trim(),
        "attendanceCount": 0,
        "totalDays": 0,
        "dateOfAdmission": dateOfAdmission,
        "status": "Active",
      });

      await loadStudents(classroomId);
      return true;

    } catch (e) {
      errorMessage = "Failed to add student";
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateStudent({
    required int id,
    required int classroomId,
    required String name,
    required String rollNumber,
    required String email,
    required String phone,
    required String status,
  }) async {

    if (name.isEmpty || rollNumber.isEmpty || email.isEmpty || phone.isEmpty) {
      errorMessage = "All fields are required";
      notifyListeners();
      return false;
    }

    if (!email.contains("@") || !email.contains(".")) {
      errorMessage = "Enter valid email";
      notifyListeners();
      return false;
    }

    if (phone.length < 10) {
      errorMessage = "Enter valid phone number";
      notifyListeners();
      return false;
    }

    // Duplicate roll check — apne aap ko exclude karo
    bool exists = await dbHelper.isRollNumberExists(classroomId, rollNumber, excludeId: id);
    if (exists) {
      errorMessage = "Roll number already exists in this classroom";
      notifyListeners();
      return false;
    }

    try {
      await dbHelper.updateStudent(id, {
        "name": name.trim(),
        "rollNumber": rollNumber.trim(),
        "email": email.trim(),
        "phone": phone.trim(),
        "status": status,
      });

      await loadStudents(classroomId);
      return true;

    } catch (e) {
      errorMessage = "Failed to update student";
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteStudent(int id, int classroomId) async {
    try {
      await dbHelper.deleteStudent(id);
      await loadStudents(classroomId);
    } catch (e) {
      errorMessage = "Failed to delete student";
      notifyListeners();
    }
  }

  // Attendance increment
  Future<void> markAttendance(Map<String, dynamic> student, int classroomId) async {
    int currentCount = student["attendanceCount"];
    int totalDays = student["totalDays"];

    // Attendance totalDays se zyada nahi ho sakti
    if (currentCount >= totalDays && totalDays > 0) {
      errorMessage = "Attendance cannot exceed total days ($totalDays)";
      notifyListeners();
      return;
    }

    await dbHelper.updateAttendance(student["id"], currentCount + 1);
    await loadStudents(classroomId);
  }

  // Total days increment
  Future<void> addTotalDay(int classroomId) async {
    await dbHelper.incrementTotalDays(classroomId);
    await loadStudents(classroomId);
  }

  void clearError() {
    errorMessage = "";
    notifyListeners();
  }
}