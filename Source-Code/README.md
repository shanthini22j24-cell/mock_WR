# Source-Code/

The Flutter application lives here. All `flutter` commands run from this folder.

```powershell
cd Source-Code
flutter pub get
flutter run -d chrome --web-port=8080
flutter run            # Android device / emulator
flutter build apk --release
```

## App structure

```text
lib/
├── app.dart                 # Providers and app-level configuration
├── main.dart                # Small Flutter entry point
├── constants/               # Shared app and storage keys
├── models/                  # App user and journey data
├── providers/               # Authentication and journey state
├── screens/
│   ├── auth/                # Registration and login
│   ├── admin/               # Role-protected administration
│   ├── dashboard/           # Role-specific landing screen
│   └── journeys/            # Journey list and create/edit form
├── services/                # Auth contract, local storage, notifications
├── theme/                   # App theme
├── utils/                   # Validation and date formatting
└── widgets/                 # Reusable journey and empty-state widgets
```

Journeys and account metadata are stored locally. `LocalAuthService` supports
registration, credential verification, login, logout, and secure session
restoration. Password hashes and the active session user ID are stored with
`flutter_secure_storage`; plaintext passwords are never persisted. Authentication
is device-local and does not provide server-backed identity or account recovery.
The splash screen verifies the saved session and routes to the dashboard or
login. Registration/login forms, password strength guidance, and profile editing
are available. “Remember me” controls whether login persists across restarts.

`AuthorizationService` grants USER permissions for personal journeys,
favourites, reminders, and profile management; ADMIN can access the local
administration dashboard and settings route. The current UI includes journeys
and profile management; favourites/reminders permissions are ready for those
feature screens. Route checks and guarded screens enforce roles inside the app
only. Local role checks are not server-enforced security.

`StorageService` uses SharedPreferences for string CRUD and typed JSON helpers.
Users, journeys, settings, and favourites have separate storage keys. Corrupted
JSON is logged and removed; reads return `null` and journey loading returns an
empty list. Do not put password hashes or authentication tokens in preferences.

`PasswordHashService` uses Argon2id with a fresh salt for each password.
`AppUser` accepts only an encoded Argon2id hash, and `SecureStorageService`
stores password hashes and authentication tokens in secure platform storage.
Do not put password hashes or authentication tokens in shared preferences.

## Starting a new project here

If this folder is empty, scaffold the app in place:

```powershell
flutter create . --project-name <your_app> --org com.example --platforms=android,web
```

