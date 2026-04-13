# Cloud Soft Academy - Development Plan

## Project Overview
A Flutter mobile application for an online learning platform (Cloud Soft Academy) with features for browsing courses, user authentication, and profile management.

**Current Status**: App builds and runs successfully. Uses mock data for courses/categories.

---

## Architecture
- **Pattern**: Clean Architecture with 3 layers (Data / Domain / Presentation)
- **State Management**: flutter_bloc (Cubit)
- **Navigation**: Navigator 1.0 (standard Flutter navigation)
- **Theme**: Light/Dark mode with RTL support

---

## Current Features

### Authentication
- [x] Login screen with email/password
- [x] Auth state management via `AuthCubit`
- [x] Mock authentication (no real backend)

### Home
- [x] Featured courses section
- [x] Course categories grid
- [x] Quick access to all courses

### Courses
- [x] Courses list by category
- [x] Course details with lessons
- [x] Related courses section
- [x] Bookmark/share buttons (UI only)

### Categories
- [x] Grid view of all categories
- [x] Category-based course filtering

### Search
- [x] Real-time search across courses and categories
- [x] Filtered results display

### Profile
- [x] User profile display
- [x] Edit profile functionality
- [x] Theme toggle (light/dark)

### Settings
- [x] Theme switching via `ThemeCubit`

---

## Development Plan

### Phase 1: Backend Integration (Priority: High)
1. **Replace mock data with real API**
   - Implement `ApiClient` in `lib/core/network/api_client.dart`
   - Add proper HTTP client (dio or http package)
   - Configure base URL and API headers

2. **Auth Repository Implementation**
   - Replace mock login with real authentication
   - Add token storage (flutter_secure_storage)
   - Implement logout and session management

3. **Courses & Categories**
   - Fetch courses from API instead of mock data
   - Add pagination for course lists
   - Implement proper error handling with retry

### Phase 2: Core Improvements (Priority: High)
1. **Navigation Upgrade**
   - Migrate to GoRouter for declarative routing
   - Add deep linking support
   - Implement proper route guards (auth protection)

2. **Dependency Injection**
   - Set up get_it or injectable for proper DI
   - Remove manual `context.read()` dependencies

3. **Error Handling**
   - Add retry logic for network failures
   - Implement offline mode detection
   - Add user-friendly error messages

### Phase 3: Feature Enhancements (Priority: Medium)
1. **Course Player**
   - Video player for lessons
   - Track lesson progress
   - Mark lessons as completed

2. **User Progress**
   - Save enrolled courses
   - Track learning progress
   - Course completion certificates (UI)

3. **Wishlist/Favorites**
   - Bookmark courses
   - Persist bookmarks locally

4. **Search Improvements**
   - Search filters (price, rating, duration)
   - Search history
   - Recent searches

### Phase 4: Polish (Priority: Low)
1. **Animations**
   - Add shimmer loading effects
   - Page transition animations
   - Micro-interactions

2. **UI/UX Improvements**
   - Onboarding screens
   - Empty state illustrations
   - Pull-to-refresh on all lists

3. **Performance**
   - Image caching
   - Lazy loading for lists
   - Optimize widget rebuilds

---

## File Structure
```
lib/
├── core/
│   ├── constants/      # App-wide constants
│   ├── error/          # Failures, Result type
│   ├── network/       # API client
│   ├── theme/          # AppTheme, colors, text styles
│   └── utils/         # Router, helpers, validators
├── data/
│   ├── mock/           # Mock data (remove after API integration)
│   └── repositories/   # Repository implementations
├── domain/
│   └── repositories/    # Repository interfaces
├── features/
│   ├── auth/
│   ├── home/
│   ├── courses/
│   ├── categories/
│   ├── profile/
│   ├── search/
│   └── settings/
├── shared/
│   ├── models/         # Entity classes
│   └── widgets/        # Reusable UI components
└── main.dart
```

---

## Priority Tasks

### Must Have (Before Production)
1. [ ] API client setup with proper error handling
2. [ ] Real authentication with JWT tokens
3. [ ] Secure storage for user credentials
4. [ ] Network connectivity checks
5. [ ] Loading states for all async operations
6. [ ] Offline error handling

### Should Have
1. [ ] GoRouter for navigation
2. [ ] Dependency injection setup
3. [ ] Course enrollment functionality
4. [ ] Lesson progress tracking
5. [ ] Search with filters

### Nice to Have
1. [ ] Video player for lessons
2. [ ] Push notifications
3. [ ] Analytics tracking
4. [ ] App rating prompt
5. [ ] Share course functionality

---

## Tech Stack Recommendations
| Category | Current | Recommended |
|----------|---------|-------------|
| HTTP Client | `http` package | `dio` (intercepters, retry) |
| Navigation | Navigator 1.0 | `go_router` |
| DI | Manual | `get_it` or `injectable` |
| Storage | `shared_preferences` | `flutter_secure_storage` (tokens) |
| State | `flutter_bloc` | Keep (good choice) |
| Network | Manual | `connectivity_plus` (offline detection) |

---

## Testing Strategy
1. Unit tests for all Cubits and Repositories
2. Widget tests for key screens
3. Integration tests for auth flow
4. Manual testing on multiple device sizes
