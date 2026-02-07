// cvChord - CV Chord Generator for Modular Synths
//
// Receives a single note (CV or audio) and outputs a 4-note chord
// as V/Oct CV on 4 consecutive output channels.
// Requires a DC-coupled audio interface (e.g. Expert Sleepers ES-8).
//
// Usage:
//   x = Synth(\cvChord);                          // CV input, major chord
//   x = Synth(\cvChord, [\mode, 1]);              // audio pitch detection
//   x = Synth(\cvChord, [\chordType, 3]);         // min7 chord
//   x.set(\chordType, 2);                         // switch to maj7 on the fly
//   x.free;
//
// Chord types:
//   0 = major, 1 = minor, 2 = maj7, 3 = min7, 4 = dom7,
//   5 = sus4, 6 = sus2, 7 = diminished, 8 = augmented
//
// Parameters:
//   inChan    - input channel (default 0)
//   outChan   - first of 4 consecutive output channels (default 0)
//   refNote   - MIDI note at 0V (default 36 = C2)
//   lagTime   - CV smoothing in seconds (default 0.005)
//   chordType - chord type 0-8 (default 0 = major)
//   mode      - 0 = CV input, 1 = audio pitch detection (default 0)
//   cvScale   - volts per 1.0 in SuperCollider (default 10.0, matches ES-8)

SynthDef(\cvChord, {
	arg inChan = 0, outChan = 0, refNote = 36, lagTime = 0.005,
	    chordType = 0, mode = 0, cvScale = 10.0;

	var input, midi, cvIn, freq, hasFreq;
	var i1, i2, i3;

	input = SoundIn.ar(inChan);

	// CV MODE: read voltage, convert to MIDI
	// V/Oct: 1 volt = 12 semitones
	// Interface scaling: 1.0 in SC = cvScale volts
	cvIn = A2K.kr(input) * cvScale * 12.0 + refNote;

	// AUDIO MODE: pitch detection
	# freq, hasFreq = Pitch.kr(input, minFreq: 30, maxFreq: 5000);

	// Select input mode
	midi = Select.kr(mode, [
		cvIn,
		Gate.kr(freq.cpsmidi, hasFreq * (Amplitude.kr(input) > 0.05))
	]);

	// Quantize to nearest semitone and smooth
	midi = Lag.kr(midi.round(1), lagTime);

	// Chord intervals (semitones from root), one Select per voice
	//                    maj min ma7 mi7 d7  su4 su2 dim aug
	i1 = Select.kr(chordType, [4,  3,  4,  3,  4,  5,  2,  3,  4]);
	i2 = Select.kr(chordType, [7,  7,  7,  7,  7,  7,  7,  6,  8]);
	i3 = Select.kr(chordType, [12, 12, 11, 10, 10, 12, 12, 12, 12]);

	// Output 4 channels of V/Oct CV: root, 3rd, 5th, upper voice
	Out.ar(outChan,     K2A.ar((midi - refNote) / 12.0));
	Out.ar(outChan + 1, K2A.ar((midi + i1 - refNote) / 12.0));
	Out.ar(outChan + 2, K2A.ar((midi + i2 - refNote) / 12.0));
	Out.ar(outChan + 3, K2A.ar((midi + i3 - refNote) / 12.0));
}).store;
