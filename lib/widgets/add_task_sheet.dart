import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/category.dart';
import '../utils/app_strings.dart';

class AddTaskSheet extends StatefulWidget {
  final Function(Task) onAdd;
  final String currentLang;
  final List<TaskCategory> categories;
  final Function(String, Color) onAddCategory;

  const AddTaskSheet({
    super.key,
    required this.onAdd,
    required this.currentLang,
    required this.categories,
    required this.onAddCategory,
  });

  @override
  State<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends State<AddTaskSheet> {
  final _titleController = TextEditingController();
  final _descController = TextEditingController();
  DateTime _selectedDate = DateTime.now();
  late String _selectedCategoryId;
  String? _locallyAddedCatId;

  @override
  void initState() {
    super.initState();
    final hasPersonal = widget.categories.any((c) => c.id == 'personal');
    _selectedCategoryId = hasPersonal ? 'personal' : widget.categories.first.id;
  }

  String t(String key) => AppStrings.get(key, widget.currentLang);

  // Helper widget for Color Picker
  Widget _buildColorPicker(
    Color selectedColor,
    Function(Color) onColorSelected,
  ) {
    final colors = [
      const Color(0xFF4F46E5), // Indigo
      const Color(0xFFEC4899), // Pink
      const Color(0xFF10B981), // Emerald
      const Color(0xFFF59E0B), // Amber
      const Color(0xFFEF4444), // Red
      const Color(0xFF3B82F6), // Blue
      const Color(0xFF8B5CF6), // Violet
    ];

    return Wrap(
      spacing: 12,
      runSpacing: 10,
      children: colors.map((color) {
        final isSelected = selectedColor == color;
        return GestureDetector(
          onTap: () => onColorSelected(color),
          child: Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              // FIXED: Replaced withOpacity(0.2) -> withAlpha(51)
              border: isSelected
                  ? Border.all(color: Colors.black, width: 2.5)
                  : Border.all(color: Colors.grey.withAlpha(51)),
              // FIXED: Replaced withOpacity(0.4) -> withAlpha(102)
              boxShadow: isSelected
                  ? [
                      BoxShadow(
                        color: color.withAlpha(102),
                        blurRadius: 8,
                        spreadRadius: 2,
                      ),
                    ]
                  : null,
            ),
            child: isSelected
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : null,
          ),
        );
      }).toList(),
    );
  }

  void _showAddCategoryDialogInsideSheet() {
    final controller = TextEditingController();
    Color selectedColor = const Color(0xFF4F46E5);

    showDialog(
      context: context,
      builder: (ctx) => StatefulBuilder(
        builder: (context, setDialogState) {
          return AlertDialog(
            title: Text(t('new_category')),
            content: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TextField(
                  controller: controller,
                  decoration: InputDecoration(
                    hintText: t('cat_name_hint'),
                    filled: true,
                    fillColor: Colors.grey[100],
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(10),
                      borderSide: BorderSide.none,
                    ),
                  ),
                  autofocus: true,
                ),
                const SizedBox(height: 20),
                Text(
                  "Renk Seç",
                  style: TextStyle(
                    color: Colors.grey[700],
                    fontSize: 13,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                _buildColorPicker(selectedColor, (color) {
                  setDialogState(() => selectedColor = color);
                }),
              ],
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(ctx),
                child: Text(
                  t('cancel'),
                  style: const TextStyle(color: Colors.black87),
                ),
              ),
              ElevatedButton(
                onPressed: () {
                  if (controller.text.isNotEmpty) {
                    final newCat = widget.onAddCategory(
                      controller.text,
                      selectedColor,
                    );

                    setState(() {
                      if (newCat is TaskCategory) {
                        _selectedCategoryId = newCat.id;
                        _locallyAddedCatId = newCat.id;
                      }
                    });
                    Navigator.pop(ctx);
                  }
                },
                child: Text(t('create_cat_button')),
              ),
            ],
          );
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    // Prepare sorted list for display: Newly added first, then the rest
    final displayCategories = widget.categories
        .where((c) => c.id != 'all')
        .toList();

    if (_locallyAddedCatId != null) {
      final index = displayCategories.indexWhere(
        (c) => c.id == _locallyAddedCatId,
      );
      if (index != -1) {
        final cat = displayCategories.removeAt(index);
        displayCategories.insert(0, cat);
      }
    }

    return Container(
      height: MediaQuery.of(context).size.height * 0.85,
      decoration: const BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(30)),
      ),
      padding: const EdgeInsets.all(25),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t('new_task'),
                style: const TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                ),
              ),
              IconButton(
                onPressed: () => Navigator.pop(context),
                icon: const Icon(Icons.close),
              ),
            ],
          ),
          const SizedBox(height: 30),
          TextField(
            controller: _titleController,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            decoration: InputDecoration(
              hintText: t('title_hint'),
              border: InputBorder.none,
              hintStyle: TextStyle(color: Colors.grey[400]),
            ),
          ),
          const Divider(),
          TextField(
            controller: _descController,
            maxLines: 3,
            decoration: InputDecoration(
              hintText: t('desc_hint'),
              border: InputBorder.none,
              hintStyle: TextStyle(color: Colors.grey[400]),
            ),
          ),
          const SizedBox(height: 20),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                t('category_label'),
                style: const TextStyle(
                  fontWeight: FontWeight.bold,
                  color: Colors.grey,
                ),
              ),
              TextButton.icon(
                onPressed: _showAddCategoryDialogInsideSheet,
                icon: const Icon(Icons.add, size: 16),
                label: Text(t('new_category')),
              ),
            ],
          ),
          const SizedBox(height: 10),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: displayCategories.map((cat) {
                final isSelected = _selectedCategoryId == cat.id;
                final displayName = cat.isDefault ? t(cat.name) : cat.name;

                return GestureDetector(
                  onTap: () => setState(() => _selectedCategoryId = cat.id),
                  child: Container(
                    margin: const EdgeInsets.only(right: 10),
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: isSelected ? Colors.black : Colors.grey[100],
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      displayName,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.black,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          Text(
            t('date_label'),
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              color: Colors.grey,
            ),
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final date = await showDatePicker(
                      context: context,
                      initialDate: _selectedDate,
                      firstDate: DateTime.now(),
                      lastDate: DateTime(2030),
                    );
                    if (date != null) {
                      setState(() => _selectedDate = date);
                    }
                  },
                  icon: const Icon(Icons.calendar_month),
                  label: Text(
                    "${_selectedDate.day}/${_selectedDate.month}/${_selectedDate.year}",
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    side: BorderSide(color: Colors.grey[300]!),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final time = await showTimePicker(
                      context: context,
                      initialTime: TimeOfDay.fromDateTime(_selectedDate),
                    );
                    if (time != null) {
                      setState(() {
                        _selectedDate = DateTime(
                          _selectedDate.year,
                          _selectedDate.month,
                          _selectedDate.day,
                          time.hour,
                          time.minute,
                        );
                      });
                    }
                  },
                  icon: const Icon(Icons.access_time),
                  label: Text(
                    "${_selectedDate.hour}:${_selectedDate.minute.toString().padLeft(2, '0')}",
                  ),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: Colors.black,
                    side: BorderSide(color: Colors.grey[300]!),
                    padding: const EdgeInsets.symmetric(vertical: 15),
                  ),
                ),
              ),
            ],
          ),
          const Spacer(),
          SizedBox(
            width: double.infinity,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFF4F46E5),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(vertical: 18),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(15),
                ),
                elevation: 5,
                // FIXED: Replaced withOpacity(0.4)
                shadowColor: const Color(0xFF4F46E5).withAlpha(102),
              ),
              onPressed: () {
                if (_titleController.text.isNotEmpty) {
                  final newTask = Task(
                    id: DateTime.now().toString(),
                    title: _titleController.text,
                    description: _descController.text,
                    dueDate: _selectedDate,
                    categoryId: _selectedCategoryId,
                  );
                  widget.onAdd(newTask);
                  Navigator.pop(context);
                }
              },
              child: Text(
                t('save_button'),
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
