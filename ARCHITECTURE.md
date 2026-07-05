# Dream Catchers — Architecture & Module Flow
# Hamad Ahmed — Flutter Developer

This document explains how the app is organized, how data flows between modules, and which files to read first when exploring the codebase.



## Overview

**Dream Catchers** is a Flutter social app where users sign up, complete a profile,
and share posts with media, likes, comments, and shares.
The backend is [Supabase](https://supabase.com) (Auth, Postgres DB Tables, Storage).
For state management, dependency injection adn navigation getX is used.



## Project Structure

```
lib/
├── main.dart                 # Entry point — initializes Supabase, runs App
├── app.dart                  # GetMaterialApp, theme, routes
├── di.dart                   # Dependency injection bindings (InitialBinding, CommentsBinding)
│
├── core/
│   ├── routes/               # Routing, auth gate, navigation helpers
│   ├── services/             # Supabase API wrapper
│   ├── utils/                # Colors, text styles, error handling, trending logic
│   └── widgets/              # Shared UI (text fields, dialogs, dropdowns, date picker)
│
└── features/
    ├── account_setup/
    │   ├── auth/               # Sign up / sign in
    │   └── user_details/       # Onboarding profile form (MBTI, demographics)
    └── social_posting/         # Feed, posts, comments
```

Each feature follows a consistent layout:

```
feature/
├── controller/   # GetX controllers — business logic, API calls
├── model/        # Data classes (Post, Comment, PersonalitySelection)
├── view/         # Screens
└── widgets/      # Feature-specific reusable widgets
```

---

## App Startup Flow

```
main.dart
   │
   ├─ WidgetsFlutterBinding.ensureInitialized()
   ├─ Supabase.initialize(url, publishableKey)
   └─ runApp(App)
         │
         └─ GetMaterialApp
               ├─ initialBinding → InitialBinding (di.dart)
               └─ initialRoute  → AuthGate
```



### Auth gate decision tree

```
AuthGate
   │
   ├─ No session          → GetStarted
   ├─ Session, no profile → UserDetailsScreen
   └─ Session + profile   → PostsScreen
```


## Module 1 — Authentication (`account_setup/auth`)

### Purpose

Landing page, email/password sign-up, sign-in, email verification enforcement, and logout.

### User flow

```
GetStarted
   ├─ "Sign up"  → EmailPasswordScreen (isSignUp: true)
   │                  └─ success → dialog → pop back to GetStarted
   │                     (user must verify email before signing in)
   │
   └─ "Sign in"  → EmailPasswordScreen (isSignUp: false)
                      └─ success → AuthGate logic:
                           ├─ has profile → PostsScreen
                           └─ no profile  → UserDetailsScreen
```

Sign-in rejects unverified emails: the user is signed out immediately and shown an error dialog.


## Module 2 — User Profile Setup (`account_setup/user_details`)

### Purpose

Collect username, demographics, MBTI personality type, and education after first sign-in.

### User flow

```
UserDetailsScreen
   ├─ Fill form (username, email, birthday, gender, etc.)
   ├─ Select 4 MBTI dimensions
   ├─ Submit → UserDetailsController.saveUserDetails()
   │              └─ SupabaseService.insertUserDetails()
   └─ Success → AppNavigator.toPosts()
```

Data is written to the Supabase `user_details` table. Row-level security requires an authenticated session (`user_id` must match `auth.uid()`).



## Module 3 — Social Posting (`social_posting`)

### Purpose

Feed of posts (recent / trending), create posts with optional media, like, share, and comment.

### User flow

```
PostsScreen
   ├─ Feed toggle: Recent | Trending
   ├─ Create post (bottom sheet) → PostsController.createPost()
   │      ├─ Optional media upload → SupabaseService.uploadPostMedia()
   │      └─ Insert post → SupabaseService.createPost()
   │
   ├─ Tap post / comment icon → PostDetailScreen
   │      └─ CommentsBinding registers CommentsController(postId)
   │             ├─ Load comments (paginated)
   │             └─ Add comment → updates comments_count on post
   │
   └─ Logout → AuthController.signOut() → GetStarted
```

### Trending algorithm

[`trending_util.dart`](lib/core/utils/trending_util.dart) scores posts by weighted engagement (comments ×2, shares ×3) with time decay. The top 50 posts from the last 7 days are fetched and sorted client-side.



## Routing & Navigation

All cross-screen navigation goes through named routes — views do not construct `MaterialPageRoute` directly.


## Dependency Injection (`di.dart`)

All GetX bindings live in one file:

Global controllers use `fenix: true` so they are recreated if disposed. `CommentsController` is route-scoped because each post has its own comment thread.


## Data Layer — Supabase Service

[`supabase_service.dart`](lib/core/services/supabase_service.dart) is the single gateway to Supabase. Controllers call it; views never call it directly.

| Domain | Methods |
|--------|---------|
| Auth | `signInWithEmail`, `signUpWithEmail`, `signOut`, `isEmailVerified`, `hasAuthenticatedSession` |
| Profile | `userDetailsExist`, `insertUserDetails` |
| Posts | `fetchPosts`, `fetchRecentPostsForTrending`, `createPost`, `uploadPostMedia`, `updatePostLikeCount`, `incrementShareCount` |
| Comments | `fetchComments`, `createComment` |

**Supabase tables:** `user_details`, `posts`, `comments`  
**Storage bucket:** `post-media` (images/videos, max 50 MB)

---

## Shared Core Utilities

| File | Purpose |
|------|---------|
| [`error_handler.dart`](lib/core/utils/error_handler.dart) | Maps Supabase/Postgres errors to user-friendly messages |
| [`app_colors.dart`](lib/core/utils/app_colors.dart) | App color palette |
| [`text_styles.dart`](lib/core/utils/text_styles.dart) | Shared text styles |
| [`custom_dialog.dart`](lib/core/widgets/custom_dialog.dart) | Alert and confirmation dialogs |
| [`reuseable_textfield.dart`](lib/core/widgets/reuseable_textfield.dart) | Styled text input |

---

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────┐
│                         Views (UI)                          │
│  GetStarted │ EmailPassword │ UserDetails │ Posts │ Detail  │
└──────────────────────────┬──────────────────────────────────┘
                           │ Get.find()
┌──────────────────────────▼──────────────────────────────────┐
│                    Controllers (GetX)                        │
│  AuthController │ UserDetailsController │ Posts │ Comments   │
└──────────────────────────┬──────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────────┐
│                   SupabaseService                            │
└──────────────────────────┬──────────────────────────────────┘
                           │
┌──────────────────────────▼──────────────────────────────────┐
│              Supabase (Auth + Postgres + Storage)            │
└─────────────────────────────────────────────────────────────┘
```
