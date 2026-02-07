// cvChordTest - Audible test version of cvChord
//
// Plays chords through your speakers so you can test
// chord logic without a DC-coupled interface or modular synth.
//
// Usage:
//   x = Synth(\cvChordTest, [\freq, 220]);        // A major
//   x.set(\freq, 261.63);                          // change root to C
//   x.set(\chordType, 1);                          // switch to minor
//   x.set(\chordType, 4);                          // dom7
//   x.free;
//
// Chord types:
//   0 = major, 1 = minor, 2 = maj7, 3 = min7, 4 = dom7,
//   5 = sus4, 6 = sus2, 7 = diminished, 8 = augmented

SynthDef(\cvChordTest, {
	arg freq = 220, amp = 0.1, chordType = 0, lagTime = 0.05;

	var midi, i1, i2, i3;
	var chord, sig;

	midi = freq.cpsmidi.round(1);

	// Same chord interval logic as cvChord
	//                    maj min ma7 mi7 d7  su4 su2 dim aug
	i1 = Select.kr(chordType, [4,  3,  4,  3,  4,  5,  2,  3,  4]);
	i2 = Select.kr(chordType, [7,  7,  7,  7,  7,  7,  7,  6,  8]);
	i3 = Select.kr(chordType, [12, 12, 11, 10, 10, 12, 12, 12, 12]);

	// Build chord as MIDI, smooth transitions, convert to Hz
	chord = [midi, midi + i1, midi + i2, midi + i3];
	chord = Lag.kr(chord, lagTime).midicps;

	// Saw oscillators mixed down
	sig = chord.collect { |f| Saw.ar(f, amp / 4) };
	sig = Mix.ar(sig);

	// LP filter to tame brightness, stereo output
	sig = LPF.ar(sig, 3000);
	Out.ar(0, sig ! 2);
}).store;
