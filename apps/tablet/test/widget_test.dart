import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:punit_tablet/core/config/app_edition.dart';
import 'package:punit_tablet/core/api/api_session.dart';
import 'package:punit_tablet/features/foundation/foundation_screen.dart';
import 'package:punit_tablet/main.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  testWidgets('renders protected tablet login', (tester) async {
    SharedPreferences.setMockInitialValues({});
    _setSurface(tester, const Size(1280, 800));

    await tester.pumpWidget(const ProviderScope(child: PunitTabletApp()));
    await tester.pumpAndSettle();

    expect(find.text(AppEdition.appTitle), findsOneWidget);
    expect(find.text('Punit ERP App Login'), findsOneWidget);
    expect(find.text('Login & Auto-Sync'), findsOneWidget);
  });

  testWidgets('renders protected mobile portrait login', (tester) async {
    SharedPreferences.setMockInitialValues({});
    _setSurface(tester, const Size(390, 844));

    await tester.pumpWidget(const ProviderScope(child: PunitTabletApp()));
    await tester.pumpAndSettle();

    expect(find.text(AppEdition.appTitle), findsOneWidget);
    expect(find.text('Login & Auto-Sync'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows only the operator modules allowed by permissions', (
    tester,
  ) async {
    _setSurface(tester, const Size(1280, 800));

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: OperatorModuleGrid(permissions: {'production.capture'}),
        ),
      ),
    );
    expect(find.text('Weighing'), findsOneWidget);
    expect(find.text('Dispatch'), findsNothing);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: OperatorModuleGrid(permissions: {'dispatch.confirm'}),
        ),
      ),
    );
    expect(find.text('Weighing'), findsNothing);
    expect(find.text('Dispatch'), findsOneWidget);

    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: OperatorModuleGrid(
            permissions: {'production.capture', 'dispatch.confirm'},
          ),
        ),
      ),
    );
    expect(find.text('Weighing'), findsOneWidget);
    expect(find.text('Dispatch'), findsOneWidget);
  });

  test('stores permissions returned for the logged-in app user', () async {
    SharedPreferences.setMockInitialValues({});

    await ApiSession.savePermissionsFromUser({
      'roles': [
        {
          'permissions': ['app.login', 'production.capture'],
        },
      ],
    });

    expect(await ApiSession.hasPermission('production.capture'), isTrue);
    expect(await ApiSession.hasPermission('dispatch.confirm'), isFalse);
  });
}

void _setSurface(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.resetPhysicalSize);
  addTearDown(tester.view.resetDevicePixelRatio);
}
