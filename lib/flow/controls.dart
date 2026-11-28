import 'package:flutter/material.dart';

class Hit {
  const Hit(this.label, this.x, this.y, this.w, this.h, this.action);

  final String label;
  final double x, y, w, h;
  final String action;

  Rect get rect => Rect.fromLTWH(x, y, w, h);
}

class FieldSlot {
  const FieldSlot(
    this.key,
    this.label,
    this.x,
    this.y,
    this.w, {
    this.height = 48,
    this.secret = false,
    this.keyboard = TextInputType.text,
  });

  final String key, label;
  final double x, y, w, height;
  final bool secret;
  final TextInputType keyboard;

  Rect get rect => Rect.fromLTWH(x, y, w, height);
}

const _email = TextInputType.emailAddress;
const _number = TextInputType.number;
const _phone = TextInputType.phone;

const _signInFields = [
  FieldSlot('email', 'Email', 84, 197, 216, keyboard: _email),
  FieldSlot('password', 'Password', 84, 293, 216, secret: true),
];

const _signUpFields = [
  FieldSlot('name', 'Name', 84, 157, 216),
  FieldSlot('email', 'Email', 84, 253, 216, keyboard: _email),
  FieldSlot('password', 'Password', 84, 349, 216, secret: true),
  FieldSlot('confirm', 'Confirm password', 84, 445, 216, secret: true),
];

const fields = <String, List<FieldSlot>>{
  'sign-in-empty': _signInFields,
  'sign-in-active': _signInFields,
  'sign-up-empty': _signUpFields,
  'sign-up-active': _signUpFields,
  'reset-password': [
    FieldSlot('email', 'Email', 54, 302, 275, keyboard: _email),
  ],
  'recover-email': [
    FieldSlot('email', 'Email', 75, 285, 242, keyboard: _email),
  ],
  'recover-phone': [
    FieldSlot('phone', 'Phone number', 101, 286, 242, keyboard: _phone),
  ],
  'create-new-password': [
    FieldSlot('password', 'Password', 84, 312, 216, secret: true),
    FieldSlot('confirm', 'Confirm password', 84, 408, 216, secret: true),
  ],
  'measurements': [
    FieldSlot('weight', 'Weight', 211, 332, 115, keyboard: _number),
    FieldSlot('height', 'Height', 211, 408, 115, keyboard: _number),
  ],
  'strength': [FieldSlot('search', 'Search practice', 82, 176, 232)],
  'search': [FieldSlot('search', 'Search exercise', 83, 142, 244)],
  'chat-typing': [FieldSlot('message', 'Message', 75, 468, 242, height: 40)],
  'chat-upload-photo': [
    FieldSlot('message', 'Message', 155, 510, 150, height: 40),
  ],
  'language-edit': [FieldSlot('search', 'Search language', 71, 118, 251)],
  'faq': [FieldSlot('search', 'Search FAQ', 71, 118, 254)],
  'blog-and-article': [FieldSlot('search', 'Search articles', 71, 114, 255)],
  'profile-edit': [
    FieldSlot('name', 'Full name', 41, 289, 277),
    FieldSlot('email', 'Email', 41, 489, 277, keyboard: _email),
    FieldSlot('birthday', 'Birthday', 41, 589, 277),
    FieldSlot('weight', 'Weight', 41, 689, 277, keyboard: _number),
    FieldSlot('height', 'Height', 41, 789, 277, keyboard: _number),
  ],
};

const _signInHits = [
  Hit('Sign in', 24, 393, 327, 52, '@sign-in'),
  Hit('Forget password', 226, 349, 133, 36, 'reset-password'),
  Hit('Show password', 296, 295, 45, 48, '@password'),
  Hit('Sign up', 82, 731, 211, 52, 'sign-up-empty'),
  Hit('Sign in with Google', 96, 497, 52, 52, '@social'),
  Hit('Sign in with Apple', 164, 497, 52, 52, '@social'),
  Hit('Sign in with Facebook', 232, 497, 52, 52, '@social'),
];

const _signUpHits = [
  Hit('Agree to terms', 24, 496, 325, 43, '@terms'),
  Hit('Sign up', 24, 549, 327, 52, '@sign-up'),
  Hit('Sign in', 82, 731, 211, 52, 'sign-in-empty'),
  Hit('Show password', 296, 349, 45, 48, '@password'),
  Hit('Show password confirmation', 296, 445, 45, 48, '@confirm'),
  Hit('Sign up with Google', 96, 653, 52, 52, '@social'),
  Hit('Sign up with Apple', 164, 653, 52, 52, '@social'),
  Hit('Sign up with Facebook', 232, 653, 52, 52, '@social'),
];

const bottomNavigation = [
  Hit('Home', 0, 756, 94, 56, 'home'),
  Hit('Search', 94, 756, 94, 56, 'search'),
  Hit('Article', 188, 756, 94, 56, 'blog-and-article'),
  Hit('Profile', 282, 756, 93, 56, 'profile'),
];

const initialGoals = {'goal-0', 'goal-1', 'goal-4'};

const _homeTabs = [
  Hit('Discover', 19, 191, 106, 49, 'home'),
  Hit('Trainers', 134, 191, 107, 49, 'home-trainers'),
  Hit('My Workouts', 250, 191, 107, 49, 'home-my-workouts'),
  Hit('Search', 257, 60, 47, 50, 'search'),
  Hit('Browse features', 312, 60, 48, 50, '@browse'),
];

const _profileTabs = [
  Hit('Back', 9, 78, 49, 51, '@back'),
  Hit('Activities', 24, 354, 162, 43, 'profile'),
  Hit('Statistics', 190, 354, 162, 43, 'profile-statistic'),
  Hit('Settings', 313, 76, 54, 56, 'settings'),
];

const back = Hit('Back', 9, 36, 48, 57, '@back');
const fullContinue = Hit('Continue', 24, 716, 327, 55, '@continue');
const hasBottomNavigation = {
  'home',
  'search',
  'profile',
  'profile-statistic',
  'blog-and-article',
};
const scrollable = {
  'home',
  'home-trainers',
  'home-my-workouts',
  'profile',
  'profile-edit',
  'trainer-profile',
  'detail-class',
};
const noBack = {
  'splash',
  'onboarding-1',
  'onboarding-2',
  'onboarding-3',
  'sign-in-empty',
  'sign-in-active',
  'sign-up-empty',
  'sign-up-active',
  'notification-success',
  'ready',
  'home',
  'home-trainers',
  'home-my-workouts',
  'search',
  'profile',
  'profile-statistic',
  'blog-and-article',
  'calling',
  'fitness-goals',
};

const actions = <String, List<Hit>>{
  'splash': [Hit('Get started', 100, 251, 175, 198, 'onboarding-1')],
  'onboarding-1': [
    Hit('Skip', 304, 41, 67, 54, 'sign-in-empty'),
    Hit('Next', 55, 202, 266, 549, 'onboarding-2'),
  ],
  'onboarding-2': [
    Hit('Skip', 304, 41, 67, 54, 'sign-in-empty'),
    Hit('Next', 55, 202, 266, 549, 'onboarding-3'),
  ],
  'onboarding-3': [
    Hit('Continue with email', 24, 506, 327, 61, 'sign-in-empty'),
    Hit('Gmail', 24, 621, 327, 59, '@social'),
    Hit('Facebook', 24, 687, 327, 59, '@social'),
  ],
  'sign-in-empty': _signInHits,
  'sign-in-active': _signInHits,
  'sign-up-empty': _signUpHits,
  'sign-up-active': _signUpHits,
  'otp': [Hit('Request again', 70, 334, 240, 38, '@resend')],
  'otp-entered': [
    Hit('Confirm', 24, 721, 327, 55, '@otp-confirm'),
    Hit('Request again', 70, 340, 240, 38, '@resend'),
  ],
  'account-created': [Hit('Confirm', 24, 721, 327, 55, 'sign-in-empty')],
  'reset-password': [Hit('Confirm', 24, 441, 327, 56, '@reset')],
  'create-new-password': [
    Hit('Confirm', 24, 497, 327, 56, '@reset-confirm'),
    Hit('Show password', 299, 315, 39, 42, '@password'),
    Hit('Show confirmation', 299, 411, 39, 42, '@confirm'),
  ],
  'verify-your-identity': [
    Hit('Verify with email', 30, 368, 318, 76, '@identity-email'),
    Hit('Verify with phone', 30, 461, 318, 76, '@identity-phone'),
    fullContinue,
  ],
  'recover-phone': [Hit('Verify phone number', 24, 403, 327, 56, '@recover')],
  'recover-email': [Hit('Verify email address', 24, 439, 327, 56, '@recover')],
  'create-your-pin': [Hit('Continue', 24, 419, 327, 56, '@continue')],
  'notification-success': [Hit('Next', 24, 489, 327, 57, 'choose-your-avatar')],
  'choose-your-avatar': [
    Hit('Avatar 1', 27, 335, 83, 83, '@avatar-1'),
    Hit('Avatar 2', 141, 324, 97, 97, '@avatar-2'),
    Hit('Avatar 3', 261, 334, 83, 83, '@avatar-3'),
    fullContinue,
  ],
  'birthday': [
    Hit('Choose your birthday', 25, 298, 325, 75, '@birthday'),
    fullContinue,
  ],
  'gender': [
    Hit('Male', 20, 277, 160, 164, '@male'),
    Hit('Female', 192, 277, 160, 164, '@female'),
    fullContinue,
  ],
  'measurements': [fullContinue],
  'working-days': [
    Hit('Choose workout days per week', 10, 316, 355, 82, '@days'),
    fullContinue,
  ],
  'fitness-goals': [
    Hit('Manage weight', 24, 180, 327, 46, '@goal-0'),
    Hit('Increase daily energy', 24, 232, 327, 46, '@goal-1'),
    Hit('Increase muscle mass', 24, 284, 327, 46, '@goal-2'),
    Hit('Try new exercise', 24, 336, 327, 46, '@goal-3'),
    Hit('Workout at home', 24, 388, 327, 46, '@goal-4'),
    Hit('Stay fit everyday', 24, 440, 327, 46, '@goal-5'),
  ],
  'ready': [Hit('Start now', 24, 672, 327, 58, 'home')],
  'home': [
    ..._homeTabs,
    Hit('Strength', 18, 303, 72, 87, 'strength'),
    Hit('Endurance', 103, 303, 79, 87, 'strength'),
    Hit('Cardio', 191, 303, 79, 87, 'strength'),
    Hit('More practice', 281, 303, 78, 87, 'more-practice'),
    Hit('Push Your Limit', 23, 458, 327, 192, 'detail-class'),
    Hit('Deep Amrap Burner', 23, 705, 327, 86, 'detail-class'),
    Hit('Deep Butt Sculp', 23, 798, 327, 86, 'detail-class'),
  ],
  'home-trainers': [
    ..._homeTabs,
    Hit('Popular trainer', 20, 303, 355, 188, 'trainer-profile'),
    Hit('The Batman', 20, 548, 336, 84, 'trainer-profile'),
    Hit('Jack Sparrow', 20, 642, 336, 84, 'trainer-profile'),
    Hit('Justin Bieber', 20, 736, 336, 84, 'trainer-profile'),
  ],
  'home-my-workouts': [
    ..._homeTabs,
    Hit('Running sets', 20, 263, 336, 85, 'detail-class'),
    Hit('Breathing', 20, 362, 336, 85, 'yoga-video'),
    Hit('Pull ups', 20, 460, 336, 85, 'detail-class'),
  ],
  'more-practice': [
    Hit('Strength practice', 24, 153, 96, 164, 'strength'),
    Hit('Respiration practice', 133, 153, 104, 164, 'yoga-video'),
    Hit('Cardio practice', 251, 153, 100, 164, 'strength'),
    Hit('Diet food', 24, 321, 96, 164, 'blog-and-article'),
    Hit('Endurance practice', 133, 321, 104, 164, 'strength'),
    Hit('Yoga practice', 251, 321, 100, 164, 'yoga-video'),
  ],
  'strength': [
    Hit('Push ups', 23, 282, 328, 94, 'detail-class'),
    Hit('Pull ups', 23, 387, 328, 94, 'detail-class'),
    Hit('Running', 23, 490, 328, 94, 'detail-class'),
  ],
  'search': [
    Hit('Push Aps', 24, 255, 327, 35, 'detail-class'),
    Hit('Best trainer', 24, 291, 327, 35, 'trainer-profile'),
    Hit('Six pack in one day', 24, 327, 327, 35, 'strength'),
  ],
  'trainer-profile': [
    Hit('Call', 41, 505, 100, 57, 'calling'),
    Hit('Chat', 145, 505, 105, 57, 'chat-with-friend'),
    Hit('Follow', 253, 505, 105, 57, '@follow'),
    Hit('Running', 24, 621, 327, 93, 'detail-class'),
    Hit('Yoga sets', 24, 723, 327, 88, 'yoga-video'),
  ],
  'detail-class': [
    Hit('Play preview', 152, 192, 71, 74, 'yoga-video'),
    Hit('Consultation', 139, 561, 100, 55, 'trainer-profile'),
    Hit('See all', 292, 622, 81, 50, 'home-my-workouts'),
    Hit('Start workout', 23, 669, 327, 88, 'yoga-video'),
    Hit('Pull up sets', 23, 767, 327, 88, 'yoga-video'),
  ],
  'yoga-video': [
    Hit('Play or pause', 161, 624, 53, 70, '@play'),
    Hit('View comments', 76, 767, 223, 45, 'yoga-video-comment'),
  ],
  'yoga-video-comment': [Hit('Write comment', 24, 468, 328, 45, '@comment')],
  'chat-with-friend': [
    Hit('Attach a photo', 17, 730, 114, 53, 'chat-upload-photo'),
    Hit('Write a message', 144, 736, 167, 48, 'chat-typing'),
    Hit('Send message', 309, 733, 51, 51, '@send'),
    Hit('Call trainer', 290, 48, 72, 55, 'calling'),
  ],
  'chat-typing': [Hit('Send message', 277, 685, 84, 44, '@send')],
  'chat-upload-photo': [
    Hit('Select sample photo', 36, 581, 319, 211, '@attach'),
    Hit('Send attachment', 305, 507, 55, 48, '@send'),
  ],
  'calling': [
    Hit('End call', 15, 47, 48, 52, '@back'),
    Hit('Video call preview', 317, 46, 52, 52, '@call-preview'),
  ],
  'display-mode': [
    Hit('Light mode', 48, 119, 137, 128, '@theme-light'),
    Hit('Dark mode', 191, 119, 137, 128, '@theme-dark'),
    Hit('Auto', 24, 308, 327, 58, '@theme-auto'),
    Hit('Morning till sundown', 24, 365, 327, 50, '@theme-day'),
  ],
  'select-gym': [Hit('View schedule', 24, 714, 327, 57, 'schedule')],
  'schedule': [
    Hit('Today', 23, 115, 66, 66, '@day-11'),
    Hit('Friday', 99, 115, 66, 66, '@day-12'),
    Hit('Saturday', 175, 115, 66, 66, '@day-13'),
    Hit('Sunday', 251, 115, 66, 66, '@day-14'),
    Hit('Monday', 327, 115, 48, 66, '@day-15'),
    Hit('Core Strength', 24, 253, 327, 135, '@class-core'),
    Hit('Amrap', 24, 453, 327, 135, '@class-amrap'),
    Hit('Hiit', 24, 653, 327, 58, '@class-hiit'),
    Hit('Reserve', 24, 713, 327, 57, 'reservation'),
  ],
  'reservation': [
    Hit('Credit card', 24, 143, 327, 192, '@payment-card'),
    Hit('PayPal', 24, 351, 327, 74, '@payment-paypal'),
    Hit('Apple Pay', 24, 438, 327, 74, '@payment-apple'),
    Hit('Continue', 24, 714, 327, 57, 'payment-confirmation'),
  ],
  'payment-confirmation': [
    Hit('Change payment method', 283, 403, 71, 48, 'reservation'),
    Hit('Confirm reservation', 24, 714, 327, 57, '@book'),
  ],
  'profile': [
    ..._profileTabs,
    Hit('Edit profile', 132, 120, 111, 119, 'profile-edit'),
    Hit('Push your limit', 24, 428, 327, 196, 'detail-class'),
    Hit('Powerful crusher', 24, 637, 327, 195, 'detail-class'),
  ],
  'profile-statistic': [
    ..._profileTabs,
    Hit('Edit profile', 132, 120, 111, 119, 'profile-edit'),
  ],
  'profile-edit': [
    Hit('Select photo', 125, 111, 125, 124, '@avatar'),
    Hit('Male', 42, 392, 132, 49, '@male'),
    Hit('Female', 211, 392, 132, 49, '@female'),
    Hit('Save changes', 24, 714, 327, 57, '@profile-save'),
  ],
  'settings': [
    Hit('Country', 24, 151, 327, 47, '@country'),
    Hit('Currency', 24, 199, 327, 47, '@currency'),
    Hit('Language', 24, 247, 327, 47, 'language-edit'),
    Hit('Notifications', 24, 351, 327, 48, '@notifications'),
    Hit('Voice coach', 24, 399, 327, 48, '@voice'),
    Hit('Display mode', 24, 447, 327, 48, 'display-mode'),
    Hit('Google Fit', 24, 495, 327, 48, '@google-fit'),
    Hit('Support and feedback', 24, 600, 327, 48, 'faq'),
    Hit('Privacy policy', 24, 649, 327, 48, '@privacy'),
    Hit('Terms and conditions', 24, 697, 327, 48, '@conditions'),
  ],
  'language-edit': [
    Hit('English', 24, 191, 327, 65, '@language-English'),
    Hit('Indonesian', 24, 259, 327, 65, '@language-Indonesian'),
    Hit('French', 24, 327, 327, 65, '@language-French'),
    Hit('Chinese', 24, 395, 327, 65, '@language-Chinese'),
    Hit('Japanese', 24, 463, 327, 65, '@language-Japanese'),
    Hit('Save changes', 24, 714, 327, 57, '@save'),
  ],
  'faq': [
    Hit('Privacy settings', 24, 192, 327, 65, '@faq-0'),
    Hit('Guided workout', 24, 264, 327, 65, '@faq-1'),
    Hit('How do I get my plan?', 24, 336, 327, 65, '@faq-2'),
    Hit('Exercise repetitions', 24, 408, 327, 65, '@faq-3'),
    Hit('Workout history', 24, 584, 327, 65, '@faq-4'),
  ],
  'blog-and-article': [
    Hit('Choice for you', 24, 216, 327, 294, '@article-0'),
    Hit('Show more', 270, 510, 84, 44, '@browse-articles'),
    Hit('Outdoor workouts', 24, 549, 327, 85, '@article-1'),
    Hit('Change your breathing', 24, 645, 327, 85, '@article-2'),
  ],
};
