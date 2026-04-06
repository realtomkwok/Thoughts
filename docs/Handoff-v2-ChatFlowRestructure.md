# Thoughts — Iteration Handoff: Chat Flow Restructure

## Goal

Restructure the chat-based entry flow to align with **Form 8.1: Practicing Cognitive Flexibility** from the Unified Protocol (Barlow et al., 2018). The current flow mixes cognitive flexibility fields with broader CBT thought-record fields. This iteration strips the flow back to the four columns of Form 8.1 and introduces the 7 guided reflection questions as an optional, user-selected step.

---

## Reference

The form defines four columns:

1. **Situation/Trigger**
2. **Automatic Thought(s)**
3. **Is this a Thinking Trap?** — answered after reflecting on up to 7 guiding questions
4. **Other Interpretation(s)** — should include "this automatic thought may not be true" and "even if it is, I could cope"

The 7 guiding questions (checkboxes on the form — user picks which ones to use):

| # | Question |
|---|----------|
| Q1 | Do I know for certain that \_\_\_ will happen or is true? |
| Q2 | What evidence do I have for this thought or belief? |
| Q3 | Could there be any other explanations? |
| Q4 | How much does it *feel* like \_\_\_ is true? What is a more *realistic* chance that \_\_\_ is true? |
| Q5 | Is my negative automatic thought driven by the intense emotions I'm experiencing? |
| Q6 | If \_\_\_ was true, could I cope with it? How would I handle it? |
| Q7 | Even if \_\_\_ was true, could I live with it? |

Each `___` placeholder should be dynamically replaced with the user's actual automatic thought text captured in step 1.

---

## New Chat Flow

### Phase 1 — Capture (linear)

| Step | App Prompt | Input Type | Saves to |
|------|-----------|------------|----------|
| 0 | "Hi there. Let's walk through what's on your mind. What situation or event triggered these thoughts?" | `.text` | `situationTrigger` |
| 1 | "Thanks for sharing that. What automatic thoughts came to mind in that moment?" | `.text` | `automaticThoughts` |

### Phase 2 — Reflect (branching)

| Step | App Prompt | Input Type | Saves to |
|------|-----------|------------|----------|
| 2 | "Let's take a closer look at that thought. Choose any of the questions below that feel relevant — you don't need to answer them all." | `.multiSelect` — display all 7 questions as selectable chips/pills | — (records which questions were selected) |
| 3…N | For each selected question: display it as a prompt (with `{automaticThoughts}` interpolated), collect a free-text response | `.text` | `reflectionResponses[questionKey]` |

### Phase 3 — Evaluate (linear)

| Step | App Prompt | Input Type | Saves to |
|------|-----------|------------|----------|
| N+1 | "Having reflected on those questions — do you think this might be a thinking trap?" | `.quickReply` (Yes / No) | `isThinkingTrap` |

### Phase 4 — Reframe & Complete (linear)

| Step | App Prompt | Input Type | Saves to |
|------|-----------|------------|----------|
| N+2 | "What's an alternative way to interpret this situation? Try to include 'this automatic thought may not be true' and 'even if it is, I could cope.'" | `.text` | `alternativeInterpretations` |
| N+3 | "Well done for working through this. Taking the time to reflect is a real strength. Remember — thoughts aren't facts, and you can always revisit this entry." | `.complete` | — |
| N+4 | "Your thought record has been saved." | `.none` | — (trigger save) |

---

## Model Changes: `ThoughtRecord.swift`

### Make existing fields optional (do NOT remove)

These fields are not part of Form 8.1 but will be used in a future iteration integrating Apple's State of Mind API (`HKStateOfMind`). Keep them in the schema with optional types so existing data isn't lost and the schema is forward-compatible.

```swift
// Change FROM required → TO optional
var physicalSensations: String?       // was: String
var behaviouralResponse: String?      // was: String
var emotionIntensity: EmotionIntensity?  // was: EmotionIntensity
var emotionSliderValue: Int?          // was: Int
```

Update the `init` to default these to `nil`:

```swift
init(
    // ... existing required params ...
    physicalSensations: String? = nil,
    behaviouralResponse: String? = nil,
    emotionIntensity: EmotionIntensity? = nil,
    emotionSliderValue: Int? = nil,
    // ...
)
```

### Add new field for reflection responses

```swift
var reflectionResponses: [String: String]  // key = question identifier, value = user's answer
```

Use stable string keys for each question:

```swift
// Question keys (used as dictionary keys in reflectionResponses)
// "certainty"    → Q1
// "evidence"     → Q2
// "alternatives" → Q3
// "feelVsReal"   → Q4
// "emotionDriven"→ Q5
// "copeAbility"  → Q6
// "liveWithIt"   → Q7
```

Default to an empty dictionary in `init`.

### Keep `EmotionIntensity` enum

Do not remove. It will map to `HKStateOfMind` valence/labels in a future iteration. The existing `fromSliderValue` initialiser and `label` computed property are fine.

---

## Flow Manager Changes: `ChatFlowManager.swift`

### Replace flat step array with phase-based state machine

The current design uses a flat `[Step]` array indexed by `currentStep: Int`. The new flow has a dynamic middle section (user picks N of 7 questions), so a flat array can't represent it cleanly.

Replace with a phase enum:

```swift
enum FlowPhase: Equatable {
    case capture(step: Int)         // 0 = situation, 1 = automatic thoughts
    case selectQuestions            // multi-select screen
    case reflect(index: Int)        // walking through selected questions one by one
    case evaluate                   // thinking trap yes/no
    case reframe                    // alternative interpretations
    case closing                    // "well done" message
    case complete                   // "saved" message + trigger save
}
```

Key properties to maintain:

- `var currentPhase: FlowPhase`
- `var selectedQuestions: [ReflectionQuestion]` — populated after the multi-select step
- `var reflectionIndex: Int` — tracks which selected question we're currently on

### Add `ReflectionQuestion` model

```swift
struct ReflectionQuestion: Identifiable, Hashable {
    let id: String          // stable key e.g. "certainty"
    let shortLabel: String  // shown in the multi-select chip e.g. "Do I know for certain?"
    let fullPrompt: String  // shown as chat bubble, with {thought} placeholder
}
```

Define all 7 as a static array. At runtime, replace `{thought}` in `fullPrompt` with the captured `automaticThoughts` string.

### Add new `InputType` case

```swift
// Add to existing InputType enum
case multiSelect([ReflectionQuestion])
```

This drives a new UI component in `ChatEntryView` — a vertical list of toggleable pills with a "Continue" button that activates once ≥1 question is selected.

### `handleResponse` logic

Instead of a single `switch currentStep`, route on `currentPhase`:

- `.capture(0)` → store `situationTrigger`, advance to `.capture(1)`
- `.capture(1)` → store `automaticThoughts`, advance to `.selectQuestions`
- `.selectQuestions` → response is a comma-separated list of question IDs → populate `selectedQuestions`, advance to `.reflect(0)`
- `.reflect(index)` → store response in `reflectionResponses[selectedQuestions[index].id]`, advance to `.reflect(index+1)` or `.evaluate` if done
- `.evaluate` → store `isThinkingTrap`, advance to `.reframe`
- `.reframe` → store `alternativeInterpretations`, advance to `.closing`
- `.closing` → user taps "Continue", advance to `.complete`
- `.complete` → trigger `save(context:)`

### Dynamic prompt interpolation

When entering the `.reflect` phase, interpolate the user's automatic thought into each question prompt. For example, if `automaticThoughts` is "I'll never find a partner", Q1 becomes:

> "Do I know for certain that *I'll never find a partner* will happen or is true?"

Use simple string replacement on the `{thought}` placeholder.

---

## UI Changes: `ChatEntryView`

### New component: Multi-select question picker

When `currentInputType == .multiSelect(questions)`:

- Display a vertical stack of toggleable pill/chip buttons, one per question
- Each shows the `shortLabel`
- Tapping toggles selection (highlighted vs dimmed)
- A "Continue" button at the bottom, disabled until ≥1 selected
- On tap "Continue", send the selected question IDs back to `handleResponse`

### Existing components — no changes needed

- `.text` input bar — same as current
- `.quickReply` pills — same as current (used for Yes/No thinking trap)
- `.complete` / `.none` — same as current

### Detail view: show reflection responses

When displaying a saved `ThoughtRecord`, if `reflectionResponses` is non-empty, show a section listing each question and the user's answer. Only display fields that have values (skip `physicalSensations`, `behaviouralResponse`, etc. if `nil`).

---

## Existing TODOs & FIXMEs in Codebase

### 1. `ChatFlowManager.swift` line 23

```
// TODO: Prompts can be generated from Foundation Model LLM based on the question type and answer (LOW-PRIORITY)
```

**Status:** Out of scope for this iteration. Keep the TODO. The current static prompts are fine for v1. Foundation Model integration (on-device LLM via Apple Intelligence) is a future enhancement.

### 2. `ThoughtRecord.swift` line 12

```
// TODO: See if we can integrate it with State Of Mind API
// https://developer.apple.com/documentation/healthkit/hkstateofmind
```

**Status:** Out of scope for this iteration, but this iteration prepares for it. By making `emotionIntensity` and `emotionSliderValue` optional rather than removing them, the schema is ready for State of Mind API integration later. Keep the TODO.

### 3. `ThoughtEditor.swift` — dismiss handler (informal TODO)

```swift
Button {
    // Dismiss if there's no new entry
    dismiss()
    // OR pop up a confirmation window
} label: {
    Label("Cancel", systemImage: "xmark")
}
```

**Status:** `ThoughtEditor.swift` is being replaced by `ChatEntryView` as the entry interface. If `ThoughtEditor` is still used elsewhere (e.g. for editing existing records), add a confirmation alert when the user has unsaved changes. Otherwise, this file can be deprecated. Claude Code should check whether `ThoughtEditor` is referenced anywhere before removing it.

---

## Files to Create or Modify

| File | Action | Notes |
|------|--------|-------|
| `Models/ThoughtRecord.swift` | **Modify** | Make 4 fields optional, add `reflectionResponses` |
| `Models/ReflectionQuestion.swift` | **Create** | `ReflectionQuestion` struct + static list of 7 questions |
| `Models/ChatMessage.swift` | **Modify** | Add `.multiSelect` case to `InputType` |
| `ViewModels/ChatFlowManager.swift` | **Rewrite** | Phase-based state machine replacing flat step array |
| `Views/ChatEntryView.swift` | **Modify** | Add multi-select question picker component |
| `Views/ThoughtDetailView.swift` | **Modify** | Show reflection responses; hide nil optional fields |
| `Views/ThoughtEditor.swift` | **Deprecate** | Check if still referenced; remove or add confirmation alert |
| `Views/ContentView.swift` | **Minor** | Ensure NavigationLink destinations use updated detail view |

---

## Out of Scope (this iteration)

- State of Mind API / HealthKit integration (schema is prepared)
- Foundation Model prompt generation (TODO kept)
- Insights/Stats tab updates for reflection data
- iCloud sync
- Export/share functionality

---

## Key Decisions for Claude Code

- Use `@Observable` (iOS 18+) for `ChatFlowManager`, not `ObservableObject`
- `FlowPhase` should conform to `Equatable` for state comparisons
- `reflectionResponses` should be `[String: String]` with `Codable` conformance (SwiftData handles this natively for dictionaries of Codable types)
- Keep the typing indicator delay (`Task.sleep` 400–900ms) — it's good UX
- Animate the multi-select pills with `.spring` transitions consistent with existing bubble animations
- Run `find . -name "*.swift" | head -40` and inspect existing files before writing — adapt to what's already built, don't duplicate
