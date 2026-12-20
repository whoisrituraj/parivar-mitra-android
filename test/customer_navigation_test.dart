import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:parivar_mitra_customer/core/api_client.dart';
import 'package:parivar_mitra_customer/core/secure_store.dart';
import 'package:parivar_mitra_customer/screens/home_screen.dart';
import 'package:parivar_mitra_customer/screens/book_screen.dart';
import 'package:parivar_mitra_customer/screens/services_screen.dart';
import 'package:parivar_mitra_customer/screens/family_entry_screen.dart';
import 'package:parivar_mitra_customer/screens/voice_input_screen.dart';
import 'package:parivar_mitra_customer/screens/payments_screen.dart';
import 'package:parivar_mitra_customer/screens/profile_screen.dart';
import 'package:parivar_mitra_customer/screens/requests_screen.dart';
import 'package:parivar_mitra_customer/state/session_controller.dart';

class TestApi extends ApiClient {
  TestApi() : super(const SecureStore());
  int submissions = 0;

  @override
  Future<dynamic> post(String path,
      {Map<String, dynamic>? body, bool auth = true}) async {
    if (path != '/requests') throw StateError('Unexpected route');
    submissions++;
    return {
      'request': {'id': '28', 'request_code': 'PM-QA-28'}
    };
  }

  @override
  Future<dynamic> get(String path,
      {Map<String, String>? query, bool auth = true}) async {
    return switch (path) {
      '/services' => {
          'services': [
            {'id': '2', 'title': 'Doctor Appointment Assistance'}
          ]
        },
      '/services/2' => {
          'service': {
            'id': '2',
            'title': 'Doctor Appointment Assistance',
            'description': 'Appointment coordination'
          }
        },
      '/family' => {'people': []},
      '/home' => {
          'recent_requests': [
            {
              'id': '28',
              'service_title': 'Doctor Appointment Assistance',
              'status': 'new'
            },
          ],
        },
      '/requests' => {
          'requests': [
            {
              'id': '28',
              'service_title': 'Doctor Appointment Assistance',
              'status': 'new'
            }
          ],
        },
      '/requests/28' => {
          'request': {
            'service_title': 'Doctor Appointment Assistance',
            'quoted_total': '1198.50'
          },
          'invoices': [
            {
              'invoice_no': 'INV-28',
              'total': '1198.50',
              'outstanding_amount': '1198.50'
            }
          ],
        },
      '/payments' => {
          'invoices': [
            {
              'invoice_no': 'INV-28',
              'total': '1198.50',
              'outstanding_amount': '1198.50'
            }
          ],
          'payments': [
            {'payment_no': 'PAY-28', 'amount': '200.25'}
          ],
        },
      '/me' => {
          'user': {'full_name': '', 'email': 'qa@example.test'}
        },
      _ => throw StateError('Unexpected route: $path'),
    };
  }
}

void main() {
  Future<void> open(WidgetTester tester, Widget screen, {TestApi? api}) async {
    await tester.binding.setSurfaceSize(const Size(320, 800));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final session =
        SessionController(const SecureStore(), client: api ?? TestApi());
    addTearDown(session.dispose);
    await tester.pumpWidget(ChangeNotifierProvider.value(
      value: session,
      child: MaterialApp(
        builder: (context, child) => MediaQuery(
          data: MediaQuery.of(context)
              .copyWith(textScaler: const TextScaler.linear(1.3)),
          child: child!,
        ),
        home: screen,
      ),
    ));
    await tester.pumpAndSettle();
  }

  testWidgets('opens request details with string IDs and amounts',
      (tester) async {
    await open(tester, const RequestsScreen());
    await tester.tap(find.text('Doctor Appointment Assistance'));
    await tester.pumpAndSettle();
    expect(find.text('Service timeline'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('opens a recent service from Home', (tester) async {
    await open(tester, const HomeScreen());
    final service = find.text('Doctor Appointment Assistance');
    await tester.ensureVisible(service);
    await tester.pumpAndSettle();
    await tester.tap(service);
    await tester.pumpAndSettle();
    expect(find.text('Service timeline'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('shows decimal string prices on Payments', (tester) async {
    await open(tester, const PaymentsScreen());
    expect(find.text('₹1198.50'), findsWidgets);
    expect(find.text('INV-28'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('profile language choices fit a narrow screen', (tester) async {
    await open(tester, const ProfileScreen());
    await tester.ensureVisible(find.text('Language'));
    await tester.tap(find.text('Language'));
    await tester.pumpAndSettle();
    expect(
        find.widgetWithText(RadioListTile<String>, 'English'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
  testWidgets('family forms validate without posting empty data',
      (tester) async {
    await open(tester, const FamilyEntryScreen(property: false));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('property form validates name and address', (tester) async {
    await open(tester, const FamilyEntryScreen(property: true));
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    expect(find.text('This field is required.'), findsNWidgets(2));
  });

  testWidgets('voice screen offers typed transcript when speech is unused',
      (tester) async {
    await open(tester, const VoiceInputScreen(language: 'en'));
    final action = find.widgetWithText(FilledButton, 'Use transcript');
    expect(tester.widget<FilledButton>(action).onPressed, isNull);
    await tester.enterText(find.byType(TextField), 'I need help with a visit');
    await tester.pumpAndSettle();
    expect(tester.widget<FilledButton>(action).onPressed, isNotNull);
  });
  testWidgets('catalogue opens API-backed service details', (tester) async {
    await open(tester, const ServicesScreen());
    await tester.tap(find.text('View details'));
    await tester.pumpAndSettle();
    expect(find.text('Appointment coordination'), findsOneWidget);
    expect(find.text('Check coverage'), findsOneWidget);
  });

  testWidgets('booking can be reviewed and edited before a single submission',
      (tester) async {
    final api = TestApi();
    await open(tester, const BookScreen(standalone: true, initialServiceId: 2),
        api: api);
    Future<void> enter(String label, String value) async {
      final field = find.byWidgetPredicate((widget) =>
          widget is TextField && widget.decoration?.labelText == label);
      await tester.scrollUntilVisible(field, 200,
          scrollable: find
              .descendant(
                  of: find.byType(ListView), matching: find.byType(Scrollable))
              .first);
      await tester.ensureVisible(field);
      await tester.enterText(field, value);
    }

    await enter('Service address', 'Apt 5, sample street');
    await enter('Describe what needs to be done', 'Help with appointment');
    FocusManager.instance.primaryFocus?.unfocus();
    final review = find.text('Review request');
    await tester.scrollUntilVisible(review, 200,
        scrollable: find
            .descendant(
                of: find.byType(ListView), matching: find.byType(Scrollable))
            .first);
    await tester.ensureVisible(review);
    await tester.tap(review);
    await tester.pumpAndSettle();
    expect(api.submissions, 0);
    expect(find.textContaining('Apt 5'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('Apt 5, sample street'), findsOneWidget);
    await tester.tap(review);
    await tester.pumpAndSettle();
    final submit = find.text('Submit request');
    await tester.scrollUntilVisible(submit, 200);
    await tester.ensureVisible(submit);
    await tester.tap(submit);
    await tester.pumpAndSettle();
    expect(api.submissions, 1);
    expect(find.text('PM-QA-28'), findsOneWidget);
  });

  testWidgets('payment-list invoice opens its read-only details',
      (tester) async {
    await open(tester, const PaymentsScreen());
    await tester.tap(find.text('INV-28'));
    await tester.pumpAndSettle();
    expect(find.text('Invoice details'), findsOneWidget);
    expect(find.text('₹1198.50'), findsWidgets);
  });
}
