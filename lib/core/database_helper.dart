import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static Database? db; // Ek hi baar database open hoga
  // static = poori app mein ek hi copy
  // ? = null bhi ho sakta hai

  Future<Database> initDB() async {
    if (db != null) return db!; // Agar pehle se khula hai toh dobara mat kholo

    String databasePath =
        await getDatabasesPath(); // Phone ka database folder dhundo
    String path = join(
      databasePath,
      "classroom.db",
    ); // Path banao: /data/.../classroom.db

    db = await openDatabase(
      path,
      version: 3, //Database ka version — table change hone pe badhao
      onCreate: (database, version) async {
        // Sirf tab chalta hai jab app pehli baar install ho
        // Ya database pehli baar bane

        await database.execute("""
          CREATE TABLE users(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT,
            email TEXT UNIQUE,
            password TEXT,
            role TEXT,
            createdAt TEXT
          )
        """);
        //class ka table
        await database.execute("""
          CREATE TABLE classrooms(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            className TEXT,
            section TEXT,
            subject TEXT,
            createdAt TEXT,
            createdBy TEXT
          )
        """);
        //student ka table
        await database.execute("""
          CREATE TABLE students(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            classroomId INTEGER,
            name TEXT,
            rollNumber TEXT,
            email TEXT,
            phone TEXT,
            attendanceCount INTEGER,
            totalDays INTEGER,
            dateOfAdmission TEXT,
            status TEXT,
            FOREIGN KEY (classroomId) REFERENCES classrooms(id)
          )
        """);
      },

      onUpgrade: (database, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          // Jab app update ho aur version badhe tab chalta hai
          // Purane users ka data safe rehta hai
          await database.execute("""
            CREATE TABLE IF NOT EXISTS classrooms(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              className TEXT,
              section TEXT,
              subject TEXT,
              createdAt TEXT,
              createdBy TEXT
            )
          """);
        }
        if (oldVersion < 3) {
          //Version 2 se 3 — students table add karo
          await database.execute("""
            CREATE TABLE IF NOT EXISTS students(
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              classroomId INTEGER,
              name TEXT,
              rollNumber TEXT,
              email TEXT,
              phone TEXT,
              attendanceCount INTEGER,
              totalDays INTEGER,
              dateOfAdmission TEXT,
              status TEXT,
              FOREIGN KEY (classroomId) REFERENCES classrooms(id)
            )
          """);
        }
      },
    );

    return db!;
  }

  //  Users ka function

  Future<int> registerUser(Map<String, dynamic> data) async {
    Database database = await initDB();
    return await database.insert("users", data); // users table mein daalo
  }

  // Login — email aur password match karo
  Future<List<Map<String, dynamic>>> loginUser(
    String email,
    String password,
  ) async {
    Database database = await initDB();
    return await database.query(
      "users",
      where: "email = ? AND password = ?",
      whereArgs: [email, password],
    );
  }

  // ID se user dhundo — session ke liye
  Future<List<Map<String, dynamic>>> getUserById(int id) async {
    Database database = await initDB();
    return await database.query("users", where: "id = ?", whereArgs: [id]);
  }

  // User delete karne ke liye
  Future<int> deleteUser(int id) async {
    Database database = await initDB();
    return await database.delete("users", where: "id = ?", whereArgs: [id]);
  }

  // Classrooms ke function

  Future<int> createClassroom(Map<String, dynamic> data) async {
    //new classroom crete
    Database database = await initDB();
    return await database.insert("classrooms", data);
  }

  // Saare classrooms lao — newest pehle
  Future<List<Map<String, dynamic>>> getAllClassrooms() async {
    Database database = await initDB();
    return await database.query("classrooms", orderBy: "id DESC");
  }

  //classroom update krne ke liye
  Future<int> updateClassroom(int id, Map<String, dynamic> data) async {
    Database database = await initDB();
    return await database.update(
      "classrooms",
      data,
      where: "id = ?",
      whereArgs: [id],
    );
  }

  //class room delect krne ke liye
  Future<int> deleteClassroom(int id) async {
    Database database = await initDB();
    return await database.delete(
      "classrooms",
      where: "id = ?",
      whereArgs: [id],
    );
  }

  //  Students ke  function

  Future<int> addStudent(Map<String, dynamic> data) async {
    //student add krne ke liye
    Database database = await initDB();
    return await database.insert("students", data);
  }

  // Ek classroom ke saare students lao — roll number se sort
  Future<List<Map<String, dynamic>>> getStudentsByClassroom(
    int classroomId,
  ) async {
    Database database = await initDB();
    return await database.query(
      "students",
      where: "classroomId = ?",
      whereArgs: [classroomId],
      orderBy: "rollNumber ASC",
    );
  }

  // Student details update karne ke liye
  Future<int> updateStudent(int id, Map<String, dynamic> data) async {
    Database database = await initDB();
    return await database.update(
      "students",
      data,
      where: "id = ?",
      whereArgs: [id],
    );
  }

  // Student delete ke liye
  Future<int> deleteStudent(int id) async {
    Database database = await initDB();
    return await database.delete("students", where: "id = ?", whereArgs: [id]);
  }

  // Duplicate roll number check
  Future<bool> isRollNumberExists(
    int classroomId,
    String rollNumber, {
    int? excludeId,
  }) async {
    Database database = await initDB();
    List<Map<String, dynamic>> result;

    if (excludeId != null) {
      // Edit ke waqt — apne aap ko exclude karo
      // Warna apna hi roll number "duplicate" lagega
      result = await database.query(
        "students",
        where: "classroomId = ? AND rollNumber = ? AND id != ?",
        whereArgs: [classroomId, rollNumber, excludeId],
      );
    } else {
      //Add ke waqt — sirf check karo exist karta hai ya nahi
      result = await database.query(
        "students",
        where: "classroomId = ? AND rollNumber = ?",
        whereArgs: [classroomId, rollNumber],
      );
    }

    return result.isNotEmpty;
  }

  // Attendance update krne ke liye

  Future<int> updateAttendance(int id, int attendanceCount) async {
    Database database = await initDB();
    return await database.update(
      "students",
      {"attendanceCount": attendanceCount}, //Sirf attendance update ho
      where: "id = ?",
      whereArgs: [id],
    );
  }

  // Increment total days for all students in classroom

  Future<void> incrementTotalDays(int classroomId) async {
    Database database = await initDB();
    await database.rawUpdate(
      "UPDATE students SET totalDays = totalDays + 1 WHERE classroomId = ?",
      [classroomId],
    );
  }
}
