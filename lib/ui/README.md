# Git Fluent — User Interface

## Overview
This folder contains the Flutter user interface for Git Fluent, a language-learning application designed to help users save, review, and practice vocabulary.

The UI uses a simple, consistent design with responsive layouts and bottom navigation.

## Implemented Screens

- **Home:** Welcome page, Word of the Day, study navigation, and progress preview.
- **Vocabulary:** View, search, add, edit, and delete vocabulary words.
- **Flashcards:** Flip vocabulary cards and navigate between them.
- **Quiz:** Answer sample multiple-choice vocabulary questions.
- **Progress:** View vocabulary statistics and learning progress.
- **Dictionary Lookup:** Search sample vocabulary and display translations and definitions.
- **Daily Vocabulary:** Display suggested words for daily learning.

## File Organization

- `screens/app_shell.dart` — Main navigation between the five primary screens.
- `screens/home_screen.dart` — Home dashboard.
- `screens/vocabulary_screen.dart` — Vocabulary management interface.
- `screens/flashcard_screen.dart` — Flashcard review interface.
- `screens/quiz_screen.dart` — Vocabulary quiz interface.
- `screens/progress_screen.dart` — Learning progress interface.
- `screens/dictionary_lookup_screen.dart` — Dictionary lookup interface.
- `screens/daily_words_screen.dart` — Daily vocabulary recommendations.
- `theme/app_theme.dart` — Shared application colors and theme.

## Current Limitations

The interface currently uses temporary sample data for demonstration purposes.

- Vocabulary changes are not permanently saved.
- Flashcards use a separate sample vocabulary list.
- Quiz questions are predefined and scores are not calculated.
- Progress statistics are placeholders.
- Dictionary lookup uses sample entries rather than an API.
- Daily vocabulary suggestions are predefined.
- Saving a dictionary result is not yet connected to vocabulary storage.

## Team Integration

Backend and feature developers can replace the sample data with application data while preserving the existing screen layouts.

Integration will require connecting vocabulary storage, flashcard content, quiz generation and grading, progress calculations, dictionary lookup, and daily recommendations.

The main navigation is managed through `AppShell`. The team's existing `main.dart` should be integrated carefully rather than overwritten.

## UI Status

All seven planned UI screens have been implemented and tested as interactive prototypes. The layout has also been checked at multiple screen sizes.

The screens are ready for team integration and further testing.