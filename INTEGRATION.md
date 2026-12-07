# Git Fluent — integration notes

This source integration is based on the two supplied snapshots:
- Frontend: `8cbf75737a5040f4f2becc9ac5b640c3f392c6da`
- Backend: `0ce2bdc8fd39a347423fe5968278c9c14339e48d`

## Run this project

From the Flutter project root:

```powershell
flutter --version
flutter pub get
flutter analyze
flutter test
flutter devices
flutter run
```

The backend's original Dart SDK constraint (`^3.13.3`) was retained. If your installed Flutter bundles an older Dart SDK, coordinate with the team to use a compatible Flutter version or agree on a lower SDK constraint. The original `pubspec.lock` is retained; `flutter pub get` must resolve the newly added `shared_preferences` dependency and update the lockfile. Commit the generated lockfile with your changes.

## What changed

- Combined the frontend's main entry point and the backend's Provider initialization.
- Preserved the theme, navigation layout, screen structure, Word model, original mock/HTTP repositories, original English dictionary API, and the original Spanish JSON asset.
- Added a device-local repository implementing the existing `WordRepository` interface. It starts with the frontend's four original demo words only on first launch. Deleting all words leaves an empty collection rather than reseeding.
- Connected vocabulary CRUD/search, flashcards and review status, home/progress, dictionary lookup and daily words to the same `WordProvider`.
- Added quiz generation (up to ten saved words with distinct answer choices), score display and a persistent completed-quiz count. An in-progress quiz uses a snapshot of the saved words at start.
- Spanish lookup uses the 95 supplied JSON entries plus Libro and Casa from the original frontend. Lookup is exact, case-insensitive, and accent-sensitive. The existing English dictionary API remains available in source but is not used by this offline Spanish lookup. The dataset's translations are preserved as supplied.
- Daily words rotate by local calendar date when the UI rebuilds; each recommendation can be saved.
- Duplicate Spanish terms are prevented (case-insensitive). Editing a word resets its review status and dates.
- Added startup loading/retry UI, empty-list handling and tests.

## Merge into the existing frontend checkout

First ensure `git status` is clean. Then, assuming the backend remote branch is `origin/backend`:

```powershell
git fetch origin
git branch -a
git switch -c integration
git merge --no-commit --no-ff origin/backend
```

If a merge conflict occurs in `lib/main.dart`, the integration version replaces both main files. Resolve any other conflicts manually. For the supplied snapshots, use the integration-only archive to overlay the changed files into the existing checkout root (the folder that contains `lib`). Do not copy its `.git` folder from anywhere or overwrite newer team changes blindly. The archive has no `.git` folder. If your remote branch names differ, substitute the actual branch name shown by `git branch -a`.

```powershell
Expand-Archive -Path "$HOME\Downloads\Git-Fluent-integration-changes.zip" -DestinationPath . -Force
flutter pub get
flutter analyze
flutter test
flutter run
```

Review changes and merge status before committing. Run all the manual checks below, then:

```powershell
git status
git add lib pubspec.yaml pubspec.lock test INTEGRATION.md
# Stage any additional resolved merge conflicts if applicable.
git diff --cached --stat
git commit -m "Integrate Flutter frontend with vocabulary backend"
git push -u origin integration
```

Open a pull request into the team's agreed target branch. Do not push to the original frontend or backend directly.

## Manual acceptance checks

1. Launch; home, navigation and four starter words appear on a clean install.
2. Add Perro / Dog; search for Dog; edit the translation, then verify the change appears in flashcards.
3. Flip a card and select Know It; verify mastered count/percentage change in Home and Progress.
4. Complete a quiz and check score and Quizzes Done. Try Again creates a fresh quiz from current vocabulary.
5. Look up gato, save it, and confirm it appears in Words. Repeated saving should be disabled or rejected.
6. Open Daily Words; save a recommendation; confirm it appears in Words.
7. Fully close/reopen the app; confirm saved words, mastered status and quiz count are retained.
8. Delete all words; flashcards should show an empty-state message, quiz should be disabled, progress should be 0%. Close and reopen; collection should remain empty.

## Verification limitations

The source was inspected and combined, and the supplied JSON and local Dart import paths were checked. Flutter/Dart SDK is not installed in the authoring environment: compilation, analyzer results, automated tests and on-device functionality still need to be verified locally. This is not a remote Git merge; the ZIP does not contain Git history. The app uses local storage, not a remote account or server. It saves a quiz completion count, not individual historical quiz scores. SharedPreferences is suitable for this small class-project dataset, not for critical data or multi-device synchronization.
