import 'package:blog/cubit/Group.cubit.dart';
import 'package:blog/cubit/Note.cubit.dart';
import 'package:blog/main.dart';
import 'package:blog/models/Group.model.dart';
import 'package:blog/models/Note.model.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  group('Issue #4 — Uygulama Acilis ve Navigasyon Regresyon Testleri (AK7, AK8)', () {
    setUp(() {
      SharedPreferences.setMockInitialValues({});
    });

    testWidgets(
      'T1 [Regresyon / AK7-AK8]: MyApp MultiBlocProvider ile hatasiz baslar ve ana ekran bilesenlerini gosterir',
      (WidgetTester tester) async {
        final noteCubit = NoteCubit();
        final groupCubit = GroupCubit();
        await tester.pump();

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<NoteCubit>.value(value: noteCubit),
              BlocProvider<GroupCubit>.value(value: groupCubit),
            ],
            child: const MyApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Notes'), findsOneWidget);
        expect(find.text('No notes available'), findsOneWidget);

        await noteCubit.close();
        await groupCubit.close();
      },
    );

    testWidgets(
      'T2 [Regresyon / AK7]: Settings sekmesi ve Clear All Data sifirlama akisi mevcut davranisi bozmadan calisir',
      (WidgetTester tester) async {
        final noteCubit = NoteCubit();
        final groupCubit = GroupCubit();
        await tester.pump();

        groupCubit.add(Group(id: 'g-reg', name: 'Regresyon Grubu'));
        noteCubit.add(Note(title: 'Regresyon Notu', content: '[{"insert":"Test\\n"}]'));

        await tester.pumpWidget(
          MultiBlocProvider(
            providers: [
              BlocProvider<NoteCubit>.value(value: noteCubit),
              BlocProvider<GroupCubit>.value(value: groupCubit),
            ],
            child: const MyApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('Regresyon Notu'), findsOneWidget);

        // Alt gezinme cubugu yalnizca ikon gosterir (etiket metni yoktur)
        await tester.tap(find.byIcon(Icons.settings));
        await tester.pumpAndSettle();

        expect(find.text('Clear All Data'), findsOneWidget);
        await tester.tap(find.text('Clear All Data'));
        await tester.pumpAndSettle();

        expect(noteCubit.state, isEmpty);
        expect(groupCubit.state, isEmpty);

        await noteCubit.close();
        await groupCubit.close();
      },
    );
  });
}
