# Posts iOS App

A native iOS application that displays a list of posts fetched from a remote API.

## Architecture

The app follows the **MVP (Model-View-Presenter)** pattern.

**Why MVP?**

Simple and effective for this app complexity:

- **View** — UI only
- **Presenter** — business logic
- **Service** — network layer

Easy to test, no unnecessary layers. Optimal balance for medium-complexity apps.

### Layers

| Layer | Responsibility |
|-------|----------------|
| **View** (`PostsViewController`, `DetailsViewController`) | UI rendering, user interactions, conforms to `PostsViewProtocol` |
| **Presenter** (`PostsPresenter`, `DetailsPresenter`) | Business logic, data formatting, view state management |
| **Model** (`APIService`) | Network requests, JSON decoding |

## Project Structure

```
Posts/
├── AppDelegate.swift          # App lifecycle
├── SceneDelegate.swift        # Scene/UIWindow setup (programmatic, no Storyboard)
├── Info.plist                 # App configuration
│
├── Models/
│   ├── Post.swift             # PostPreview, PostDetail, Response models
│
├── Views/
│   ├── PostsViewController.swift      # Main list of posts
│   ├── DetailsViewController.swift    # Post detail view
│   ├── PostCell.swift                 # Custom collection view cell
│
├── Presenters/
│   ├── PostsPresenter.swift           # Main list logic
│   ├── DetailsPresenter.swift         # Detail view logic
│
├── Services/
│   └── APIService.swift               # API networking
│
├── Localization/
│   ├── L10n.swift                     # Type-safe localization wrapper
│   └── Localizable.xcstrings          # Localized strings
│
└── Assets/
    └── Assets.xcassets                # Images, colors
```

## Key Features

- **Programmatic UI**: No storyboards; all UI is built in code
- **UICollectionViewDiffableDataSource**: Modern data-driven collection view
- **Async Network Layer**: Completion handler-based API calls
- **Expandable Cells**: Users can toggle post preview expansion
- **Error Handling**: Retry mechanism on network failures
- **Loading States**: Activity indicator during data fetch

## API

The app fetches data from:
- **List**: `https://raw.githubusercontent.com/anton-natife/jsons/master/api/main.json`
- **Detail**: `https://raw.githubusercontent.com/anton-natife/jsons/master/api/posts/{id}.json`

## Requirements

- iOS 17+
- Xcode 14+
- Swift 5.7+

## Build & Run

1. Open `Posts.xcodeproj` in Xcode
2. Select your target device/simulator
3. Press **Cmd + R** to build and run
