import 'dart:async';
import 'dart:math';

import '../models/models.dart';
import 'categories.dart';
import 'sample_data.dart';

/// The boundary between the app and its backend.
///
/// The app ships with [MockApiService] so it runs out of the box on
/// Android, iOS and web with no server. To go live, implement this
/// interface against your backend (REST, Firebase, Supabase…) and swap it
/// in `main.dart`.
abstract class ApiService {
  Future<List<Helper>> fetchHelpers({String? categoryId});

  /// Returns the offers helpers make on a freshly posted request.
  Future<List<Offer>> collectOffers(HelpRequest request);

  /// Returns a helper's reply to a chat message.
  Future<String> helperReply(String helperId, String message);
}

class MockApiService implements ApiService {
  final Random _rand;
  final Duration latency;

  MockApiService({Random? random, this.latency = const Duration(milliseconds: 600)})
    : _rand = random ?? Random();

  @override
  Future<List<Helper>> fetchHelpers({String? categoryId}) async {
    await Future<void>.delayed(latency);
    if (categoryId == null) return kSampleHelpers;
    return kSampleHelpers.where((h) => h.categoryIds.contains(categoryId)).toList();
  }

  @override
  Future<List<Offer>> collectOffers(HelpRequest request) async {
    await Future<void>.delayed(latency);
    var pool = kSampleHelpers.where((h) => h.categoryIds.contains(request.categoryId)).toList();
    if (pool.isEmpty) pool = List.of(kSampleHelpers);
    pool.shuffle(_rand);
    final category = categoryById(request.categoryId);
    return [
      for (var i = 0; i < min(3, pool.length); i++)
        Offer(
          id: '${request.id}_o$i',
          helperId: pool[i].id,
          price: _price(pool[i], request),
          message: kOfferMessages[i % kOfferMessages.length],
          eta: category.inPerson
              ? ['Today', 'Tomorrow morning', 'Within 2 days'][i % 3]
              : ['Within 15 min', 'Within 1 hour', 'This evening'][i % 3],
          createdAt: DateTime.now(),
        ),
    ];
  }

  double _price(Helper h, HelpRequest r) {
    final base = r.budget ?? h.hourlyRate * (categoryById(r.categoryId).inPerson ? 2 : 1);
    final factor = 0.85 + _rand.nextDouble() * 0.3;
    return (base * factor).roundToDouble();
  }

  @override
  Future<String> helperReply(String helperId, String message) async {
    await Future<void>.delayed(latency * 2);
    return kHelperReplies[_rand.nextInt(kHelperReplies.length)];
  }
}
