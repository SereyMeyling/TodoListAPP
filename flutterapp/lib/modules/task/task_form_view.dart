import 'package:demo_sccess_refresh_token_app/models/task/task.dart';
import 'package:demo_sccess_refresh_token_app/modules/task/task_controller.dart';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:demo_sccess_refresh_token_app/constants/colors.dart';
import 'package:demo_sccess_refresh_token_app/core/services/notification_service.dart';

class TaskFormView extends StatefulWidget {
  const TaskFormView({super.key});

  @override
  State<TaskFormView> createState() => _TaskFormViewState();
}

class _TaskFormViewState extends State<TaskFormView> {
  final controller = Get.find<TaskController>();
  late final Task? editingTask;

  late TextEditingController titleCtrl;
  late TextEditingController descCtrl;
  late TextEditingController categoryCtrl;

  Priority priority = Priority.medium;
  DateTime? deadline;
  bool isSaving = false;
  @override
  void initState() {
    titleCtrl = TextEditingController();
    descCtrl = TextEditingController();
    categoryCtrl = TextEditingController();

    super.initState();

    editingTask = Get.arguments as Task?;

    if (editingTask != null) {
      titleCtrl.text = editingTask!.title;
      descCtrl.text = editingTask!.description ?? '';
      categoryCtrl.text = editingTask!.category ?? '';
      priority = editingTask!.priority;
      deadline = editingTask!.deadline;
    }
  }

  @override
  void dispose() {
    titleCtrl.dispose();
    descCtrl.dispose();
    categoryCtrl.dispose();
    super.dispose();
  }

  Future<void> _pickDeadline() async {
    // Step 1: Pick date
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: deadline ?? DateTime.now(),
      firstDate: DateTime.now().subtract(const Duration(days: 1)),
      lastDate: DateTime.now().add(const Duration(days: 365 * 3)),
    );

    if (pickedDate == null) return;

    // Step 2: Pick time
    final pickedTime = await showTimePicker(
      context: context,
      initialTime: deadline != null
          ? TimeOfDay.fromDateTime(deadline!)
          : TimeOfDay.now(),
    );

    if (pickedTime == null) return;

    // Step 3: Combine date + time
    final selectedDateTime = DateTime(
      pickedDate.year,
      pickedDate.month,
      pickedDate.day,
      pickedTime.hour,
      pickedTime.minute,
    );

    setState(() {
      deadline = selectedDateTime;
    });
  }

  Future<void> _save() async {
    if (titleCtrl.text.trim().isEmpty) {
      Get.snackbar("Error", "Title is required");
      return;
    }

    if (isSaving) return;

    setState(() {
      isSaving = true;
    });

    final task = Task(
      id: editingTask?.id,
      title: titleCtrl.text.trim(),
      description: descCtrl.text.trim().isEmpty ? null : descCtrl.text.trim(),
      priority: priority,
      category: categoryCtrl.text.trim().isEmpty
          ? null
          : categoryCtrl.text.trim(),
      createdAt: editingTask?.createdAt ?? DateTime.now(),
      deadline: deadline,
      isCompleted: editingTask?.isCompleted ?? false,
    );

    bool success = false;

    try {
      if (editingTask == null) {
        success = await controller.addTask(task);
      } else {
        success = await controller.editTask(task);
      }

      if (!mounted) return;

      if (!success) {
        setState(() {
          isSaving = false;
        });
        return;
      }

      // Schedule notification
      if (deadline != null && task.id != null) {
        try {
          await NotificationService.scheduleTaskReminder(
            id: task.id!,
            title: task.title,
            deadline: deadline!,
          );
        } catch (e) {
          debugPrint("⚠️ Notification scheduling failed: $e");
        }
      }

      if (!mounted) return;

      Get.back();
    } catch (e) {
      debugPrint("❌ Save task error: $e");

      if (!mounted) return;

      Get.snackbar("Error", "Failed to save task: $e");

      setState(() {
        isSaving = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = editingTask != null;
    return Scaffold(
      appBar: AppBar(title: Text(isEditing ? "Edit Task" : "New Task")),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: titleCtrl,
              decoration: const InputDecoration(labelText: "Title"),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: descCtrl,
              decoration: const InputDecoration(labelText: "Description"),
              maxLines: 3,
            ),
            const SizedBox(height: 12),
            TextField(
              controller: categoryCtrl,
              decoration: const InputDecoration(labelText: "Category"),
            ),
            const SizedBox(height: 16),
            const Text(
              "Priority",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            Wrap(
              spacing: 8,
              children: Priority.values.map((p) {
                return ChoiceChip(
                  label: Text(p.name),
                  selected: priority == p,
                  onSelected: (_) => setState(() => priority = p),
                );
              }).toList(),
            ),
            const SizedBox(height: 16),
            ListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(
                deadline == null
                    ? "No deadline"
                    : "Deadline: ${deadline!.day.toString().padLeft(2, '0')}/"
                          "${deadline!.month.toString().padLeft(2, '0')}/"
                          "${deadline!.year} "
                          "${TimeOfDay.fromDateTime(deadline!).format(context)}",
              ),
              subtitle: deadline == null
                  ? null
                  : const Text("Notification will remind you at this time"),
              leading: const Icon(Icons.schedule),
              trailing: const Icon(Icons.edit_calendar),
              onTap: _pickDeadline,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.darkNavy,
                  foregroundColor: Colors.white,
                ),
                onPressed: isSaving ? null : _save,
                child: isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(isEditing ? "Update Task" : "Add Task"),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
