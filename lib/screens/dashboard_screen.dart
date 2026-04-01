import 'package:flutter/material.dart';
import '../models/task.dart';
import '../models/category.dart';
import '../utils/app_strings.dart';
import '../widgets/task_card.dart';
import '../widgets/add_task_sheet.dart';

class DashboardScreen extends StatefulWidget {
  final String currentLang;
  final VoidCallback onLanguageToggle;

  const DashboardScreen({
    super.key,
    required this.currentLang,
    required this.onLanguageToggle,
  });

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late List<TaskCategory> _categories;
  late PageController _pageController;
  int _selectedCategoryIndex = 0;
  bool _isMuted = false;

  final List<Task> _tasks = [];

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: 0);
    _initializeDefaults();
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _initializeDefaults() {
    _categories = [
      TaskCategory(
        id: 'all',
        name: 'cat_all',
        color: Colors.grey,
        isDefault: true,
      ),
      TaskCategory(
        id: 'work',
        name: 'cat_work',
        color: const Color(0xFF4F46E5),
        isDefault: true,
      ),
      TaskCategory(
        id: 'personal',
        name: 'cat_personal',
        color: const Color(0xFFEC4899),
        isDefault: true,
      ),
      TaskCategory(
        id: 'health',
        name: 'cat_health',
        color: const Color(0xFF10B981),
        isDefault: true,
      ),
    ];

    _tasks.addAll([
      Task(
        id: '1',
        title: 'Proje Raporunu Hazırla',
        description: 'Q4 finansalları için sunum hazırlanacak',
        dueDate: DateTime.now().add(const Duration(hours: 2)),
        categoryId: 'work',
      ),
      Task(
        id: '2',
        title: 'Koşu Yap',
        description: 'Sahilde 5km hafif tempo, su almayı unutma',
        dueDate: DateTime.now().add(const Duration(hours: 5)),
        categoryId: 'health',
      ),
    ]);
  }

  String t(String key) => AppStrings.get(key, widget.currentLang);

  List<Task> _getTasksForCategory(String categoryId) {
    if (categoryId == 'all') return _tasks;
    return _tasks.where((t) => t.categoryId == categoryId).toList();
  }

  void _addTask(Task task) {
    setState(() {
      _tasks.add(task);
    });
  }

  TaskCategory _addCategory(String name, Color color) {
    final newId = DateTime.now().millisecondsSinceEpoch.toString();

    final newCat = TaskCategory(
      id: newId,
      name: name,
      color: color,
      isDefault: false,
    );

    setState(() {
      _categories.add(newCat);
    });

    return newCat;
  }

  void _deleteCategory(int index) {
    final cat = _categories[index];
    if (cat.id == 'all') return;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t('delete_cat_title')),
        content: Text(t('delete_cat_content')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text(
              t('cancel'),
              style: const TextStyle(color: Colors.black87),
            ),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.red),
            onPressed: () {
              // 1. Capture data for Undo
              final deletedCategory = cat;
              final deletedTasks = _tasks
                  .where((t) => t.categoryId == cat.id)
                  .toList();

              setState(() {
                _tasks.removeWhere((t) => t.categoryId == cat.id);
                _categories.removeAt(index);

                _selectedCategoryIndex = 0;
                if (_pageController.hasClients) {
                  _pageController.jumpToPage(0);
                }
              });
              Navigator.pop(ctx);

              // 2. Show SnackBar with Undo
              ScaffoldMessenger.of(context).clearSnackBars();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(t('delete_cat_success')),
                  duration: const Duration(seconds: 2),
                  behavior: SnackBarBehavior.floating,
                  action: SnackBarAction(
                    label: t('undo'),
                    onPressed: () {
                      setState(() {
                        _categories.insert(index, deletedCategory);
                        _tasks.addAll(deletedTasks);
                      });
                    },
                  ),
                ),
              );
            },
            child: Text(t('delete')),
          ),
        ],
      ),
    );
  }

  void _toggleTask(String id) {
    setState(() {
      final index = _tasks.indexWhere((t) => t.id == id);
      if (index != -1) {
        _tasks[index].isCompleted = !_tasks[index].isCompleted;
      }
    });
  }

  void _deleteTask(String id) {
    final taskIndex = _tasks.indexWhere((t) => t.id == id);
    final deletedTask = _tasks[taskIndex];
    setState(() {
      _tasks.removeAt(taskIndex);
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(t('delete_undo')),
        duration: const Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: t('undo'),
          onPressed: () {
            setState(() {
              _tasks.insert(taskIndex, deletedTask);
            });
          },
        ),
      ),
    );
  }

  void _toggleMute() {
    setState(() {
      _isMuted = !_isMuted;
    });
    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(_isMuted ? t('muted') : t('unmuted')),
        duration: const Duration(seconds: 1),
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  void _onCategorySelected(int index) {
    setState(() {
      _selectedCategoryIndex = index;
    });
    _pageController.animateToPage(
      index,
      duration: const Duration(milliseconds: 300),
      curve: Curves.easeInOut,
    );
  }

  void _onPageChanged(int index) {
    setState(() {
      _selectedCategoryIndex = index;
    });
  }

  String _getMotivationalMessage(double progress) {
    if (progress >= 1.0) return t('mot_100');
    if (progress >= 0.9) return t('mot_90');
    if (progress >= 0.7) return t('mot_70');
    if (progress >= 0.5) return t('mot_50');
    if (progress >= 0.3) return t('mot_30');
    return t('mot_0');
  }

  Color _getMotivationColor(double progress) {
    if (progress >= 1.0) return const Color(0xFF10B981);
    if (progress >= 0.7) return const Color(0xFF4F46E5);
    if (progress >= 0.3) return const Color(0xFFF59E0B);
    return Colors.white70;
  }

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
              // FIXED: Replaced withOpacity(0.2)
              border: isSelected
                  ? Border.all(color: Colors.black, width: 2.5)
                  : Border.all(color: Colors.grey.withAlpha(51)),
              // FIXED: Replaced withOpacity(0.4)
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

  void _showAddCategoryDialog() {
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
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(20),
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
                    _addCategory(controller.text, selectedColor);
                    Future.delayed(const Duration(milliseconds: 100), () {
                      if (_pageController.hasClients) {
                        _onCategorySelected(_categories.length - 1);
                      }
                    });
                    Navigator.pop(ctx);
                  }
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4F46E5),
                  foregroundColor: Colors.white,
                ),
                child: Text(t('create_cat_button')),
              ),
            ],
          );
        },
      ),
    );
  }

  void _showAddTaskSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddTaskSheet(
        onAdd: _addTask,
        currentLang: widget.currentLang,
        categories: _categories,
        onAddCategory: _addCategory,
      ),
    );
  }

  Widget _buildDismissBackground() {
    return Container(
      margin: const EdgeInsets.symmetric(vertical: 10),
      decoration: BoxDecoration(
        color: Colors.red[100],
        borderRadius: BorderRadius.circular(20),
      ),
      alignment: Alignment.centerRight,
      padding: const EdgeInsets.only(right: 20),
      child: const Icon(Icons.delete_outline, color: Colors.red, size: 30),
    );
  }

  @override
  Widget build(BuildContext context) {
    final total = _tasks.length;
    final completed = _tasks.where((t) => t.isCompleted).length;
    final progress = total == 0 ? 0.0 : completed / total;

    return Scaffold(
      body: Column(
        children: [
          _buildHeader(context, progress, completed, total),
          Container(
            height: 48,
            margin: const EdgeInsets.symmetric(vertical: 20),
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20),
              children: [
                ...List.generate(_categories.length, (index) {
                  final cat = _categories[index];
                  final isSelected = _selectedCategoryIndex == index;
                  final displayName = cat.isDefault ? t(cat.name) : cat.name;

                  return GestureDetector(
                    onTap: () => _onCategorySelected(index),
                    onLongPress: () => _deleteCategory(index),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 300),
                      margin: const EdgeInsets.only(right: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 10),
                      constraints: const BoxConstraints(minWidth: 80),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: isSelected ? Colors.black : Colors.white,
                        borderRadius: BorderRadius.circular(30),
                        boxShadow: isSelected
                            // FIXED: Replaced withOpacity(0.3)
                            ? [
                                BoxShadow(
                                  color: Colors.black.withAlpha(76),
                                  blurRadius: 8,
                                  offset: const Offset(0, 4),
                                ),
                              ]
                            // FIXED: Replaced withOpacity(0.1)
                            : [
                                BoxShadow(
                                  color: Colors.grey.withAlpha(25),
                                  blurRadius: 4,
                                  offset: const Offset(0, 2),
                                ),
                              ],
                      ),
                      child: Text(
                        displayName.toUpperCase(),
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: isSelected ? Colors.white : Colors.grey[700],
                          fontWeight: FontWeight.bold,
                          fontSize: 11,
                        ),
                      ),
                    ),
                  );
                }),
                GestureDetector(
                  onTap: _showAddCategoryDialog,
                  child: Container(
                    margin: const EdgeInsets.only(right: 12),
                    padding: const EdgeInsets.symmetric(horizontal: 10),
                    constraints: const BoxConstraints(minWidth: 80),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      // FIXED: Replaced withOpacity(0.1)
                      color: const Color(0xFF4F46E5).withAlpha(25),
                      borderRadius: BorderRadius.circular(30),
                      border: Border.all(
                        color: const Color(0xFF4F46E5),
                        width: 1.5,
                      ),
                    ),
                    child: const Icon(
                      Icons.add,
                      color: Color(0xFF4F46E5),
                      size: 22,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: PageView.builder(
              controller: _pageController,
              onPageChanged: _onPageChanged,
              itemCount: _categories.length,
              itemBuilder: (context, index) {
                final cat = _categories[index];
                final catTasks = _getTasksForCategory(cat.id);

                if (catTasks.isEmpty) {
                  return Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.assignment_outlined,
                          size: 60,
                          color: Colors.grey[300],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          t('empty_list'),
                          style: TextStyle(color: Colors.grey[400]),
                        ),
                      ],
                    ),
                  );
                }

                return ListView.builder(
                  padding: const EdgeInsets.fromLTRB(20, 0, 20, 80),
                  itemCount: catTasks.length,
                  itemBuilder: (ctx, i) {
                    final task = catTasks[i];
                    return Dismissible(
                      key: Key(task.id),
                      background: _buildDismissBackground(),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => _deleteTask(task.id),
                      child: TaskCard(
                        task: task,
                        onToggle: () => _toggleTask(task.id),
                        category: _categories.firstWhere(
                          (c) => c.id == task.categoryId,
                          orElse: () => _categories[0],
                        ),
                        langCode: widget.currentLang,
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showAddTaskSheet(context),
        backgroundColor: Colors.black,
        label: Text(t('new_task'), style: const TextStyle(color: Colors.white)),
        icon: const Icon(Icons.add, color: Colors.white),
      ),
    );
  }

  Widget _buildHeader(
    BuildContext context,
    double progress,
    int completed,
    int total,
  ) {
    return Container(
      width: double.infinity,
      constraints: const BoxConstraints(minHeight: 280),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF4F46E5), Color(0xFF6366F1)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(40),
          bottomRight: Radius.circular(40),
        ),
      ),
      padding: EdgeInsets.only(
        top: MediaQuery.of(context).padding.top + 20,
        left: 25,
        right: 25,
        bottom: 30,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      t('hello'),
                      style: const TextStyle(
                        color: Colors.white70,
                        fontSize: 16,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      t('subtitle'),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                      maxLines: 2,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 10),
              Row(
                children: [
                  GestureDetector(
                    onTap: widget.onLanguageToggle,
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.white24,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        t('switch_lang'),
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 12,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 10),
                  IconButton(
                    onPressed: _toggleMute,
                    icon: Icon(
                      _isMuted
                          ? Icons.notifications_off_outlined
                          : Icons.notifications_outlined,
                      color: Colors.white,
                    ),
                    style: IconButton.styleFrom(
                      backgroundColor: Colors.white24,
                    ),
                  ),
                ],
              ),
            ],
          ),
          const SizedBox(height: 30),
          Container(
            padding: const EdgeInsets.all(20),
            decoration: BoxDecoration(
              // FIXED: Replaced withOpacity(0.15)
              color: Colors.white.withAlpha(38),
              borderRadius: BorderRadius.circular(25),
              border: Border.all(color: Colors.white30),
            ),
            child: Row(
              children: [
                TweenAnimationBuilder<double>(
                  tween: Tween<double>(begin: 0.0, end: progress),
                  duration: const Duration(seconds: 1),
                  curve: Curves.easeOutCubic,
                  builder: (context, value, child) {
                    return Stack(
                      alignment: Alignment.center,
                      children: [
                        SizedBox(
                          width: 60,
                          height: 60,
                          child: CircularProgressIndicator(
                            value: value,
                            backgroundColor: Colors.white24,
                            color: _getMotivationColor(value),
                            strokeWidth: 8,
                            strokeCap: StrokeCap.round,
                          ),
                        ),
                        Text(
                          "${(value * 100).toInt()}%",
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 14,
                          ),
                        ),
                      ],
                    );
                  },
                ),
                const SizedBox(width: 20),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '$completed / $total ${t('tasks_completed')}',
                        style: const TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                      ),
                      const SizedBox(height: 8),
                      AnimatedSwitcher(
                        duration: const Duration(milliseconds: 500),
                        child: Text(
                          _getMotivationalMessage(progress),
                          key: ValueKey<String>(
                            _getMotivationalMessage(progress),
                          ),
                          style: TextStyle(
                            // FIXED: Replaced withOpacity(0.9)
                            color: Colors.white.withAlpha(230),
                            fontSize: 15,
                            fontWeight: FontWeight.w500,
                            height: 1.3,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
