# cv-chord-generator

A SuperCollider instrument that turns a single note into a chord for modular synthesizers.

Feed it one note (as CV or audio) and it outputs 4 channels of V/Oct CV — a full chord routed back to your modular.

## Requirements

- [SuperCollider](https://supercollider.github.io/)
- A DC-coupled audio interface for modular use (e.g. Expert Sleepers ES-8, MOTU)
- For testing: any audio output (laptop speakers work fine)

## Quick Start

### Test with speakers (no modular needed)

```supercollider
"cvChordTest.scd".loadRelative;

x = Synth(\cvChordTest, [\freq, 220]);   // A major chord
x.set(\chordType, 1);                     // switch to minor
x.set(\freq, 330);                        // change root to E
x.free;
```

### With modular synth

```supercollider
"cvChord.scd".loadRelative;

// CV input on channel 0, chord CV out on channels 0-3
x = Synth(\cvChord);

// Or use audio pitch detection
x = Synth(\cvChord, [\mode, 1]);

// Change chord type on the fly
x.set(\chordType, 2);  // maj7

x.free;
```

## Chord Types

| Value | Type       | Intervals (semitones) |
|-------|------------|-----------------------|
| 0     | Major      | 0, 4, 7, 12          |
| 1     | Minor      | 0, 3, 7, 12          |
| 2     | Maj7       | 0, 4, 7, 11          |
| 3     | Min7       | 0, 3, 7, 10          |
| 4     | Dom7       | 0, 4, 7, 10          |
| 5     | Sus4       | 0, 5, 7, 12          |
| 6     | Sus2       | 0, 2, 7, 12          |
| 7     | Diminished | 0, 3, 6, 12          |
| 8     | Augmented  | 0, 4, 8, 12          |

## Parameters

### cvChord (modular)

| Parameter  | Default | Description                                  |
|------------|---------|----------------------------------------------|
| `inChan`   | 0       | Audio input channel                          |
| `outChan`  | 0       | First of 4 consecutive output channels       |
| `chordType`| 0       | Chord type (0-8, see table above)            |
| `mode`     | 0       | 0 = CV input (fast), 1 = audio pitch detect  |
| `refNote`  | 36      | MIDI note at 0V (36 = C2)                    |
| `cvScale`  | 10.0    | Volts per 1.0 in SuperCollider (ES-8 = 10.0) |
| `lagTime`  | 0.005   | CV smoothing in seconds                      |

### cvChordTest (speakers)

| Parameter  | Default | Description                       |
|------------|---------|-----------------------------------|
| `freq`     | 220     | Root note frequency in Hz         |
| `amp`      | 0.1     | Volume (0-1)                      |
| `chordType`| 0       | Chord type (0-8, see table above) |
| `lagTime`  | 0.05    | Transition smoothing in seconds   |

## Patching Guide

```
                    ┌──────────────┐
Sequencer/KB ──CV──▶│  Audio       │
                    │  Interface   │
                    │  (DC-coupled)│
                    │              │──Out 0──▶ VCO 1 (root)
                    │  SuperCollider│──Out 1──▶ VCO 2 (3rd)
                    │  cvChord     │──Out 2──▶ VCO 3 (5th)
                    │              │──Out 3──▶ VCO 4 (7th/oct)
                    └──────────────┘
```

## Input Modes

**CV input (mode 0)** — Reads V/Oct voltage directly. Near-zero latency (~1-2ms, one audio buffer). Best when your source is a sequencer, keyboard, or any CV source.

**Audio pitch detection (mode 1)** — Uses `Pitch.kr` to detect the fundamental frequency of an audio signal. Adds ~20-50ms latency due to the pitch detection algorithm. Use when your source is an oscillator or audio signal.
