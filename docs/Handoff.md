# Thoughts — Claude Code Handoff Plan

## Project Overview

**Thoughts** is a SwiftUI cognitive flexibility journal app. Users record thought records (CBT-style) to identify negative thinking traps and practise reframing. The app is based on "Form 8.1: Practicing Cognitive Flexibility" from the Unified Protocol for Transdiagnostic Treatment of Emotional Disorders (Barlow et al., Oxford University Press, 2018).

**Repo name:** `Thoughts`  
**Target:** iOS 18+  
**Frameworks:** SwiftUI, SwiftData, Swift Charts, Natural Language (v2 only)  
**Architecture:** MVVM with SwiftData  

---

## What Already Exists

> ⚠️ Claude Code: inspect the existing repo first. Run `find . -name "*.swift" | head -40` and read key files before writing anything. Adapt this plan to what's already built — don't duplicate or overwrite working code.

---

## Data Model

### ThoughtRecord (SwiftData @Model)

```swift
@Model
class ThoughtRecord {
    var id: UUID
    var createdAt: Date
    
    // Core fields (collected via chat flow)
    var situationTrigger: String      // "What triggered this thought?"
    var automaticThoughts: String     // "What went through your mind?"
    var physicalSensations: String    // "What did you feel in your body?"
    var behaviouralResponse: String   // "How did you respond or react?"
    var isThinkingTrap: Bool          // "Do you think this is a thinking trap?"
    var alternativeInterpretations: String  // "What's another way to see this?"
    var emotionIntensity: Int         // 0–10 scale
    
    // Metadata
    var isComplete: Bool              // false until all questions answered
}
```

---

## Core Feature: Chat-Based Entry Flow

### Concept

Replace the traditional scrollable Form with a **conversational UI** — the app asks questions one at a time in a chat-like thread, and the user responds via a text input bar. Think iMessage / Claude UI but simpler.

### Chat Flow Sequence

The app drives the conversation through these steps in order:

| Step | App Message | Input Type | Maps to Field |
|------|------------|------------|---------------|
| 1 | "What's on your mind? Describe the situation or trigger." | Text | `situationTrigger` |
| 2 | "What automatic thoughts came up?" | Text | `automaticThoughts` |
| 3 | "How intense is this feeling? (0 = calm, 10 = overwhelming)" | Slider / number | `emotionIntensity` |
| 4 | "Did you notice any physical sensations? (e.g. tight chest, racing heart)" | Text | `physicalSensations` |
| 5 | "How did you respond or react to this?" | Text | `behaviouralResponse` |
| 6 | "Let's pause and reflect. Consider these questions:" | Non-input prompt | — |
|   | • "Do I know for certain this will happen or is true?" | | |
|   | • "What evidence do I have for this thought?" | | |
|   | • "Could there be any other explanations?" | | |
|   | • "Even if it was true, could I live with it?" | | |
|   | • "Is my negative thought driven by the intense emotions I'm experiencing?" | | |
| 7 | "Do you think this might be a thinking trap?" | Yes/No buttons | `isThinkingTrap` |
| 8 | "What's an alternative way to interpret this situation? Try to include 'this automatic thought may not be true' and 'even if it is, I could cope'." | Text | `alternativeInterpretations` |
| 9 | "Nice one. Entry saved ✓" | — (auto-save) | — |

### UI Components Needed

#### ChatMessage Model (view-level, NOT persisted)

```swift
struct ChatMessage: Identifiable {
    let id = UUID()
    let role: Role
    let content: String
    let timestamp: Date
    let inputType: InputType?
    
    enum Role {
        case app    // left-aligned bubble
        case user   // right-aligned bubble
    }
    
    enum InputType {
        case text
        case slider          // emotion intensity
        case yesNo           // thinking trap toggle
        case reflectionPrompt // display-only, no input needed
        case none            // closing message
    }
}
```

#### ChatEntryView (the main chat screen)

- `ScrollViewReader` with a `LazyVStack` of message bubbles
- Auto-scroll to bottom on new messages
- Input bar at bottom that adapts based on current `InputType`:
  - `.text` → `TextField` with send button
  - `.slider` → inline slider (0–10) with confirm button
  - `.yesNo` → two pill buttons side by side
  - `.reflectionPrompt` → a "Continue" button (no text input)
  - `.none` → input bar hidden, show "Done" button
- Typing indicator animation (three dots) before each app message for feel

#### ChatFlowManager (ObservableObject)

Drives the conversation state machine:

```
- Holds an array of ChatMessage (the visible thread)
- Tracks currentStep: Int
- On user response:
    1. Append user's message to thread
    2. Store value in a draft ThoughtRecord
    3. Increment step
    4. After brief delay (~0.5s), append next app message
    5. If final step → save ThoughtRecord to SwiftData
```

### Visual Design Notes

- **App bubbles:** Left-aligned, light grey background, rounded corners
- **User bubbles:** Right-aligned, tinted (soft blue or teal), white text
- **Colour palette:** Calming — muted blues, soft greys, gentle greens
- **Typography:** System default, body size for messages, caption for timestamps
- **Animation:** Messages should animate in with a subtle slide-up + fade

---

## Journal List View

- `@Query` sorted by `createdAt` descending
- Each row: date, truncated trigger text, thinking trap badge (if yes)
- Tap → read-only detail view showing all fields
- Swipe to delete
- FAB or toolbar "+" button → opens `ChatEntryView` as a full-screen sheet

---

## Stats / Insights Tab

### Data to visualise (all using Swift Charts)

1. **Top Triggers** — Horizontal `BarMark`
   - Tokenise all `situationTrigger` strings
   - Count word frequency (lowercase, strip stop words)
   - Show top 5

2. **Emotion Over Time** — `LineMark` or `PointMark`
   - X axis: `createdAt` date
   - Y axis: `emotionIntensity`
   - Annotation for average line

3. **Thinking Trap Ratio** — `SectorMark` (donut)
   - Count of `isThinkingTrap == true` vs `false`
   - Two segments with labels

### Helper: TriggerAnalyser

```swift
struct TriggerCount: Identifiable {
    let id = UUID()
    let word: String
    let count: Int
}

// Tokenise, lowercase, remove stop words, count frequency
func topTriggers(from records: [ThoughtRecord], limit: Int = 5) -> [TriggerCount]
```

---

## Navigation Structure

```
TabView
├── Tab 1: "Journal"
│   └── NavigationStack
│       ├── ThoughtListView (main list)
│       ├── ThoughtDetailView (read-only)
│       └── ChatEntryView (sheet, new entry)
│
└── Tab 2: "Insights"
    └── InsightsView (charts)
```

---

## Build Order (priority sequence)

1. **ThoughtRecord** SwiftData model
2. **ChatMessage** struct + **ChatFlowManager** state machine
3. **ChatEntryView** — bubbles, input bar, flow logic
4. **ThoughtListView** — list with `@Query`
5. **ThoughtDetailView** — read-only
6. **InsightsView** — three charts
7. **TabView** shell + navigation
8. Polish — colours, animations, empty states

---

## Out of Scope (v1)

- Natural Language framework text analysis
- Foundation Models summaries
- iCloud sync / CloudKit
- Widgets / Live Activities
- Push notifications
- Multiple journal "threads" per entry
- Image or voice attachments
- Export / share functionality

---

## Key Decisions for Claude Code

- Use `@Observable` (iOS 18+) for ChatFlowManager, not `ObservableObject`
- Use SwiftData `@Model` and `@Query`, no Core Data
- No external dependencies — everything is Apple-native
- Keep the chat flow logic in a single manager, don't over-abstract
- Prefer `.animation(.spring)` for bubble entrance transitions
