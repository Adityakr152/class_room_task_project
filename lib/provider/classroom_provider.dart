import 'package:flutter/material.dart';
import '../core/database_helper.dart';

class ClassroomProvider extends ChangeNotifier {
  List<Map<String, dynamic>> classrooms = [];
  bool isLoading = false;
  String errorMessage = "";

  DatabaseHelper dbHelper = DatabaseHelper();

  Future<void> loadClassrooms() async {
    isLoading = true;
    errorMessage = "";
    notifyListeners();

    try {
      classrooms = await dbHelper.getAllClassrooms();
    } catch (e) {
      errorMessage = "Failed to load classrooms";
    }

    isLoading = false;
    notifyListeners();
  }

  Future<bool> createClassroom({
    required String className,
    required String section,
    required String subject,
    required String createdBy,
  }) async {
    if (className.isEmpty || section.isEmpty || subject.isEmpty) {
      errorMessage = "All fields are required";
      notifyListeners();
      return false;
    }

    try {
      await dbHelper.createClassroom({
        "className": className.trim(),
        "section": section.trim(),
        "subject": subject.trim(),
        "createdAt": DateTime.now().toString(),
        "createdBy": createdBy,
      });

      await loadClassrooms();
      return true;

    } catch (e) {
      errorMessage = "Failed to create classroom";
      notifyListeners();
      return false;
    }
  }

  Future<bool> updateClassroom({
    required int id,
    required String className,
    required String section,
    required String subject,
  }) async {
    if (className.isEmpty || section.isEmpty || subject.isEmpty) {
      errorMessage = "All fields are required";
      notifyListeners();
      return false;
    }

    try {
      await dbHelper.updateClassroom(id, {
        "className": className.trim(),
        "section": section.trim(),
        "subject": subject.trim(),
      });

      await loadClassrooms();
      return true;

    } catch (e) {
      errorMessage = "Failed to update classroom";
      notifyListeners();
      return false;
    }
  }

  Future<void> deleteClassroom(int id) async {
    try {
      await dbHelper.deleteClassroom(id);
      await loadClassrooms();
    } catch (e) {
      errorMessage = "Failed to delete classroom";
      notifyListeners();
    }
  }
}