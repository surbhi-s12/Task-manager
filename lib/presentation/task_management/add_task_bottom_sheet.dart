import 'package:flutter/material.dart';
import 'package:task_manager/resources/strings.dart' show AppStrings;

class CustomBottomSheet {
  static void show(
    BuildContext context, {
    required TextEditingController controller,
    required Function() onSubmitted,
  }) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(25)),
      ),
      backgroundColor: Colors.white,
      builder: (context) {
        return Padding(
          padding: MediaQuery.of(context).viewInsets, // Avoid keyboard overlap
          child: Container(
            padding: const EdgeInsets.all(16),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  AppStrings.addTask,
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 10),
                TextField(
                  controller: controller,
                  decoration: const InputDecoration(
                    hintText: AppStrings.enterTaskTitle,
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),
                ElevatedButton(
                  onPressed: () {
                    onSubmitted();
                  },
                  child: const Text(AppStrings.addTask),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
