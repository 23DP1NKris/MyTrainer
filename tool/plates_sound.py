# Makes assets/sounds/plates.wav: python tool/plates_sound.py
# The times are when the plates land in the 1.2 s animation of BarbellPainter.
import math, random, struct, wave

R = 44100
N = int(R * 1.75)
random.seed(7)
# How a free steel disc rings: its tones are not multiples of the lowest one,
# which is what the ear takes for metal.
MODES = [(1, .55), (1.73, .8), (2.33, 1), (3.91, .85), (4.11, .7), (6.3, .6), (6.71, .5),
         (8.6, .38), (9.4, .3), (11.8, .2)]


def hit(b, t, f, vol, ring):
    s = int(t * R)
    for ratio, a in MODES:
        # Real discs are never quite round, so each tone is a close pair that beats.
        for part in (1, 1.004 + random.random() * .004):
            hz = f * ratio * part
            if hz > 15000:
                continue
            d = ring / (1 + (hz / 3200) ** 1.2)
            ph = random.random() * 6.28
            for i in range(min(N - s, int(R * d * 7))):
                b[s + i] += vol * a * .5 * math.exp(-i / R / d) * math.sin(6.2832 * hz * i / R + ph)
    # The contact itself: a very short bright scrape and a low knock.
    last = 0
    for i in range(int(R * .012)):
        n = random.random() * 2 - 1
        b[s + i] += vol * 2.2 * (n - last) * math.exp(-i / R / .0016)
        last = n
    for i in range(int(R * .08)):
        b[s + i] += vol * .9 * math.exp(-i / R / .018) * math.sin(6.2832 * 150 * i / R)


out = [0.0] * N
hits = [(.377, 520, 1, .34), (.595, 640, .85, .3), (.812, 830, .7, .32)]
for k, (t, f, v, ring) in enumerate(hits):
    b = [0.0] * N
    hit(b, t, f, v, ring)
    hit(b, t + .026 + .006 * k, f * 1.03, v * .3, ring * .6)  # it rattles once against the last one
    # The next plate presses on this one and mutes most of its ring.
    end = int(hits[k + 1][0] * R) if k < 2 else N
    for i in range(N):
        out[i] += b[i] * (1 if i < end else .25 + .75 * math.exp(-(i - end) / R / .02))
for i in range(int(R * .15)):
    out[N - 1 - i] *= i / (R * .15)
# Soften the peaks a little instead of making everything quieter.
m = max(map(abs, out))
out = [math.tanh(1.8 * x / m) / math.tanh(1.8) for x in out]
with wave.open('assets/sounds/plates.wav', 'wb') as w:
    w.setnchannels(1)
    w.setsampwidth(2)
    w.setframerate(R)
    w.writeframes(b''.join(struct.pack('<h', int(x * .36 * 32767)) for x in out))
