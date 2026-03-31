import 'package:flutter/material.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../services/task_service.dart';
import 'task_form_screen.dart';
import 'dart:async';

class TaskListScreen extends StatefulWidget {
  const TaskListScreen({super.key});

  @override
  State<TaskListScreen> createState() => _TaskListScreenState();
}

class _TaskListScreenState extends State<TaskListScreen> {

  final taskService = TaskService();
  final searchController = TextEditingController();
  Timer? debounce;

  String searchText = "";
  String selectedFilter = "All";

  Color getStatusColor(String status) {
    switch (status) {
      case "Done":
        return Colors.green;
      case "In Progress":
        return Colors.orange;
      default:
        return Colors.blue;
    }
  }

  /// NEW: change status
  Future<void> changeStatus(Box box, int index, Map task) async {

    final selected = await showDialog<String>(
      context: context,
      builder: (context) {
        return SimpleDialog(
          title: const Text("Change Status"),
          children: [
            statusOption("To-Do"),
            statusOption("In Progress"),
            statusOption("Done"),
          ],
        );
      },
    );

    if (selected == null) return;

    final updated = Map<String, dynamic>.from(task);
    updated["status"] = selected;

    box.putAt(index, updated);
  }

  SimpleDialogOption statusOption(String status) {
    return SimpleDialogOption(
      onPressed: () => Navigator.pop(context, status),
      child: Text(status),
    );
  }

  Map<String,int> getStats(List tasks){

    int total = tasks.length;
    int done = 0;
    int progress = 0;
    int todo = 0;

    for (var t in tasks){

      final status = (t as Map)["status"];

      if(status == "Done") done++;
      else if(status == "In Progress") progress++;
      else todo++;

    }

    return {
      "total": total,
      "done": done,
      "progress": progress,
      "todo": todo
    };
  }

 Future<void> confirmDelete(Box box, Map task) async {

  final confirm = await showDialog(
    context: context,
    builder: (context)=> AlertDialog(
      title: const Text("Delete Task"),
      content: const Text("Are you sure you want to delete this task?"),
      actions: [
        TextButton(
          onPressed: ()=> Navigator.pop(context,false),
          child: const Text("Cancel"),
        ),
        TextButton(
          onPressed: ()=> Navigator.pop(context,true),
          child: const Text("Delete"),
        ),
      ],
    ),
  );

  if(confirm == true){

    final allTasks = box.values.toList();

    final realIndex = allTasks.indexOf(task);

    if(realIndex != -1){
      box.deleteAt(realIndex);
    }

  }
}

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      appBar: AppBar(
        title: const Text(
          "Task Manager",
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [

            /// SEARCH
            TextField(
              controller: searchController,
              onChanged: (value){

  if(debounce?.isActive ?? false) debounce!.cancel();

  debounce = Timer(const Duration(milliseconds:300), (){
    setState(() {
      searchText = value.toLowerCase();
    });
  });

},
              decoration: InputDecoration(
                hintText: "Search tasks...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.grey.shade100,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),

            const SizedBox(height: 15),

            /// FILTERS
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                filterChip("All"),
                filterChip("To-Do"),
                filterChip("In Progress"),
                filterChip("Done"),
              ],
            ),

            const SizedBox(height: 20),

            Expanded(
              child: ValueListenableBuilder<Box>(
                valueListenable: taskService.taskBox.listenable(),
                builder: (context, box, _) {

                  final allTasks = box.values.toList();

                  /// STATS ALWAYS FROM FULL DATASET
                  final stats = getStats(allTasks);

                  /// APPLY SEARCH
                  var tasks = allTasks.where((task){

                    final t = task as Map;

                    final title = (t["title"] ?? "").toLowerCase();
                    final desc = (t["description"] ?? "").toLowerCase();

                    return title.contains(searchText) ||
                           desc.contains(searchText);

                  }).toList();

                  /// APPLY STATUS FILTER
                  if(selectedFilter != "All"){
                    tasks = tasks.where((task){
                      return (task as Map)["status"] == selectedFilter;
                    }).toList();
                  }

                  return Column(
                    children: [

                      /// DASHBOARD STATS
                      Container(
                        padding: const EdgeInsets.all(14),
                        margin: const EdgeInsets.only(bottom:16),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(.05),
                              blurRadius: 6,
                            )
                          ],
                        ),

                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.spaceAround,
                          children: [

                            statItem("Total",stats["total"]!,Colors.black),
                            statItem("Done",stats["done"]!,Colors.green),
                            statItem("Progress",stats["progress"]!,Colors.orange),
                            statItem("Todo",stats["todo"]!,Colors.blue),

                          ],
                        ),
                      ),

                      /// TASK LIST
                      Expanded(
                        child: tasks.isEmpty
                            ? const Center(child: Text("No tasks found"))
                            : ListView.builder(
                                itemCount: tasks.length,
                                itemBuilder: (context,index){

                                  final task = tasks[index] as Map;
                                  final status = task["status"];
                                  final dueDate = task["dueDate"];

                                  bool isBlocked = false;

if(task["blockedBy"] != null){
  final blocker = allTasks.firstWhere(
      (t) => (t as Map)["id"] == task["blockedBy"],
      orElse: ()=>null);

  if(blocker != null && blocker["status"] != "Done"){
    isBlocked = true;
  }
}

return Card(
  color: isBlocked ? Colors.grey.shade200 : null,
                                    margin: const EdgeInsets.only(bottom:12),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),

                                    child: ListTile(

                                      title: Text(
                                        task["title"] ?? "",
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),

                                      subtitle: Column(
                                        crossAxisAlignment: CrossAxisAlignment.start,
                                        children: [

                                          Text(
                                            task["description"] ?? "No description",
                                          ),

                                          if(dueDate != null)
                                            Text(
                                              "Due: ${dueDate.toString().split("T")[0]}",
                                              style: const TextStyle(
                                                fontSize: 12,
                                                color: Colors.grey,
                                              ),
                                            ),

                                        ],
                                      ),

                                      trailing: Row(
                                        mainAxisSize: MainAxisSize.min,
                                        children: [

                                          /// STATUS CLICKABLE
                                          GestureDetector(
                                            onTap: ()=>changeStatus(box,index,task),
                                            child: Container(
                                              padding: const EdgeInsets.symmetric(
                                                horizontal: 10,
                                                vertical: 4,
                                              ),
                                              decoration: BoxDecoration(
                                                color: getStatusColor(status).withOpacity(.15),
                                                borderRadius: BorderRadius.circular(8),
                                              ),
                                              child: Text(
                                                status,
                                                style: TextStyle(
                                                  color: getStatusColor(status),
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),

                                          const SizedBox(width:10),

                                          IconButton(
                                            icon: const Icon(
                                              Icons.delete_outline,
                                              color: Colors.red,
                                            ),
                                            onPressed: (){
                                              confirmDelete(box,task);
                                            },
                                          ),

                                        ],
                                      ),
                                    ),
                                  );

                                },
                              ),
                      )
                    ],
                  );

                },
              ),
            ),
          ],
        ),
      ),

      floatingActionButton: FloatingActionButton(
        onPressed: (){
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context)=> const TaskFormScreen(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }

  Widget filterChip(String label){

    return ChoiceChip(
      label: Text(label),
      selected: selectedFilter == label,
      onSelected: (_){
        setState(() {
          selectedFilter = label;
        });
      },
    );
  }

  Widget statItem(String title,int value,Color color){

    return Column(
      children: [

        Text(
          value.toString(),
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),

        Text(title),

      ],
    );
  }
}