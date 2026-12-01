# AI-Powered Dictation and Summarization App

## 🎙️ What This App Does
Talking is easy, but organizing raw thoughts is a pain. **AI-Powered Dictation and Summarization App** turns your voice into structured, professional knowledge in seconds.

- **Record** your thoughts, ideas, or meeting notes with zero latency.
- **Transcribe** instantly using Groq's LPU-powered Whisper engine.
- **Polish** with a high-capacity LLM "Secretary" that fixes jargon, removes fillers, and organizes your notes.
- **Structured Output**: Get high-quality Markdown notes with clear headings and bullet points.

---

## 📖 Story
- **Historical Context**: Before the advent of typing and texting, people relied on handwriting for communication.  
- **Evolution to Text**: To reduce delays and save time, communication transitioned to typing and texting.  
- **Our Solution (Audio Input)**: Our app takes this further by allowing users to speak naturally. The app instantly converts speech into polished, easy-to-read text.  

### Why This Matters
This process is:
- ⏱ **Instant Transcription** – Instantly turns speech into text.  
- ✅ **More Perfect** – AI corrects mistakes and fillers.  
- 🔒 **More Reliable** – Keeps your dictation accurate and safe.  
- 🙌 **More Easy** – No typing, just speak and let the app do the rest.  
- 🧠 **More Understandable** – Summaries highlight key points for quick reading.  

Overall, the process takes very little time while ensuring clarity, efficiency, and usability for everyone.

---

## 🎯 Why Build This?
Because professionals, students, and creators are always on the go. Voice notes are quick, but text is **easier to search, edit, and share**. This app bridges the gap by turning your spoken words into **usable content**.

---

## ✨ Features
- 🎙 **Instant Recording**: Minimalist UI with waveform visualizer and immediate startup.
- 🧠 **AI Brain Animation**: Premium high-end feedback during processing.
- 🔌 **Bring Your Own Provider**: OpenRouter and Gemini are preconfigured — tap **+** in Settings to connect any OpenAI-compatible provider (Groq, OpenAI, Mistral, a local server…) and it is used immediately. If the primary brain fails for **any** reason (wrong key, retired model, rate limit, server error) the next connected provider answers instead of an error.
- ⚡ **Smart Retry**: a retry never re-uploads the audio — once Groq has transcribed it, only the AI step re-runs against the model you pick.
- 🔄 **Free Models Only**: a **Retry free model list** button in Settings pulls OpenRouter's live catalog and keeps just the models that are still free.
- 🔑 **On-Device API Keys**: Keys stay on your device.
- 📊 **Staged Progress**: Real-time tracking through **Uploading → Processing → Downloading**.
- 📝 **Triple View Tabs**:
  - **Raw Transcript**: Your exact spoken words.
  - **Cleaned Text**: A readable version of the transcript.
  - **Polished Note**: Professional Markdown with headings (#) and sections (##).
- 🧠 **Knows its brain**: each tab shows the **provider and the exact model** that produced it
  (e.g. `Provider: Groq` / `Model: whisper-large-v3`, or `Provider: Gemini` / `Model: gemini-2.5-flash`)
  right above the Copy / Edit buttons — so you always know which LLM wrote the note.
- 🔄 **Sparkle ✨ Re-polish**: Didn't like the result? Re-process with a different LLM instantly (the label updates to the new brain).
- 🫧 **Floating dictation bubble (Android)**: open WhatsApp (or any allow-listed app), tap a text field, and a mic bubble appears above the keyboard. Tap it, speak, stop, then insert Raw / Clean / Polished text without leaving the chat. The default format is chosen in Settings and can be overridden per message in the preview sheet.

---

## 📦 Tech Stack
- **Flutter** (cross-platform mobile)
- **Framework**: Flutter (Material 3)
- **Speech-to-Text**: Groq Cloud (LPU Inference, Whisper)
- **LLM Brain**: provider-independent registry — OpenRouter and Gemini built in, plus any
  OpenAI-compatible `/chat/completions` endpoint you connect with the **+** button
- **State Management**: Provider
- **Persistence**: SharedPreferences
- **Markdown Rendering**: Flutter Markdown

---

## 🛠️ Setup Guide
1. **Clone the Repo**:
   ```bash
   git clone https://github.com/ullas9525/Dictation_App.git
   cd Dictation_App
   ```
2. **Install Dependencies**:
   ```bash
   flutter pub get
   ```
3. **API Keys** (configured in-app):
   - **Groq** key from [console.groq.com](https://console.groq.com) → **Settings → Groq API Key** (speech-to-text).
   - **LLM Brain**: an **OpenRouter** and a **Gemini** card are preconfigured — paste a key into either, or tap **+** to connect any provider you like.
4. **Run**:
   ```bash
   flutter run --release
   ```
5. **Floating bubble (Android, optional)**: open **Settings → Floating Dictation Bubble**, turn it on, then grant:
   - **Display over other apps** — lets the mic bubble sit above WhatsApp.
   - **Dictation bubble** in **Accessibility** — detects the focused text field and pastes the result. The service only reads the focused editable field; it does not store screen content.
   - **Notifications** (Android 13+) — shows the “Floating dictation ready” foreground-service notification.
   - **Android 13+ sideloaded installs**: enabling the accessibility service may show a **“Restricted setting”** lock. Fix: **Settings → Apps → Dictation app → ⋮ → Allow restricted settings**, then enable the service (or install with `adb install`, which is not restricted).

   Choose the **Default transcript** (Raw / Clean / Polished) and keep WhatsApp in **Apps that show the bubble**, or add another package name (`*` allows any app). Then open WhatsApp, open the keyboard, and tap the bubble that appears above it: the recorder pill (**✕** cancel · **voice visualizer** · **✓**) starts with the tap; **✓** transcribes and **auto-inserts the default format** with no further prompt. The bubble is hidden whenever the keyboard is closed. If Accessibility is unavailable, the chosen text is copied to the clipboard so it can be pasted manually.

   > The bubble is Android-only. OEM battery optimizers may stop the accessibility service; reopen Settings → Floating Dictation Bubble to refresh the status. See `KNOWN_ISSUES.md` for the prototype limitations.

## Web

The same app runs in a browser. Recording, Groq transcription, cleaning, polishing, translation, and the provider registry all work there. The floating bubble does not: a browser cannot draw an overlay or use an accessibility service. On the web, record from Home and copy the note.

```bash
flutter run -d chrome
flutter build web --release --base-href /Dictation_App/
```

`--base-href` must match the path the site is served from. Use `/` for a local server or a `*.github.io` user site, and `/Dictation_App/` for this repository's GitHub Pages project site. The value has to start and end with `/`.

Browser requirements:

- **Microphone access needs a secure page.** HTTPS and `localhost` work. A plain `http://` host will refuse the microphone.
- Chrome and Firefox record Opus in a WebM file. Safari records AAC in an MP4 file. If neither format is available, the app records WAV. Groq accepts all three.
- **API keys stay in this browser's local storage** (`SharedPreferences` on the web) and are sent directly from the page to Groq and the LLM providers you configure. Do not save keys on a shared or public computer. The Settings screen says this when the app is running on the web.
- Groq, OpenRouter, and Gemini answer browser requests (their CORS preflight allows `Authorization` and `Content-Type`; OpenRouter also allows `HTTP-Referer` and `X-Title`). A custom provider has to allow this site's origin or the browser will block the call.

Keyboard shortcuts on the web: **Space** or **Ctrl/⌘+R** starts and stops recording, **Esc** cancels, and **Ctrl/⌘+Shift+C** copies the note tab you are looking at.

## CI/CD

`.github/workflows/web_ci_cd.yml` runs on pull requests and on pushes to `groq` (the default branch) and `main`.

1. `flutter analyze`, `flutter test`, and `flutter build web --release`.
2. On a push to `groq` or `main`, the workflow uploads `build/web` and deploys it with GitHub's Pages actions (`configure-pages`, `upload-pages-artifact`, `deploy-pages`).
3. The build's `--base-href` comes from `configure-pages` (for example `/Dictation_App/`). If Pages is not enabled yet, it falls back to `/<repository>/`.

Before the first deploy, open the repository on GitHub → **Settings → Pages → Build and deployment → Source: GitHub Actions**. Pushing this branch does not turn that setting on by itself. After it is on, a push to `groq` or `main` publishes the site, usually at `https://ullas9525.github.io/Dictation_App/`.

---

## 🔐 API Key Setup
1. **Speech-to-Text (required)**: get a Groq key at [console.groq.com](https://console.groq.com/) and paste it under **Settings → Groq API Key**.
2. **LLM Brain (at least one required)**: paste a key into the **OpenRouter** or **Gemini** card, or press the **+** button next to a provider to connect another one. Tap a provider entry once to paste its API key — it is remembered, and later taps open its settings directly:
   - Presets: **Gemini**, **OpenRouter**, **Groq**, **OpenAI**, **Mistral** — or **Custom** for any OpenAI-compatible `/chat/completions` endpoint (just give it a name, base URL and model; the key is asked the first time you tap it).
   - Mark the provider you want tried first with ★ (**Set as primary**). Every other connected provider is then used automatically if the primary hits a rate limit.
3. **There is no save button** — every change (keys, models, toggles) is stored automatically as you make it, with no indicator to watch. Models are chosen from a **dropdown** that shows only the selected model until you tap it. Keys are stored **only on your device**.

---

## 🛠 Roadmap
- [x] Multi-language transcription (8 target languages via the polish prompt)
- [x] Provider-specific model auto-discovery (`Retry free model list` fetches OpenRouter's free models)

---

## 📜 License
This project is licensed under the MIT License. See [LICENSE](LICENSE) for details.
