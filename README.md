# UniConnect prototype

UniConnect is a Flutter campus-community prototype. It opens directly on Home and has no account flow. All prototype users share one MongoDB-seeded demo profile and conversation; these stable IDs are test fixtures, not a way to identify or protect a real person.

## Backend

The Express API source is in `backend/` and stores prototype data in MongoDB. Configure Atlas:

1. Copy `backend/.env.example` to `backend/.env`.
2. Set `MONGODB_URI` to your MongoDB connection string.
3. Allow your development machine in Atlas Network Access.
4. Start the API:

```powershell
Set-Location C:\myflutterproject\uniconnect\uniconnect\backend
npm install
npm run dev
```

The API seeds the stable demo profile, one conversation with starter messages, and sample feed posts with idempotent upserts. `GET /api/health` reports database availability.
If `MONGODB_URI` is not configured, the API still starts in degraded mode; health reports the database as disconnected and database-backed features remain unavailable until you configure `backend/.env`.

Available prototype APIs:

- `GET /api/prototype` — demo user and conversation IDs plus their profile data.
- `GET /api/users/:id` and `PATCH /api/users/:id` — read/update the fixed demo profile.
- `GET /api/posts/:postId/comments` and `POST /api/posts/:postId/comments` — list/create demo-user comments.
- `GET /api/groups`, `GET /api/groups/:id`, `POST /api/groups` — browse, inspect, and create groups; the demo user is creator and initial member.
- `GET /api/conversations`, `GET /api/conversations/:id/messages`, and `POST /api/conversations/:id/messages` — persistent demo conversation history and idempotent message writes.

Requests need no login or token. Endpoints intentionally operate as the same demo user and must not be used for real/private data or exposed publicly without prototype-appropriate network and abuse controls.

## Flutter app

From the Flutter project root:

```powershell
Set-Location C:\myflutterproject\uniconnect\uniconnect
flutter pub get
flutter run --dart-define=API_BASE_URL=http://10.0.2.2:3000/api
```

`10.0.2.2` reaches the host computer from the Android emulator. For a physical Android device, use your computer's LAN IP instead, for example:

```powershell
flutter run --dart-define=API_BASE_URL=http://192.168.1.25:3000/api
```

Keep both devices on the same network and allow inbound connections to port 3000 in the development firewall. The app defaults to the Android emulator address; override `API_BASE_URL` for physical-device testing. Use HTTPS for a deployed API.

## Tests

```powershell
# Flutter project root
dart format lib test
flutter analyze
flutter test

# Backend directory
npm test
```

Backend endpoint tests use in-memory model doubles. They verify validation and persistence-service behavior without requiring a configured Atlas database; use `GET /api/health` and the running app to verify your own MongoDB connection.
