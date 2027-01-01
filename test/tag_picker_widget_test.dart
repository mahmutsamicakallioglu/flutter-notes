import 'package:blog/cubit/Group.cubit.dart';
import 'package:blog/cubit/Note.cubit.dart';
import 'package:blog/models/Group.model.dart';
import 'package:blog/models/Note.model.dart';
import 'package:blog/ui/views/NoteCreationPage.dart';
import 'package:blog/ui/widget/BottomModalGroup.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Issue #3 — Etiket Secim Tutarsizligi (_pickTags), Grup Silme ve Baslik Dogrulama', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    Widget wrapWithCubits({
      required NoteCubit noteCubit,
      required GroupCubit groupCubit,
      required Widget child,
    }) {
      return MultiBlocProvider(
        providers: [
          BlocProvider<NoteCubit>.value(value: noteCubit),
          BlocProvider<GroupCubit>.value(value: groupCubit),
        ],
        child: MaterialApp(
          home: child,
        ),
      );
    }

    testWidgets(
      'T1 [Regresyon / AK3]: Yeniden yukleme sonrasi farkli bellek ornekli secili gruba dokunuldugunda cift eklenmez, kaldirilir',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1200, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final noteCubit = NoteCubit();
        final groupCubit = GroupCubit();
        await tester.pump();

        final groupInCubit = Group(id: 'grp-okul', name: 'Okul', icon: Icons.school);
        final separateDeserializedGroup = Group.fromJson(groupInCubit.toJson());
        expect(identical(groupInCubit, separateDeserializedGroup), isFalse);

        groupCubit.add(groupInCubit);
        final existingNote = Note(
          title: 'Ders Notu',
          description: 'Vize',
          content: '[{"insert":"Deneme\\n"}]',
        )..setGroup([separateDeserializedGroup]);
        noteCubit.add(existingNote);

        await tester.pumpWidget(
          wrapWithCubits(
            noteCubit: noteCubit,
            groupCubit: groupCubit,
            child: NoteCreationPage(note: existingNote),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.descendant(of: find.byType(AppBar), matching: find.text('1')), findsOneWidget);

        await tester.tap(find.byIcon(Icons.label));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Okul'));
        await tester.pumpAndSettle();

        expect(find.descendant(of: find.byType(AppBar), matching: find.text('0')), findsOneWidget);
        expect(find.descendant(of: find.byType(AppBar), matching: find.text('2')), findsNothing);

        await noteCubit.close();
        await groupCubit.close();
      },
    );

    testWidgets(
      'T2 [Normal / AK4]: BottomGroupModal uzerinden grup silindiginde notlardaki hayalet grup rozeti de temizlenir',
      (WidgetTester tester) async {
        final noteCubit = NoteCubit();
        final groupCubit = GroupCubit();
        await tester.pump();

        final groupInCubit = Group(id: 'grp-proje', name: 'Proje');
        final separateGroupInNote = Group.fromJson(groupInCubit.toJson());

        groupCubit.add(groupInCubit);
        final note = Note(title: 'Toplanti', content: '[{"insert":"Not\\n"}]')
          ..setGroup([separateGroupInNote]);
        noteCubit.add(note);

        await tester.pumpWidget(
          wrapWithCubits(
            noteCubit: noteCubit,
            groupCubit: groupCubit,
            child: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    showModalBottomSheet(
                      context: context,
                      builder: (_) => BottomGroupModal(group: groupInCubit),
                    );
                  },
                  child: const Text('Grup Modali Ac'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Grup Modali Ac'));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Delete'));
        await tester.pumpAndSettle();

        expect(groupCubit.state, isEmpty);
        expect(noteCubit.state.first.groups, isEmpty);

        await noteCubit.close();
        await groupCubit.close();
      },
    );

    testWidgets(
      'T3 [Olumsuz-Hata / AK9]: Yalnizca bosluk karakterlerinden olusan baslikla not kaydedilmesi engellenir',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1200, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final noteCubit = NoteCubit();
        final groupCubit = GroupCubit();
        await tester.pump();

        await tester.pumpWidget(
          wrapWithCubits(
            noteCubit: noteCubit,
            groupCubit: groupCubit,
            child: const NoteCreationPage(),
          ),
        );
        await tester.pumpAndSettle();

        await tester.enterText(find.widgetWithText(TextField, 'Title'), '     ');
        await tester.tap(find.byIcon(Icons.save));
        await tester.pump();

        expect(noteCubit.state, isEmpty);
        expect(find.text('Please fill all the fields'), findsOneWidget);

        await noteCubit.close();
        await groupCubit.close();
      },
    );

    testWidgets(
      'T4 [Sinir Durumu / AK9]: 21 karakterlik baslik reddedilirken tam 20 karakterlik (MAX_TITLE_LENGTH) baslik kaydedilir',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(1200, 900);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        final noteCubit = NoteCubit();
        final groupCubit = GroupCubit();
        await tester.pump();

        await tester.pumpWidget(
          wrapWithCubits(
            noteCubit: noteCubit,
            groupCubit: groupCubit,
            child: Scaffold(
              body: Builder(
                builder: (context) => ElevatedButton(
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(builder: (_) => const NoteCreationPage()),
                    );
                  },
                  child: const Text('Yeni Not'),
                ),
              ),
            ),
          ),
        );

        await tester.tap(find.text('Yeni Not'));
        await tester.pumpAndSettle();

        await tester.enterText(
          find.widgetWithText(TextField, 'Title'),
          '123456789012345678901',
        );
        await tester.tap(find.byIcon(Icons.save));
        await tester.pump();
        expect(noteCubit.state, isEmpty);
        expect(find.text('Title is too long'), findsOneWidget);

        await tester.enterText(
          find.widgetWithText(TextField, 'Title'),
          '  12345678901234567890  ',
        );
        await tester.tap(find.byIcon(Icons.save));
        await tester.pumpAndSettle();

        expect(noteCubit.state.length, equals(1));
        expect(noteCubit.state.first.title, equals('12345678901234567890'));

        await noteCubit.close();
        await groupCubit.close();
      },
    );
  });
}
