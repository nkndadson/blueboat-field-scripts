# Getting Started

This guide outlines the prerequisites and initial steps for reproducing the BlueBoat system. It assumes familiarity with Linux, basic electronics, and robotic system integration.

The system is modular, so individual components can be implemented independently depending on the intended application.

## Prerequisites

### Hardware

The complete system uses the following components:

| Component | Purpose |
|---|---|
| Blue Robotics BlueBoat | Autonomous surface vehicle |
| Navigator Flight Controller | Vehicle control and navigation |
| Raspberry Pi with BlueOS | Onboard computing and vehicle management |
| Arduino | Winch motor control |
| NEMA 23 Stepper Motor and TB6600 | Instrument deployment |
| Aqua TROLL 700 and VuLink | Water-quality measurements |
| Prophesee EVK4 | Event-based vision |
| NVIDIA Jetson Orin Nano | Event-camera acquisition and processing |
| Cerulean Omniscan 450 | Side-scan sonar |

Only the components relevant to the intended configuration are required. For example, the motorized winch can be adapted to deploy instruments other than the Aqua TROLL sonde.

### Software

The following software is used throughout the project:

- [BlueOS](https://blueos.cloud/) — BlueBoat management and configuration.
- [ArduPilot](https://ardupilot.org/rover/) — Autonomous navigation and mission execution.
- [QGroundControl](https://qgroundcontrol.com/) — Mission planning and vehicle monitoring.
- [Arduino IDE](https://www.arduino.cc/en/software) — Arduino firmware configuration and upload.
- [Metavision SDK](https://docs.prophesee.ai/) — Event-camera acquisition and processing.
- **Python 3** — Data processing and supporting utilities.

Additional dependencies are described in the relevant integration guides.

## Repository Setup

Clone the project repository:

```bash
git clone https://github.com/Stein-NKND/blueboat-field-scripts.git
cd blueboat-field-scripts
```

The repository contains the custom scripts and documentation used to integrate and operate the system.

Individual scripts should be reviewed before deployment, particularly when using hardware configurations that differ from those documented.

## Initial Setup

### 1. Configure the BlueBoat

Begin with a functional BlueBoat running BlueOS and ArduPilot.

Verify that:

- The Navigator flight controller is accessible through BlueOS.
- The vehicle can connect to QGroundControl.
- GPS and navigation systems are operational.
- The vehicle can execute a basic waypoint mission.

Refer to the [BlueBoat documentation](https://bluerobotics.com/learn/) for the initial vehicle setup.

### 2. Integrate the Required Hardware

Follow the relevant integration guides to install and configure the additional subsystems.

- [System Architecture](integrations/system_overview.md)
- [Motorized Winch](integrations/winch.md)
- [Water-Quality Sonde](integrations/sonde.md)
- [Event Camera](integrations/event_camera.md)
- [Acoustic Sensing](integrations/acoustics.md)

Each subsystem should be tested independently before being incorporated into autonomous operations.

### 3. Configure the Mission Scripts

The project includes custom scripts for coordinating navigation and instrument operation.

| Script | Function |
|---|---|
| [Mission Controller](mission_scripts/mission_controller.md) | Coordinates navigation and sampling operations through ArduPilot Lua scripting. |
| [Winch Controller](mission_scripts/winch_controller.md) | Controls instrument deployment and retrieval through Arduino firmware. |
| [Camera Scripts](mission_scripts/camera_scripts.md) | Handles event-camera acquisition and recording. |

Follow the corresponding guides for installation, configuration, and execution.

### 4. Prepare an Autonomous Mission

Use QGroundControl to create and upload a navigation mission.

For missions involving automated instrument deployment, ensure that the waypoint configuration is compatible with the mission controller's sampling logic.

See [Mission Planning](operation/mission_planning.md) for details.

### 5. Verify the Integrated System

Before field deployment:

1. Confirm communication between the required onboard devices.
2. Test the winch deployment and retrieval sequence without placing the instrument in water.
3. Verify sensor acquisition and data logging.
4. Check that the mission controller correctly communicates with the Arduino.
5. Perform a controlled mission test before attempting a complete sampling operation.

> **Important:** Test the deployment mechanism with appropriate safety precautions. Ensure that the instrument and cable are unobstructed before operating the winch.

## Next Steps

Once the system has been configured and tested, proceed to:

- [Mission Planning](operation/mission_planning.md) — Prepare autonomous navigation and sampling missions.
- [Field Deployment](operation/deployment.md) — Follow the field operation procedure.
- [Troubleshooting](troubleshooting.md) — Diagnose common hardware and software issues.

For additional implementation details, consult the individual subsystem documentation.