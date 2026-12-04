import 'package:material_ui/material_ui.dart';

/// A top-level area people can ask for help in.
class HelpCategory {
  final String id;
  final String name;
  final String description;
  final IconData icon;
  final Color color;
  final List<String> subcategories;

  /// Whether this category usually needs someone to act in person
  /// (e.g. queueing at a government office or running an errand).
  final bool inPerson;

  /// Sensitive categories show extra safety information.
  final bool sensitive;

  const HelpCategory({
    required this.id,
    required this.name,
    required this.description,
    required this.icon,
    required this.color,
    required this.subcategories,
    this.inPerson = false,
    this.sensitive = false,
  });
}

/// How the person wants to be helped.
enum HelpMode {
  chat('Chat', Icons.chat_bubble_outline),
  voice('Voice call', Icons.call_outlined),
  video('Video call', Icons.videocam_outlined),
  inPerson('In person / errand', Icons.directions_walk);

  final String label;
  final IconData icon;
  const HelpMode(this.label, this.icon);
}

enum Urgency {
  flexible('Flexible', Colors.green),
  thisWeek('This week', Colors.blue),
  today('Today', Colors.orange),
  urgent('Urgent', Colors.red);

  final String label;
  final Color color;
  const Urgency(this.label, this.color);
}

enum RequestStatus {
  open('Open – waiting for offers', Icons.hourglass_empty, Colors.blue),
  matched('Associate assigned', Icons.handshake_outlined, Colors.indigo),
  inProgress('In progress', Icons.autorenew, Colors.orange),
  completed('Completed', Icons.check_circle_outline, Colors.green),
  cancelled('Cancelled', Icons.cancel_outlined, Colors.grey);

  final String label;
  final IconData icon;
  final Color color;
  const RequestStatus(this.label, this.icon, this.color);
}

class Helper {
  final String id;
  final String name;
  final String headline;
  final String bio;
  final List<String> categoryIds;
  final List<String> skills;
  final List<String> languages;
  final double rating;
  final int reviewCount;
  final int jobsDone;
  final double hourlyRate;
  final bool verified;
  final bool backgroundChecked;
  final bool licensedProfessional;
  final bool online;
  final String city;
  final String responseTime;
  final Color avatarColor;

  const Helper({
    required this.id,
    required this.name,
    required this.headline,
    required this.bio,
    required this.categoryIds,
    required this.skills,
    required this.languages,
    required this.rating,
    required this.reviewCount,
    required this.jobsDone,
    required this.hourlyRate,
    required this.city,
    required this.responseTime,
    required this.avatarColor,
    this.verified = true,
    this.backgroundChecked = false,
    this.licensedProfessional = false,
    this.online = false,
  });

  String get initials => name.split(' ').where((p) => p.isNotEmpty).take(2).map((p) => p[0]).join();
}

class Offer {
  final String id;
  final String helperId;
  final double price;
  final String message;
  final String eta;
  final DateTime createdAt;

  const Offer({
    required this.id,
    required this.helperId,
    required this.price,
    required this.message,
    required this.eta,
    required this.createdAt,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'helperId': helperId,
    'price': price,
    'message': message,
    'eta': eta,
    'createdAt': createdAt.toIso8601String(),
  };

  factory Offer.fromJson(Map<String, dynamic> j) => Offer(
    id: j['id'],
    helperId: j['helperId'],
    price: (j['price'] as num).toDouble(),
    message: j['message'],
    eta: j['eta'],
    createdAt: DateTime.parse(j['createdAt']),
  );
}

class ChatMessage {
  final String id;
  final String text;
  final bool fromMe;
  final DateTime sentAt;
  final bool isSystem;

  const ChatMessage({
    required this.id,
    required this.text,
    required this.fromMe,
    required this.sentAt,
    this.isSystem = false,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'text': text,
    'fromMe': fromMe,
    'sentAt': sentAt.toIso8601String(),
    'isSystem': isSystem,
  };

  factory ChatMessage.fromJson(Map<String, dynamic> j) => ChatMessage(
    id: j['id'],
    text: j['text'],
    fromMe: j['fromMe'],
    sentAt: DateTime.parse(j['sentAt']),
    isSystem: j['isSystem'] ?? false,
  );
}

/// A request for help posted by the user.
class HelpRequest {
  final String id;
  final String categoryId;
  final String? subcategory;
  final String title;
  final String description;
  final HelpMode mode;
  final Urgency urgency;
  final double? budget;
  final bool anonymous;
  final String? location;
  final DateTime? preferredDate;
  final List<String> attachments;
  final DateTime createdAt;
  RequestStatus status;
  String? assignedHelperId;
  double? agreedPrice;
  final List<Offer> offers;
  final List<ChatMessage> messages;
  int? myRating;
  String? myReview;

  HelpRequest({
    required this.id,
    required this.categoryId,
    required this.title,
    required this.description,
    required this.mode,
    required this.urgency,
    required this.createdAt,
    this.subcategory,
    this.budget,
    this.anonymous = false,
    this.location,
    this.preferredDate,
    List<String>? attachments,
    this.status = RequestStatus.open,
    this.assignedHelperId,
    this.agreedPrice,
    List<Offer>? offers,
    List<ChatMessage>? messages,
    this.myRating,
    this.myReview,
  }) : attachments = attachments ?? [],
       offers = offers ?? [],
       messages = messages ?? [];

  bool get isActive =>
      status == RequestStatus.open ||
      status == RequestStatus.matched ||
      status == RequestStatus.inProgress;

  Map<String, dynamic> toJson() => {
    'id': id,
    'categoryId': categoryId,
    'subcategory': subcategory,
    'title': title,
    'description': description,
    'mode': mode.name,
    'urgency': urgency.name,
    'budget': budget,
    'anonymous': anonymous,
    'location': location,
    'preferredDate': preferredDate?.toIso8601String(),
    'attachments': attachments,
    'createdAt': createdAt.toIso8601String(),
    'status': status.name,
    'assignedHelperId': assignedHelperId,
    'agreedPrice': agreedPrice,
    'offers': offers.map((o) => o.toJson()).toList(),
    'messages': messages.map((m) => m.toJson()).toList(),
    'myRating': myRating,
    'myReview': myReview,
  };

  factory HelpRequest.fromJson(Map<String, dynamic> j) => HelpRequest(
    id: j['id'],
    categoryId: j['categoryId'],
    subcategory: j['subcategory'],
    title: j['title'],
    description: j['description'],
    mode: HelpMode.values.byName(j['mode']),
    urgency: Urgency.values.byName(j['urgency']),
    budget: (j['budget'] as num?)?.toDouble(),
    anonymous: j['anonymous'] ?? false,
    location: j['location'],
    preferredDate: j['preferredDate'] == null ? null : DateTime.parse(j['preferredDate']),
    attachments: List<String>.from(j['attachments'] ?? const []),
    createdAt: DateTime.parse(j['createdAt']),
    status: RequestStatus.values.byName(j['status']),
    assignedHelperId: j['assignedHelperId'],
    agreedPrice: (j['agreedPrice'] as num?)?.toDouble(),
    offers: (j['offers'] as List? ?? [])
        .map((o) => Offer.fromJson(Map<String, dynamic>.from(o)))
        .toList(),
    messages: (j['messages'] as List? ?? [])
        .map((m) => ChatMessage.fromJson(Map<String, dynamic>.from(m)))
        .toList(),
    myRating: j['myRating'],
    myReview: j['myReview'],
  );
}

/// A public question in the community Q&A space.
class CommunityPost {
  final String id;
  final String categoryId;
  final String author;
  final String question;
  final String details;
  final DateTime createdAt;
  int upvotes;
  bool upvotedByMe;
  final List<CommunityAnswer> answers;

  CommunityPost({
    required this.id,
    required this.categoryId,
    required this.author,
    required this.question,
    required this.details,
    required this.createdAt,
    this.upvotes = 0,
    this.upvotedByMe = false,
    List<CommunityAnswer>? answers,
  }) : answers = answers ?? [];
}

class CommunityAnswer {
  final String author;
  final String text;
  final bool byVerifiedHelper;
  final DateTime createdAt;
  int helpful;

  CommunityAnswer({
    required this.author,
    required this.text,
    required this.createdAt,
    this.byVerifiedHelper = false,
    this.helpful = 0,
  });
}

class WalletTransaction {
  final String id;
  final String title;
  final double amount; // positive = money in, negative = money out
  final DateTime date;
  final String status; // e.g. "Held in escrow", "Released", "Top-up"

  const WalletTransaction({
    required this.id,
    required this.title,
    required this.amount,
    required this.date,
    required this.status,
  });

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'amount': amount,
    'date': date.toIso8601String(),
    'status': status,
  };

  factory WalletTransaction.fromJson(Map<String, dynamic> j) => WalletTransaction(
    id: j['id'],
    title: j['title'],
    amount: (j['amount'] as num).toDouble(),
    date: DateTime.parse(j['date']),
    status: j['status'],
  );
}

class AppNotification {
  final String id;
  final String title;
  final String body;
  final DateTime date;
  final IconData icon;
  final String? requestId;
  bool read;

  AppNotification({
    required this.id,
    required this.title,
    required this.body,
    required this.date,
    this.icon = Icons.notifications_outlined,
    this.requestId,
    this.read = false,
  });
}

class UserProfile {
  String name;
  String email;
  String phone;
  String city;
  String language;
  bool appliedToJoin;
  List<String> helperCategoryIds;
  String helperBio;

  UserProfile({
    required this.name,
    required this.email,
    this.phone = '',
    this.city = '',
    this.language = 'English',
    this.appliedToJoin = false,
    List<String>? helperCategoryIds,
    this.helperBio = '',
  }) : helperCategoryIds = helperCategoryIds ?? [];

  String get initials =>
      name.split(' ').where((p) => p.isNotEmpty).take(2).map((p) => p[0].toUpperCase()).join();

  Map<String, dynamic> toJson() => {
    'name': name,
    'email': email,
    'phone': phone,
    'city': city,
    'language': language,
    'appliedToJoin': appliedToJoin,
    'helperCategoryIds': helperCategoryIds,
    'helperBio': helperBio,
  };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
    name: j['name'],
    email: j['email'],
    phone: j['phone'] ?? '',
    city: j['city'] ?? '',
    language: j['language'] ?? 'English',
    appliedToJoin: j['appliedToJoin'] ?? false,
    helperCategoryIds: List<String>.from(j['helperCategoryIds'] ?? const []),
    helperBio: j['helperBio'] ?? '',
  );
}
