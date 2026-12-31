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

## Branches and test builds

| Branch | Purpose |
|---|---|
| `dev` | All work happens here |
| `beta` | Never edited directly. Pushing `dev` to it publishes a test APK |
| `main` | Tested, releasable code |

Send the current `dev` to testers:

```bash
git push origin dev:beta
```

`.github/workflows/beta-apk.yml` then analyzes, tests, builds and publishes
the APK under Releases. The app installs as "Wandelo Beta". It is signed with
the keystore in the `BETA_KEYSTORE_BASE64` repository secret. Without that
secret each build gets a one-off key, and Android asks testers to uninstall the
old beta first.

## How it is organised

| Folder | What is in it |
|---|---|
| `lib/app` | Theme: Figma tokens plus category colours; routes |
| `lib/data` | Models, destination search, sample content, on-device storage |
| `lib/state` | Riverpod providers: catalogue, recent searches, sorting |
| `lib/widgets` | Shared pieces: post card, colour bands, post and destination rows, icons |
| `lib/features` | One file per screen |

## Plugging in the next pieces

- **Backend:** implement `DiscoveryRepository` and return it from
  `repositoryProvider`. All current content is invented sample data in
  `lib/data/sample_data.dart`.
- **Sign-in:** guests can only search and read. Adding, saving, voting and
  profiles all need a login, so none of them are in the app yet. Their icons
  are kept in `assets/icons` for when they are.
