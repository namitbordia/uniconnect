import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:uniconnect/core/network/api_exception.dart';
import 'package:uniconnect/features/groups/models/campus_group.dart';
import 'package:uniconnect/features/groups/screens/groups_screen.dart';
import 'package:uniconnect/features/groups/services/groups_service.dart';
import 'package:uniconnect/features/home/models/post_comment.dart';
import 'package:uniconnect/features/home/services/comments_service.dart';
import 'package:uniconnect/features/home/widgets/comments_sheet.dart';

void main() {
  testWidgets('comments load, reject blank text, and refresh after submit', (
    tester,
  ) async {
    final service = FakeCommentsService();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CommentsSheet(postId: 'post-1', service: service),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('No comments yet. Start the conversation.'),
      findsOneWidget,
    );
    await tester.tap(find.byTooltip('Send comment'));
    await tester.pump();
    expect(find.text('Write a comment first.'), findsOneWidget);
    expect(service.createCalls, 0);

    await tester.enterText(find.byType(TextField), '  Persist this comment  ');
    await tester.tap(find.byTooltip('Send comment'));
    await tester.pumpAndSettle();

    expect(find.text('Persist this comment'), findsOneWidget);
    expect(service.createCalls, 1);
    expect(service.loadCalls, 2);
  });

  testWidgets('comment submission cannot be duplicated while pending', (
    tester,
  ) async {
    final service = FakeCommentsService()
      ..createCompleter = Completer<PostComment>();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CommentsSheet(postId: 'post-1', service: service),
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'One submission');
    await tester.tap(find.byTooltip('Send comment'));
    await tester.pump();
    await tester.tap(find.byTooltip('Send comment'));
    await tester.pump();

    expect(service.createCalls, 1);
    service.createCompleter!.complete(_comment('One submission'));
    await tester.pumpAndSettle();
  });

  testWidgets(
    'group creation validates fields and refreshes persisted groups',
    (tester) async {
      final service = FakeGroupsService();
      await tester.pumpWidget(
        MaterialApp(home: GroupsScreen(service: service)),
      );
      await tester.pumpAndSettle();

      expect(find.text('Robotics Study Circle'), findsOneWidget);
      await tester.tap(find.text('Create group'));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, 'Create'));
      await tester.pumpAndSettle();
      expect(service.createCalls, 0);

      await tester.enterText(find.byType(TextFormField).at(0), 'Design Club');
      await tester.enterText(
        find.byType(TextFormField).at(1),
        'A group for collaborative design projects.',
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Create'));
      await tester.pumpAndSettle();

      expect(service.createCalls, 1);
      expect(find.text('Design Club'), findsOneWidget);
      expect(find.text('Group created and saved.'), findsOneWidget);
    },
  );

  testWidgets('group loading errors are shown with retry', (tester) async {
    final service = FakeGroupsService()..failNextLoad = true;
    await tester.pumpWidget(MaterialApp(home: GroupsScreen(service: service)));
    await tester.pumpAndSettle();

    expect(find.text('Test network failure'), findsOneWidget);
    await tester.tap(find.byTooltip('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Robotics Study Circle'), findsOneWidget);
  });
}

PostComment _comment(String text) => PostComment(
  id: 'comment-1',
  postId: 'post-1',
  text: text,
  authorName: 'Campus member',
  createdAt: DateTime.utc(2026, 10, 29, 10),
);

class FakeCommentsService extends CommentsService {
  int loadCalls = 0;
  int createCalls = 0;
  Completer<PostComment>? createCompleter;
  final List<PostComment> comments = [];

  @override
  Future<List<PostComment>> getComments(String postId) async {
    loadCalls++;
    return List.of(comments);
  }

  @override
  Future<PostComment> createComment(String postId, String text) async {
    createCalls++;
    final created = createCompleter == null
        ? _comment(text)
        : await createCompleter!.future;
    comments.add(created);
    return created;
  }
}

class FakeGroupsService extends GroupsService {
  final List<CampusGroup> groups = [
    const CampusGroup(
      id: 'group-1',
      name: 'Robotics Study Circle',
      description: 'Weekly robotics study and build sessions.',
      category: 'Study',
      memberCount: 0,
      creatorLabel: 'Community member (unverified)',
    ),
  ];
  int createCalls = 0;
  bool failNextLoad = false;

  @override
  Future<List<CampusGroup>> getGroups() async {
    if (failNextLoad) {
      failNextLoad = false;
      throw const ApiException('Test network failure');
    }
    return List.of(groups);
  }

  @override
  Future<CampusGroup> createGroup(GroupDraft draft) async {
    createCalls++;
    final group = CampusGroup(
      id: 'group-${groups.length + 1}',
      name: draft.name,
      description: draft.description,
      category: draft.category,
      memberCount: 0,
      creatorLabel: 'Community member (unverified)',
    );
    groups.insert(0, group);
    return group;
  }

  @override
  Future<CampusGroup> getGroup(String groupId) async =>
      groups.firstWhere((group) => group.id == groupId);
}
