import 'package:commentum_client/commentum_client.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shonenx/features/comments/api/commentum_storage.dart';
import 'package:shonenx/core/utils/env.dart';

final commentumClientProvider = Provider.autoDispose<CommentumClient>((ref) {
  final simklClientId = Env.SIMKL_CLIENT_ID_LIST
      .map((id) => id.trim())
      .firstWhere((id) => id.isNotEmpty, orElse: () => '');

  return CommentumClient(
    config: CommentumConfig(
      baseUrl: Env.COMMENTUM_API_URL,
      appClient: 'shonenx',
      providerClientIds: {
        if (simklClientId.isNotEmpty) CommentumProvider.simkl: simklClientId,
      },
      enableLogging: kDebugMode,
    ),
    storage: CommentumTokenStorage(),
    preferredProvider: CommentumProvider.anilist,
  );
});
