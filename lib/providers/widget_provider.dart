import 'package:flutter/foundation.dart';
import '../models/widget_preferences.dart';

class WidgetProvider with ChangeNotifier {
  final WidgetPreferences _preferences = WidgetPreferences();

  WidgetPreferences get preferences => _preferences;

  int get textSize => _preferences.textSize;
  bool get highContrast => _preferences.highContrast;
  bool get grayscale => _preferences.grayscale;
  bool get underlineLinks => _preferences.underlineLinks;
  bool get readableFont => _preferences.readableFont;
  bool get textSpacing => _preferences.textSpacing;
  bool get highlightFocus => _preferences.highlightFocus;
  bool get reduceMotion => _preferences.reduceMotion;

  // New Accommodations
  bool get readingMask => _preferences.readingMask;
  bool get bigCursor => _preferences.bigCursor;
  bool get highlightHeadings => _preferences.highlightHeadings;
  bool get alignLeft => _preferences.alignLeft;
  bool get hideImages => _preferences.hideImages;
  String? get activeProfile => _preferences.activeProfile;
  bool get readingActive => _preferences.readingActive;
  bool get readingPaused => _preferences.readingPaused;
  double get speechRate => _preferences.speechRate;

  void increaseTextSize() {
    if (_preferences.textSize < 5) {
      _preferences.textSize++;
      notifyListeners();
    }
  }

  void decreaseTextSize() {
    if (_preferences.textSize > -2) {
      _preferences.textSize--;
      notifyListeners();
    }
  }

  void toggleHighContrast() {
    _preferences.highContrast = !_preferences.highContrast;
    notifyListeners();
  }

  void toggleGrayscale() {
    _preferences.grayscale = !_preferences.grayscale;
    notifyListeners();
  }

  void toggleUnderlineLinks() {
    _preferences.underlineLinks = !_preferences.underlineLinks;
    notifyListeners();
  }

  void toggleReadableFont() {
    _preferences.readableFont = !_preferences.readableFont;
    notifyListeners();
  }

  void toggleTextSpacing() {
    _preferences.textSpacing = !_preferences.textSpacing;
    notifyListeners();
  }

  void toggleHighlightFocus() {
    _preferences.highlightFocus = !_preferences.highlightFocus;
    notifyListeners();
  }

  void toggleReduceMotion() {
    _preferences.reduceMotion = !_preferences.reduceMotion;
    notifyListeners();
  }

  void toggleReadingMask() {
    _preferences.readingMask = !_preferences.readingMask;
    notifyListeners();
  }

  void toggleBigCursor() {
    _preferences.bigCursor = !_preferences.bigCursor;
    notifyListeners();
  }

  void toggleHighlightHeadings() {
    _preferences.highlightHeadings = !_preferences.highlightHeadings;
    notifyListeners();
  }

  void toggleAlignLeft() {
    _preferences.alignLeft = !_preferences.alignLeft;
    notifyListeners();
  }

  void toggleHideImages() {
    _preferences.hideImages = !_preferences.hideImages;
    notifyListeners();
  }

  void applyProfile(String profileKey) {
    _preferences.applyProfile(profileKey);
    notifyListeners();
  }

  void toggleTextReader() {
    if (_preferences.readingActive) {
      _preferences.readingActive = false;
      _preferences.readingPaused = false;
    } else {
      _preferences.readingActive = true;
      _preferences.readingPaused = false;
    }
    notifyListeners();
  }

  void setSpeechRate(double rate) {
    _preferences.speechRate = rate;
    notifyListeners();
  }

  void reset() {
    _preferences.reset();
    notifyListeners();
  }
}

