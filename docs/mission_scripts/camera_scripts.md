# Event Camera Scripts

## Overview

The event camera scripts provide an interface for recording asynchronous event data from the Prophesee EVK4 camera connected to the NVIDIA Jetson Orin Nano.

The acquisition system operates independently of the BlueBoat's ArduPilot navigation controller. Recordings are stored locally on the Jetson and can be retrieved after field deployment.

The implementation uses Prophesee's OpenEB/Metavision software environment and a custom Python recording script.

For hardware installation and software prerequisites, refer to [Event Camera Integration](../integrations/event_camera.md).

## Recording Architecture

The camera acquisition workflow consists of two main components:

| Script | Purpose |
|---|---|
| `record_events.py` | Interfaces with the event camera and records event data. |
| `record_events.sh` | Provides a shell-based entry point for launching the recording workflow. |

The recording architecture follows this arrangement:

```text
       Prophesee EVK4
              |
             USB
              |
       Jetson Orin Nano
              |
       record_events.py
              |
       RAW Event Recording
              |
        Local Storage
```

The Jetson communicates with the BlueBoat's Raspberry Pi through Ethernet, allowing the acquisition system to be accessed remotely.

## Software Requirements

The scripts require a configured Jetson environment with the appropriate Prophesee software dependencies.

The current platform uses:

- NVIDIA Jetson Orin Nano
- Ubuntu 24.04
- JetPack R36.4.7
- Prophesee OpenEB / Metavision SDK
- Python 3

The SDK version and Python environment must be compatible with the Jetson's ARM64 architecture.

Before using the recording scripts, verify that the camera can be accessed through:

```bash
metavision_viewer
```

If the camera does not appear in the viewer, resolve the hardware or SDK issue before attempting a recording.

## Python Recording Script

The `record_events.py` script is responsible for acquiring events from the EVK4 and saving them for subsequent processing.

The intended workflow is:

1. Initialize the camera through the Metavision interface.
2. Begin event acquisition.
3. Write the acquired event stream to the configured output file.
4. Continue recording until the configured stopping condition is reached.
5. Release the camera and finalize the recording.

### Running the Script

From the directory containing the recording script, activate the appropriate Python environment and execute:

```bash
python3 record_events.py
```

This assumes that the script is configured to run without required command-line arguments. If the repository version requires an output path, recording duration, or other options, supply them according to the script's argument definitions.

### Recording Format

The acquisition workflow uses Prophesee's RAW event recording format.

RAW files preserve the sensor's event stream for subsequent decoding and processing with compatible Metavision tools.

The recording can later be used for:

- Event-stream visualization.
- Event filtering and preprocessing.
- Motion analysis.
- Dataset generation.
- Development and evaluation of event-based perception algorithms.

Retaining the original RAW files is recommended when generating processed datasets.

## Shell Recording Script

The `record_events.sh` script provides a convenient entry point for the recording workflow.

This avoids manually entering the Python acquisition command and any associated environment configuration each time a recording is started.

### Running the Script

From the script's directory:

```bash
bash record_events.sh
```

Alternatively, if the script has executable permissions and a valid interpreter declaration:

```bash
chmod +x record_events.sh
./record_events.sh
```

The exact recording behavior depends on the commands and configuration contained in the shell script.

## Remote Operation

The Jetson can be accessed from the Raspberry Pi or another computer connected to the BlueBoat's onboard network.

### Connecting to the Jetson

Establish an SSH connection:

```bash
ssh <username>@<jetson-ip>
```

After connecting, navigate to the recording-script directory and execute the appropriate acquisition script.

For example:

```bash
cd /path/to/camera-scripts
bash record_events.sh
```

Replace the example path with the actual script location.

### Checking the Recording Process

To inspect running recording processes:

```bash
pgrep -af record_events
```

If the process has been launched in an interactive terminal, its output can also be monitored directly.

A running process does not necessarily guarantee that event data is being written successfully. Verify the output file during initial testing.

## Recording Management

### Storage

Event recordings are stored locally on the Jetson.

Before beginning a mission, check available storage:

```bash
df -h
```

Event-camera data rates depend on scene activity, camera settings, and recording duration.

High event rates can generate large recording files, particularly in environments with rapid motion or significant brightness changes.

### Retrieving Recordings

Recorded files can be transferred from the Jetson using `scp`.

From a computer with network access:

```bash
scp <username>@<jetson-ip>:/path/to/recording.raw .
```

To transfer an entire recording directory:

```bash
scp -r <username>@<jetson-ip>:/path/to/recordings/ .
```

Verify that the transfer completed successfully before deleting any files from the Jetson.

### Verifying a Recording

After acquisition:

1. Confirm that the expected output file exists.
2. Check that its size is greater than zero.
3. Open the recording using a compatible Metavision application.
4. Verify that event activity is present during the expected recording interval.
5. Confirm that the recorded duration corresponds to the intended acquisition period.

For example, a RAW recording can be inspected using:

```bash
metavision_viewer -i recording.raw
```

## Integration with Autonomous Missions

The camera recording system operates separately from the Lua mission controller responsible for navigation and winch deployment.

The intended field workflow is:

1. Power the Jetson and initialize the camera.
2. Establish communication with the Jetson.
3. Start event acquisition.
4. Begin the BlueBoat's autonomous navigation mission.
5. Continue recording during vehicle operation.
6. Stop acquisition after the mission.
7. Retrieve and verify the recorded files.

This arrangement allows the event camera to collect data continuously while the vehicle navigates between sampling locations.

### Timestamp Considerations

The event camera and ArduPilot maintain separate time references.

When associating recorded events with navigation data, account for differences between event timestamps and the vehicle's system clock.

Recording start times, mission timestamps, and any clock synchronization information should be retained for subsequent analysis.

> **Note:** Starting camera acquisition and vehicle navigation at approximately the same time does not guarantee timestamp synchronization.

## Pre-Deployment Verification

Before a field mission:

1. Confirm the Jetson is powered and accessible.
2. Verify the EVK4 USB connection.
3. Confirm that Metavision can access the camera.
4. Check available storage.
5. Run a short test recording.
6. Verify the recorded RAW file.
7. Confirm that the intended recording script can be launched remotely.
8. Ensure that the camera enclosure and cables are secured.

## Troubleshooting

| Issue | Possible Cause |
|---|---|
| Camera cannot be opened | USB connection, permissions, or another process accessing the device |
| Python script fails to start | Missing dependencies or incorrect Python environment |
| Recording file is empty | Acquisition failure or insufficient event activity |
| Recording stops unexpectedly | Power interruption, storage exhaustion, or process termination |
| SSH connection fails | Network configuration or Jetson availability |
| RAW file cannot be opened | Incomplete recording or incompatible software version |

Refer to [Troubleshooting](../troubleshooting.md) for additional diagnostic procedures.

## Related Documentation

- [Event Camera Integration](../integrations/event_camera.md)
- [Mission Controller](mission_controller.md)
- [Mission Planning](../operation/mission_planning.md)
- [Field Deployment](../operation/deployment.md)
- [Troubleshooting](../troubleshooting.md)

## References

- [Prophesee OpenEB](https://github.com/prophesee-ai/openeb)
- [Metavision Documentation](https://docs.prophesee.ai/)
- [NVIDIA Jetson Documentation](https://docs.nvidia.com/jetson/)