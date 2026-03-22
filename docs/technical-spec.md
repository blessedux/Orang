🦧 Orang — macOS Living AI Assistant

Overview

Orang is a macOS-native AI assistant embodied as an animated orangutan that lives on the user’s desktop. It combines voice interaction, system-level actions, and contextual awareness with a persistent, character-driven interface.

⸻

🎯 Product Goals
• Create an emotionally engaging AI assistant
• Enable natural voice-first interaction (STT/TTS)
• Provide real utility through OS-level actions
• Maintain strict user permission and trust boundaries
• Deliver smooth, non-intrusive animations

⸻

👤 User Flow (MVP)

1. First Launch
   • User installs and opens Orang
   • Guided onboarding:
   • Enable microphone access
   • Enable accessibility permissions
   • Select personality mode (Chill / Active)
   • Orang appears and introduces itself

2. Idle State
   • Orang animates on screen (walking, sitting, observing)
   • Occasional greetings (based on frequency setting)

3. Voice Interaction

User says:

“Hey Orang, open my downloads folder”

Flow:
• STT captures input
• Intent parsed
• Action confirmed (optional)
• Orang executes via system APIs
• TTS response

4. Task Execution

Examples:
• Open apps
• Search files
• Set reminders
• Timers

5. Passive Awareness
   • Detect active application
   • Light contextual comments (optional)

⸻

🧩 Feature Breakdown

V1 (MVP)
• Animated desktop agent (SpriteKit)
• Voice input/output (STT/TTS)
• Basic system commands
• Permission system
• Idle + reactive animations

V2
• File system navigation
• Email + calendar integration
• Context awareness
• Memory layer

V3
• Proactive agent behavior
• Multi-step task execution
• Plugin ecosystem

⸻

🏗️ Technical Architecture

+--------------------------------------------------+
| macOS System |
|--------------------------------------------------|
| Finder | Apps | Calendar | Mail | Filesystem |
+------------------------|-------------------------+
|
v
+--------------------------------------------------+
| Orang Core Application |
|--------------------------------------------------|
| UI Layer (SwiftUI) |
| - Transparent overlay window |
| - Settings panel |
| |
| Animation Engine (SpriteKit) |
| - Character states |
| - Movement physics |
| |
| Interaction Engine |
| - Input handler (voice/text) |
| - Output handler (speech/visual) |
| |
| Agent Brain |
| - Intent parsing (LLM) |
| - Task planning |
| - Memory/context |
| |
| Action Executor |
| - AppleScript |
| - Shortcuts API |
| - Accessibility API |
+------------------------|-------------------------+
|
v
+--------------------------------------------------+
| AI Services Layer |
|--------------------------------------------------|
| STT (Whisper / Apple Speech) |
| TTS (Apple Neural / External) |
| LLM (Local or Cloud) |
+--------------------------------------------------+

⸻

🔄 Data Flow

User Voice
↓
Speech-to-Text (STT)
↓
Intent Parsing (LLM)
↓
Task Planner
↓
Action Executor
↓
macOS APIs / System Actions
↓
Response Generation
↓
Text-to-Speech (TTS)
↓
User hears response

⸻

🧠 Agent Brain Design

Components
• Intent classifier
• Task planner (multi-step optional)
• Context memory
• Safety + permission validator

Example Intent

Input: “clean my downloads”

Parsed:
• Intent: File Management
• Action: Organize
• Target: Downloads Folder

⸻

🎭 Animation System

States
• Idle
• Walking
• Climbing (window edges)
• Listening
• Speaking
• Sleeping

Behavior Rules
• Avoid obstructing active UI
• Respond to cursor proximity
• React to events (task complete, errors)

⸻

🔐 Permissions & Safety
• Explicit user consent required for:
• File access
• Email/calendar
• Automation
• Confirmation layer for critical actions
• Local-only mode (optional)

⸻

⚡ Performance Requirements
• <200ms UI response time
• Smooth 60fps animations
• Low CPU usage in idle state

⸻

🧪 MVP Build Plan

Phase 1
• Floating animated character
• Basic voice input/output
• Hardcoded commands

Phase 2
• Integrate LLM for parsing
• Add system actions

Phase 3
• Add memory + context
• Improve animation realism

⸻

🚀 Future Extensions
• Plugin SDK
• Multiple characters
• Cross-device sync
• Shared agents (multiplayer)

⸻

🧭 Design Principles
• Delight first, utility second
• Non-intrusive presence
• Fast and responsive
• Trust through transparency

⸻

📌 Summary

Orang is not just an assistant — it is a living interface layer for AI on macOS, combining embodiment, agency, and utility into a single cohesive experience.
