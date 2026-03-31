import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../services/task_service.dart';

class TaskFormScreen extends StatefulWidget {
  const TaskFormScreen({super.key});

  @override
  State<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends State<TaskFormScreen> {

  final taskService = TaskService();
  final titleController = TextEditingController();
  final descriptionController = TextEditingController();

  String status = "To-Do";
  DateTime? dueDate;
  String? blockedById;

  bool isSaving = false;

  final draftBox = Hive.box("draft");

  @override
  void initState() {
    super.initState();

    /// Load draft if exists
    titleController.text = draftBox.get("title") ?? "";
    descriptionController.text = draftBox.get("description") ?? "";
  }

  void saveDraft() {
    draftBox.put("title", titleController.text);
    draftBox.put("description", descriptionController.text);
  }

  Future<void> saveTask() async {

    if(titleController.text.trim().isEmpty){
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text("Title required")));
      return;
    }

    setState(() {
      isSaving = true;
    });

    await Future.delayed(const Duration(seconds: 2));

    taskService.taskBox.add({
      "id": const Uuid().v4(),
      "title": titleController.text,
      "description": descriptionController.text,
      "status": status,
      "dueDate": dueDate?.toIso8601String(),
      "blockedBy": blockedById
    });

    draftBox.clear();

    if(mounted){
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {

    final tasks = taskService.taskBox.values.toList();

    return Scaffold(
      appBar: AppBar(title: const Text("Create Task")),

      body: Padding(
        padding: const EdgeInsets.all(16),

        child: Column(
          children: [

            TextField(
              controller: titleController,
              decoration: const InputDecoration(labelText: "Title"),
              onChanged: (_) => saveDraft(),
            ),

            const SizedBox(height:12),

            TextField(
              controller: descriptionController,
              decoration: const InputDecoration(labelText: "Description"),
              onChanged: (_) => saveDraft(),
            ),

            const SizedBox(height:12),

            DropdownButtonFormField<String>(
              value: status,
              items: const [
                DropdownMenuItem(value:"To-Do", child:Text("To-Do")),
                DropdownMenuItem(value:"In Progress", child:Text("In Progress")),
                DropdownMenuItem(value:"Done", child:Text("Done")),
              ],
              onChanged:(v){
                setState(() {
                  status = v!;
                });
              },
              decoration: const InputDecoration(labelText: "Status"),
            ),

            const SizedBox(height:12),

            /// DUE DATE
            ListTile(
              title: Text(
                dueDate == null
                    ? "Select Due Date"
                    : "Due: ${dueDate.toString().split(" ")[0]}",
              ),
              trailing: const Icon(Icons.calendar_today),
              onTap: () async {

                final picked = await showDatePicker(
                  context: context,
                  initialDate: DateTime.now(),
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2100),
                );

                if(picked != null){
                  setState(() {
                    dueDate = picked;
                  });
                }

              },
            ),

            const SizedBox(height:12),

            /// BLOCKED BY
            DropdownButtonFormField<String>(
              value: blockedById,
             items: tasks.map<DropdownMenuItem<String>>((task){

  final t = task as Map;

  return DropdownMenuItem<String>(
    value: t["id"] as String,
    child: Text(t["title"]),
  );

}).toList(),

              onChanged:(v){
                setState(() {
                  blockedById = v;
                });
              },

              decoration: const InputDecoration(
                labelText: "Blocked By (optional)",
              ),
            ),

            const SizedBox(height:20),

            SizedBox(
              width: double.infinity,
              child: ElevatedButton(

                onPressed: isSaving ? null : saveTask,

                child: isSaving
                    ? const SizedBox(
                        height:20,
                        width:20,
                        child: CircularProgressIndicator(
                          color: Colors.white,
                          strokeWidth:2,
                        ),
                      )
                    : const Text("Save Task"),
              ),
            )
          ],
        ),
      ),
    );
  }
}