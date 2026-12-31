# Wandelo

Real travel experiences, budget finds and hidden gems, shared by travellers.

## Run it

```bash
flutter run
```

## Check it

```bash
flutter analyze
```

```bash
flutter test
```

## How it is organised

| Folder | What is in it |
|---|---|
| `lib/app` | Theme tokens from Figma, routes, bottom navigation |
| `lib/data` | Models, destination search, sample content, on-device storage |
| `lib/state` | Riverpod providers: catalogue, saved posts, recent searches, sorting |
| `lib/widgets` | Shared pieces: post card, search pill, covers, icons |
| `lib/features` | One file per screen |

## Plugging in the next pieces

- **Backend:** implement `DiscoveryRepository` and return it from
  `repositoryProvider`. All current content is invented sample data in
  `lib/data/sample_data.dart`.
- **Sign-in:** everything that needs an account goes through `requireAccount`
  in `lib/widgets/common.dart`. Searching, browsing and saving never call it.
