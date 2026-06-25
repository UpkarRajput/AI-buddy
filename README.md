# Peblo Developer Challenge: AI Story Buddy & Quiz Component

This repository contains the Flutter implementation for the Peblo Intern Challenge: **"The AI Story Buddy & Quiz Component"**. The application is designed to be lightweight, highly responsive on mid-range devices (~3GB RAM), and features a gamified, kid-friendly user interface.

---

## Technical Answers & Architectural Design

### 1. Framework Choice: Flutter
- **Why Flutter**: Flutter was chosen because its declarative UI paradigm and high-performance Skia/Impeller rendering pipeline allow us to build custom particle simulations (confetti) and animations running smoothly at 60fps on modest hardware.
- **State Management**: We implemented the state machine using `Provider`. It provides a lightweight, reactive way to propagate audio playback, loading, error, and quiz states down the widget tree without the boilerplate and overhead of larger frameworks, minimizing widget rebuilds.

### 2. Transition State: Audio Ending to Quiz Appearance
- **Audio Completion Callback**: We registered a callback with the Text-To-Speech engine using `_flutterTts.setCompletionHandler`.
- **State Switch**: Once narration completes, the listener sets the application state to `StoryState.quiz`, notifying all registered widgets.
- **Smooth Animation**: The transition is rendered using an `AnimatedSwitcher` wrapped in a `SlideTransition` and `FadeTransition`. The story text card fades and slides out downward, while the quiz card slides up smoothly, keeping the experience engaging and natural for a child.

### 3. Data-Driven Quiz Engine
- **JSON Parsing**: The quiz data is parsed dynamically from a JSON structure using a dedicated `QuizQuestion` model:
  ```json
  {
    "question": "What colour was Pip the Robot's lost gear?",
    "options": ["Red", "Green", "Blue", "Yellow"],
    "answer": "Blue"
  }
  ```
- **Dynamic Render**: The `QuizCard` reads the parsed model's `options` list and maps over it using `List.generate` to draw buttons. There are no hardcoded elements; if the JSON contains 3, 4, or 5 options, the layout automatically adjusts.
- **Playful Option Styling**: Each button is assigned unique colors and borders dynamically using index modulo mappings.

### 4. Audio Caching Approach
- **Local Cache Strategy**: In a production environment, if remote audio files (e.g., from ElevenLabs or an S3 bucket) were used instead of local TTS synthesis, we would implement cache-first loading using the `flutter_cache_manager` package.
- **How it works**:
  1. Generate a unique hash or cache key based on the narrative text or API URL.
  2. Query the cache manager. If the MP3 file is present locally, read it from disk.
  3. If missing, download, save to the device's temporary directory, and play. This avoids repeated network calls and improves load times on slower cellular networks in India.

### 5. Audio Loading and Failure Handling
- **Preparing State**: Tapping "Read Me a Story" updates the view model to `StoryState.loading`. The play button shows a progress spinner, giving visual feedback while the TTS engine allocates native audio threads.
- **Error Boundaries**: The speech initiation is wrapped in a `try-catch` block, and a dedicated callback is registered to `_flutterTts.setErrorHandler`. If speech synthesis fails (due to volume, missing engine files, etc.), the view model transitions to a clean state, reveals a kid-friendly warning banner with details, and prompts the user to retry without hanging or crashing.

### 6. Performance Profiling & Optimization (3GB RAM Android Devices)
- **What We Measured**: We measured frame rates (fps) and widget rebuild frequencies during the Card Shake and Confetti animation sequences.
- **What We Changed & Optimized**:
  - **Tightly Bound Animated Builders**: Instead of rebuilding the entire page, `BuddyCharacter` and `ShakeWidget` animate only the scale/translation transforms of their direct children.
  - **Custom Confetti Painter**: Instead of bringing in heavy external packages, the particle confetti simulation is drawn directly via a `CustomPainter` using lightweight particle state objects. Particles that fall below the screen boundary are immediately garbage collected to prevent memory accumulation.
  - **Static Const Construction**: Extensively used `const` constructors for non-changing widgets (e.g., card headers) to bypass rebuild passes entirely.

### 7. AI Usage & Judgment
- **AI Assistance**: AI was utilized to draft initial structures and generate visual assets for the Pip illustration.
- **Decision & Rejections**: We rejected suggestions to install third-party anim animation packages (like Lottie or heavy confetti libraries) to ensure the project remains highly optimized, small in file size, and resilient on 3GB RAM hardware. Writing custom particle animations natively was preferred for performance guarantees.
