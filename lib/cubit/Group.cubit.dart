import 'dart:convert';

import 'package:blog/models/Group.model.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:shared_preferences/shared_preferences.dart';

class GroupCubit extends Cubit<List<Group>> {
  SharedPreferences? prefs;

  GroupCubit({bool autoInit = true}) : super([]) {
    if (autoInit) {
      init();
    }
  }

  Future<void> init() async {
    prefs = await SharedPreferences.getInstance();
    getGroups();
  }

  void clear() {
    emit([]);
    prefs?.remove('groups');
  }

  void getGroups() {
    final activePrefs = prefs;
    if (activePrefs == null) return;

    final List<String> groupsString = activePrefs.getStringList('groups') ?? [];
    final List<Group> groups = groupsString.map((groupString) {
      return Group.fromJson(jsonDecode(groupString) as Map<String, dynamic>);
    }).toList();

    emit(groups);
  }

  void add(Group group) {
    final currentState = List<Group>.from(state);
    currentState.add(group);
    emit(currentState);

    _saveToPrefs(currentState);
  }

  void update(Group updatedGroup) {
    final currentState = List<Group>.from(state);
    final index =
        currentState.indexWhere((existing) => existing.id == updatedGroup.id);
    if (index != -1) {
      currentState[index] = updatedGroup;
      emit(currentState);
      _saveToPrefs(currentState);
    }
  }

  void delete(Group group) {
    final currentState = List<Group>.from(state);
    currentState.removeWhere((existing) => existing.id == group.id);
    emit(currentState);

    _saveToPrefs(currentState);
  }

  void _saveToPrefs(List<Group> groups) {
    final activePrefs = prefs;
    if (activePrefs == null) return;

    final List<String> groupsString = groups.map((group) {
      return jsonEncode(group.toJson());
    }).toList();

    activePrefs.setStringList('groups', groupsString);
  }
}
