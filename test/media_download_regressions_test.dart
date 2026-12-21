import 'package:flutter_test/flutter_test.dart';
import 'package:shonenx/core/router/notification_destination.dart';
import 'package:shonenx/features/downloads/utils/download_transfer_progress.dart';
import 'package:shonenx/features/tracking/engine/reading_library_page.dart';
import 'package:shonenx/shared/models/unified_media.dart';
import 'package:shonenx/source_engine/utils/source_filter_payload.dart';

void main() {
  test(
    'known upcoming states block consumption without blocking unknown states',
    () {
      for (final status in [
        'Upcoming',
        'NOT_YET_RELEASED',
        'not_yet_published',
        'Not Yet Aired',
      ]) {
        for (final type in MediaType.values) {
          expect(
            UnifiedMedia(id: '1', type: type, status: status).isUpcoming,
            isTrue,
          );
        }
      }
      for (final status in [null, '', 'Unknown', 'Ongoing', 'Completed']) {
        expect(
          UnifiedMedia(
            id: '1',
            type: MediaType.ANIME,
            status: status,
          ).isUpcoming,
          isFalse,
        );
      }
    },
  );

  test('HLS estimates cannot report transfer completion', () {
    expect(
      activeTransferProgress(receivedBytes: 5, totalBytes: 5, estimated: true),
      (totalBytes: 0, fraction: 0.0),
    );
    expect(
      activeTransferProgress(
        receivedBytes: 20,
        totalBytes: 100,
        estimated: true,
      ),
      (totalBytes: 100, fraction: 0.2),
    );
    expect(
      activeTransferProgress(
        receivedBytes: 50,
        totalBytes: 50,
        estimated: false,
      ).fraction,
      0.99,
    );
    expect(
      hasCompleteDownloadFile(fileSize: 4, expectedBytes: 50, estimated: false),
      isFalse,
    );
    expect(
      hasCompleteDownloadFile(fileSize: 4, expectedBytes: 50, estimated: true),
      isTrue,
    );
    expect(
      hasCompleteDownloadFile(
        fileSize: 0,
        expectedBytes: null,
        estimated: true,
      ),
      isFalse,
    );
  });

  test(
    'source filter options are scoped to their group and use schema IDs',
    () {
      final raw = [
        {
          'name': 'Genre',
          'type': 'Select',
          'state': 0,
          'values': [
            {'name': 'Everything', 'value': 'all'},
            {'name': 'Action', 'value': 'a'},
          ],
        },
        {
          'name': 'Status',
          'type': 'Select',
          'state': 0,
          'values': [
            {'name': 'Everything', 'value': 'all'},
            {'name': 'Active', 'value': 'a'},
          ],
        },
      ];
      final payload = buildSourceFilterPayload(
        raw,
        selections: {
          'genre': ['a'],
        },
      );
      expect(payload, [
        {'state': 1},
        {'state': 0},
      ]);
    },
  );

  test(
    'reading library pages skip unrelated media without ending pagination',
    () async {
      final pages = [
        ['m', 'm', 'n'],
        ['m', 'n', 'n'],
        ['n', 'm', 'n'],
        ['n'],
      ];
      Future<List<String>> fetch(int page) async =>
          page <= pages.length ? pages[page - 1] : [];
      expect(
        await readingLibraryPage(
          page: 1,
          pageSize: 3,
          fetch: fetch,
          matches: (item) => item == 'n',
        ),
        ['n', 'n', 'n'],
      );
      expect(
        await readingLibraryPage(
          page: 2,
          pageSize: 3,
          fetch: fetch,
          matches: (item) => item == 'n',
        ),
        ['n', 'n', 'n'],
      );
    },
  );

  test(
    'notification destinations preserve the download tab and media origin',
    () {
      const path = 'C:/Downloads/title/file.mkv';
      final destination = Uri.parse(
        downloadNotificationRoute(
          'download:library:7:${Uri.encodeComponent(path)}',
        )!,
      );
      expect(destination.path, '/downloads');
      expect(destination.queryParameters['tab'], 'library');
      expect(destination.queryParameters['file'], path);
      expect(
        Uri.parse(downloadNotificationRoute('download:queue:3')!)
            .queryParameters['tab'],
        'queue',
      );
      expect(downloadNotificationRoute('download:unknown:3'), isNull);
      const origin = MediaRef.tracker('myanimelist', '123');
      final route = Uri.parse(
        notificationMediaRoute(
          UnifiedMedia(id: '123', type: MediaType.NOVEL, origin: origin),
        )!,
      );
      expect(MediaRef.decode(route.queryParameters['origin']), origin);
      expect(route.queryParameters['type'], 'novel');
    },
  );
}
