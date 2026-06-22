💳 Card Wallet — Local-First Secure Card Manager
A privacy-focused Flutter application for managing bank card details. Built with a Local-First architecture, ensuring that all data remains exclusively on the user's device, encrypted by the OS, and never transmitted to external servers.
🚀 Key Features
🔒 True Privacy (Local-First): No cloud sync, no analytics, no accounts. Your data stays on your device.
🛡️ Robust Security:
Secure storage using flutter_secure_storage (AES encryption on Android, Keychain on iOS).
SHA-256 hashing for PIN codes.
Auto-lock mechanism upon app backgrounding or inactivity.
Default masking of sensitive card numbers.
🎨 Modern UI/UX:
Realistic card visualization (Visa, MasterCard, MIR support).
Material 3 design with dynamic Light/Dark theme support.
One-tap copying of card numbers and expiry dates.
Smooth animations for adding and dismissing cards.
⚙️ Customizable Settings:
Toggle PIN code protection.
Configure auto-hide behavior for card numbers.
Enable/disable deletion confirmations.
🛠 Tech Stack
Framework: Flutter (Dart)
State Management: setState with Singleton Service Pattern for lightweight efficiency.
Storage: flutter_secure_storage for sensitive data persistence.
Utilities: uuid for unique identifiers, crypto for secure hashing.
Architecture: Modular structure separating Models, Services, Screens, and Widgets.
🏗 Project Architecture
The codebase is organized for clarity and maintainability:
text
1234567891011121314
🔐 Security Principles
This application adheres to a "Zero Knowledge" philosophy regarding the developer:
Local Storage: All sensitive information is stored in the device's native secure enclave/keychain.
PIN Protection: PINs are never stored in plain text. Verification is performed by comparing SHA-256 hashes.
Session Management: The app monitors AppLifecycleState. If the app is paused or inactive for more than 5 minutes, the security lock is re-engaged.
📄 License & Legal
Provided "AS IS". The developer is not responsible for data loss due to device theft or OS compromise. Full Terms of Service and Privacy Policy are available within the app.
🤝 Contributing
Contributions are welcome! If you find a bug or have a feature request, please open an Issue or submit a Pull Request.



