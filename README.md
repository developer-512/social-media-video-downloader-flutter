# TikTok Downloader

A Flutter Android app to download TikTok videos and images with an Apple-inspired UI.

## Features

- Paste any TikTok share link (`vm.tiktok.com`, full URLs, or video IDs)
- **Videos:** HD without watermark, standard without watermark, or with watermark
- **Image slideshows:** Select individual images or download all at once
- Saves directly to your device gallery (`TikTok Downloads` album)
- Frosted glass cards, iOS-style navigation, and smooth animations

## Getting Started

### Prerequisites

- [Flutter SDK](https://docs.flutter.dev/get-started/install) (3.12+)
- Android device or emulator (API 21+)

### Run the app

```bash
cd tiktok-downloader
flutter pub get
flutter run
```

### Build APK

```bash
flutter build apk --release
```

The APK will be at `build/app/outputs/flutter-apk/app-release.apk`.

## Project Structure

```
lib/
├── core/           # Theme, constants
├── models/         # TikTokPost data models
├── providers/      # App state (MediaProvider)
├── screens/        # Home screen
├── services/       # API parsing & file downloads
└── widgets/        # Reusable UI components
```

## How It Works

1. User pastes a TikTok share URL
2. The app calls the [tikwm.com](https://tikwm.com) API to resolve media metadata
3. Videos offer quality/watermark options; images show a selectable grid
4. Downloads are saved to the gallery via the `gal` package

## Notes

- Fresh `vm.tiktok.com` links may take a few seconds before they can be resolved
- Requires internet and storage permissions on first download
- For personal use; respect TikTok's terms of service and content creators' rights

## License

Private project — not published to pub.dev.
