import 'package:flutter_test/flutter_test.dart';
import 'package:phantomlink/app.dart';

void main() {
  testWidgets('PhantomLink renders home screen', (WidgetTester tester) async {
    await tester.pumpWidget(const PhantomLinkApp());

    expect(find.text('PhantomLink'), findsOneWidget);
    expect(
      find.text('Private routing for the underground signal.'),
      findsOneWidget,
    );
    expect(find.text('EXPOSED'), findsOneWidget);
    expect(find.text('Smart Route'), findsOneWidget);
    expect(find.text('Observed nodes'), findsOneWidget);
    expect(find.text('Route quality'), findsOneWidget);
    expect(find.text('Settings'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.textContaining('VPN'), findsNothing);
    expect(find.text('Locations'), findsNothing);

    await tester.ensureVisible(find.text('Sign in'));
    await tester.pump();
    await tester.tap(find.text('Sign in'));
    await tester.pump(const Duration(milliseconds: 300));

    expect(find.text('Create account'), findsWidgets);
    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Continue'), findsOneWidget);
  });
}
