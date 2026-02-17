import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/student_provider.dart';

class AddStudentScreen extends StatefulWidget {
  final Map<String, dynamic> classroom;

  AddStudentScreen({required this.classroom});

  @override
  State<AddStudentScreen> createState() => AddStudentScreenState();
}

class AddStudentScreenState extends State<AddStudentScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<StudentProvider>(
        context,
        listen: false,
      ).loadStudents(widget.classroom["id"]);
    });
  }

  void showStudentDialog({Map<String, dynamic>? existing}) {
    final studentProvider = Provider.of<StudentProvider>(
      context,
      listen: false,
    );
    studentProvider.clearError();

    TextEditingController nameController = TextEditingController(
      text: existing != null ? existing["name"] : "",
    );
    TextEditingController rollController = TextEditingController(
      text: existing != null ? existing["rollNumber"] : "",
    );
    TextEditingController emailController = TextEditingController(
      text: existing != null ? existing["email"] : "",
    );
    TextEditingController phoneController = TextEditingController(
      text: existing != null ? existing["phone"] : "",
    );

    String selectedStatus = existing != null ? existing["status"] : "Active";
    String selectedDate =
        existing != null
            ? existing["dateOfAdmission"]
            : DateTime.now().toString().substring(0, 10);

    showDialog(
      context: context,
      builder: (context) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: Text(existing != null ? "Edit Student" : "Add Student"),
              content: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: nameController,
                      decoration: InputDecoration(
                        labelText: "Name",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 10),

                    TextField(
                      controller: rollController,
                      decoration: InputDecoration(
                        labelText: "Roll Number",
                        border: OutlineInputBorder(),
                      ),
                    ),
                    SizedBox(height: 10),

                    TextField(
                      controller: emailController,
                      decoration: InputDecoration(
                        labelText: "Email",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.emailAddress,
                    ),
                    SizedBox(height: 10),

                    TextField(
                      controller: phoneController,
                      decoration: InputDecoration(
                        labelText: "Phone",
                        border: OutlineInputBorder(),
                      ),
                      keyboardType: TextInputType.phone,
                    ),
                    SizedBox(height: 10),

                    // Date of Admission
                    Row(
                      children: [
                        Text(
                          "Admission: $selectedDate",
                          style: TextStyle(fontSize: 14),
                        ),
                        Spacer(),
                        TextButton(
                          onPressed: () async {
                            DateTime? picked = await showDatePicker(
                              context: context,
                              initialDate: DateTime.now(),
                              firstDate: DateTime(2000),
                              lastDate: DateTime.now(),
                            );
                            if (picked != null) {
                              setDialogState(() {
                                selectedDate = picked.toString().substring(
                                  0,
                                  10,
                                );
                              });
                            }
                          },
                          child: Text("Pick Date"),
                        ),
                      ],
                    ),
                    SizedBox(height: 10),

                    // Status dropdown — only show in edit
                    if (existing != null)
                      DropdownButtonFormField<String>(
                        value: selectedStatus,
                        decoration: InputDecoration(
                          labelText: "Status",
                          border: OutlineInputBorder(),
                        ),
                        items:
                            ["Active", "Inactive"].map((status) {
                              return DropdownMenuItem(
                                value: status,
                                child: Text(status),
                              );
                            }).toList(),
                        onChanged: (value) {
                          setDialogState(() {
                            selectedStatus = value!;
                          });
                        },
                      ),

                    // Error message
                    Consumer<StudentProvider>(
                      builder: (context, provider, child) {
                        if (provider.errorMessage.isNotEmpty) {
                          return Padding(
                            padding: EdgeInsets.only(top: 10),
                            child: Text(
                              provider.errorMessage,
                              style: TextStyle(color: Colors.red, fontSize: 13),
                            ),
                          );
                        }
                        return SizedBox();
                      },
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text("Cancel"),
                ),
                ElevatedButton(
                  onPressed: () async {
                    bool success;

                    if (existing != null) {
                      success = await studentProvider.updateStudent(
                        id: existing["id"],
                        classroomId: widget.classroom["id"],
                        name: nameController.text,
                        rollNumber: rollController.text,
                        email: emailController.text,
                        phone: phoneController.text,
                        status: selectedStatus,
                      );
                    } else {
                      success = await studentProvider.addStudent(
                        classroomId: widget.classroom["id"],
                        name: nameController.text,
                        rollNumber: rollController.text,
                        email: emailController.text,
                        phone: phoneController.text,
                        dateOfAdmission: selectedDate,
                      );
                    }

                    if (!context.mounted) return;
                    if (success) {
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text(
                            existing != null
                                ? "Student Updated!"
                                : "Student Added!",
                          ),
                        ),
                      );
                    }
                  },
                  child: Text(existing != null ? "Update" : "Add"),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void showDeleteDialog(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Delete Student"),
          content: Text("Are you sure?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                await Provider.of<StudentProvider>(
                  context,
                  listen: false,
                ).deleteStudent(id, widget.classroom["id"]);
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text("Student Deleted!")));
              },
              child: Text("Delete", style: TextStyle(color: Colors.white)),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final studentProvider = Provider.of<StudentProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: Text("${widget.classroom["className"]} — Students"),
        actions: [
          // Add total day button
          IconButton(
            icon: Icon(Icons.calendar_today),
            tooltip: "Add School Day",
            onPressed: () async {
              await studentProvider.addTotalDay(widget.classroom["id"]);
              if (!context.mounted) return;
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(content: Text("Total days updated for all students!")),
              );
            },
          ),
        ],
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: () => showStudentDialog(),
        child: Icon(Icons.person_add),
      ),

      body:
          studentProvider.isLoading
              ? Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                onRefresh:
                    () => studentProvider.loadStudents(widget.classroom["id"]),
                child:
                    studentProvider.students.isEmpty
                        // Empty State
                        ? ListView(
                          children: [
                            SizedBox(height: 250),
                            Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.people_outline,
                                    size: 70,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    "No Students Yet",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    "Tap + to add a student",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                        //  Student List
                        : ListView.builder(
                          padding: EdgeInsets.all(12),
                          itemCount: studentProvider.students.length,
                          itemBuilder: (context, index) {
                            Map<String, dynamic> student =
                                studentProvider.students[index];

                            return Card(
                              margin: EdgeInsets.only(bottom: 10),
                              child: Padding(
                                padding: EdgeInsets.symmetric(
                                  horizontal: 14,
                                  vertical: 10,
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    //  Name + Status + Buttons
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Column(
                                          crossAxisAlignment:
                                              CrossAxisAlignment.start,
                                          children: [
                                            Text(
                                              student["name"],
                                              style: TextStyle(
                                                fontSize: 16,
                                                fontWeight: FontWeight.bold,
                                              ),
                                            ),
                                            Container(
                                              padding: EdgeInsets.symmetric(
                                                horizontal: 8,
                                                vertical: 2,
                                              ),
                                              decoration: BoxDecoration(
                                                color:
                                                    student["status"] ==
                                                            "Active"
                                                        ? Colors.green[100]
                                                        : Colors.red[100],
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Text(
                                                student["status"],
                                                style: TextStyle(
                                                  fontSize: 11,
                                                  color:
                                                      student["status"] ==
                                                              "Active"
                                                          ? Colors.green
                                                          : Colors.red,
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        Row(
                                          children: [
                                            IconButton(
                                              icon: Icon(
                                                Icons.edit_outlined,
                                                color: Colors.blue,
                                                size: 20,
                                              ),
                                              onPressed:
                                                  () => showStudentDialog(
                                                    existing: student,
                                                  ),
                                            ),
                                            IconButton(
                                              icon: Icon(
                                                Icons.delete_outline,
                                                color: Colors.red,
                                                size: 20,
                                              ),
                                              onPressed:
                                                  () => showDeleteDialog(
                                                    student["id"],
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),

                                    Divider(height: 16),

                                    //  Fields
                                    Text(
                                      "ID: #${student["id"]}",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                    SizedBox(height: 4),
                                    Text("Roll No: ${student["rollNumber"]}"),
                                    Text("Email: ${student["email"]}"),
                                    Text("Phone: ${student["phone"]}"),
                                    Text(
                                      "Admission: ${student["dateOfAdmission"]}",
                                    ),

                                    SizedBox(height: 8),

                                    //  Attendance Row
                                    Row(
                                      children: [
                                        Text(
                                          "Attendance: ${student["attendanceCount"]} / ${student["totalDays"]}",
                                          style: TextStyle(
                                            fontWeight: FontWeight.w500,
                                          ),
                                        ),
                                        Spacer(),
                                        IconButton(
                                          icon: Icon(
                                            Icons.check_circle_outline,
                                            color: Colors.green,
                                          ),
                                          tooltip: "Mark Present",
                                          onPressed: () async {
                                            await studentProvider
                                                .markAttendance(
                                                  student,
                                                  widget.classroom["id"],
                                                );
                                            if (!context.mounted) return;
                                            if (studentProvider
                                                .errorMessage
                                                .isNotEmpty) {
                                              ScaffoldMessenger.of(
                                                context,
                                              ).showSnackBar(
                                                SnackBar(
                                                  content: Text(
                                                    studentProvider
                                                        .errorMessage,
                                                  ),
                                                ),
                                              );
                                              studentProvider.clearError();
                                            }
                                          },
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
              ),
    );
  }
}
