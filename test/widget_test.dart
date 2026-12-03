import 'package:flutter_test/flutter_test.dart';
import 'package:veridex_ada_app/models/scan_models.dart';
import 'package:veridex_ada_app/models/widget_preferences.dart';
import 'package:veridex_ada_app/theme/app_theme.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('VeriDex ADA Unit & Model Tests', () {
    test('ScanRequest model converts to JSON properly', () {
      final req = ScanRequest(url: 'https://example.com', maxPages: 5, standard: 'wcag21aa');
      final json = req.toJson();
      expect(json['url'], 'https://example.com');
      expect(json['maxPages'], 5);
      expect(json['standard'], 'wcag21aa');
    });

    test('ScanResponse deserializes correctly with standard', () {
      final json = {
        'id': 'scan-123',
        'status': 'completed',
        'url': 'https://example.com',
        'standard': 'wcag22aa',
        'createdAt': '2026-11-02T10:00:00Z',
        'result': {
          'score': 95,
          'scoringVersion': '1.0.0',
          'violationCount': 1,
          'passCount': 15,
          'incompleteCount': 2,
          'scanDurationSeconds': 3.5,
          'violations': [
            {
              'id': 'color-contrast',
              'impact': 'serious',
              'description': 'Elements must have sufficient color contrast',
              'help': 'Fix contrast',
              'helpUrl': 'https://dequeuniversity.com',
              'tags': ['wcag2aa'],
              'nodes': [
                {
                  'html': '<button>Click</button>',
                  'target': 'button.cta',
                  'failureSummary': 'Contrast ratio 2.1:1 below 4.5:1'
                }
              ]
            }
          ],
          'passes': [],
          'incomplete': [],
          'metadata': {
            'title': 'Example Domain',
            'url': 'https://example.com',
            'scannedAt': '2026-11-02T10:00:00Z'
          },
          'scannedPages': [
            {
              'url': 'https://example.com',
              'title': 'Example Domain',
              'score': 95,
              'violationCount': 1,
              'passCount': 15,
              'scanDurationSeconds': 3.5
            }
          ]
        }
      };

      final response = ScanResponse.fromJson(json);
      expect(response.id, 'scan-123');
      expect(response.status, 'completed');
      expect(response.standard, 'wcag22aa');
      expect(response.isCompleted, true);
      expect(response.result?.score, 95);
      expect(response.result?.violationCount, 1);
      expect(response.result?.violations.first.nodes.first.target, 'button.cta');
      expect(response.result?.scannedPages.length, 1);
    });

    test('WidgetPreferences handles toggles, profiles, and reset', () {
      final wp = WidgetPreferences();
      expect(wp.textSize, 0);
      expect(wp.highContrast, false);
      expect(wp.readingMask, false);
      expect(wp.bigCursor, false);

      // Test 5 Accessibility Profiles
      wp.applyProfile('seizure-safe');
      expect(wp.activeProfile, 'seizure-safe');
      expect(wp.reduceMotion, true);
      expect(wp.hideImages, true);

      wp.applyProfile('vision-impaired');
      expect(wp.activeProfile, 'vision-impaired');
      expect(wp.highContrast, true);
      expect(wp.textSize, 2);
      expect(wp.underlineLinks, true);

      wp.applyProfile('adhd-friendly');
      expect(wp.activeProfile, 'adhd-friendly');
      expect(wp.readingMask, true);
      expect(wp.highlightHeadings, true);
      expect(wp.reduceMotion, true);

      wp.applyProfile('cognitive-dyslexia');
      expect(wp.activeProfile, 'cognitive-dyslexia');
      expect(wp.readableFont, true);
      expect(wp.textSpacing, true);
      expect(wp.highlightHeadings, true);

      wp.applyProfile('motor-skills');
      expect(wp.activeProfile, 'motor-skills');
      expect(wp.bigCursor, true);
      expect(wp.highlightFocus, true);

      // Toggle off active profile
      wp.applyProfile('motor-skills');
      expect(wp.activeProfile, null);
      expect(wp.bigCursor, false);

      // Reset
      wp.textSize = 5;
      wp.highContrast = true;
      wp.readingMask = true;
      wp.reset();
      expect(wp.textSize, 0);
      expect(wp.highContrast, false);
      expect(wp.readingMask, false);
    });

    test('AppTheme returns correct score tiers and descriptions', () {
      expect(AppTheme.getScoreColor(95), AppTheme.scoreExcellent);
      expect(AppTheme.getScoreColor(75), AppTheme.scoreGood);
      expect(AppTheme.getScoreColor(55), AppTheme.scoreFair);
      expect(AppTheme.getScoreColor(30), AppTheme.scorePoor);
    });

    test('ScanResponse deserializes live scan progress cleanly', () {
      final scan = ScanResponse.fromJson({
        'id': 'scan-prog-1',
        'status': 'scanning',
        'url': 'https://example.com',
        'createdAt': '2026-12-03T10:00:00Z',
        'progress': {
          'stage': 'auditing',
          'message': 'Auditing page 3 of 12...',
          'percent': 42,
          'pagesCompleted': 2,
          'pagesDiscovered': 12,
          'maxPages': 50,
          'currentUrl': 'https://example.com/about',
        },
      });

      expect(scan.isScanning, true);
      expect(scan.progress, isNotNull);
      expect(scan.progress!.stage, 'auditing');
      expect(scan.progress!.percent, 42);
      expect(scan.progress!.pagesCompleted, 2);
      expect(scan.progress!.pagesDiscovered, 12);
      expect(scan.progress!.currentUrl, 'https://example.com/about');
    });
  });
}
