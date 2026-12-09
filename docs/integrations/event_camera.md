# Event Camera

## Overview

An event-based vision system was integrated into the BlueBoat to support visual data collection during autonomous field operations.

The system consists of a Prophesee EVK4 event camera connected to an NVIDIA Jetson Orin Nano, which handles event acquisition and recording. Both devices are installed within a custom enclosure attached to the BlueBoat.

Unlike conventional cameras that capture images at fixed intervals, event cameras asynchronously detect changes in pixel brightness. Each event contains its pixel coordinates, timestamp, and polarity, indicating an increase or decrease in brightness.

The system provides an additional sensing modality for investigating underwater environments, particularly applications involving motion, suspended particles, and challenging visual conditions.

![Event camera assembly](../assets/event_camera/camera-assembly.jpg)

*Figure 1: Event camera system integrated with the BlueBoat.*

## Hardware Components

| Component | Description |
|---|---|
| Event camera | Prophesee EVK4 |
| Processing unit | NVIDIA Jetson Orin Nano |
| Operating system | Ubuntu 24.04 |
| Camera interface | USB |
| Vehicle communication | Ethernet |
| Enclosure | Custom PETG housing |
| Sealing | O-rings and Blue Robotics cable penetrators |
| Power | BlueBoat power distribution system |

The Jetson operates independently of the Raspberry Pi running BlueOS, allowing event acquisition and processing without relying on the vehicle's primary navigation computer.

## Mechanical Integration

### Camera Housing

A custom enclosure was designed to accommodate the event camera and Jetson Orin Nano.

The housing incorporates off-the-shelf Blue Robotics components and custom 3D-printed PETG parts.

The main components include:

- 3D-printed enclosure body and lid.
- Camera mounting bracket.
- O-ring seals between the enclosure components.
- Blue Robotics flange components.
- Cable penetrators for power and Ethernet connections.

![Camera housing CAD](../assets/event_camera/camera-housing-cad.png)

*Figure 2: CAD assembly of the event camera enclosure.*

### Sealing Considerations

The enclosure uses a spliced O-ring between the body and lid, with additional O-rings at the camera mounting interface.

Prototype submersion tests demonstrated that the housing provided some resistance to water ingress. However, prolonged submersion resulted in slow leakage, primarily associated with the 3D-printed components and imperfect O-ring sealing surfaces.

:::{warning}
The current housing is a prototype and should **not be considered waterproof or pressure-rated**.

It was considered suitable for the intended BlueBoat mounting arrangement, where prolonged or deep submersion was not expected. Reproductions should undergo appropriate leak testing before electronics are installed and before field deployment.

For applications requiring continuous underwater operation, a properly sealed and pressure-rated enclosure is recommended.
:::

![Camera enclosure](../assets/event_camera/camera-housing.jpg)

*Figure 3: Physical implementation of the camera enclosure.*

## Electrical and Communication Integration

The event camera connects directly to the Jetson through USB.

The Jetson is connected to the BlueBoat's onboard Raspberry Pi through Ethernet, allowing remote access and data management.

The system follows this general arrangement:

```text
         BlueBoat
             |
      Raspberry Pi
         (BlueOS)
             |
          Ethernet
             |
     Jetson Orin Nano
       (Ubuntu 24.04)
             |
            USB
             |
     Prophesee EVK4
```

The Jetson receives power through the BlueBoat's power distribution system using the appropriate regulated supply.

Power and Ethernet cables are routed from the camera enclosure into the vehicle's starboard hull.

### Network Configuration

The Ethernet connection allows the Jetson to be accessed using Secure Shell (SSH).

Once both devices are configured on the same network, verify their IP addresses.

On the Jetson:

```bash
ip addr
```

From the Raspberry Pi or another device with network access:

```bash
ping <jetson-ip>
```

Connect through SSH:

```bash
ssh <username>@<jetson-ip>
```

Replace the placeholders with the configured Jetson credentials and address.

> **Note:** A static IP address or predictable network configuration is recommended for field operation to avoid changes in the Jetson's address between deployments.

## Software Environment

The event acquisition system runs on an NVIDIA Jetson Orin Nano with Ubuntu 24.04 and JetPack R36.4.7.

The primary software components are:

| Software | Purpose |
|---|---|
| Ubuntu 24.04 | Operating system |
| NVIDIA JetPack | Jetson platform support |
| Prophesee OpenEB / Metavision SDK | Event-camera access and acquisition |
| Python | Custom recording and processing scripts |
| ROS 2 Jazzy | Optional robotics integration |

The camera can be operated directly through the installed Metavision environment. A ROS 2 Jazzy container was also configured for additional robotics integration, although basic event acquisition does not require ROS 2.

### Metavision Installation

Install a version of the Prophesee Metavision SDK or OpenEB compatible with the selected Jetson environment.

Refer to the official documentation for installation requirements:

[Prophesee Metavision Documentation](https://docs.prophesee.ai/)

Installation procedures depend on the SDK release, operating system, Python version, and hardware architecture.

> **Important:** Use a compatible SDK configuration for the Jetson's ARM64 architecture. Do not assume that installation packages intended for x86-64 Ubuntu are compatible.

### Verify Camera Detection

Connect the EVK4 to the Jetson and inspect connected USB devices:

```bash
lsusb
```

Check recent USB-related system messages if the camera is not detected:

```bash
dmesg | tail -n 30
```

Once the Metavision environment has been configured, launch:

```bash
metavision_viewer
```

The viewer should open the camera stream and display events generated by changes within the field of view.

Move an object in front of the camera or change the observed scene to confirm that the sensor is responding.

## Event Acquisition

The EVK4 produces an asynchronous stream of brightness-change events rather than conventional image frames.

Each event is represented by:

\[
e_i = (x_i, y_i, t_i, p_i)
\]

where:

- \(x_i\) is the horizontal pixel coordinate.
- \(y_i\) is the vertical pixel coordinate.
- \(t_i\) is the event timestamp.
- \(p_i\) is the event polarity, indicating a positive or negative brightness change.

In other words, each event identifies where and when a brightness change occurred and whether the brightness increased or decreased.

The EVK4 used in this project has a sensor resolution of 1280 × 720 pixels.

The resulting data can be recorded directly for subsequent processing without converting the event stream into conventional image frames.

### Recording Events

Event recordings are handled through a custom Python acquisition script based on Prophesee's OpenEB interface.

The recording setup stores event streams in RAW format, preserving the events for subsequent processing.

The recording script can be executed directly on the Jetson or through the project's host-side recording workflow.

The implementation and execution commands are documented in [Camera Scripts](../mission_scripts/camera_scripts.md).

### Recording Verification

After capturing a short test sequence:

1. Confirm that the output file was created.
2. Verify that the recorded file contains data.
3. Open the file using a compatible Metavision tool.
4. Inspect the event activity to confirm that the expected scene was captured.
5. Verify that sufficient storage is available for the planned mission.

Event recording size depends on the event rate and recording duration. Environments with substantial motion or brightness fluctuations may generate significantly more data.

## Field Operation

During BlueBoat missions, the Jetson records event-camera data independently of the primary navigation controller.

The camera is initialized before data collection and can record continuously throughout vehicle operation.

A typical recording procedure is:

1. Power the Jetson and confirm that it has completed startup.
2. Verify network connectivity.
3. Confirm that the event camera is detected.
4. Check available storage.
5. Start the acquisition script.
6. Verify that the recording process is active.
7. Conduct the planned BlueBoat mission.
8. Stop the recording process after the mission.
9. Verify and retrieve the recorded data.

> **Note:** Event-camera recordings and navigation logs are collected by separate systems. Their timestamps must be aligned during postprocessing if the events are to be associated with vehicle position or other measurements.

## Data Storage and Retrieval

Event recordings are stored locally on the Jetson.

After a mission, the files can be transferred to another computer for inspection, processing, or archiving.

For example, using `scp` from a computer with network access:

```bash
scp <username>@<jetson-ip>:/path/to/recording.raw .
```

For transferring a recording directory:

```bash
scp -r <username>@<jetson-ip>:/path/to/recordings/ .
```

Keep the original RAW files when performing any subsequent event filtering, visualization, or format conversion.

## Pre-Deployment Checks

Before operating the event camera in the field:

1. Inspect the enclosure for cracks or damage.
2. Check O-rings and sealing surfaces.
3. Verify cable penetrators and electrical connections.
4. Confirm that the Jetson receives stable power.
5. Check Ethernet connectivity.
6. Verify that the EVK4 is detected.
7. Test event acquisition using `metavision_viewer`.
8. Perform a short test recording.
9. Check available storage.
10. Confirm that the enclosure is securely mounted to the BlueBoat.

## Maintenance and Limitations

### Enclosure Maintenance

Inspect the enclosure after each deployment, particularly around:

- O-ring contact surfaces.
- Cable penetrators.
- 3D-printed joints.
- Camera mounting interfaces.
- Areas where moisture may accumulate.

If moisture is detected inside the enclosure, disconnect power and inspect the sealing arrangement before further operation.

### Thermal Management

The Jetson generates heat during operation. When installed inside a sealed enclosure, heat dissipation may be restricted.

Monitor device temperature during extended recording sessions and ensure that the selected enclosure and cooling configuration are suitable for the expected operating conditions.

### Event Camera Limitations

Event cameras respond to brightness changes rather than absolute image intensity.

Consequently:

- Stationary scenes may generate very few events.
- Rapid lighting variations can produce substantial event activity.
- Water reflections and suspended particles can influence the observed event stream.
- Poor illumination or insufficient scene contrast may reduce useful event activity.

These characteristics should be considered when evaluating the recorded data.

## Related Documentation

- [System Overview](system_overview.md)
- [Camera Scripts](../mission_scripts/camera_scripts.md)
- [Mission Planning](../operation/mission_planning.md)
- [Field Deployment](../operation/deployment.md)
- [Troubleshooting](../troubleshooting.md)

## References

- [Prophesee Metavision Documentation](https://docs.prophesee.ai/)
- [Prophesee OpenEB](https://github.com/prophesee-ai/openeb)
- [NVIDIA Jetson Documentation](https://docs.nvidia.com/jetson/)
- [Blue Robotics Documentation](https://bluerobotics.com/learn/)