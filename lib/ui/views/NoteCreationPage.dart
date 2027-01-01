import 'dart:convert';

import 'package:blog/config/quill_configurations.dart';
import 'package:blog/cubit/Note.cubit.dart';
import 'package:blog/models/Group.model.dart';
import 'package:blog/models/Note.model.dart';
import 'package:blog/service/Snackbar.service.dart';
import 'package:blog/ui/list/ColorPickerListView.dart';
import 'package:blog/ui/list/GroupListVIew.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_quill/flutter_quill.dart'
    show QuillController, QuillEditor, QuillToolbar;

class NoteCreationPage extends StatefulWidget {
  final Note? note;
  final bool isEditing;

  const NoteCreationPage({
    super.key,
    this.note,
  }) : isEditing = note != null;

  @override
  _NoteCreationPageState createState() => _NoteCreationPageState();
}

class _NoteCreationPageState extends State<NoteCreationPage> {
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _descriptionController = TextEditingController();
  late QuillController _contentController;

  // Toolbar tek sefer olusturulur: flutter_quill 9.6.0 QuillToolbarClipboardButton,
  // ust widget her setState ile yeniden kuruldugunda eski ClipboardMonitor
  // zamanlayicisini iptal edemiyor (timer sizintisi). Ayni ornegi yeniden
  // kullanmak _pickTags() sonrasi gereksiz toolbar yeniden kurulumunu onler.
  late final Widget _toolbar;

  Color _selectedColor = Colors.black;
  List<Group> selectedGroups = [];

  Note? get note => widget.note;

  @override
  void initState() {
    super.initState();
    String initialContent = widget.isEditing && widget.note != null
        ? widget.note!.content
        : '[{"insert":"This is a new note\\n"}]';
    _contentController =
        QuillConfigurations.getController(jsonContent: initialContent);
    _toolbar = QuillToolbar.simple(
      configurations: QuillConfigurations.getToolbarConfigurations(
        controller: _contentController,
      ),
    );

    if (widget.isEditing && widget.note != null) {
      _selectedColor = widget.note!.color;
      _titleController.text = widget.note!.title;
      _descriptionController.text = widget.note!.description;
      selectedGroups = List<Group>.from(widget.note!.groups);
    }
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    _contentController.dispose();
    super.dispose();
  }

  void _saveNote(BuildContext context) async {
    final String title = _titleController.text.trim();
    final String description = _descriptionController.text.trim();
    final String content =
        jsonEncode(_contentController.document.toDelta().toJson());

    if (title.isNotEmpty && content.isNotEmpty) {
      if (title.length > MAX_TITLE_LENGTH) {
        SnackbarService.showErrorSnackbar(context, message: 'Title is too long');
        return;
      }

      Note note = Note(
        title: title,
        description: description,
        content: content,
        color: _selectedColor,
      );

      note.setGroup(selectedGroups);

      context.read<NoteCubit>().add(note);

      Navigator.of(context).pop();

      SnackbarService.showSuccessSnackbar(
        context,
        message: 'Note created successfully',
      );

      return;
    }

    SnackbarService.showErrorSnackbar(
      context,
      message: 'Please fill all the fields',
    );
  }

  void _updateNote(BuildContext context) {
    final String title = _titleController.text.trim();
    final String content =
        _contentController.document.toDelta().toJson().toString();

    if (title.isNotEmpty && content.isNotEmpty) {
      if (title.length > MAX_TITLE_LENGTH) {
        SnackbarService.showErrorSnackbar(context, message: 'Title is too long');
        return;
      }

      note!.title = title;
      note!.description = _descriptionController.text.trim();
      note!.content = jsonEncode(_contentController.document.toDelta().toJson());
      note!.color = _selectedColor;
      note!.setGroup(selectedGroups);

      context.read<NoteCubit>().update(note!);

      Navigator.of(context).pop();

      SnackbarService.showSuccessSnackbar(
        context,
        message: 'Note updated successfully',
      );

      return;
    }

    SnackbarService.showErrorSnackbar(
      context,
      message: 'Please fill all the fields',
    );
  }

  void _pickColor() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return ColorPickerWidget(
          onSelectColor: (Color color) {
            setState(() {
              _selectedColor = color;
            });
          },
        );
      },
    );
  }

  void _pickTags() {
    showModalBottomSheet(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (BuildContext context, StateSetter setModalState) {
            return GroupListVIew(
              selectedGroupsId:
                  selectedGroups.map((group) => group.id).toList(),
              onTap: (group) {
                final bool alreadySelected = selectedGroups
                    .any((selected) => selected.id == group.id);
                setState(() {
                  if (alreadySelected) {
                    selectedGroups
                        .removeWhere((selected) => selected.id == group.id);
                  } else {
                    selectedGroups.add(group);
                  }
                });
                setModalState(() {});
              },
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? 'Edit note' : 'New note'),
        actions: [
          IconButton(
            icon: const Icon(Icons.label),
            onPressed: _pickTags,
          ),
          Text(selectedGroups.length.toString()),
          IconButton(
            icon: const Icon(Icons.color_lens),
            onPressed: _pickColor,
          ),
          CircleAvatar(
            backgroundColor: _selectedColor,
            radius: 5,
          ),
          IconButton(
            icon: const Icon(Icons.save),
            color: Colors.green,
            onPressed: () =>
                widget.isEditing ? _updateNote(context) : _saveNote(context),
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Title',
              ),
              style: Theme.of(context).textTheme.headlineSmall,
            ),
            TextField(
              controller: _descriptionController,
              decoration: const InputDecoration(
                border: InputBorder.none,
                hintText: 'Description',
              ),
              style: Theme.of(context).textTheme.bodyMedium,
            ),
            const SizedBox(height: 16),
            _toolbar,
            const SizedBox(height: 16),
            Expanded(
              child: QuillEditor.basic(
                configurations: QuillConfigurations.getEditorConfigurations(
                  controller: _contentController,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
