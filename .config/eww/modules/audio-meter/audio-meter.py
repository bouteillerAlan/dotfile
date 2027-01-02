#!/usr/bin/env python3
"""Stream stereo peak, RMS, and held peak levels as JSON for Eww."""

import array
import json
import math
import os
import select
import signal
import subprocess
import sys
import time

FRAME_INTERVAL = 0.025
RMS_TIME_CONSTANT = 0.3
PEAK_HOLD_SECONDS = 2.0
PEAK_FALL_PERCENT_PER_SECOND = 40.0  # 24 dB/s on the 60 dB scale.
SILENCE = dict(peak=0, rms=0, hold=0)


def level_percent(amplitude):
    """Map a linear amplitude to 0–100% over the -60 to 0 dBFS range."""
    dbfs = 20 * math.log10(max(amplitude, 1e-9))
    return 100 * max(0, min(1, (dbfs + 60) / 60))


class ChannelMeter:
    """Track instantaneous peak, smoothed RMS, and a falling peak marker."""

    def __init__(self, now):
        self.last_update = now
        self.hold_until = now
        self.held_peak = 0.0
        self.mean_square = 0.0
        self.peak_sample = 0
        self.square_sum = 0
        self.sample_count = 0

    def add(self, samples):
        """Accumulate signed 16-bit samples for the next update."""
        self.peak_sample = max(self.peak_sample, max(map(abs, samples)))
        self.square_sum += sum(sample * sample for sample in samples)
        self.sample_count += len(samples)

    def read(self, now):
        """Return the latest levels and reset the frame's sample totals."""
        peak = level_percent(self.peak_sample / 32768)
        frame_mean_square = self.square_sum / (self.sample_count * 32768**2) if self.sample_count else 0
        weight = 1 - math.exp(-(now - self.last_update) / RMS_TIME_CONSTANT)
        self.mean_square += weight * (frame_mean_square - self.mean_square)

        fall_time = max(0, now - max(self.hold_until, self.last_update))
        self.held_peak = max(0, self.held_peak - fall_time * PEAK_FALL_PERCENT_PER_SECOND)
        if peak >= self.held_peak:
            self.held_peak = peak
            self.hold_until = now + PEAK_HOLD_SECONDS

        self.last_update = now
        self.peak_sample = self.square_sum = self.sample_count = 0
        return dict(peak=peak, rms=level_percent(math.sqrt(self.mean_square)), hold=self.held_peak)


def emit(left, right):
    """Print one JSON update with the left and right meter readings."""
    print(json.dumps(dict(left=left, right=right), separators=(",", ":")), flush=True)


def stop(signum, frame):
    """Exit on termination so the capture process is cleaned up."""
    raise SystemExit(0)


def main():
    """Display stereo levels at 40 Hz over a -60 to 0 dBFS range."""
    signal.signal(signal.SIGTERM, stop)
    emit(SILENCE, SILENCE)
    while True:
        capture = subprocess.Popen(
            ["parec", "--device=@DEFAULT_MONITOR@", "--format=s16le", "--rate=24000",
             "--channels=2", "--channel-map=front-left,front-right",
             "--latency-msec=10", "--process-time-msec=10"],
            stdout=subprocess.PIPE, stderr=subprocess.DEVNULL,
        )
        now = time.monotonic()
        left, right = ChannelMeter(now), ChannelMeter(now)
        pending = b""
        deadline = now + FRAME_INTERVAL
        try:
            while True:
                readable, _, _ = select.select(
                    [capture.stdout], [], [], max(0, deadline - time.monotonic())
                )
                if readable:
                    chunk = os.read(capture.stdout.fileno(), 65536)
                    if not chunk:
                        break
                    pending += chunk
                    size = len(pending) // 4 * 4
                    if size:
                        samples = array.array("h", pending[:size])
                        pending = pending[size:]
                        if sys.byteorder != "little":
                            samples.byteswap()
                        left.add(samples[::2])
                        right.add(samples[1::2])
                now = time.monotonic()
                if now >= deadline:
                    emit(left.read(now), right.read(now))
                    deadline += FRAME_INTERVAL
                    if deadline <= now:
                        deadline = now + FRAME_INTERVAL
        finally:
            capture.terminate()
            capture.wait()
            capture.stdout.close()
        emit(SILENCE, SILENCE)
        time.sleep(2)


if __name__ == "__main__":
    try:
        main()
    except (BrokenPipeError, KeyboardInterrupt):
        pass
