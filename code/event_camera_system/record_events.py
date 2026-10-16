import argparse
import signal
import sys
import time

from metavision_hal import DeviceDiscovery

# Recording flag
running = True

# Flag switch
def handle_stop(signum, frame):
    global running
    running = False

# HH:MM:SS
def format_elapsed(seconds: float) -> str:
    total = int(seconds)
    h = total // 3600
    m = (total % 3600) // 60
    s = total % 60
    return f"{h:02d}:{m:02d}:{s:02d}"


def main():
    parser = argparse.ArgumentParser(description="Headless RAW recorder")
    parser.add_argument("-o", "--output", required=True, help="Output RAW file")
    parser.add_argument(
        "-d",
        "--duration",
        type=float,
        default=0.0,
        help="Recording duration in seconds (0 = until Ctrl+C)",
    )
    args = parser.parse_args()

    signal.signal(signal.SIGINT, handle_stop)
    signal.signal(signal.SIGTERM, handle_stop)

    # Open the first available event camera
    # Note to self: Need to specify when multiplecameras are connected
    device = DeviceDiscovery.open("")
    
    # Device Check
    if device is None:
        print("Could not open event camera.", file=sys.stderr)
        sys.exit(1)

    i_eventsstream = device.get_i_events_stream()
    if i_eventsstream is None:
        print("Could not access events stream.", file=sys.stderr)
        sys.exit(1)

    i_eventsstreamdecoder = device.get_i_events_stream_decoder()
    if i_eventsstreamdecoder is None:
        print("Could not access events stream decoder.", file=sys.stderr)
        sys.exit(1)

    i_cddecoder = device.get_i_event_cd_decoder()
    if i_cddecoder is None:
        print("Could not access CD decoder.", file=sys.stderr)
        sys.exit(1)

    total_events = 0
    window_events = 0
    window_start = time.time()
    current_rate_eps = 0.0

    def count_cd_events(event_buffer):
        nonlocal total_events, window_events
        n = len(event_buffer)
        total_events += n
        window_events += n

    i_cddecoder.add_event_buffer_callback(count_cd_events)


    
    # Start logging raw data to the specified output file
    ok = i_eventsstream.log_raw_data(args.output)
    if ok is False:
        print(f"Could not start logging to {args.output}", file=sys.stderr)
        sys.exit(1)

    i_eventsstream.start()

    print(f"Recording to {args.output}")
    print(
        f"Target duration: {args.duration:.1f} s"
        if args.duration > 0
        else "To stop recording: Ctrl+C"
    )

    start_time = time.time()
    last_printed_sec = -1

    try:
        while running:
            elapsed = time.time() - start_time
            if args.duration > 0 and elapsed >= args.duration:
                break

            ret = i_eventsstream.poll_buffer()
            if ret < 0:
                print("\nStream ended or returned an error.", file=sys.stderr)
                break
            elif ret > 0:
                raw_data = i_eventsstream.get_latest_raw_data()
                if raw_data is not None:
                    i_eventsstreamdecoder.decode(raw_data)

            now = time.time()
            dt = now - window_start
            if dt >= 1.0:
                current_rate_eps = window_events / dt
                window_events = 0
                window_start = now

            whole_sec = int(elapsed)
            if whole_sec != last_printed_sec:
                if args.duration > 0:
                    print(
                        f"\rElapsed: {format_elapsed(elapsed)} / {format_elapsed(args.duration)}"
                        f" | Event Rate: {current_rate_eps:,.0f} ev/s"
                        f" | Total Events: {total_events:,}",
                        end="",
                        flush=True,
                    )
                else:
                    print(
                        f"\rElapsed: {format_elapsed(elapsed)}"
                        f" | Event Rate: {current_rate_eps:,.0f} ev/s"
                        f" | Total Events: {total_events:,}",
                        end="",
                        flush=True,
                    )
                last_printed_sec = whole_sec

    finally:
        print("\nStopping recording...")
        try:
            i_eventsstream.stop_log_raw_data()
        finally:
            i_eventsstream.stop()

        total = time.time() - start_time
        print(f"Recording duration: {format_elapsed(total)}")
        print(f"Total events: {total_events:,}")
        print(f"Saved to: {args.output}")


if __name__ == "__main__":
    main()