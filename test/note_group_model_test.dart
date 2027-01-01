import 'package:blog/cubit/Group.cubit.dart';
import 'package:blog/cubit/Note.cubit.dart';
import 'package:blog/models/Group.model.dart';
import 'package:blog/models/Note.model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Issue #1 — Note & Group Model Kaliciligi, Esitlik ve Cubit Guvenligi', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    test('T1 [Normal / AK5]: Note.toJson ve Note.fromJson tum alanlari (id, createdAt, groups) birebir korur', () {
      final fixedDate = DateTime.utc(2026, 12, 22, 14, 30);
      final schoolGroup = Group(
        id: 'grp-okul-1',
        name: 'Okul',
        description: 'Ders notlari',
        color: Colors.blue,
        icon: Icons.school,
        createdAt: fixedDate,
      );

      final originalNote = Note(
        id: 'note-101',
        title: 'Yazilim Muh',
        description: 'Asama 2 Notu',
        content: '[{"insert":"Test metni\\n"}]',
        color: Colors.indigo,
        createdAt: fixedDate,
        groups: [schoolGroup],
      );

      final restoredNote = Note.fromJson(originalNote.toJson());

      expect(restoredNote.id, equals('note-101'));
      expect(restoredNote.createdAt, equals(fixedDate));
      expect(restoredNote.title, equals('Yazilim Muh'));
      expect(restoredNote.description, equals('Asama 2 Notu'));
      expect(restoredNote.content, equals('[{"insert":"Test metni\\n"}]'));
      expect(restoredNote.color.value, equals(Colors.indigo.value));
      expect(restoredNote.groups.length, equals(1));
      expect(restoredNote.groups.first.id, equals('grp-okul-1'));
    });

    test('T2 [Normal / AK5]: Farkli JSON okumalarindan uretilen ayni ID\'li Group nesneleri degerce esittir', () {
      final groupA = Group(id: 'grp-42', name: 'Proje', icon: Icons.work);
      final groupB = Group.fromJson(groupA.toJson());

      expect(identical(groupA, groupB), isFalse);
      expect(groupA, equals(groupB));
      expect(groupA.hashCode, equals(groupB.hashCode));
      expect([groupA].contains(groupB), isTrue);
    });

    test('T3 [Normal / AK5]: NoteCubit.syncGroup ve removeGroupById bagli notlari gunceller', () async {
      final noteCubit = NoteCubit(autoInit: false);
      await noteCubit.init();

      final group = Group(id: 'grp-sync', name: 'Eski Ad', color: Colors.red);
      final note = Note(id: 'n-sync', title: 'Not 1', groups: [group]);
      noteCubit.add(note);

      final renamedGroup = Group(id: 'grp-sync', name: 'Yeni Ad', color: Colors.green);
      noteCubit.syncGroup(renamedGroup);

      expect(noteCubit.state.first.groups.first.name, equals('Yeni Ad'));
      expect(noteCubit.state.first.groups.first.color.value, equals(Colors.green.value));

      noteCubit.removeGroupById('grp-sync');
      expect(noteCubit.state.first.groups, isEmpty);
      await noteCubit.close();
    });

    test('T4 [Olumsuz-Hata / AK6]: SharedPreferences baslatilmadan (prefs == null) Cubit cagrilari cokmez', () async {
      final uninitializedNoteCubit = NoteCubit(autoInit: false);
      final uninitializedGroupCubit = GroupCubit(autoInit: false);

      expect(uninitializedNoteCubit.prefs, isNull);
      expect(uninitializedGroupCubit.prefs, isNull);

      final group = Group(id: 'g-safe', name: 'Guvenli Grup');
      final note = Note(id: 'n-safe', title: 'Guvenli Not', groups: [group]);

      expect(() => uninitializedGroupCubit.getGroups(), returnsNormally);
      expect(() => uninitializedGroupCubit.add(group), returnsNormally);
      expect(() => uninitializedNoteCubit.getNotes(), returnsNormally);
      expect(() => uninitializedNoteCubit.add(note), returnsNormally);
      expect(() => uninitializedNoteCubit.clear(), returnsNormally);

      expect(uninitializedGroupCubit.state.length, equals(1));
      await uninitializedNoteCubit.close();
      await uninitializedGroupCubit.close();
    });

    test('T5 [Sinir Durumu]: Bos grup listesi ve MAX_TITLE_LENGTH (20) sinirini asan baslik kurucuda kirpilir', () {
      final exact20Title = '12345678901234567890';
      final over20Title = '1234567890123456789012345';

      final noteExact = Note(id: 'n-20', title: exact20Title);
      final noteOver = Note(id: 'n-25', title: over20Title);

      expect(noteExact.title, equals(exact20Title));
      expect(noteOver.title, equals('12345678901234567890...'));
      expect(noteExact.groups, isEmpty);
    });

    test('T6 [Kod Incelemesi / Olumsuz-Sinir]: Bozuk createdAt dizgesi cokmez ve addGroup mukerrer ID eklemez', () {
      final brokenJsonNote = Note.fromJson({
        'id': 'note-broken-date',
        'title': 'Tarih Testi',
        'description': '',
        'content': '',
        'createdAt': 'gecersiz-tarih-formati',
      });

      expect(brokenJsonNote.id, equals('note-broken-date'));
      expect(brokenJsonNote.createdAt, isNotNull);

      final group1 = Group(id: 'grp-dup', name: 'Okul');
      final group2SameId = Group(id: 'grp-dup', name: 'Okul Kopya');
      brokenJsonNote.addGroup(group1);
      brokenJsonNote.addGroup(group2SameId);

      expect(brokenJsonNote.groups.length, equals(1));
    });
  });
}
