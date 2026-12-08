import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:studybuddy/core/theme/app_theme.dart';

/// Pumps [page] inside a themed MaterialApp.
Future<void> pumpPage(WidgetTester tester, Widget page) =>
    tester.pumpWidget(MaterialApp(theme: AppTheme.light(), home: page));
