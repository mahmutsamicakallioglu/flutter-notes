import 'dart:convert';

import 'package:blog/models/Group.model.dart';
import 'package:blog/models/Note.model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class NoteCubit extends Cubit<List<Note>> {
  SharedPreferences? prefs;

  NoteCubit({bool autoInit = true}) : super([]) {
    if (autoInit) {
      init();
    }
  }

  Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
    getNotes();
  }

  void clear() {
    emit([]);
    prefs?.remove('notes');
  }

  void getNotes() {
    final activePrefs = prefs;
    if (activePrefs == null) return;

    final String storedData = activePrefs.getString('notes') ?? '[]';
    final List<dynamic> jsonData = json.decode(storedData) as List<dynamic>;
    final List<Note> loadedNotes = jsonData
        .map((jsonItem) => Note.fromJson(jsonItem as Map<String, dynamic>))
        .toList();

    emit(loadedNotes);
  }

  void add(Note note) {
    final currentState = List<Note>.from(state);
    currentState.add(note);
    emit(currentState);
    _saveToPrefs();
  }

  void update(Note note) {
    final currentState = List<Note>.from(state);
    final index = currentState.indexWhere((element) => element.id == note.id);
    if (index != -1) {
      currentState[index] = note;
      emit(currentState);
      _saveToPrefs();
    }
  }

  void delete(Note note) {
    final currentState = List<Note>.from(state);
    currentState.removeWhere((element) => element.id == note.id);
    emit(currentState);
    _saveToPrefs();
  }

  void removeFromGroup(Note note, Group group) {
    final currentState = List<Note>.from(state);
    final index = currentState.indexWhere((element) => element.id == note.id);
    if (index != -1) {
      currentState[index].removeGroupById(group.id);
      emit(currentState);
      _saveToPrefs();
    }
  }

  void removeGroup(Group group) {
    removeGroupById(group.id);
  }

  void removeGroupById(String groupId) {
    final currentState = List<Note>.from(state);
    for (final note in currentState) {
      note.removeGroupById(groupId);
    }
    emit(currentState);
    _saveToPrefs();
  }

  void syncGroup(Group updatedGroup) {
    final currentState = List<Note>.from(state);
    bool changed = false;
    for (final note in currentState) {
      for (int i = 0; i < note.groups.length; i++) {
        if (note.groups[i].id == updatedGroup.id) {
          note.groups[i] = updatedGroup;
          changed = true;
        }
      }
    }
    if (changed) {
      emit(currentState);
      _saveToPrefs();
    }
  }

  void _saveToPrefs() {
    final activePrefs = prefs;
    if (activePrefs == null) return;

    final String jsonData =
        json.encode(state.map((note) => note.toJson()).toList());
    activePrefs.setString('notes', jsonData);
  }
}
