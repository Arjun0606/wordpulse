# WordPulse 🧠⚡

A SwiftUI vocabulary micro-learning game that makes learning fun through daily challenges, streaks, and gamification.

![Platform](https://img.shields.io/badge/platform-iOS%2016%2B-blue)
![Swift](https://img.shields.io/badge/Swift-5.8%2B-orange)
![Firebase](https://img.shields.io/badge/Firebase-10.19-yellow)
![License](https://img.shields.io/badge/license-MIT-green)

## 🎯 Features

### Core Gameplay
- **Daily Challenges**: Exactly 3 vocabulary challenges per day at configurable times
- **Smart Word Selection**: Spaced repetition algorithm prioritizes unseen > weak > random words
- **Streak System**: Consecutive days with at least 1 completed challenge
- **Score Tracking**: Points for correct answers, compete on global leaderboard

### Monetization
- **One Ad Per Day**: Watch unskippable ad to unlock after failure
- **Extra Lives**: $0.99 consumable purchases for unlimited unlocks
- **Pro Subscription**: $4.99/month removes all ads + 1 free unlock/day
- **Banner Ads**: Non-intrusive display on home screen (removed for Pro)

### Technical Highlights
- **Firebase Integration**: Auth (Apple/Google/Anonymous), Firestore, Remote Config
- **Real StoreKit 2**: Consumables and subscriptions with receipt validation
- **AdMob Integration**: Banner, interstitial, and rewarded video ads
- **AI-Powered Content**: Gemini API for automatic word generation
- **Dark-Mode First**: Beautiful, accessible UI with bold typography
- **Offline Support**: Local persistence with cloud sync when available

## 🚀 Quick Start

### Prerequisites
- Xcode 15.0+
- iOS 16.0+ target
- Firebase project (optional for development)
- AdMob account (optional for development)

### Setup

1. **Clone the repository**
   ```bash
   git clone https://github.com/Arjun0606/wordpulse.git
   cd wordpulse
   ```

2. **Open in Xcode**
   ```bash
   open WordPulse.xcodeproj
   ```

3. **Run on Simulator**
   - Select iPhone 15 simulator
   - Press Cmd+R to build and run
   - App works with mocked services out of the box

### Firebase Configuration (Optional)

1. Create Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Add iOS app with bundle ID: `com.yourcompany.wordpulse`
3. Download `GoogleService-Info.plist` and add to Xcode project
4. Enable Authentication, Firestore, Functions, Remote Config

### AdMob Configuration (Optional)

1. Create AdMob app at [admob.google.com](https://admob.google.com)
2. Create ad units: Banner, Interstitial, Rewarded
3. Replace test IDs in `AdManager.swift`

### App Store Connect (Required for IAP)

1. Create app in App Store Connect
2. Configure In-App Purchases:
   - `extra_life` (Consumable) - $0.99
   - `pro_monthly` (Auto-Renewable) - $4.99
3. Enable "Sign in with Apple" capability

## 🏗️ Architecture

### MVVM Pattern
- **Models**: Word, UserProfile, LeaderboardEntry, DailyState
- **ViewModels**: AppViewModel (main state)
- **Views**: SwiftUI with dark-mode-first design
- **Services**: Abstracted for easy testing and mocking

### Key Services
- **AuthManager**: Firebase Auth with Apple/Google/Anonymous
- **PersistenceService**: UserDefaults with codable support
- **Snapshotter**: Screen capture for sharing functionality

### Data Flow
```
User Action → ViewModel → Service → Firebase/Local Storage
                ↓
            UI Update ← Published Properties
```

## 🔧 Development

### Dependencies (SPM)
- Firebase iOS SDK
- Google Sign-In
- Google Mobile Ads
- No third-party dependencies for core functionality

### Testing
```bash
# Run unit tests
xcodebuild test -scheme WordPulse -destination 'platform=iOS Simulator,name=iPhone 15'
```

### CI/CD
GitHub Actions automatically:
- Runs tests on push/PR
- Builds release configuration
- Requires secrets: `GOOGLE_SERVICE_INFO_PLIST`

## 💰 Monetization Strategy

### Revenue Streams
1. **Ad Revenue**: Banner + interstitial + rewarded video
2. **Consumables**: Extra Life purchases ($0.99 each)
3. **Subscriptions**: Pro monthly ($4.99) with ad removal + perks

### User Funnel
```
Anonymous Play → Failure/Lock → Ad Unlock → Repeat
                     ↓
            Extra Life Purchase → Pro Conversion
```

### Retention Features
- Daily streaks and notifications
- Leaderboard competition
- Share streak functionality
- Progressive difficulty

## 🎨 Design System

### Colors
- Primary: Black backgrounds
- Accent: White text with green/red feedback
- Pro Badge: Green highlight
- Error States: Red with clear messaging

### Typography
- Headers: System Heavy/Black, rounded design
- Body: System Regular with good contrast
- Monospaced: Scores, timers, ranks

### Accessibility
- VoiceOver labels on all interactive elements
- Sufficient color contrast ratios
- Large touch targets (44pt minimum)
- Semantic markup for screen readers

## 🔐 Privacy & Security

### Data Collection
- Gameplay content for app functionality
- User ID for account linking (if signed in)
- No tracking or advertising identifiers

### Security
- Receipt validation for IAP (server-side recommended)
- Firebase security rules for user data
- Local data encryption for sensitive content

## 📱 App Store Submission

### Required Assets
- App icons (1024x1024 for store, multiple sizes for app)
- Screenshots (6.7" and 6.5" displays)
- Privacy manifest (TODO: add PrivacyInfo.xcprivacy)
- App description emphasizing educational value

### Review Notes
- Explain one-ad-per-day unlock mechanism
- Highlight educational vocabulary focus
- Demonstrate Pro subscription value
- Clarify no forced ad viewing

## 🚀 Deployment

### Production Checklist
- [ ] Replace AdMob test IDs with production IDs
- [ ] Configure Firebase project for production
- [ ] Set up App Store Connect IAP products
- [ ] Enable Firebase Functions for Gemini API
- [ ] Configure remote config values
- [ ] Test StoreKit in sandbox environment
- [ ] Verify push notification certificates

### Launch Strategy
1. **Soft Launch**: TestFlight with limited users
2. **ASO Optimization**: Keywords, screenshots, description
3. **PR Strategy**: Emphasize educational value, not gambling
4. **Growth**: Referral system, social sharing

## 🤝 Contributing

1. Fork the repository
2. Create your feature branch (`git checkout -b feature/amazing-feature`)
3. Commit your changes (`git commit -m 'Add some amazing feature'`)
4. Push to the branch (`git push origin feature/amazing-feature`)
5. Open a Pull Request

## 📄 License

This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

## 🙏 Acknowledgments

- Firebase for backend infrastructure
- Google AI for Gemini API
- SwiftUI community for inspiration
- Beta testers for feedback

---

**Ready to make learning vocabulary fun and profitable!** 🎯💰
