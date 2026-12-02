import math
import struct
import wave

SAMPLE_RATE = 44100
DURATION = 35.0
NUM_SAMPLES = int(SAMPLE_RATE * DURATION)

# Chord progression: D - G - Bm - A (Warm, inspiring, agritech/innovation feel)
# Frequencies (Hz):
# D maj: D3 (146.83), A3 (220.00), F#4 (369.99), D4 (293.66)
# G maj: G2 (98.00), G3 (196.00), B3 (246.94), D4 (293.66)
# B min: B2 (123.47), F#3 (185.00), B3 (246.94), D4 (293.66)
# A maj: A2 (110.00), E3 (164.81), A3 (220.00), C#4 (277.18)

chords = [
    [146.83, 220.00, 293.66, 369.99], # D maj (0 - 8.75s)
    [98.00, 196.00, 246.94, 293.66],  # G maj (8.75 - 17.5s)
    [123.47, 185.00, 246.94, 293.66], # B min (17.5 - 26.25s)
    [110.00, 164.81, 220.00, 277.18], # A maj (26.25 - 35.0s)
]

output_filename = "bgm_ambient.wav"

with wave.open(output_filename, "w") as wav_file:
    wav_file.setnchannels(2)
    wav_file.setsampwidth(2)
    wav_file.setframerate(SAMPLE_RATE)

    for i in range(NUM_SAMPLES):
        t = i / SAMPLE_RATE
        chord_idx = min(3, int(t / 8.75))
        current_chord = chords[chord_idx]

        # Subtle pulsing swell
        pulse = 0.5 + 0.5 * math.sin(2 * math.pi * 0.25 * t)
        
        # Fade in at start and fade out at end
        fade = 1.0
        if t < 2.0:
            fade = t / 2.0
        elif t > 33.0:
            fade = max(0.0, (35.0 - t) / 2.0)

        sample_val = 0.0
        for freq in current_chord:
            # Soft sine with gentle second harmonic
            sine1 = math.sin(2 * math.pi * freq * t)
            sine2 = 0.25 * math.sin(2 * math.pi * freq * 2 * t)
            sample_val += (sine1 + sine2)

        sample_val = (sample_val / len(current_chord)) * 0.18 * pulse * fade
        int_sample = int(sample_val * 32767)
        int_sample = max(-32768, min(32767, int_sample))

        wav_file.writeframes(struct.pack("<hh", int_sample, int_sample))

print("Ambient BGM generated successfully:", output_filename)
