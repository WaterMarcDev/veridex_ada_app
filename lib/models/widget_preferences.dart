class WidgetPreferences {
  int textSize; // -2 to +5
  bool highContrast;
  bool grayscale;
  bool underlineLinks;
  bool readableFont;
  bool textSpacing;
  bool highlightFocus;
  bool reduceMotion;

  // Assistive Reading & Layout
  bool readingMask;
  bool bigCursor;
  bool highlightHeadings;
  bool alignLeft;
  bool hideImages;

  // Active Accessibility Profile
  String? activeProfile;

  // Speech Reader TTS simulation
  bool readingActive;
  bool readingPaused;
  double speechRate;

  WidgetPreferences({
    this.textSize = 0,
    this.highContrast = false,
    this.grayscale = false,
    this.underlineLinks = false,
    this.readableFont = false,
    this.textSpacing = false,
    this.highlightFocus = false,
    this.reduceMotion = false,
    this.readingMask = false,
    this.bigCursor = false,
    this.highlightHeadings = false,
    this.alignLeft = false,
    this.hideImages = false,
    this.activeProfile,
    this.readingActive = false,
    this.readingPaused = false,
    this.speechRate = 1.0,
  });

  void reset() {
    textSize = 0;
    highContrast = false;
    grayscale = false;
    underlineLinks = false;
    readableFont = false;
    textSpacing = false;
    highlightFocus = false;
    reduceMotion = false;
    readingMask = false;
    bigCursor = false;
    highlightHeadings = false;
    alignLeft = false;
    hideImages = false;
    activeProfile = null;
    readingActive = false;
    readingPaused = false;
    speechRate = 1.0;
  }

  void applyProfile(String profileKey) {
    if (activeProfile == profileKey) {
      // Toggle off
      reset();
      return;
    }

    reset();
    activeProfile = profileKey;

    switch (profileKey) {
      case 'seizure-safe':
        reduceMotion = true;
        hideImages = true;
        break;
      case 'vision-impaired':
        highContrast = true;
        textSize = 2;
        underlineLinks = true;
        break;
      case 'adhd-friendly':
        readingMask = true;
        highlightHeadings = true;
        reduceMotion = true;
        break;
      case 'cognitive-dyslexia':
        readableFont = true;
        textSpacing = true;
        highlightHeadings = true;
        break;
      case 'motor-skills':
        bigCursor = true;
        highlightFocus = true;
        break;
    }
  }

  WidgetPreferences copyWith({
    int? textSize,
    bool? highContrast,
    bool? grayscale,
    bool? underlineLinks,
    bool? readableFont,
    bool? textSpacing,
    bool? highlightFocus,
    bool? reduceMotion,
    bool? readingMask,
    bool? bigCursor,
    bool? highlightHeadings,
    bool? alignLeft,
    bool? hideImages,
    String? activeProfile,
    bool? readingActive,
    bool? readingPaused,
    double? speechRate,
  }) {
    return WidgetPreferences(
      textSize: textSize ?? this.textSize,
      highContrast: highContrast ?? this.highContrast,
      grayscale: grayscale ?? this.grayscale,
      underlineLinks: underlineLinks ?? this.underlineLinks,
      readableFont: readableFont ?? this.readableFont,
      textSpacing: textSpacing ?? this.textSpacing,
      highlightFocus: highlightFocus ?? this.highlightFocus,
      reduceMotion: reduceMotion ?? this.reduceMotion,
      readingMask: readingMask ?? this.readingMask,
      bigCursor: bigCursor ?? this.bigCursor,
      highlightHeadings: highlightHeadings ?? this.highlightHeadings,
      alignLeft: alignLeft ?? this.alignLeft,
      hideImages: hideImages ?? this.hideImages,
      activeProfile: activeProfile ?? this.activeProfile,
      readingActive: readingActive ?? this.readingActive,
      readingPaused: readingPaused ?? this.readingPaused,
      speechRate: speechRate ?? this.speechRate,
    );
  }
}

