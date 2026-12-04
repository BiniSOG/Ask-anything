import 'package:material_ui/material_ui.dart';

import '../models/models.dart';

/// Demo helpers. In production these come from the backend
/// (see `lib/data/api_service.dart`).
const List<Helper> kSampleHelpers = [
  Helper(
    id: 'h1',
    name: 'Daniel Mekonnen',
    headline: 'IT technician · 9 yrs experience',
    bio:
        'I fix phones, laptops, Wi‑Fi and printers, and I explain things patiently. '
        'Remote sessions or home visits.',
    categoryIds: ['tech', 'education'],
    skills: ['Windows & macOS', 'Android & iPhone', 'Networking', 'Virus removal', 'Data recovery'],
    languages: ['English', 'Amharic'],
    rating: 4.9,
    reviewCount: 312,
    jobsDone: 540,
    hourlyRate: 18,
    city: 'Addis Ababa',
    responseTime: '~10 min',
    avatarColor: Color(0xFF3B82F6),
    backgroundChecked: true,
    online: true,
  ),
  Helper(
    id: 'h2',
    name: 'Sara Tesfaye',
    headline: 'Licensed counsellor (MA Clinical Psychology)',
    bio:
        'A calm, confidential space to talk through stress, anxiety, grief and '
        'relationship challenges. Licensed and supervised.',
    categoryIds: ['wellbeing'],
    skills: ['CBT', 'Grief counselling', 'Stress management', 'Couples'],
    languages: ['English', 'Amharic', 'Oromo'],
    rating: 5.0,
    reviewCount: 188,
    jobsDone: 420,
    hourlyRate: 30,
    city: 'Remote',
    responseTime: '~1 hr',
    avatarColor: Color(0xFFEC4899),
    licensedProfessional: true,
    backgroundChecked: true,
    online: true,
  ),
  Helper(
    id: 'h3',
    name: 'Yonas Alemu',
    headline: 'Government errand specialist',
    bio:
        'I know the offices, the queues and the paperwork. ID, passport, licences, '
        'tax and municipality errands handled with signed authorization and photo updates.',
    categoryIds: ['government', 'errands', 'translation'],
    skills: [
      'Passport & ID',
      'Driving licence',
      'Tax office',
      'Municipality',
      'Document follow-up',
    ],
    languages: ['Amharic', 'English'],
    rating: 4.8,
    reviewCount: 274,
    jobsDone: 610,
    hourlyRate: 12,
    city: 'Addis Ababa',
    responseTime: '~20 min',
    avatarColor: Color(0xFF0EA5E9),
    backgroundChecked: true,
    online: true,
  ),
  Helper(
    id: 'h4',
    name: 'Hanna Bekele',
    headline: 'Executive assistant & Excel expert',
    bio:
        'CVs, cover letters, reports, Excel models, PowerPoint decks and data entry – '
        'fast, accurate and confidential.',
    categoryIds: ['office', 'translation', 'business'],
    skills: ['Excel', 'Word', 'PowerPoint', 'CV writing', 'Data entry'],
    languages: ['English', 'Amharic', 'French'],
    rating: 4.9,
    reviewCount: 201,
    jobsDone: 350,
    hourlyRate: 15,
    city: 'Remote',
    responseTime: '~15 min',
    avatarColor: Color(0xFF6366F1),
    online: false,
  ),
  Helper(
    id: 'h5',
    name: 'Michael Haile',
    headline: 'Lawyer · tenancy & employment',
    bio:
        'Clear, practical legal guidance. I review contracts and tell you your options '
        'in plain language.',
    categoryIds: ['legal', 'finance'],
    skills: ['Contracts', 'Employment law', 'Tenancy', 'Small claims'],
    languages: ['English', 'Amharic'],
    rating: 4.7,
    reviewCount: 96,
    jobsDone: 150,
    hourlyRate: 40,
    city: 'Addis Ababa',
    responseTime: '~2 hrs',
    avatarColor: Color(0xFF64748B),
    licensedProfessional: true,
    backgroundChecked: true,
  ),
  Helper(
    id: 'h6',
    name: 'Ruth Girma',
    headline: 'Life & career coach',
    bio: 'Job search strategy, interview prep, tough decisions and life transitions.',
    categoryIds: ['advice', 'education', 'business'],
    skills: ['Career coaching', 'Interview prep', 'Goal setting', 'Parenting advice'],
    languages: ['English', 'Amharic'],
    rating: 4.8,
    reviewCount: 143,
    jobsDone: 260,
    hourlyRate: 20,
    city: 'Remote',
    responseTime: '~30 min',
    avatarColor: Color(0xFFF59E0B),
    online: true,
  ),
  Helper(
    id: 'h7',
    name: 'Abel Tadesse',
    headline: 'Handyman · plumbing & electrical',
    bio: 'Leaks, sockets, assembly, small renovations. Tools included.',
    categoryIds: ['home', 'errands'],
    skills: ['Plumbing', 'Electrical', 'Furniture assembly', 'Painting'],
    languages: ['Amharic', 'English'],
    rating: 4.6,
    reviewCount: 88,
    jobsDone: 190,
    hourlyRate: 14,
    city: 'Addis Ababa',
    responseTime: '~45 min',
    avatarColor: Color(0xFF8B5CF6),
    backgroundChecked: true,
  ),
  Helper(
    id: 'h8',
    name: 'Meron Assefa',
    headline: 'Financial planner & tax preparer',
    bio: 'Budgets, debt plans, tax returns and insurance claims made simple.',
    categoryIds: ['finance', 'government', 'business'],
    skills: ['Budgeting', 'Tax returns', 'Debt plans', 'Insurance claims'],
    languages: ['English', 'Amharic'],
    rating: 4.9,
    reviewCount: 120,
    jobsDone: 230,
    hourlyRate: 25,
    city: 'Remote',
    responseTime: '~1 hr',
    avatarColor: Color(0xFF10B981),
    licensedProfessional: true,
    online: true,
  ),
  Helper(
    id: 'h9',
    name: 'Selam Worku',
    headline: 'Nurse & health navigator',
    bio:
        'I help you book appointments, understand bills and results, and can '
        'accompany you or your parents to visits.',
    categoryIds: ['health', 'care'],
    skills: ['Appointment booking', 'Medical paperwork', 'Elderly care', 'Accompaniment'],
    languages: ['Amharic', 'English', 'Tigrinya'],
    rating: 4.9,
    reviewCount: 77,
    jobsDone: 140,
    hourlyRate: 16,
    city: 'Addis Ababa',
    responseTime: '~30 min',
    avatarColor: Color(0xFFEF4444),
    licensedProfessional: true,
    backgroundChecked: true,
  ),
  Helper(
    id: 'h10',
    name: 'Kidus Fikre',
    headline: 'Visa & travel consultant',
    bio: 'Visa forms, embassy appointments, document checklists and trip planning.',
    categoryIds: ['travel', 'translation', 'government'],
    skills: ['Schengen visa', 'US/UK visa', 'Itineraries', 'Document checklist'],
    languages: ['English', 'Amharic', 'Arabic'],
    rating: 4.7,
    reviewCount: 64,
    jobsDone: 110,
    hourlyRate: 22,
    city: 'Remote',
    responseTime: '~1 hr',
    avatarColor: Color(0xFF2563EB),
    online: true,
  ),
];

Helper? helperById(String? id) {
  if (id == null) return null;
  for (final h in kSampleHelpers) {
    if (h.id == id) return h;
  }
  return null;
}

List<CommunityPost> buildSampleCommunity() {
  final now = DateTime.now();
  return [
    CommunityPost(
      id: 'p1',
      categoryId: 'tech',
      author: 'Anonymous',
      question: 'I got a text saying my bank account is locked with a link. Is it real?',
      details: 'It has my bank\'s name but the link looks strange. What should I do?',
      createdAt: now.subtract(const Duration(hours: 3)),
      upvotes: 42,
      answers: [
        CommunityAnswer(
          author: 'Daniel M.',
          byVerifiedHelper: true,
          text:
              'Almost certainly a phishing scam. Do not tap the link. Call your bank '
              'using the number on the back of your card, and delete the message.',
          createdAt: now.subtract(const Duration(hours: 2)),
          helpful: 37,
        ),
      ],
    ),
    CommunityPost(
      id: 'p2',
      categoryId: 'government',
      author: 'Tigist',
      question: 'Which documents do I need to renew my passport?',
      details: 'My passport expires in two months. First time renewing.',
      createdAt: now.subtract(const Duration(days: 1)),
      upvotes: 28,
      answers: [
        CommunityAnswer(
          author: 'Yonas A.',
          byVerifiedHelper: true,
          text:
              'Usually: old passport, national ID (original + copy), passport photos and '
              'the online application receipt. Book the appointment online first – '
              'requirements can change, so check the official site.',
          createdAt: now.subtract(const Duration(hours: 20)),
          helpful: 21,
        ),
      ],
    ),
    CommunityPost(
      id: 'p3',
      categoryId: 'office',
      author: 'Anonymous',
      question: 'How do I make a dropdown list in Excel?',
      details: '',
      createdAt: now.subtract(const Duration(days: 2)),
      upvotes: 15,
      answers: [
        CommunityAnswer(
          author: 'Hanna B.',
          byVerifiedHelper: true,
          text:
              'Select the cells → Data → Data Validation → Allow: List → type your '
              'options separated by commas (or select a range) → OK.',
          createdAt: now.subtract(const Duration(days: 2)),
          helpful: 12,
        ),
      ],
    ),
    CommunityPost(
      id: 'p4',
      categoryId: 'advice',
      author: 'Samuel',
      question: 'Should I accept a higher-paying job with a much longer commute?',
      details: '25% more pay but 2 hours of commuting a day. Two young kids.',
      createdAt: now.subtract(const Duration(days: 3)),
      upvotes: 19,
      answers: [
        CommunityAnswer(
          author: 'Ruth G.',
          byVerifiedHelper: true,
          text:
              'Put a price on your time: 10 hrs/week is a lot with young kids. Ask '
              'whether hybrid/remote days are negotiable – that often changes the math.',
          createdAt: now.subtract(const Duration(days: 3)),
          helpful: 14,
        ),
        CommunityAnswer(
          author: 'Lily',
          text: 'I did this and regretted it after 6 months. Negotiate remote days!',
          createdAt: now.subtract(const Duration(days: 2)),
          helpful: 6,
        ),
      ],
    ),
    CommunityPost(
      id: 'p5',
      categoryId: 'wellbeing',
      author: 'Anonymous',
      question: 'How do you cope when you feel overwhelmed at work every day?',
      details: '',
      createdAt: now.subtract(const Duration(days: 4)),
      upvotes: 33,
      answers: [
        CommunityAnswer(
          author: 'Sara T.',
          byVerifiedHelper: true,
          text:
              'You are not alone. Small steps help: short breaks, writing down the top '
              '3 tasks, and talking to someone. If it is affecting sleep or mood for '
              'weeks, a counsellor can really help.',
          createdAt: now.subtract(const Duration(days: 4)),
          helpful: 25,
        ),
      ],
    ),
  ];
}

/// Templates used to simulate helpers responding to a new request.
const List<String> kOfferMessages = [
  "Hi! I've handled many requests like this. I can start right away.",
  'I can help with this. Happy to jump on a quick call first to understand the details.',
  "This is exactly what I do. I'll keep you updated at every step.",
];

const List<String> kHelperReplies = [
  'Thanks for the details! Let me take a look.',
  'Got it. Could you share a bit more information?',
  "Okay, I'm on it. I'll update you shortly.",
  'No problem at all – that is easy to sort out.',
];
