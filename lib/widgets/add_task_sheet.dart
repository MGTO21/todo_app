import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../models/task.dart';
import '../providers/tasks_provider.dart';
import '../l10n/app_localizations.dart';

class AddTaskSheet extends ConsumerStatefulWidget {
  final Task? task;
  const AddTaskSheet({super.key, this.task});

  @override
  ConsumerState<AddTaskSheet> createState() => _AddTaskSheetState();
}

class _AddTaskSheetState extends ConsumerState<AddTaskSheet> {
  final _formKey = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _notes = TextEditingController();
  final _tagsController = TextEditingController();
  DateTime? _dueAt;
  Priority _priority = Priority.normal;
  String? _imagePath;
  bool _saving = false;
  bool _imageLoading = false;

  @override
  void initState() {
    super.initState();
    final t = widget.task;
    if (t != null) {
      _title.text = t.title;
      _notes.text = t.notes ?? '';
      _tagsController.text = t.tags.join(', ');
      _dueAt = t.dueAt;
      _priority = t.priority;
      _imagePath = t.imagePath;
    }
  }

  @override
  void dispose() {
    _title.dispose();
    _notes.dispose();
    _tagsController.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      firstDate: DateTime(now.year - 1),
      lastDate: DateTime(now.year + 5),
      initialDate: _dueAt ?? now,
      locale: Localizations.localeOf(context),
    );
    if (picked != null) setState(() => _dueAt = picked);
  }

  Future<void> _pickTime() async {
    final now = TimeOfDay.now();
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(
        hour: _dueAt?.hour ?? now.hour,
        minute: _dueAt?.minute ?? now.minute,
      ),
    );
    if (picked != null) {
      setState(() {
        final base = _dueAt ?? DateTime.now();
        _dueAt = DateTime(
          base.year,
          base.month,
          base.day,
          picked.hour,
          picked.minute,
        );
      });
    }
  }

  Future<void> _pickImage() async {
    await _pickImageFrom(ImageSource.gallery);
  }

  Future<void> _captureImage() async {
    await _pickImageFrom(ImageSource.camera);
  }

  Future<void> _pickImageFrom(ImageSource source) async {
    setState(() => _imageLoading = true);
    try {
      final picker = ImagePicker();
      final xfile = await picker.pickImage(
        source: source,
        maxWidth: 2048,
        imageQuality: 85,
      );
      if (xfile == null) return;
      final dir = await getApplicationDocumentsDirectory();
      final imagesDir = p.join(dir.path, 'task_images');
      final io = await Directory(imagesDir).create(recursive: true);
      final prefix = source == ImageSource.camera ? 'cam' : 'gal';
      final fileName =
          '${prefix}_${DateTime.now().millisecondsSinceEpoch}_${p.basename(xfile.path)}';
      final saved = p.join(io.path, fileName);
      await File(xfile.path).copy(saved);
      setState(() => _imagePath = saved);
    } finally {
      if (mounted) setState(() => _imageLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final viewInsets = MediaQuery.of(context).viewInsets.bottom;
    return Padding(
      padding: EdgeInsets.only(bottom: viewInsets),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(20)),
          boxShadow: const [BoxShadow(blurRadius: 16, color: Colors.black12)],
        ),
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            physics: const BouncingScrollPhysics(),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 48,
                  height: 5,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(3),
                  ),
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _title,
                  decoration: InputDecoration(
                    labelText: t.taskTitle,
                    hintText: t.taskTitleHint,
                  ),
                  validator: (v) =>
                      (v == null || v.trim().isEmpty) ? t.taskTitle : null,
                  textInputAction: TextInputAction.next,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _notes,
                  decoration: InputDecoration(labelText: t.notesOptional),
                  maxLines: 3,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: _tagsController,
                  decoration: InputDecoration(
                    labelText: t.tagsLabel,
                    hintText: t.tagsHint,
                  ),
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: _pickDate,
                        icon: const Icon(Icons.event),
                        label: Text(
                          _dueAt == null
                              ? t.dueDate
                              : '${_dueAt!.year}/${_dueAt!.month}/${_dueAt!.day}',
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    IconButton(
                      tooltip: t.pickTime,
                      onPressed: _pickTime,
                      icon: const Icon(Icons.schedule),
                    ),
                    const SizedBox(width: 4),
                    PopupMenuButton<String>(
                      tooltip: t.image,
                      icon: _imageLoading
                          ? const SizedBox(
                              width: 24,
                              height: 24,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : const Icon(Icons.image_outlined),
                      onSelected: (value) async {
                        if (value == 'gallery') {
                          await _pickImage();
                        } else if (value == 'camera') {
                          await _captureImage();
                        }
                      },
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'gallery',
                          child: Row(
                            children: [
                              const Icon(Icons.photo_library_outlined),
                              const SizedBox(width: 8),
                              Text(t.pickFromGallery),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'camera',
                          child: Row(
                            children: [
                              const Icon(Icons.photo_camera_outlined),
                              const SizedBox(width: 8),
                              Text(t.captureFromCamera),
                            ],
                          ),
                        ),
                      ],
                    ),
                    Expanded(
                      child: SegmentedButton<Priority>(
                        segments: [
                          ButtonSegment(
                            value: Priority.low,
                            icon: const Icon(Icons.south),
                            label: Text(t.priorityLow),
                          ),
                          ButtonSegment(
                            value: Priority.normal,
                            icon: const Icon(Icons.drag_handle),
                            label: Text(t.priorityNormal),
                          ),
                          ButtonSegment(
                            value: Priority.high,
                            icon: const Icon(Icons.north),
                            label: Text(t.priorityHigh),
                          ),
                          ButtonSegment(
                            value: Priority.urgent,
                            icon: const Icon(Icons.priority_high),
                            label: Text(t.priorityUrgent),
                          ),
                        ],
                        selected: {_priority},
                        onSelectionChanged: (s) =>
                            setState(() => _priority = s.first),
                      ),
                    ),
                  ],
                ),
                if (_imagePath != null && _imagePath!.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: Stack(
                      alignment: AlignmentDirectional.topEnd,
                      children: [
                        Image.file(
                          File(_imagePath!),
                          width: double.infinity,
                          height: 160,
                          fit: BoxFit.cover,
                        ),
                        Padding(
                          padding: const EdgeInsets.all(8.0),
                          child: CircleAvatar(
                            backgroundColor: Theme.of(
                              context,
                            ).colorScheme.surfaceContainer,
                            child: IconButton(
                              icon: const Icon(Icons.close),
                              onPressed: () =>
                                  setState(() => _imagePath = null),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    icon: _saving
                        ? const SizedBox(
                            width: 18,
                            height: 18,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              color: Colors.white,
                            ),
                          )
                        : Icon(
                            widget.task == null
                                ? Icons.add_task
                                : Icons.save_outlined,
                          ),
                    label: Text(widget.task == null ? t.add : t.save),
                    onPressed: (_saving || _imageLoading)
                        ? null
                        : () async {
                            if (!(_formKey.currentState?.validate() ?? false)) {
                              return;
                            }
                            setState(() => _saving = true);
                            try {
                              final rawTags = _tagsController.text.trim();
                              final tags = rawTags.isEmpty
                                  ? <String>[]
                                  : rawTags
                                        .split(',')
                                        .map((e) => e.trim())
                                        .where((e) => e.isNotEmpty)
                                        .toList();
                              if (widget.task == null) {
                                await ref
                                    .read(tasksProvider.notifier)
                                    .addTask(
                                      title: _title.text,
                                      notes: _notes.text.isEmpty
                                          ? null
                                          : _notes.text,
                                      dueAt: _dueAt,
                                      priority: _priority,
                                      tags: tags,
                                      imagePath: _imagePath,
                                    );
                              } else {
                                final updated = widget.task!.copyWith(
                                  title: _title.text,
                                  notes: _notes.text.isEmpty
                                      ? null
                                      : _notes.text,
                                  dueAt: _dueAt,
                                  priority: _priority,
                                  tags: tags,
                                  imagePath: _imagePath,
                                );
                                await ref
                                    .read(tasksProvider.notifier)
                                    .updateTask(updated);
                              }
                              if (mounted) Navigator.of(context).pop();
                            } finally {
                              if (mounted) setState(() => _saving = false);
                            }
                          },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
