# GhanaCardSDK

<p align="center">
  <img src="https://www.codelyticalhub.com/logo.png" alt="CodeLytical Logo" width="120" />
</p>

<p align="center">
  <strong>Ghana National ID Card scanner for iOS — automatic, on-device, MRZ + photo extraction.</strong>
</p>

<p align="center">
  <img src="https://img.shields.io/badge/iOS-15.0%2B-blue?style=flat-square" />
  <img src="https://img.shields.io/badge/Swift-5.9-orange?style=flat-square" />
  <img src="https://img.shields.io/badge/CocoaPods-1.0.0-red?style=flat-square" />
  <img src="https://img.shields.io/badge/SPM-1.0.0-green?style=flat-square" />
  <img src="https://img.shields.io/badge/License-Commercial-lightgrey?style=flat-square" />
</p>

---

## What It Does

GhanaCardSDK gives your iOS app a fully automatic Ghana Card scanning screen. The user points the camera at the front of their Ghana National ID Card, then the back. The SDK detects the card automatically, captures both sides, and returns all extracted fields including the MRZ data and the passport photo — no manual capture button needed.

**What gets extracted:**
- Full name
- Personal ID number
- Document number
- Date of birth
- Expiry date
- Sex
- Nationality
- Passport photo (base64 JPEG)
- Processing time

---

## Requirements

- iOS 15.0+
- Xcode 15+
- A CodeLytical API key (see below)

---

## Step 1 — Get Your API Key

1. Go to **[https://www.codelyticalhub.com](https://www.codelyticalhub.com)**
2. Create an account or sign in
3. Navigate to **Dashboard → API Keys**
4. Click **Generate Key**
5. Copy your key

Keep your key private. Do not commit it to a public repository.

---

## Step 2 — Installation

### CocoaPods

Add this to your `Podfile`:

```ruby
pod 'GhanaCardSDK', '~> 1.0.0'
```

Then run:

```bash
pod install
```

Open your project using the `.xcworkspace` file from now on.

---

### Swift Package Manager

In Xcode:

1. Go to **File → Add Package Dependencies**
2. Paste this URL:
```
https://github.com/CodeLytialHub/ghana-card-ios
```
3. Select **Up to Next Major Version** → `1.0.0`
4. Click **Add Package**

---

## Step 3 — Camera Permission

Add this to your `Info.plist`:

```xml
<key>NSCameraUsageDescription</key>
<string>This app uses the camera to scan your Ghana Card.</string>
```

Without this the app will crash when the SDK tries to access the camera.

---

## Step 4 — Integration

### Import the SDK

```swift
import GhanaCardSDK
```

---

### Register (call once at app start)

Call this in your `App` struct or `SceneDelegate` — it is a no-op on iOS but required for consistency:

```swift
GhanaCardClient.register()
```

---

### Initialize (validate your API key)

Call this before launching the scanner. It validates your key against the CodeLytical portal:

```swift
GhanaCardClient.initialize(apiKey: "YOUR_API_KEY_HERE") { success, error in
    if success {
        print("SDK ready")
    } else {
        print("Error: \(error ?? "Invalid key")")
    }
}
```

The callback is always called on the **main thread**.

---

### Launch the Scanner

Present it from any `UIViewController`:

```swift
GhanaCardClient.scan(from: self) { result in
    switch result {
    case .success(let data):
        print(data.fullName)
        print(data.personalIdNumber)
        print(data.dateOfBirth)

    case .error(let error):
        print("\(error.code.rawValue): \(error.message)")
    }
}
```

The scanner is presented full screen and dismisses itself automatically when done.

---

## Full Example

Here is a complete working screen you can copy directly:

```swift
import SwiftUI
import GhanaCardSDK

struct ContentView: View {

    private let apiKey = "YOUR_API_KEY_HERE"

    @State private var isLoading    = false
    @State private var result: GhanaCardResult? = nil
    @State private var errorMessage: String? = nil

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 16) {
                    Spacer().frame(height: 20)

                    Text("GhanaCard Scanner")
                        .font(.system(size: 22, weight: .bold))

                    Text("Tap Scan to launch the scanner. Position the front of your Ghana Card, then the back.")
                        .font(.system(size: 14))
                        .foregroundColor(.gray)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    Button(action: startScan) {
                        HStack {
                            if isLoading {
                                ProgressView().tint(.white).padding(.trailing, 4)
                            }
                            Text(isLoading ? "Initializing..." : "Scan Ghana Card")
                                .font(.system(size: 15, weight: .medium))
                                .foregroundColor(.white)
                        }
                        .frame(maxWidth: .infinity)
                        .frame(height: 52)
                        .background(Color.accentColor)
                        .cornerRadius(26)
                    }
                    .disabled(isLoading)
                    .padding(.horizontal)

                    Divider().padding(.vertical, 8)

                    // Result display
                    if let errorMessage = errorMessage {
                        errorCard(message: errorMessage)
                    } else if let result = result {
                        switch result {
                        case .success(let data): resultCard(data: data)
                        case .error(let err):    errorCard(message: "\(err.code.rawValue): \(err.message)")
                        }
                    } else {
                        Text("No result yet.")
                            .foregroundColor(.gray)
                            .font(.system(size: 14))
                    }

                    Spacer()
                }
                .padding(.vertical)
            }
        }
        .onAppear {
            GhanaCardClient.register()
        }
    }

    private func startScan() {
        isLoading    = true
        errorMessage = nil
        result       = nil

        GhanaCardClient.initialize(apiKey: apiKey) { success, error in
            isLoading = false
            guard success else {
                errorMessage = error ?? "Initialization failed"
                return
            }

            guard let vc = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first?.windows.first?.rootViewController else { return }

            GhanaCardClient.scan(from: vc) { scanResult in
                self.result = scanResult
            }
        }
    }

    @ViewBuilder
    private func resultCard(data: GhanaCardData) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("✓ Scan Successful")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Color(red: 0.18, green: 0.49, blue: 0.20))

            Divider()

            row("Full Name",       data.fullName)
            row("Personal ID",     data.personalIdNumber)
            row("Document No.",    data.documentNumber)
            row("Date of Birth",   data.dateOfBirth)
            row("Expiry Date",     data.expiryDate)
            row("Sex",             data.sex)
            row("Nationality",     data.nationality)
            row("Processing Time", "\(data.processingTimeMs)ms")

            // Passport photo
            if !data.passportPhotoBase64.isEmpty,
               let imageData = Data(base64Encoded: data.passportPhotoBase64),
               let uiImage   = UIImage(data: imageData) {
                Divider()
                Text("Extracted Photo")
                    .font(.system(size: 13))
                    .foregroundColor(.gray)
                Image(uiImage: uiImage)
                    .resizable()
                    .scaledToFill()
                    .frame(width: 100, height: 100)
                    .clipShape(RoundedRectangle(cornerRadius: 8))
            }
        }
        .padding(16)
        .background(Color(red: 0.91, green: 0.96, blue: 0.91))
        .cornerRadius(12)
        .padding(.horizontal)
    }

    @ViewBuilder
    private func errorCard(message: String) -> some View {
        VStack(alignment: .leading, spacing: 8) {
            Text("✕ Error")
                .font(.system(size: 16, weight: .bold))
                .foregroundColor(Color(red: 0.78, green: 0.10, blue: 0.10))
            Text(message)
                .font(.system(size: 13))
                .foregroundColor(Color(red: 0.72, green: 0.11, blue: 0.11))
        }
        .padding(16)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(Color(red: 1.0, green: 0.92, blue: 0.92))
        .cornerRadius(12)
        .padding(.horizontal)
    }

    private func row(_ label: String, _ value: String) -> some View {
        HStack(alignment: .top) {
            Text(label)
                .font(.system(size: 13))
                .foregroundColor(.gray)
                .frame(width: 120, alignment: .leading)
            Text(value.isEmpty ? "—" : value)
                .font(.system(size: 13, weight: .medium))
                .frame(maxWidth: .infinity, alignment: .leading)
        }
    }
}
```

---

## Scanning Flow

The scanner guides the user through two steps automatically:

1. **Front scan** — user positions the front of the Ghana Card. The SDK detects it, holds for ~2 seconds to confirm focus, then captures.
2. **Back scan** — user flips the card. The SDK detects the MRZ on the back, captures, then processes both sides together.

The entire flow takes about 10–15 seconds under normal lighting.

---

## Result Reference

### Success

```swift
case .success(let data):
    data.fullName            // e.g. "BRIDGET GAFA"
    data.personalIdNumber    // e.g. "GHA-000000000-0"
    data.documentNumber      // from MRZ
    data.dateOfBirth         // e.g. "01/01/1990"
    data.expiryDate          // e.g. "01/01/2030"
    data.sex                 // "M" or "F"
    data.nationality         // "GHA"
    data.passportPhotoBase64 // base64 JPEG string
    data.processingTimeMs    // Int64
    data.confidence          // Float
```

### Error codes

| Code | Meaning |
|---|---|
| `INVALID_API_KEY` | `initialize()` was not called or key is invalid |
| `CANCELLED` | User tapped the close button |
| `CAMERA_PERMISSION_DENIED` | Camera access not granted |
| `PROCESSING_FAILED` | Card detected but data extraction failed |
| `NOT_GHANA_CARD` | Document scanned is not a Ghana Card |

---

## Using the Passport Photo

The passport photo is returned as a base64 JPEG string. To display it:

```swift
if let imageData = Data(base64Encoded: data.passportPhotoBase64),
   let uiImage   = UIImage(data: imageData) {
    Image(uiImage: uiImage)
        .resizable()
        .scaledToFill()
        .frame(width: 100, height: 100)
        .clipShape(RoundedRectangle(cornerRadius: 8))
}
```

To send it to your backend, include the base64 string directly in your JSON request body.

---

## Tips for Best Results

- Ensure the card is well lit with no harsh reflections or glare
- Keep the entire card visible — do not cover any part with your finger
- Hold the phone and card steady while scanning
- Avoid scanning in very dark environments
- The back of the card must show the MRZ lines clearly

---

## Privacy

All text recognition and face detection runs **entirely on-device** using ML Kit. No card data or images are transmitted anywhere by the SDK. Only your app receives the extracted result.

---

## Support

- Website: [https://www.codelyticalhub.com](https://www.codelyticalhub.com)
- Email: codelyticalhub@gmail.com

---

## License

Commercial. Copyright © CodeLytical. All rights reserved.  
Redistribution, reverse engineering, or resale of this SDK is strictly prohibited.
