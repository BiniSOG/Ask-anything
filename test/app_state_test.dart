import 'package:ask_anything/data/api_service.dart';
import 'package:ask_anything/models/models.dart';
import 'package:ask_anything/state/app_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

HelpRequest _request({String category = 'government', double? budget}) => HelpRequest(
  id: 'r1',
  categoryId: category,
  title: 'Renew my ID',
  description: 'Please renew my national ID card at the city office.',
  mode: HelpMode.inPerson,
  urgency: Urgency.thisWeek,
  budget: budget,
  location: 'City office',
  createdAt: DateTime(2026, 1, 1),
);

Future<AppState> _state() async {
  SharedPreferences.setMockInitialValues({});
  final s = AppState(api: MockApiService(latency: Duration.zero));
  await s.load();
  s.signIn(name: 'Test User', email: 'test@example.com');
  return s;
}

void main() {
  test('new users start with a welcome credit', () async {
    final s = await _state();
    expect(s.walletBalance, 50);
    expect(s.transactions, hasLength(1));
  });

  test('posting a request gathers offers from matching helpers', () async {
    final s = await _state();
    final r = await s.postRequest(_request());
    expect(r.offers, isNotEmpty);
    expect(r.offers.length, lessThanOrEqualTo(3));
    expect(s.activeRequests, contains(r));
    expect(s.unreadNotifications, greaterThan(1));
  });

  test('accepting an offer holds money in escrow; cancelling refunds it', () async {
    final s = await _state();
    final r = await s.postRequest(_request(budget: 20));
    final offer = r.offers.first;
    expect(s.acceptOffer(r, offer), isTrue);
    expect(r.status, RequestStatus.matched);
    expect(s.walletBalance, 50 - offer.price);
    expect(s.escrowHeld, offer.price);

    s.setStatus(r, RequestStatus.cancelled);
    expect(s.walletBalance, 50);
    expect(s.escrowHeld, 0);
    expect(s.pastRequests, contains(r));
  });

  test('cannot accept an offer larger than the wallet balance', () async {
    final s = await _state();
    final r = await s.postRequest(_request(budget: 500));
    expect(s.acceptOffer(r, r.offers.first), isFalse);
    expect(r.status, RequestStatus.open);
  });

  test('completing and rating a request', () async {
    final s = await _state();
    final r = await s.postRequest(_request(budget: 10));
    s.acceptOffer(r, r.offers.first);
    await s.sendMessage(r, 'Hello');
    expect(r.status, RequestStatus.inProgress);
    expect(r.messages.where((m) => !m.fromMe && !m.isSystem), isNotEmpty);
    s.setStatus(r, RequestStatus.completed);
    s.rate(r, 5, 'Great');
    expect(r.myRating, 5);
  });

  test('requests survive a JSON round trip', () async {
    final s = await _state();
    final r = await s.postRequest(_request(budget: 10));
    s.acceptOffer(r, r.offers.first);
    final copy = HelpRequest.fromJson(r.toJson());
    expect(copy.title, r.title);
    expect(copy.status, r.status);
    expect(copy.offers.length, r.offers.length);
    expect(copy.agreedPrice, r.agreedPrice);
  });

  test('search finds categories by subcategory keyword', () async {
    final s = await _state();
    expect(s.searchCategories('passport').map((c) => c.id), contains('government'));
    expect(s.searchCategories('excel').map((c) => c.id), contains('office'));
    expect(s.searchHelpers('wifi'), isEmpty);
    expect(s.searchHelpers('Networking'), isNotEmpty);
  });

  test('applying to join only files an application for review', () async {
    final s = await _state();
    s.applyToJoin(['tech'], 'IT technician, 5 years');
    expect(s.user!.appliedToJoin, isTrue);
    expect(s.notifications.first.title, 'Application received');
  });
}
