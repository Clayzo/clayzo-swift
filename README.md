# Clayzo for iOS and macOS

Play Clayzo animations natively in Swift apps.

| | |
|---|---|
| Platforms | iOS 16+, macOS 13+ (Apple silicon) |
| Xcode | 16 or later |
| Size | Compare stripped Release archives with and without the player for your target |

## Install

In Xcode, choose File → Add Package Dependencies and enter
`https://github.com/Clayzo/clayzo-swift`, or in a `Package.swift`:

```swift
.package(url: "https://github.com/Clayzo/clayzo-swift.git", exact: "0.3.30")
// target dependency: .product(name: "Clayzo", package: "clayzo-swift")
```

Match the Swift package to the authoring CLI version. The package download
contains three platform slices. For context, in a 0.3.29 macOS arm64 test
a minimal stripped SwiftUI executable grew from 52 KB to 5.24 MB. Measure
iOS separately with app thinning.

## Play a bundle in SwiftUI

Create one document per player and retain it for the lifetime of that player.
A new document restarts the clock and the state machine. Avoid
`ClayzoPlayer(bundle:)` inside `body`, since it creates a document every time
SwiftUI recomputes the view. For a small local app resource with a fixed URL:

```swift
import Clayzo
import SwiftUI

struct HeroView: View {
  let url: URL
  @State private var loaded: (bundle: ClayzoBundle, document: ClayzoDocument)?
  @State private var errorMessage: String?

  var body: some View {
    Group {
      if let loaded {
        ClayzoPlayer(document: loaded.document, images: loaded.bundle.images,
                     audio: loaded.bundle.audio, models: loaded.bundle.models,
                     points: loaded.bundle.points, label: "Backup status")
          .onComplete { state in print("Finished", state.name) }
          .onPlayerError { error in print(error) }
          .placeholder { Image("backup-poster").resizable().scaledToFit() }
      } else if let errorMessage {
        Text(errorMessage)
      } else {
        ProgressView()
      }
    }
    .task {
      guard loaded == nil else { return }
      do {
        let bundle = try ClayzoBundle(contentsOf: url)
        loaded = (bundle, try ClayzoDocument(bundle: bundle))
      } catch {
        errorMessage = error.localizedDescription
      }
    }
  }
}
```

For large files, fetch and unpack the bundle off the main actor, then create
the document on the main actor. Give a replacement resource a new view identity
with `HeroView(url: url).id(url)`. Use `decorative: true` for a purely visual
child of a native control. SwiftUI reads Reduce Motion from the environment.

## UIKit and AppKit

```swift
let bundle = try ClayzoBundle(contentsOf: url)
let view = try ClayzoPlayerView.make(frame: bounds)
try view.load(bundle)
```

### Native access and manual frames

A UIKit or AppKit player exposes the document name as an image label by
default. Set `view.label` to a localized description or `view.decorative = true`
to hide it. Give a single-action player an explicit button action with
`view.onAccessibilityActivate = { … }` (SwiftUI `.onAccessibilityActivate { … }`).
Run the same app action as a click. Capture the view weakly if needed. On
macOS the focused view also accepts Space and Return. For multiple targets,
provide separate native controls. A mouse can hover on macOS before pressing.
A finger enters on touch-down and leaves after lifting.

Set `view.reducesMotion` from the system preference and update it when the
preference changes. A plain timeline holds its frame. States still respond
to input and settle immediately, including completion callbacks. Reduce Motion
and pause both freeze seconds and noise bindings. Input-driven springs and
delays can still finish. A timeline reaching its end leaves binding clocks
running until their output settles.

For a headless Metal test or an external clock, give the view nonzero bounds
and switch clocks before loading. No window, sleep or display timer is needed
on macOS with an available drawable.

```swift
let view = try ClayzoPlayerView.make(frame: CGRect(x: 0, y: 0, width: 400, height: 160))
view.isManuallyDriven = true
try view.load(bundle)
if view.step() {
  view.setInput("progress", .number(0.5))
  view.step(by: 1.0 / 60.0)
  print(view.tick, view.currentState?.name ?? "timeline")
}
view.isManuallyDriven = false  // resume the display clock from this tick
```

Each `step` submits one silent frame, consumes at most one queued pointer
sample and returns false if it cannot submit. A zero step processes input.
Documents with bindings accept intervals from zero through one second.
Each step integrates the full interval, including springs. Longer intervals
return false before advancing time or consuming input. Split them into
multiple steps. Keep `isPlaying` true to advance time. Use
`isPlaying` for ordinary pause and resume, leaving `MTKView.isPaused` to the
player. It can sleep on a held state or a finished non-looping timeline.

### States

A document with a state machine plays one state at a time, such as idle,
hover, pressed, loading and done. Touches, inputs and `setState` move it
between states.

```swift
struct UploadButton: View {
  let document: ClayzoDocument   // loaded once, as above
  let isLoading: Bool

  var body: some View {
    ClayzoPlayer(document: document, inputs: ["loading": .boolean(isLoading)], state: "idle")
      .onStateChange { change in print(change.from.name, "→", change.to.name) }
  }
}

view.setState("done")
view.currentState   // its id and name
```

`state` moves the machine when its value changes. `onComplete` reports a state
that plays once reaching its end.

### Interaction

```swift
view.onInteractionEvent = { event in print(event.kind, event.hitAreaId) }
view.setInput("reach", .number(0.8))
view.fire("pulse")
```

### Audio

The player starts muted. Turn sound on from your own control:

```swift
view.isMuted = false
ClayzoPlayer(document: document, audio: bundle.audio, isMuted: false)
```

`hasAudio` says whether the document has any.

### Footage and live effects

The player decodes embedded upright SDR constant-rate H.264 video and mattes
with AVFoundation. Package audio separately as audio nodes. Keep each file
within 128 MiB and 2,073,600 pixels per picture, up to 4096 pixels per side.
When a manual video step returns `false` during a cold seek, retry `step()`
with zero elapsed time on subsequent display callbacks until it succeeds.
Use a timeout and handle `onError` for unavailable footage.

For long videos or effects above that budget, export a composite offline
and play it with AVPlayer. For interactive controls, keep only the responsive
layers in a separate transparent Clayzo overlay. Let the movie own audio.
For frame-locked graphics, drive a plain timeline from the movie's presentation
time, set `view.tick` to seconds × ticks per second, then call `step()`.
Update on seeks and loops too. Check crop and aspect ratio against the video.

For live camera effects, the host must supply capture, tracking and any
segmentation. Pass positions or progress through declared inputs. Check
`view.lastStats.unsupported`, GPU time and memory on your slowest target
phone at playback resolution. Lower the drawable resolution or frame rate
if needed and keep a poster or pre-rendered fallback.

## License

The Clayzo SDK License; see `LICENSE.md`.
