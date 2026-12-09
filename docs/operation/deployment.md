# Field Deployment

## Overview

This guide describes the procedures for deploying, operating, and recovering the BlueBoat during environmental data collection missions.

The platform combines autonomous waypoint navigation, depth-controlled water-quality sampling, acoustic sensing, and event-camera recording.

Although the subsystems can operate independently, field missions typically involve coordinating their operation to collect measurements across selected survey regions.

![BlueBoat field deployment](../assets/operation/field-deployment.jpg)

*Figure 1: BlueBoat equipped with integrated sensing and deployment systems during field operations.*

## Pre-Deployment Preparation

Before transporting or launching the vehicle, verify the condition and functionality of the onboard systems.

### Vehicle Inspection

Inspect the BlueBoat and its payloads for any damage sustained during transportation or previous deployments.

Pay particular attention to:

- Hull seals and watertight connections.
- Battery condition and available charge.
- Propellers and propulsion components.
- GPS and communication antennas.
- Payload mounting brackets.
- Electrical connections and cable routing.
- External camera and sonar housings.

Confirm that the installed payloads are securely mounted and do not interfere with the propulsion system.

### Power Distribution

The BlueBoat uses onboard lithium-ion batteries with power distributed between the port and starboard hulls.

Additional subsystems receive power through the vehicle's power-distribution architecture.

Before operation:

1. Verify battery charge levels.
2. Inspect the power-distribution connections.
3. Confirm that the appropriate subsystem fuses are installed.
4. Verify that all required devices receive power.
5. Check that the onboard computers initialize successfully.

> **Warning:** Disconnect electrical power before modifying subsystem wiring or inspecting exposed electrical connections.

### Winch Inspection

Before operating the winch:

1. Inspect the spool and deployment cable.
2. Confirm that the cable is correctly wound.
3. Check the motor and gearbox mounting.
4. Verify that the instrument is securely attached.
5. Ensure that the deployment path is unobstructed.
6. Confirm the initial instrument position.

A short deployment and retrieval test should be performed before launching the vehicle.

### Sensor Inspection

Verify the condition of the water-quality sonde, event camera, and side-scan sonar.

For the Aqua TROLL:

- Confirm sensor calibration and general condition.
- Verify communication with VuLink.
- Check that measurements are being recorded.
- Confirm the configured logging interval.

For the event camera:

- Verify that the Jetson is operational.
- Confirm that the EVK4 is detected.
- Check available recording storage.
- Inspect the enclosure for signs of moisture or damage.

For the side-scan sonar:

- Verify both sonar connections.
- Confirm that the acquisition software detects the devices.
- Check the recording configuration.

## System Initialization

Once the hardware checks are complete, initialize the onboard systems.

### 1. Connect to the BlueBoat

Establish communication between the ground control station and the BlueBoat.

Open QGroundControl and verify:

- Vehicle connectivity.
- GPS positioning.
- Battery status.
- Navigation readiness.
- Active operating mode.
- ArduPilot status messages.

Resolve any pre-arm or system errors before continuing.

### 2. Verify the Mission Controller

The Lua mission controller runs within the ArduPilot scripting environment.

Confirm that the script has initialized and established communication with the Arduino.

Relevant status messages should appear in the QGroundControl message interface.

Verify that the uploaded mission has been recognized and that the expected sampling waypoints have been identified.

### 3. Initialize the Event Camera

Access the Jetson through the onboard network.

```bash
ssh <username>@<jetson-ip>
```

Navigate to the directory containing the camera scripts and launch the configured recording workflow.

Verify that the recording process has started and that the output files are being created.

See [Camera Scripts](../mission_scripts/camera_scripts.md) for the recording procedures.

### 4. Initialize the Sonar

Open the configured sonar acquisition software.

Verify that:

- The port sonar is responding.
- The starboard sonar is responding.
- The required acquisition settings are configured.
- The recording destination is available.

Start recording before the vehicle begins its survey path.

### 5. Verify Water-Quality Logging

Confirm that the Aqua TROLL is communicating with the VuLink and recording measurements.

The sonde logging system operates independently of the ArduPilot mission controller and does not require the Lua script to initiate individual measurements.

## Launch Procedure

Once the onboard systems are operational:

1. Move the BlueBoat to the designated launch location.
2. Confirm that the surrounding water is clear of obstacles.
3. Ensure that the sonde is fully retrieved and secured.
4. Carefully place the vehicle in the water.
5. Verify that the hulls are floating normally.
6. Check vehicle communication and navigation status.
7. Confirm that the vehicle responds correctly to manual control.
8. Move the vehicle to a safe starting location.

Do not begin an autonomous mission until the vehicle's propulsion and navigation systems have been verified.

## Autonomous Mission Execution

After launching, the uploaded mission can be executed through QGroundControl.

### Starting the Mission

1. Verify the intended waypoint sequence.
2. Confirm that sufficient battery capacity remains.
3. Ensure that the survey area is clear.
4. Arm the vehicle when it is safe to do so.
5. Switch to `AUTO` mode to begin mission execution.

The BlueBoat navigates according to the uploaded ArduPilot mission.

### Automated Instrument Deployment

During mission execution, the Lua controller monitors the currently active navigation waypoint.

When an eligible sampling waypoint is detected, the controller requests `LOITER` mode and initiates the winch sampling sequence.

The Arduino then manages the instrument deployment.

The current sampling configuration uses:

| Stage | Deployment Depth | Holding Duration |
|---|---|---|
| 1 | 0.5 m | 60 seconds |
| 2 | 1.0 m | 60 seconds |
| 3 | 2.0 m | 60 seconds |

After completing the sampling sequence, the winch retrieves the instrument.

The Arduino reports completion to the Lua controller, which processes the acknowledgment and requests a return to `AUTO` mode.

:::{important}
The current mission controller initiates sampling based on the active navigation index rather than independently verified waypoint arrival.

Before field deployment, confirm that the resulting sampling behavior is compatible with the intended survey locations.
:::

### Mission Monitoring

During autonomous operation, monitor the following:

- Vehicle position and navigation path.
- Battery voltage and power consumption.
- Active vehicle mode.
- ArduPilot status and failsafe messages.
- Winch deployment and retrieval.
- Communication with onboard systems.
- Recording status of the sensing subsystems.

The operator should remain prepared to intervene if navigation, communication, or deployment problems occur.

> **Warning:** Do not allow the vehicle to travel with the instrument deployed unless the operation has been specifically designed and verified for that condition.

## Mission Interruption

A mission may need to be interrupted because of environmental conditions, communication problems, power limitations, or unexpected vehicle behavior.

If an interruption occurs:

1. Assess the vehicle's current position and surroundings.
2. Determine whether the winch is operating or the instrument remains deployed.
3. Prevent further navigation if the instrument or cable could become entangled.
4. Follow the appropriate procedure to secure or retrieve the instrument.
5. Review the vehicle's status and reported errors.
6. Resume autonomous operation only after confirming that the affected systems are functioning correctly.

:::{warning}
Changing the vehicle operating mode does not independently guarantee that the instrument has been retrieved.

The position of the instrument must be verified before moving the vehicle away from the sampling location.
:::

## Mission Completion

After the vehicle has completed the planned survey:

1. Confirm that the winch is no longer operating.
2. Verify that the instrument has been fully retrieved.
3. Stop the event-camera recording.
4. Stop sonar acquisition.
5. Verify that the collected measurements have been saved.
6. Return the BlueBoat to the recovery location under appropriate control.
7. Disarm the vehicle when safe.

Ensure that the propulsion system is stopped before physically handling the vehicle during recovery.

## Vehicle Recovery

Carefully remove the BlueBoat from the water and position it on a stable surface.

After recovery:

1. Inspect the hulls and external payloads.
2. Check for damage or loose connections.
3. Inspect the winch cable and spool.
4. Examine the camera enclosure for water ingress.
5. Check the sonar housings and mounting brackets.
6. Disconnect or shut down the appropriate electrical systems.
7. Clean and store the sensors according to their manufacturers' recommendations.

Pay particular attention to the event-camera enclosure, which is not designed for prolonged submersion.

## Data Retrieval

The BlueBoat collects data from several independent systems.

| Data Source | Storage / Acquisition |
|---|---|
| ArduPilot | Vehicle navigation and mission logs |
| Aqua TROLL 700 | VuLink logger and associated cloud service |
| Event Camera | RAW event recordings on the Jetson |
| Side-Scan Sonar | Sonar recordings through the Raspberry Pi and ground control station |

### Navigation Logs

Retrieve the ArduPilot logs through the available vehicle-management interface.

These logs provide information such as:

- GPS position.
- Vehicle heading.
- Mission execution.
- Operating modes.
- System status.

### Water-Quality Measurements

Access the VuLink recordings through the appropriate In-Situ interface.

Export the measurements for the deployment period and verify that the expected parameters and timestamps are present.

### Event-Camera Recordings

Transfer the recorded RAW files from the Jetson.

For example:

```bash
scp <username>@<jetson-ip>:/path/to/recording.raw .
```

Confirm that the transferred files can be opened using the appropriate Metavision tools.

### Sonar Recordings

Retrieve the sonar recordings from the configured acquisition locations.

Verify that the files contain data from the intended survey period and that the expected sonar channels are present.

## Data Organization

Organizing data by mission and collection date helps maintain traceability between recordings from different instruments.

A suggested directory structure is:

```text
field_data/
└── YYYY-MM-DD_location/
    ├── navigation/
    │   └── ardupilot_logs/
    ├── sonde/
    │   └── measurements.csv
    ├── event_camera/
    │   └── recording.raw
    ├── sonar/
    │   ├── port/
    │   └── starboard/
    └── mission_notes.md
```

This is a recommended organization scheme rather than a structure automatically generated by the acquisition scripts.

### Mission Metadata

Record relevant deployment information alongside the datasets.

Useful metadata includes:

- Mission date and location.
- Vehicle and payload configuration.
- Sampling depths and durations.
- Mission start and end times.
- Sensor logging settings.
- Environmental conditions.
- Any interruptions or unusual observations.

Preserve the original recorded files before performing data conversion or postprocessing.

## Post-Deployment Verification

After retrieving the data, verify that:

- [ ] Navigation logs cover the intended mission.
- [ ] Water-quality measurements contain the expected parameters.
- [ ] Event-camera RAW files can be opened.
- [ ] Sonar recordings contain the expected channels.
- [ ] Timestamps can be interpreted consistently.
- [ ] Sampling locations and depths can be associated with the recorded measurements.
- [ ] Original datasets have been backed up.
- [ ] Any field issues have been documented.

## Related Documentation

- [Mission Planning](mission_planning.md)
- [Mission Controller](../mission_scripts/mission_controller.md)
- [Winch Controller](../mission_scripts/winch_controller.md)
- [Camera Scripts](../mission_scripts/camera_scripts.md)
- [Sonde Integration](../integrations/sonde.md)
- [Acoustic Sensing](../integrations/acoustics.md)
- [Troubleshooting](../troubleshooting.md)