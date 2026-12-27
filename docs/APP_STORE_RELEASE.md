# App Store Release Kit (iOS / iPadOS)

Everything needed to archive, upload, and submit **Socialism Destroyer** to the Apple App Store. The repository side is done; the steps in [Section 7](#7-what-only-jon-can-do) can only be performed with the Apple Developer account.

Related: [BUILD.md](BUILD.md), [DISTRIBUTION.md](DISTRIBUTION.md), [STORE-SUBMISSION.md](STORE-SUBMISSION.md) (cross-platform store copy and screenshot list).

---

## 1. What the repository already guarantees

| Item | Value / location |
|------|------------------|
| Bundle identifier | `com.libertyengine.socialismDestroyer` (`ios/Runner.xcodeproj`, identical to the macOS target) |
| Display name | `Socialism Destroyer` (`CFBundleDisplayName` and `CFBundleName` in `ios/Runner/Info.plist`) |
| Version / build | `pubspec.yaml` `version: X.Y.Z+N` flows to `CFBundleShortVersionString` / `CFBundleVersion` through `FLUTTER_BUILD_NAME` / `FLUTTER_BUILD_NUMBER` |
| Minimum iOS | 15.0 (`IPHONEOS_DEPLOYMENT_TARGET`, `ios/Podfile`) - the minimum supported by current Flutter stable |
| Devices | iPhone and iPad (`TARGETED_DEVICE_FAMILY = 1,2`); all four orientations on iPad so Split View works |
| Export compliance | `ITSAppUsesNonExemptEncryption = false` (HTTPS only; no custom cryptography) |
| Privacy manifest | `ios/Runner/PrivacyInfo.xcprivacy`, linked in the Runner target: no tracking, no collected data, required-reason APIs `CA92.1` (UserDefaults), `C617.1` (file timestamps), `E174.1` (disk space) |
| Usage descriptions | `NSMicrophoneUsageDescription`, `NSSpeechRecognitionUsageDescription` (optional voice input), `NSPhotoLibraryAddUsageDescription` (Save Image from the share sheet) |
| Entitlements | `ios/Runner/Runner.entitlements` is intentionally empty; no App ID capabilities are required |
| App icon | All iPhone/iPad sizes plus 1024x1024 App Store icon, RGB without alpha (`flutter_launcher_icons` with `remove_alpha_ios: true`) |
| Launch screen | Navy `#0A1628` storyboard with the brand mark |
| Accounts | None. No sign-in UI exists in the shipped app and Supabase is never initialized, so Guidelines 4.8 and 5.1.1(v) do not apply |
| Privacy policy / support | https://destroyer.jonbailey.xyz/privacy.html and https://destroyer.jonbailey.xyz/support.html, also reachable in-app from Home > info icon |
| CI | `.github/workflows/ios.yml` compiles `flutter build ios --release --no-codesign` on `macos-latest` |

---

## 2. One-time setup on the MacBook Air

```bash
# Xcode from the Mac App Store (16.x or newer), then:
sudo xcodebuild -license accept
xcode-select --install

# CocoaPods (still needed for sign_in_with_apple; everything else is Swift Package Manager)
brew install cocoapods        # or: sudo gem install cocoapods

# Flutter stable
git clone https://github.com/flutter/flutter.git -b stable ~/flutter
echo 'export PATH="$HOME/flutter/bin:$PATH"' >> ~/.zshrc && source ~/.zshrc
flutter doctor                # Xcode and CocoaPods rows must be green
```

Sign in to Xcode with the Apple ID that belongs to the Developer Program team: **Xcode > Settings > Accounts > +**.

---

## 3. Per-release checklist

1. `git pull` on `main`.
2. Bump the version in `pubspec.yaml`. The **build number must increase on every upload**:
   ```yaml
   version: 2.9.2+23      # marketing version + build number
   ```
   Mirror the marketing version in `CHANGELOG.md`, the README badge, and the `web/index.html` / `web/llms.txt` meta strings if you are also shipping the web build.
3. Run the repository gate:
   ```bash
   flutter pub get
   flutter analyze --no-fatal-infos --no-fatal-warnings
   flutter test --reporter compact --concurrency=1
   ```
4. Smoke-test on a simulator and, once, on a physical iPhone (microphone, share sheet, external links, offline mode with Airplane Mode on):
   ```bash
   open -a Simulator
   flutter run -d "iPhone 16 Pro"
   ```

---

## 4. Archive and upload

### 4a. Select the signing team (first time only)

```bash
open ios/Runner.xcworkspace
```

In Xcode: select the **Runner** project > **Runner** target > **Signing & Capabilities** > check **Automatically manage signing** > pick your **Team**. Xcode registers the App ID `com.libertyengine.socialismDestroyer` automatically and creates the provisioning profile. Do not add capabilities; none are needed. Close Xcode. (This step stores the team in your local Xcode settings and does not need to be committed.)

### 4b. Build the App Store archive

```bash
flutter clean
flutter pub get
flutter build ipa --release --export-method app-store
```

Outputs:

- `build/ios/archive/Runner.xcarchive`
- `build/ios/ipa/socialism_destroyer.ipa`

If the command stops at signing, open `build/ios/archive/Runner.xcarchive` in Xcode (double-click) and use **Distribute App** instead; the IPA export step is the only part that needs the Team.

### 4c. Upload (pick one)

**Xcode Organizer (simplest).** `open build/ios/archive/Runner.xcarchive` > **Distribute App** > **App Store Connect** > **Upload** > accept the defaults (upload symbols, manage version and build number **off** so the pubspec build number is kept) > **Upload**.

**Transporter app.** Install Transporter from the Mac App Store, sign in, drag `build/ios/ipa/socialism_destroyer.ipa` in, click **Deliver**.

**Command line with an App Store Connect API key.**

```bash
# One time: App Store Connect > Users and Access > Integrations > App Store Connect API
# Create a key with the "App Manager" role, download AuthKey_<KEY_ID>.p8 once, and keep it outside the repo:
mkdir -p ~/.private_keys && mv ~/Downloads/AuthKey_<KEY_ID>.p8 ~/.private_keys/

xcrun altool --upload-app --type ios \
  -f build/ios/ipa/socialism_destroyer.ipa \
  --apiKey <KEY_ID> --apiIssuer <ISSUER_ID>
```

Never commit the `.p8` file, certificates, or provisioning profiles. `.gitignore` already excludes `*.pem`, `secrets/`, and `.env*`; keep the key in `~/.private_keys`.

Processing takes 5 to 30 minutes. The build then appears under **TestFlight** in App Store Connect. Install it through TestFlight on a real device before submitting.

---

## 5. App Store Connect metadata (ready to paste)

### App information

| Field | Value |
|-------|-------|
| Name (30) | `Socialism Destroyer` |
| Subtitle (30) | `Liberty Argument Engine` |
| Primary category | Education |
| Secondary category | Reference |
| Content rights | Contains third-party content: **Yes** (public-domain texts; short quotations from cited sources under fair use). You hold the rights to use it: **Yes** |
| Age rating | See below |
| Price | Free, all territories |
| Privacy Policy URL | `https://destroyer.jonbailey.xyz/privacy.html` |
| Support URL | `https://destroyer.jonbailey.xyz/support.html` |
| Marketing URL | `https://destroyer.jonbailey.xyz/` |
| Copyright | `2026 Jon Bailey / Pitchfork-and-Torch (MIT License)` |
| Sign-in required for review | **No** |
| Export compliance | Uses encryption: **Yes** (standard HTTPS only); exempt: **Yes** (already declared in Info.plist, so the question is skipped on upload) |
| Advertising identifier (IDFA) | **No** |

### Promotional text (170)

```
Steelman the strongest socialist claim, then answer it with Census, BLS, CBO and peer-reviewed evidence. 229 sourced claims and 120 public-domain classics, fully offline.
```

### Description (4000)

```
Socialism Destroyer is a free, offline-first debate reference for anyone who wants to argue about economics and liberty with evidence instead of slogans.

STEELMAN FIRST
Every entry starts with the strongest version of the socialist or collectivist claim, stated fairly, before the rebuttal. No strawmen, no ad hominem.

FULLY SOURCED
Rebuttals cite primary sources: U.S. Census Bureau, Bureau of Labor Statistics, Congressional Budget Office, Bureau of Economic Analysis, Federal Reserve, World Bank, GAO, peer-reviewed research and historical archives. Every claim carries at least two working citations you can open and check.

WHAT IS INSIDE
- Topic Tree: 229 curated claims across 11 topic families, from rent control and minimum wage to the Nordic model, the labor theory of value, wealth taxes, degrowth and AI central planning.
- Argument Crusher: paste or dictate any argument and get the matching steelman, executive summary, evidence bullets, the logical fallacies involved, and a shareable Battle Card or PDF.
- Debate Simulator: multi-turn sparring, timed drills and playlists with scoring and an evidence sidebar.
- Library: 120 public-domain full texts, including Bastiat, Adam Smith, Tocqueville, the Federalist Papers, Spencer, Spooner, Henry George and Bohm-Bawerk, alongside Marx, Engels, Lenin and Luxemburg so you can read the other side in the original.
- Study tools: notes, highlights, favorites, reading progress, streaks and a local full-text search that works with no connection.

PRIVATE BY DESIGN
No account. No ads. No analytics. Everything you write stays on your device. The optional Sync panel fetches new claim bundles from the project website when you ask it to.

OPEN SOURCE
MIT licensed. Inspect the code, the sources and the change history on GitHub, and suggest new claims or corrections through the same public process.
```

### Keywords (100 characters max)

```
socialism,capitalism,debate,economics,liberty,free market,rebuttal,argument,facts,history,library
```

### What's New (first release)

```
First App Store release. 229 sourced claims, Argument Crusher with voice input, Debate Simulator, and a 120-book public-domain library, all available offline.
```

### Age rating questionnaire

Answer **None** to every category (cartoon or realistic violence, sexual content, nudity, profanity, horror, alcohol/tobacco/drugs, gambling, medical information, contests) with one judgement call:

- *Realistic violence* - the library and some claims describe historical wars, revolutions, famines and political repression in neutral, textual form. Answering **Infrequent/Mild** is the conservative choice and produces a **12+** rating; **None** produces **4+**. Pick one and keep the review notes consistent with it.
- Unrestricted web access: **No** (links open in Safari, there is no in-app browser).
- User-generated content, messaging, advertising, loot boxes, parental controls: **No**.
- Made for Kids: **No**.

### App Privacy (nutrition label)

- Do you or your third-party partners collect data from this app? **No** - select **Data Not Collected**.
- Rationale, if asked: no accounts, no analytics, no tracking SDKs; all user content is stored locally; knowledge-base updates are anonymous static JSON fetches; optional dictation uses Apple's system speech recognizer and the app never stores or transmits audio.

### App Review notes

```
Socialism Destroyer is a free educational reference about economics and political philosophy. There is no account, paywall, subscription, or login; please do not expect a sign-in screen. The full knowledge base and library are bundled, so the app works with the network off.

Content: each entry presents the strongest form of a socialist or collectivist claim first, then a rebuttal citing government statistics (Census, BLS, CBO, BEA, Federal Reserve, World Bank) and peer-reviewed research. Public-domain primary texts from both sides are included in full. Sources are linked and open in Safari.

Permissions: the microphone and speech recognition are requested only when the user taps the mic button in the Argument Crusher (Home screen or Crusher tab). Photos add-only access is requested by the system share sheet only if the user picks Save Image for an exported Battle Card. Nothing else is requested.

Privacy policy: https://destroyer.jonbailey.xyz/privacy.html - also available in-app from the info icon on the Home screen.
```

### Screenshots

App Store Connect requires at least one set for the largest iPhone (6.9-inch, 1320 x 2868 or 1290 x 2796) and, because the app runs on iPad, the 13-inch iPad (2064 x 2752 or 2048 x 2732). Capture from the simulator:

```bash
flutter run -d "iPhone 16 Pro Max" --release
xcrun simctl io booted screenshot ~/Desktop/sd-iphone-01-home.png
# repeat for Topic Tree, Claim detail, Argument Crusher result, Debate Simulator, Library reader
flutter run -d "iPad Pro 13-inch (M4)" --release
xcrun simctl io booted screenshot ~/Desktop/sd-ipad-01-home.png
```

The shot list and ordering live in [STORE-SUBMISSION.md](STORE-SUBMISSION.md). Use the dark navy theme and real content; no personal data.

---

## 6. Submit

1. App Store Connect > **My Apps** > Socialism Destroyer > **iOS App** > **+ Version**.
2. Paste the metadata above, upload screenshots, attach the processed build from TestFlight.
3. **App Privacy** > Data Not Collected > Publish.
4. **Age Rating** > answer as above.
5. Release option: **Manually release this version** (recommended for the first release so the web badges can go live at the same time).
6. **Add for Review** > **Submit to App Review**.

Typical review time is 24 to 48 hours. If the reviewer asks about the app name or tone, point to the steelman-first format, the primary-source citations, and the fact that opposing primary texts are bundled in full.

---

## 7. What only Jon can do

These need the Apple Developer account and cannot be done from the repository:

1. **Enroll / confirm the Apple Developer Program membership** and accept the current Paid Applications and Developer agreements in App Store Connect (even free apps need the latest agreement accepted).
2. **Select the Team in Xcode** once (Section 4a). This registers the `com.libertyengine.socialismDestroyer` App ID. If Apple reports that identifier as already taken by another team, change `PRODUCT_BUNDLE_IDENTIFIER` in `ios/Runner.xcodeproj/project.pbxproj` (three occurrences, plus `.RunnerTests` variants) and `macos/Runner/Configs/AppInfo.xcconfig` to a new reverse-DNS value such as `xyz.jonbailey.destroyer`, then commit.
3. **Create the app record** in App Store Connect (Name: Socialism Destroyer, Platform: iOS, Bundle ID from step 2, SKU: `socialism-destroyer-ios`).
4. **Bump `pubspec.yaml`**, archive and upload (Sections 3 and 4).
5. **Upload screenshots, fill in metadata, answer the age rating and privacy questionnaires, and Submit for Review** (Sections 5 and 6).
6. After approval, **release** and link the App Store badge from destroyer.jonbailey.xyz.

---

## 8. If cloud sign-in is ever turned on

The code base contains a dormant Supabase / Google / Apple sign-in service. It is not wired into any screen and `Supabase.initialize` is never called, so nothing in this release depends on it. Before exposing it on iOS you must:

- Add `com.apple.developer.applesignin` to `ios/Runner/Runner.entitlements` and enable **Sign in with Apple** on the App ID (Guideline 4.8 requires Apple sign-in whenever Google sign-in is offered).
- Add `GIDClientID` and the reversed client ID URL scheme for `google_sign_in_ios` to `Info.plist`.
- Provide in-app **account deletion** (Guideline 5.1.1(v)) and update the privacy policy and the App Privacy label, since a user identifier would then be collected.
- Re-add an `applinks:` associated domain only for a domain you control that serves an `apple-app-site-association` file.

---

## 9. Optional: automated upload from GitHub Actions

`.github/workflows/ios.yml` only proves the unsigned build compiles. Signed archives in CI need four secrets (the distribution certificate as base64 `.p12`, its password, the App Store provisioning profile as base64, and the App Store Connect API key `.p8` as base64 with its key and issuer IDs), imported into a temporary keychain with `security import`, followed by `flutter build ipa --export-options-plist` and `xcrun altool --upload-app --apiKey ... --apiIssuer ...`. Keep that as a follow-up once manual uploads from the Mac are routine; it adds no value for the first submission.
