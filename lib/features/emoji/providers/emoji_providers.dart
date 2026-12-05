import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../data/db/app_database.dart';
import '../../../data/providers/data_providers.dart';

/// Live list of user-defined keyword → emoji overrides.
final customEmojiProvider = StreamProvider<List<CustomEmojiData>>((ref) {
  return ref.watch(emojiRepositoryProvider).watchCustomEmoji();
});
