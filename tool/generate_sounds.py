#!/usr/bin/env python3
"""Synthesises Snake Arena's original sound effects and music loop.

Every sound is generated from sine/noise maths in this script: there are
no third-party, licensed or downloaded audio assets. Effects are written
as WAV; the music loop is converted to AAC (.m4a) with macOS `afconvert`.

Usage: python3 tool/generate_sounds.py
"""
import math
import os
import random
import shutil
import struct
import subprocess
import wave

RATE = 22050
OUT = os.path.join(os.path.dirname(__file__), '..', 'assets', 'audio')


def write(name, samples, volume=0.8):
    peak = max(1e-9, max(abs(s) for s in samples))
    scale = volume / peak
    os.makedirs(OUT, exist_ok=True)
    path = os.path.join(OUT, name + '.wav')
    with wave.open(path, 'wb') as w:
        w.setnchannels(1)
        w.setsampwidth(2)
        w.setframerate(RATE)
        w.writeframes(b''.join(
            struct.pack('<h', int(max(-1, min(1, s * scale)) * 32767)) for s in samples))
    return path


def n(sec):
    return int(sec * RATE)


def tone(freq, dur, decay=6.0, partials=((1, 1.0), (2.0, 0.3)), attack=0.003):
    out = []
    for i in range(n(dur)):
        t = i / RATE
        env = math.exp(-decay * t) * min(1.0, t / attack)
        out.append(env * sum(a * math.sin(2 * math.pi * freq * m * t) for m, a in partials))
    return out


def sweep(f0, f1, dur, decay=4.0, shape=1.0, wave_fn=math.sin):
    out, ph = [], 0.0
    for i in range(n(dur)):
        t = i / RATE
        f = f0 + (f1 - f0) * (t / dur) ** shape
        ph += 2 * math.pi * f / RATE
        env = math.exp(-decay * t) * min(1.0, t / 0.004)
        out.append(env * wave_fn(ph))
    return out


def mix(*tracks):
    length = max(off + len(t) for t, off in tracks)
    out = [0.0] * length
    for track, off in tracks:
        for i, s in enumerate(track):
            out[off + i] += s
    return out


def noise(dur, decay, cutoff=0.3, seed=3):
    rnd = random.Random(seed)
    out, lp = [], 0.0
    for i in range(n(dur)):
        t = i / RATE
        lp += cutoff * ((rnd.random() * 2 - 1) - lp)
        out.append(lp * math.exp(-decay * t))
    return out


def eat():
    # Bright bubbly "blip" rising.
    return sweep(620, 1240, 0.09, decay=28, shape=0.6)


def grow():
    return mix((tone(880, 0.22, 14), 0), (tone(1320, 0.2, 14), n(0.05)))


def boost():
    # Whoosh: filtered noise swelling + rising tone.
    d = 0.42
    rnd = random.Random(5)
    out, lp, ph = [], 0.0, 0.0
    for i in range(n(d)):
        t = i / RATE
        cutoff = 0.05 + 0.4 * (t / d)
        lp += cutoff * ((rnd.random() * 2 - 1) - lp)
        ph += 2 * math.pi * (180 + 420 * t / d) / RATE
        env = math.sin(math.pi * t / d) ** 1.2
        out.append(env * (lp * 1.2 + 0.25 * math.sin(ph)))
    return out


def crash():
    body = sweep(240, 50, 0.45, decay=7, shape=0.5)
    return mix((body, 0), ([s * 0.9 for s in noise(0.35, 12, 0.5)], 0))


def game_over():
    notes = [523.25, 466.16, 392.0, 311.13]
    tracks = [(tone(f, 0.6, 4.5, ((1, 1), (2, 0.25), (3, 0.08))), n(0.17 * i)) for i, f in enumerate(notes)]
    tracks.append((tone(155.56, 1.2, 2.5, ((1, 0.7),)), n(0.5)))
    return mix(*tracks)


def click():
    return tone(1400, 0.05, 70, ((1, 1.0), (2.7, 0.3)))


def achievement():
    notes = [659.25, 783.99, 987.77, 1318.5]
    tracks = [(tone(f, 0.7, 4.5), n(0.08 * i)) for i, f in enumerate(notes)]
    tracks.append((tone(2637.0, 0.5, 6, ((1, 0.3),)), n(0.32)))
    return mix(*tracks)


def kill():
    hit = sweep(900, 300, 0.18, decay=14)
    return mix((hit, 0), (tone(1046.5, 0.35, 8), n(0.07)), (tone(1568, 0.3, 9), n(0.12)))


def wave_sfx():
    return mix((tone(440, 0.4, 5, ((1, 1), (2, 0.4))), 0), (tone(659.25, 0.45, 5), n(0.12)))


def music():
    """A driving but unobtrusive 24 s synthwave loop in A minor, 100 BPM."""
    bpm = 100
    beat = 60 / bpm
    bar = 4 * beat
    chords = [  # Am, F, C, G (root, third, fifth)
        (110.0, 130.81, 164.81),
        (87.31, 110.0, 130.81),
        (130.81, 164.81, 196.0),
        (98.0, 123.47, 146.83),
    ]
    arp = [0, 1, 2, 1, 2, 1, 0, 2]
    loops = 2
    total = n(bar * 4 * loops)
    out = [0.0] * total
    for rep in range(loops):
        for b, chord in enumerate(chords):
            start = n((rep * 4 + b) * bar)
            # Pad.
            for k in range(n(bar)):
                t = k / RATE
                env = min(1.0, t / 0.4, (bar - t) / 0.4)
                pad = sum(math.sin(2 * math.pi * f * 2 * t) + 0.3 * math.sin(2 * math.pi * f * 2.006 * t) for f in chord)
                out[start + k] += 0.035 * env * pad
            # Pulsing bass, eighth notes.
            for step in range(8):
                note = tone(chord[0] / 2, beat * 0.45, 6, ((1, 1.0), (2, 0.5), (3, 0.2)), attack=0.005)
                off = start + n(step * beat / 2)
                for k, s in enumerate(note):
                    if off + k < total:
                        out[off + k] += 0.14 * s
            # Sparkly arpeggio, sixteenths an octave up.
            for step in range(16):
                f = chord[arp[step % 8]] * 4
                note = tone(f, beat * 0.3, 14, ((1, 1.0), (2, 0.15)))
                off = start + n(step * beat / 4)
                for k, s in enumerate(note):
                    if off + k < total:
                        out[off + k] += 0.05 * s
            # Soft kick on each beat.
            for bt in range(4):
                kick = sweep(120, 45, 0.18, decay=18)
                off = start + n(bt * beat)
                for k, s in enumerate(kick):
                    if off + k < total:
                        out[off + k] += 0.22 * s
    return out


if __name__ == '__main__':
    write('eat', eat(), 0.35)
    write('grow', grow(), 0.4)
    write('boost', boost(), 0.5)
    write('crash', crash(), 0.75)
    write('gameOver', game_over(), 0.6)
    write('click', click(), 0.35)
    write('achievement', achievement(), 0.55)
    write('kill', kill(), 0.6)
    write('wave', wave_sfx(), 0.5)
    wav = write('music_loop', music(), 0.38)
    if shutil.which('afconvert'):
        m4a = wav[:-4] + '.m4a'
        subprocess.run(['afconvert', '-f', 'm4af', '-d', 'aac', '-b', '64000', wav, m4a], check=True)
        os.remove(wav)
    print('Sounds written to', os.path.abspath(OUT))
