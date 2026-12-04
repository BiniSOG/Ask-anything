import 'dart:convert';

import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data/api_service.dart';
import '../data/categories.dart';
import '../data/sample_data.dart';
import '../models/models.dart';

/// Central app state: account, settings, requests, chats, wallet,
/// community and notifications. Persisted locally with SharedPreferences.
class AppState extends ChangeNotifier {
  AppState({required this.api, this._prefs});

  final ApiService api;
  SharedPreferences? _prefs;

  static const _kUser = 'user';
  static const _kOnboarded = 'onboarded';
  static const _kThemeMode = 'themeMode';
  static const _kTextScale = 'textScale';
  static const _kRequests = 'requests';
  static const _kWallet = 'wallet';
  static const _kTx = 'transactions';
  static const _kFavs = 'favourites';

  bool loaded = false;
  bool onboarded = false;
  UserProfile? user;
  ThemeMode themeMode = ThemeMode.system;
  double textScale = 1.0;
  double walletBalance = 0;
  final List<HelpRequest> requests = [];
  final List<WalletTransaction> transactions = [];
  final Set<String> favouriteHelperIds = {};
  final List<CommunityPost> community = buildSampleCommunity();
  final List<AppNotification> notifications = [];

  bool get isSignedIn => user != null;
  int get unreadNotifications => notifications.where((n) => !n.read).length;
  List<HelpRequest> get activeRequests => requests.where((r) => r.isActive).toList();
  List<HelpRequest> get pastRequests => requests.where((r) => !r.isActive).toList();
  double get escrowHeld => requests
      .where(
        (r) =>
            r.agreedPrice != null &&
            (r.status == RequestStatus.matched || r.status == RequestStatus.inProgress),
      )
      .fold(0.0, (sum, r) => sum + r.agreedPrice!);

  // ---------------------------------------------------------------- loading

  Future<void> load() async {
    _prefs ??= await SharedPreferences.getInstance();
    final p = _prefs!;
    onboarded = p.getBool(_kOnboarded) ?? false;
    final u = p.getString(_kUser);
    if (u != null) user = UserProfile.fromJson(jsonDecode(u));
    themeMode = ThemeMode.values[p.getInt(_kThemeMode) ?? ThemeMode.system.index];
    textScale = p.getDouble(_kTextScale) ?? 1.0;
    walletBalance = p.getDouble(_kWallet) ?? 50.0;
    final r = p.getString(_kRequests);
    if (r != null) {
      requests
        ..clear()
        ..addAll(
          (jsonDecode(r) as List).map((e) => HelpRequest.fromJson(Map<String, dynamic>.from(e))),
        );
    }
    final t = p.getString(_kTx);
    if (t != null) {
      transactions
        ..clear()
        ..addAll(
          (jsonDecode(t) as List).map(
            (e) => WalletTransaction.fromJson(Map<String, dynamic>.from(e)),
          ),
        );
    } else {
      transactions.add(
        WalletTransaction(
          id: 'welcome',
          title: 'Welcome credit',
          amount: 50,
          date: DateTime.now(),
          status: 'Bonus',
        ),
      );
    }
    favouriteHelperIds.addAll(p.getStringList(_kFavs) ?? const []);
    if (notifications.isEmpty) {
      notifications.add(
        AppNotification(
          id: 'n0',
          title: 'Welcome to Ask Anything',
          body: 'Post your first request – verified helpers usually respond within minutes.',
          date: DateTime.now(),
          icon: Icons.waving_hand_outlined,
        ),
      );
    }
    loaded = true;
    notifyListeners();
  }

  Future<void> _save() async {
    final p = _prefs;
    if (p == null) return;
    await p.setBool(_kOnboarded, onboarded);
    if (user != null) {
      await p.setString(_kUser, jsonEncode(user!.toJson()));
    } else {
      await p.remove(_kUser);
    }
    await p.setInt(_kThemeMode, themeMode.index);
    await p.setDouble(_kTextScale, textScale);
    await p.setDouble(_kWallet, walletBalance);
    await p.setString(_kRequests, jsonEncode(requests.map((r) => r.toJson()).toList()));
    await p.setString(_kTx, jsonEncode(transactions.map((t) => t.toJson()).toList()));
    await p.setStringList(_kFavs, favouriteHelperIds.toList());
  }

  void _changed() {
    notifyListeners();
    _save();
  }

  // ---------------------------------------------------------------- account

  void completeOnboarding() {
    onboarded = true;
    _changed();
  }

  void signIn({required String name, required String email}) {
    user = UserProfile(name: name.trim(), email: email.trim());
    _changed();
  }

  void updateProfile(UserProfile updated) {
    user = updated;
    _changed();
  }

  void becomeHelper(List<String> categoryIds, String bio) {
    if (user == null) return;
    user!
      ..isHelper = true
      ..helperCategoryIds = categoryIds
      ..helperBio = bio;
    _notify(
      'You are now a helper',
      'We will review your profile and verify your ID within 24 hours.',
      icon: Icons.verified_outlined,
    );
    _changed();
  }

  Future<void> signOut() async {
    user = null;
    requests.clear();
    notifications.clear();
    transactions.clear();
    favouriteHelperIds.clear();
    walletBalance = 0;
    await _prefs?.clear();
    onboarded = true;
    notifyListeners();
    await _save();
  }

  // ---------------------------------------------------------------- settings

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    _changed();
  }

  void setTextScale(double scale) {
    textScale = scale;
    _changed();
  }

  void toggleFavourite(String helperId) {
    if (!favouriteHelperIds.remove(helperId)) favouriteHelperIds.add(helperId);
    _changed();
  }

  // ---------------------------------------------------------------- requests

  HelpRequest? requestById(String id) {
    for (final r in requests) {
      if (r.id == id) return r;
    }
    return null;
  }

  /// Posts a request and asynchronously gathers offers from helpers.
  /// If [directHelperId] is given the request is sent straight to that helper.
  Future<HelpRequest> postRequest(HelpRequest request, {String? directHelperId}) async {
    requests.insert(0, request);
    request.messages.add(
      ChatMessage(
        id: 'sys0',
        text:
            'Request posted. Never share passwords or full card numbers in chat. '
            'Payments are held safely until you confirm the job is done.',
        fromMe: false,
        sentAt: DateTime.now(),
        isSystem: true,
      ),
    );
    _changed();

    if (directHelperId != null) {
      final h = helperById(directHelperId)!;
      request.offers.add(
        Offer(
          id: '${request.id}_direct',
          helperId: h.id,
          price: request.budget ?? h.hourlyRate,
          message: 'Thanks for choosing me! I am reviewing your request now.',
          eta: h.responseTime,
          createdAt: DateTime.now(),
        ),
      );
      _changed();
      return request;
    }

    final offers = await api.collectOffers(request);
    request.offers.addAll(offers);
    _notify(
      '${offers.length} helpers offered to help',
      '"${request.title}" – compare offers and pick the best fit.',
      icon: Icons.local_offer_outlined,
      requestId: request.id,
    );
    _changed();
    return request;
  }

  /// Accepts an offer, holding the agreed price in escrow.
  /// Returns false if the wallet balance is too low.
  bool acceptOffer(HelpRequest request, Offer offer) {
    if (walletBalance < offer.price) return false;
    walletBalance -= offer.price;
    request
      ..assignedHelperId = offer.helperId
      ..agreedPrice = offer.price
      ..status = RequestStatus.matched;
    final h = helperById(offer.helperId)!;
    transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
        title: 'Payment to ${h.name} – ${request.title}',
        amount: -offer.price,
        date: DateTime.now(),
        status: 'Held in escrow',
      ),
    );
    request.messages.add(
      ChatMessage(
        id: 'sys_${request.messages.length}',
        text:
            '${h.name} is now assigned. \$${offer.price.toStringAsFixed(0)} is held in '
            'escrow and released when you mark the job complete.',
        fromMe: false,
        sentAt: DateTime.now(),
        isSystem: true,
      ),
    );
    _notify(
      '${h.name} is on it',
      'Your request "${request.title}" has a helper.',
      icon: Icons.handshake_outlined,
      requestId: request.id,
    );
    _changed();
    return true;
  }

  void setStatus(HelpRequest request, RequestStatus status) {
    request.status = status;
    if (status == RequestStatus.cancelled && request.agreedPrice != null) {
      walletBalance += request.agreedPrice!;
      transactions.insert(
        0,
        WalletTransaction(
          id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
          title: 'Refund – ${request.title}',
          amount: request.agreedPrice!,
          date: DateTime.now(),
          status: 'Refunded',
        ),
      );
    }
    if (status == RequestStatus.completed && request.agreedPrice != null) {
      final h = helperById(request.assignedHelperId);
      transactions.insert(
        0,
        WalletTransaction(
          id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
          title: 'Released to ${h?.name ?? 'helper'}',
          amount: 0,
          date: DateTime.now(),
          status: 'Released',
        ),
      );
    }
    _changed();
  }

  void rate(HelpRequest request, int stars, String review) {
    request
      ..myRating = stars
      ..myReview = review;
    _changed();
  }

  Future<void> sendMessage(HelpRequest request, String text) async {
    request.messages.add(
      ChatMessage(
        id: 'm_${DateTime.now().microsecondsSinceEpoch}',
        text: text,
        fromMe: true,
        sentAt: DateTime.now(),
      ),
    );
    if (request.status == RequestStatus.matched) {
      request.status = RequestStatus.inProgress;
    }
    _changed();
    final helperId = request.assignedHelperId;
    if (helperId == null) return;
    final reply = await api.helperReply(helperId, text);
    request.messages.add(
      ChatMessage(
        id: 'm_${DateTime.now().microsecondsSinceEpoch}',
        text: reply,
        fromMe: false,
        sentAt: DateTime.now(),
      ),
    );
    _changed();
  }

  // ---------------------------------------------------------------- wallet

  void topUp(double amount, String method) {
    walletBalance += amount;
    transactions.insert(
      0,
      WalletTransaction(
        id: 'tx_${DateTime.now().microsecondsSinceEpoch}',
        title: 'Top-up via $method',
        amount: amount,
        date: DateTime.now(),
        status: 'Completed',
      ),
    );
    _changed();
  }

  // ---------------------------------------------------------------- community

  void askCommunity(String categoryId, String question, String details, bool anonymous) {
    community.insert(
      0,
      CommunityPost(
        id: 'p_${DateTime.now().microsecondsSinceEpoch}',
        categoryId: categoryId,
        author: anonymous ? 'Anonymous' : (user?.name ?? 'Me'),
        question: question,
        details: details,
        createdAt: DateTime.now(),
      ),
    );
    notifyListeners();
  }

  void answerCommunity(CommunityPost post, String text) {
    post.answers.add(
      CommunityAnswer(
        author: user?.name ?? 'Me',
        text: text,
        createdAt: DateTime.now(),
        byVerifiedHelper: user?.isHelper ?? false,
      ),
    );
    notifyListeners();
  }

  void toggleUpvote(CommunityPost post) {
    post.upvotedByMe = !post.upvotedByMe;
    post.upvotes += post.upvotedByMe ? 1 : -1;
    notifyListeners();
  }

  // ---------------------------------------------------------------- notifications

  void _notify(String title, String body, {IconData? icon, String? requestId}) {
    notifications.insert(
      0,
      AppNotification(
        id: 'n_${DateTime.now().microsecondsSinceEpoch}',
        title: title,
        body: body,
        date: DateTime.now(),
        icon: icon ?? Icons.notifications_outlined,
        requestId: requestId,
      ),
    );
  }

  void markRead(AppNotification n) {
    n.read = true;
    notifyListeners();
  }

  void markAllRead() {
    for (final n in notifications) {
      n.read = true;
    }
    notifyListeners();
  }

  // ---------------------------------------------------------------- search

  List<HelpCategory> searchCategories(String q) {
    final query = q.toLowerCase().trim();
    if (query.isEmpty) return kCategories;
    return kCategories
        .where(
          (c) =>
              c.name.toLowerCase().contains(query) ||
              c.description.toLowerCase().contains(query) ||
              c.subcategories.any((s) => s.toLowerCase().contains(query)),
        )
        .toList();
  }

  List<Helper> searchHelpers(String q) {
    final query = q.toLowerCase().trim();
    if (query.isEmpty) return kSampleHelpers;
    return kSampleHelpers
        .where(
          (h) =>
              h.name.toLowerCase().contains(query) ||
              h.headline.toLowerCase().contains(query) ||
              h.skills.any((s) => s.toLowerCase().contains(query)),
        )
        .toList();
  }
}
