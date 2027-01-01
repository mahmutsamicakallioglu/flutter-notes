import 'package:blog/cubit/Group.cubit.dart';
import 'package:blog/cubit/Note.cubit.dart';
import 'package:blog/models/Group.model.dart';
import 'package:blog/ui/widget/BottomModal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

class BottomGroupModal extends StatelessWidget {
  final Group group;

  final List<Widget> children;

  const BottomGroupModal({
    super.key,
    required this.group,
    this.children = const [],
  });

  @override
  Widget build(BuildContext context) {
    return BottomModal(
      createdAt: group.createdAt ?? DateTime.now(),
      onDelete: () {
        final groupCubit = context.read<GroupCubit>();
        final noteCubit = context.read<NoteCubit>();
        Navigator.of(context).pop();
        groupCubit.delete(group);
        for (final note in noteCubit.state) {
          note.groups.removeWhere((existing) => existing.id == group.id);
        }
        noteCubit.removeGroup(group);
      },
      onEdit: () {
        Navigator.of(context).pop();
        GoRouter.of(context).push('/add-group', extra: group);
      },
      children: children,
    );
  }
}
