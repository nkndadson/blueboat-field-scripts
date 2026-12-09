# Acoustic Sensing

## Overview

A side-scan sonar system was integrated into the BlueBoat to collect acoustic imagery of the surrounding underwater environment during autonomous field operations.

The system consists of Cerulean Omniscan 450 side-scan sonars mounted on the port and starboard sides of the vehicle. The sensors provide complementary environmental information alongside the water-quality sonde and event camera.

Unlike optical imaging, side-scan sonar uses acoustic reflections to observe underwater features, making it particularly useful in environments where suspended particles, turbidity, and limited visibility restrict conventional cameras.

![Side-scan sonar installation](../assets/acoustics/sonar-installation.jpg)

*Figure 1: Cerulean Omniscan 450 side-scan sonar installation on the BlueBoat.*

## Hardware Components

| Component | Description |
|---|---|
| Side-scan sonar | Cerulean Omniscan 450 |
| Configuration | Port and starboard |
| Vehicle platform | Blue Robotics BlueBoat |
| Onboard computer | Raspberry Pi running BlueOS |
| Navigation | ArduPilot GPS and heading information |
| Data acquisition | Sonar acquisition and visualization software |

The sonar units are installed externally and connected to the vehicle's onboard electronics.

## Mechanical Integration

The sonar units are mounted on opposite sides of the BlueBoat to provide acoustic coverage on both sides of the vehicle.

The port and starboard arrangement allows the system to observe underwater terrain as the vehicle travels along a planned survey path.

![Sonar mounting arrangement](../assets/acoustics/sonar-mounting.jpg)

*Figure 2: Port and starboard sonar mounting configuration.*

### Mounting Considerations

When installing the sonar units:

1. Secure both sensors to the vehicle structure.
2. Ensure that their acoustic fields of view are not obstructed by the hull or other payloads.
3. Position the sensors to minimize interference from propulsion components.
4. Route cables to avoid contact with moving components.
5. Verify that the mounting arrangement remains rigid during operation.

The position and orientation of the transducers should be considered when interpreting the resulting acoustic images.

## Electrical and Communication Integration

The sonar system is integrated with the BlueBoat's onboard power and computing infrastructure.

The Raspberry Pi running BlueOS provides the primary onboard computing environment, while the sonar acquisition software handles acoustic data collection and visualization.

The general integration is illustrated below.

```text
              BlueBoat
                  |
          Power Distribution
                  |
           Sonar System
            /        \
        Port        Starboard
        Sonar         Sonar
            \        /
        Data Acquisition
                  |
             Raspberry Pi
               (BlueOS)
                  |
         Ground Control Station
```

The exact power and communication connections depend on the sonar hardware configuration and should follow the manufacturer's requirements.

### Power Configuration

The sonar system receives power through the BlueBoat's onboard electrical distribution system.

Before operation:

- Verify that the supply voltage is compatible with the sonar hardware.
- Confirm that the associated power circuit is enabled.
- Check that electrical connections are secure.
- Inspect cable penetrators and connectors for potential water ingress.

### Communication

The sonar acquisition system must be accessible from the onboard computer or ground control station.

Verify that the sonar devices are detected and that both port and starboard channels are available before beginning a mission.

Consult the manufacturer's documentation for the required communication interface, network configuration, and software setup.

## Acoustic Data Acquisition

Side-scan sonar transmits acoustic pulses into the surrounding water and records the returning echoes.

The measured reflections provide information about the location and acoustic reflectivity of underwater surfaces and objects.

As the BlueBoat moves, successive acoustic measurements are combined to form a two-dimensional representation of the surrounding underwater environment.

### Port and Starboard Channels

The two sonar channels provide coverage on opposite sides of the vehicle.

| Channel | Coverage |
|---|---|
| Port | Underwater environment to the left of the vehicle |
| Starboard | Underwater environment to the right of the vehicle |

The combined observations allow underwater features to be examined along the vehicle's survey path.

### Navigation Information

Position and heading information from the BlueBoat can be used to associate acoustic measurements with their corresponding locations.

This enables sonar observations to be interpreted alongside the vehicle's navigation data.

Accurate geographic association depends on the synchronization and configuration of the navigation and sonar acquisition systems.

## Data Recording

During field deployments, acoustic data is collected alongside the other onboard sensor measurements.

The current workflow supports recording sonar data through the onboard Raspberry Pi and the ground control station.

### Recording Procedure

1. Power the BlueBoat and sonar system.
2. Establish communication with the sonar devices.
3. Open the configured sonar acquisition software.
4. Verify that both sonar channels are responding.
5. Confirm the recording destination and available storage.
6. Begin recording before starting the survey.
7. Execute the planned navigation mission.
8. Stop recording after the mission.
9. Verify that the acquired data has been saved successfully.

> **Note:** The sonar operates independently of the winch deployment sequence and can collect data continuously as the BlueBoat navigates between sampling locations.

## Field Operation

Side-scan sonar is particularly suited to surveys in which the vehicle moves along a continuous path.

The BlueBoat can execute predefined waypoint missions to collect acoustic measurements over selected regions.

A lawnmower survey pattern is useful for obtaining systematic coverage of an area.

![Sonar survey path](../assets/acoustics/sonar-survey-path.png)

*Figure 3: Example navigation path used for acoustic data collection.*

### Survey Considerations

The quality and coverage of the recorded data depend on several factors:

- **Vehicle speed:** Affects the spacing between successive acoustic measurements.
- **Sonar range:** Determines the lateral extent of the surveyed area.
- **Water depth:** Influences the geometry of the acoustic observations.
- **Vehicle heading:** Affects the spatial alignment of successive measurements.
- **Environmental conditions:** Waves, bottom composition, and suspended material can influence data quality.

Maintaining relatively consistent speed and heading during survey passes can improve the continuity of the resulting imagery.

## Acoustic Data Visualization

Recorded sonar measurements can be visualized as acoustic images showing differences in the reflectivity and texture of underwater surfaces.

Strong reflections may indicate objects or surfaces with high acoustic contrast, while weaker reflections may correspond to different materials, geometries, or acoustic shadows.

An example acquired during field testing at False River, Louisiana, is shown below.

![Side-scan sonar imagery](../assets/acoustics/sonar-example.png)

*Figure 4: Example side-scan sonar imagery collected during field deployment at False River.*

The recorded imagery demonstrated variations in lakebed texture and several elongated features that may correspond to submerged objects.

Interpretation of these features requires consideration of acoustic shadows, surface geometry, and the limitations of the available resolution.

> **Note:** Acoustic intensity does not directly identify an object's material or composition. Feature identification may require additional observations or independent verification.

## Pre-Deployment Checks

Before beginning an acoustic survey:

1. Inspect the sonar mounting brackets and fasteners.
2. Verify that the transducers are unobstructed.
3. Check the electrical connections and cable routing.
4. Confirm that both sonar units receive power.
5. Verify communication with the acquisition software.
6. Check the sonar range and acquisition settings.
7. Confirm that recording is enabled.
8. Verify available storage.
9. Perform a short test recording and inspect the resulting data.

## Maintenance and Limitations

### Maintenance

After field deployment:

- Inspect the sonar housings for damage.
- Remove accumulated debris or biological material according to the manufacturer's recommendations.
- Check mounting brackets and electrical connections.
- Inspect cable penetrators for signs of water ingress.
- Verify that both channels remain operational.

### Limitations

Although acoustic imaging is less affected by optical turbidity than conventional cameras, side-scan sonar has its own limitations.

- Acoustic shadows may obscure features behind objects.
- Small objects may be difficult to distinguish from background clutter.
- Image quality depends on range, bottom geometry, and acoustic reflectivity.
- Vehicle motion can introduce geometric distortions.
- Side-scan imagery does not directly provide a complete three-dimensional reconstruction of the underwater environment.

These limitations should be considered when interpreting acoustic images or combining sonar measurements with other sensor data.

## Related Documentation

- [System Overview](system_overview.md)
- [Mission Planning](../operation/mission_planning.md)
- [Field Deployment](../operation/deployment.md)
- [Troubleshooting](../troubleshooting.md)

## References

- [Cerulean Sonar](https://ceruleansonar.com/)
- [Blue Robotics](https://bluerobotics.com/)
- [ArduPilot Rover Documentation](https://ardupilot.org/rover/)