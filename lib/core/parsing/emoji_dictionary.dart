/// Keyword → emoji dictionary.
/// Keys are lowercase; matching is case-insensitive and whole-word.
/// First match wins. ~120 keywords across: food, travel, bills, shopping, health, entertainment.
const Map<String, String> keywordToEmoji = {
  // ── Food & Drinks ──────────────────────────────────────────────────────────
  'coffee': '☕',
  'tea': '🍵',
  'milk': '🥛',
  'juice': '🧃',
  'water': '💧',
  'beer': '🍺',
  'wine': '🍷',
  'cocktail': '🍹',
  'breakfast': '🍳',
  'lunch': '🍱',
  'dinner': '🍽️',
  'pizza': '🍕',
  'burger': '🍔',
  'sandwich': '🥪',
  'salad': '🥗',
  'pasta': '🍝',
  'sushi': '🍣',
  'cake': '🎂',
  'bread': '🍞',
  'croissant': '🥐',
  'egg': '🥚',
  'eggs': '🥚',
  'rice': '🍚',
  'noodles': '🍜',
  'soup': '🍲',
  'fruit': '🍎',
  'apple': '🍎',
  'banana': '🍌',
  'mango': '🥭',
  'chocolate': '🍫',
  'icecream': '🍦',
  'ice cream': '🍦',
  'snack': '🍿',
  'popcorn': '🍿',
  'cookie': '🍪',
  'donut': '🍩',
  'chicken': '🍗',
  'fish': '🐟',
  'mutton': '🥩',
  'meat': '🥩',
  'paneer': '🧀',
  'cheese': '🧀',
  'dal': '🫘',
  'biryani': '🍛',
  'curry': '🍛',
  'roti': '🫓',
  'chai': '☕',

  // ── Travel ────────────────────────────────────────────────────────────────
  'flight': '✈️',
  'flights': '✈️',
  'hotel': '🏨',
  'taxi': '🚕',
  'uber': '🚗',
  'ola': '🚗',
  'auto': '🛺',
  'rickshaw': '🛺',
  'bus': '🚌',
  'train': '🚂',
  'metro': '🚇',
  'cab': '🚕',
  'trip': '🧳',
  'travel': '✈️',
  'vacation': '🏖️',
  'holiday': '🏖️',
  'tour': '🗺️',
  'visa': '🛂',
  'passport': '📕',
  'hostel': '🏠',
  'airbnb': '🏡',
  'toll': '🛣️',
  'petrol': '⛽',
  'petrol pump': '⛽',
  'fuel': '⛽',

  // ── Shopping ──────────────────────────────────────────────────────────────
  'grocery': '🛒',
  'groceries': '🛒',
  'vegetables': '🥦',
  'veggies': '🥦',
  'market': '🏪',
  'shop': '🛍️',
  'shopping': '🛍️',
  'clothes': '👕',
  'clothing': '👕',
  'shoes': '👟',
  'book': '📚',
  'books': '📚',
  'gift': '🎁',
  'stationery': '✏️',
  'medicine': '💊',
  'medicines': '💊',
  'pharmacy': '🏪',

  // ── Bills & Utilities ─────────────────────────────────────────────────────
  'rent': '🏠',
  'mortgage': '🏦',
  'electricity': '⚡',
  'gas': '🔥',
  'internet': '📶',
  'wifi': '📶',
  'phone': '📱',
  'mobile': '📱',
  'recharge': '📱',
  'bill': '📄',
  'bills': '📄',
  'utility': '🔧',
  'insurance': '🛡️',
  'tax': '🧾',
  'subscription': '📋',
  'netflix': '📺',
  'spotify': '🎵',
  'amazon': '📦',
  'emi': '🏦',
  'loan': '💳',

  // ── Health ────────────────────────────────────────────────────────────────
  'doctor': '👨‍⚕️',
  'hospital': '🏥',
  'clinic': '🏥',
  'gym': '💪',
  'fitness': '🏋️',
  'yoga': '🧘',
  'dental': '🦷',
  'dentist': '🦷',
  'haircut': '💈',
  'salon': '💅',
  'spa': '🧖',

  // ── Entertainment ─────────────────────────────────────────────────────────
  'movie': '🎬',
  'movies': '🎬',
  'cinema': '🎬',
  'theatre': '🎭',
  'concert': '🎵',
  'music': '🎵',
  'game': '🎮',
  'gaming': '🎮',
  'sports': '⚽',
  'football': '⚽',
  'cricket': '🏏',
  'park': '🌳',
  'zoo': '🦁',
  'museum': '🏛️',
  'tickets': '🎟️',

  // ── Finance ───────────────────────────────────────────────────────────────
  'savings': '💰',
  'investment': '📈',
  'credit': '💳',
  'salary': '💵',
  'income': '💵',
  'expense': '💸',
  'tip': '💸',
  'fee': '💳',
  'fine': '💸',
  'interest': '📈',

  // ── Home & Transport ──────────────────────────────────────────────────────
  'parking': '🅿️',
  'repair': '🔧',
  'maintenance': '🔧',
  'cleaning': '🧹',
  'laundry': '👕',
  'delivery': '📦',
  'shipping': '📦',

  // ── Social ────────────────────────────────────────────────────────────────
  'donation': '❤️',
  'charity': '❤️',
  'wedding': '💍',
  'birthday': '🎂',
  'party': '🎉',
  'celebration': '🎉',

  // ── Education ─────────────────────────────────────────────────────────────
  'education': '📚',
  'tuition': '🎓',
  'school': '🏫',
  'college': '🎓',
  'course': '📖',
  'coaching': '📖',

  // ── Pets ──────────────────────────────────────────────────────────────────
  'pet': '🐾',
  'vet': '🐾',
  'dog': '🐶',
  'cat': '🐱',
};

/// Built-in keywords grouped for the read-only half of the emoji dictionary
/// screen. Every key in [keywordToEmoji] appears in exactly one group (the
/// dictionary test asserts this, so adding a keyword cannot silently leave the
/// browser incomplete).
class EmojiKeywordGroup {
  const EmojiKeywordGroup(this.name, this.keywords);
  final String name;
  final List<String> keywords;
}

const emojiKeywordGroups = <EmojiKeywordGroup>[
  EmojiKeywordGroup('Food & Drinks', [
    'coffee', 'tea', 'milk', 'juice', 'water', 'beer', 'wine', 'cocktail',
    'breakfast', 'lunch', 'dinner', 'pizza', 'burger', 'sandwich', 'salad',
    'pasta', 'sushi', 'cake', 'bread', 'croissant', 'egg', 'eggs', 'rice',
    'noodles', 'soup', 'fruit', 'apple', 'banana', 'mango', 'chocolate',
    'icecream', 'ice cream', 'snack', 'popcorn', 'cookie', 'donut', 'chicken',
    'fish', 'mutton', 'meat', 'paneer', 'cheese', 'dal', 'biryani', 'curry',
    'roti', 'chai',
  ]),
  EmojiKeywordGroup('Travel', [
    'flight', 'flights', 'hotel', 'taxi', 'uber', 'ola', 'auto', 'rickshaw',
    'bus', 'train', 'metro', 'cab', 'trip', 'travel', 'vacation', 'holiday',
    'tour', 'visa', 'passport', 'hostel', 'airbnb', 'toll', 'petrol',
    'petrol pump', 'fuel',
  ]),
  EmojiKeywordGroup('Shopping', [
    'grocery', 'groceries', 'vegetables', 'veggies', 'market', 'shop',
    'shopping', 'clothes', 'clothing', 'shoes', 'book', 'books', 'gift',
    'stationery', 'medicine', 'medicines', 'pharmacy',
  ]),
  EmojiKeywordGroup('Bills & Utilities', [
    'rent', 'mortgage', 'electricity', 'gas', 'internet', 'wifi', 'phone',
    'mobile', 'recharge', 'bill', 'bills', 'utility', 'insurance', 'tax',
    'subscription', 'netflix', 'spotify', 'amazon', 'emi', 'loan',
  ]),
  EmojiKeywordGroup('Health', [
    'doctor', 'hospital', 'clinic', 'gym', 'fitness', 'yoga', 'dental',
    'dentist', 'haircut', 'salon', 'spa',
  ]),
  EmojiKeywordGroup('Entertainment', [
    'movie', 'movies', 'cinema', 'theatre', 'concert', 'music', 'game',
    'gaming', 'sports', 'football', 'cricket', 'park', 'zoo', 'museum',
    'tickets',
  ]),
  EmojiKeywordGroup('Finance', [
    'savings', 'investment', 'credit', 'salary', 'income', 'expense', 'tip',
    'fee', 'fine', 'interest',
  ]),
  EmojiKeywordGroup('Home & Transport', [
    'parking', 'repair', 'maintenance', 'cleaning', 'laundry', 'delivery',
    'shipping',
  ]),
  EmojiKeywordGroup('Social', [
    'donation', 'charity', 'wedding', 'birthday', 'party', 'celebration',
  ]),
  EmojiKeywordGroup('Education', [
    'education', 'tuition', 'school', 'college', 'course', 'coaching',
  ]),
  EmojiKeywordGroup('Pets', ['pet', 'vet', 'dog', 'cat']),
];

/// Distinct emoji choices for the picker (built-in dictionary order).
List<String> get emojiChoices {
  final seen = <String>{};
  return [
    for (final emoji in keywordToEmoji.values)
      if (seen.add(emoji)) emoji,
  ];
}
