import 'package:classroom_task/screen/add_student_screen.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../provider/auth_provider.dart';
import '../provider/classroom_provider.dart';
import 'login_screen.dart';

class AddClassScreen extends StatefulWidget {
  @override
  State<AddClassScreen> createState() => AddClassScreenState();
}

class AddClassScreenState extends State<AddClassScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() {
      Provider.of<ClassroomProvider>(context, listen: false).loadClassrooms();
    });
  }

  void showClassroomDialog({Map<String, dynamic>? existing}) {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    final classroom = Provider.of<ClassroomProvider>(context, listen: false);

    TextEditingController classNameController = TextEditingController(
      text: existing != null ? existing["className"] : "",
    );
    TextEditingController sectionController = TextEditingController(
      text: existing != null ? existing["section"] : "",
    );
    TextEditingController subjectController = TextEditingController(
      text: existing != null ? existing["subject"] : "",
    );

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text(existing != null ? "Edit Classroom" : "New Classroom"),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextField(
                  controller: classNameController,
                  decoration: InputDecoration(
                    labelText: "Class Name",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: sectionController,
                  decoration: InputDecoration(
                    labelText: "Section",
                    border: OutlineInputBorder(),
                  ),
                ),
                SizedBox(height: 12),
                TextField(
                  controller: subjectController,
                  decoration: InputDecoration(
                    labelText: "Subject",
                    border: OutlineInputBorder(),
                  ),
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton( style: ElevatedButton.styleFrom(
              backgroundColor: Colors.orangeAccent
            ),
              onPressed: () async {
                bool success;

                if (existing != null) {
                  success = await classroom.updateClassroom(
                    id: existing["id"],
                    className: classNameController.text,
                    section: sectionController.text,
                    subject: subjectController.text,
                  );
                } else {
                  success = await classroom.createClassroom(
                    className: classNameController.text,
                    section: sectionController.text,
                    subject: subjectController.text,
                    createdBy: auth.currentUser?["name"] ?? "Teacher",
                  );
                }

                if (!context.mounted) return;
                if (success) {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        existing != null ? "Updated!" : "Classroom Created!",
                      ),
                    ),
                  );
                }
              },
              child: Text(existing != null ? "Update" : "Create"),
            ),
          ],
        );
      },
    );
  }

  void showDeleteDialog(int id) {
    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text("Delete Classroom"),
          content: Text("Are you sure?"),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text("Cancel"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () async {
                await Provider.of<ClassroomProvider>(
                  context,
                  listen: false,
                ).deleteClassroom(id);
                if (!context.mounted) return;
                Navigator.pop(context);
                ScaffoldMessenger.of(
                  context,
                ).showSnackBar(SnackBar(content: Text("Classroom Deleted!")));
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
    final classroom = Provider.of<ClassroomProvider>(context);
    final auth = Provider.of<AuthProvider>(context);

    return Scaffold(
      drawer: Drawer(
        child: Column(
          children: [
            UserAccountsDrawerHeader(
              accountName: Text(auth.currentUser?["name"] ?? "Teacher"),
              accountEmail: Text(auth.currentUser?["email"] ?? ""),
              currentAccountPicture: CircleAvatar(
                child: Text(
                  (auth.currentUser?["name"] ?? "T")[0].toUpperCase(),
                  style: TextStyle(fontSize: 24),
                ),
              ),
            ),

            ListTile(
              leading: Icon(Icons.class_outlined),
              title: Text("Classroom Management"),
              selected: true,
              onTap: () {
                Navigator.pop(context);
              },
            ),

            ListTile(
                leading: Icon(Icons.people_outline),
                title: Text("Student Management"),
                onTap: () {
                  Navigator.pop(context);
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text("Pehle koi classroom select karo!")),
                  );
                }
            ),

            Spacer(),

            Divider(),

            ListTile(
              leading: Icon(Icons.logout, color: Colors.red),
              title: Text("Logout", style: TextStyle(color: Colors.red)),
              onTap: () {
                auth.logout();
                Navigator.pushReplacement(
                  context,
                  MaterialPageRoute(builder: (context) => LoginScreen()),
                );
              },
            ),

            SizedBox(height: 12),
          ],
        ),
      ),

      appBar: AppBar(title: Text("My Classrooms")),

      floatingActionButton: FloatingActionButton(
        onPressed: () => showClassroomDialog(),
        child: Icon(Icons.add),
      ),

      body:
          classroom.isLoading
              ? Center(child: CircularProgressIndicator())
              : RefreshIndicator(
                onRefresh: () => classroom.loadClassrooms(),
                child:
                    classroom.classrooms.isEmpty
                        ? ListView(
                          children: [
                            SizedBox(height: 250),
                            Center(
                              child: Column(
                                children: [
                                  Icon(
                                    Icons.class_outlined,
                                    size: 70,
                                    color: Colors.grey,
                                  ),
                                  SizedBox(height: 12),
                                  Text(
                                    "No Classrooms Yet",
                                    style: TextStyle(
                                      fontSize: 16,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  SizedBox(height: 6),
                                  Text(
                                    "Tap  to add one",
                                    style: TextStyle(color: Colors.grey),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        )
                        : ListView.builder(
                          padding: EdgeInsets.all(12),
                          itemCount: classroom.classrooms.length,
                          itemBuilder: (context, index) {
                            Map<String, dynamic> item =
                                classroom.classrooms[index];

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
                                    Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.spaceBetween,
                                      children: [
                                        Text(
                                          item["className"],
                                          style: TextStyle(
                                            fontSize: 16,
                                            fontWeight: FontWeight.bold,
                                          ),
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
                                                  () => showClassroomDialog(
                                                    existing: item,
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
                                                    item["id"],
                                                  ),
                                            ),
                                          ],
                                        ),
                                      ],
                                    ),
                                    SizedBox(height: 6),
                                    Text("Section: ${item["section"]}"),
                                    Text("Subject: ${item["subject"]}"),
                                    Text("Created By: ${item["createdBy"]}"),
                                    SizedBox(height: 4),
                                    Text(
                                      "Created: ${item["createdAt"]}",
                                      style: TextStyle(
                                        color: Colors.grey,
                                        fontSize: 12,
                                      ),
                                    ),
                                      SizedBox(height: 8),
                                      SizedBox(
                                        width: double.infinity,
                                        child: ElevatedButton.icon(
                                          onPressed: () {
                                            Navigator.push(
                                              context,
                                              MaterialPageRoute(
                                                builder: (context) => AddStudentScreen(classroom: item),
                                              ),
                                            );
                                          },
                                          icon: Icon(Icons.people_outline, size: 16),
                                          label: Text("View Students"),
                                        ),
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
