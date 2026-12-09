# System Architecture

The system is built upon the Blue Robotics BlueBoat autonomous surface vehicle (ASV), which provides a modular platform for the integration of additional sensing, computing, and actuation systems.

The architecture extends the existing navigation and vehicle control infrastructure to support autonomous environmental monitoring, instrument deployment, and data acquisition. Emphasis is placed on modularity and extensibility, allowing additional payloads to be integrated without requiring significant modifications to the underlying vehicle architecture.

The subsystems presented in this documentation demonstrate the integration capabilities of the platform and are not intended to define a fixed hardware configuration.

## Base Platform

The BlueBoat provides the foundational infrastructure upon which additional subsystems are integrated. This includes:

- Modular payload mounting provisions.
- Internal compartments for electronic components.
- Power distribution for onboard electronics and additional payloads.
- GPS-based localization and navigation.
- Onboard computing and network communication.
- Autonomous mission execution through ArduPilot.

The existing vehicle infrastructure is retained, with additional hardware and software introduced to extend its operational capabilities.

## Computing and Control

The system employs a distributed computing and control architecture, with individual components assigned specific responsibilities.

| Component | Primary Responsibility |
|---|---|
| Navigator Flight Controller | Vehicle control and navigation |
| Raspberry Pi | Vehicle management, mission coordination, and onboard communication |
| Arduino | Low-level control of the instrument deployment mechanism |
| NVIDIA Jetson Orin Nano | Event-camera data acquisition and processing |
| Ground Control Station | Mission planning, configuration, and remote monitoring |

This separation allows additional computing devices and controllers to be introduced according to the processing and control requirements of individual payloads.

## Communication Interfaces

Communication between the onboard components is established through interfaces supported by the respective hardware and software systems.

The architecture accommodates several communication mechanisms, including:

- Network-based communication between onboard computers, compatible sensors, and the ground control station.
- Serial communication between onboard computing devices and peripheral controllers.
- USB communication for compatible sensing and data acquisition devices.
- MAVLink communication for vehicle monitoring, mission execution, and telemetry.

The selection of a communication interface depends on the requirements of the integrated subsystem, including its supported protocols, data rate, and control requirements.

Additional devices using compatible interfaces can be incorporated into the existing architecture with appropriate hardware connections and software adaptations.

## Power Distribution

Additional payloads draw power from the vehicle's onboard power infrastructure or dedicated power conversion circuits, depending on their electrical requirements.

When integrating additional hardware, considerations include:

- Operating voltage and current requirements.
- Power conversion and regulation.
- Total system power consumption.
- Electrical protection.
- Available payload power capacity.

Subsystem-specific power requirements and electrical connections are described in the corresponding integration guides.

## Integrated Subsystems

The following subsystems were integrated to demonstrate the platform's capabilities across different sensing and actuation requirements.

| Subsystem | Implemented Hardware | Demonstrated Capability |
|---|---|---|
| Instrument Deployment | Motorized winch | Controlled-depth deployment and retrieval of instruments |
| Water-Quality Monitoring | Aqua TROLL 700 and VuLink | Autonomous environmental measurements |
| Event-Based Vision | Prophesee EVK4 and NVIDIA Jetson Orin Nano | High-temporal-resolution visual data acquisition |
| Acoustic Sensing | Cerulean Omniscan 450 | Acoustic observation of underwater environments |

Detailed descriptions of the hardware configuration and implementation are provided in the following sections:

- [Instrument Deployment](winch.md)
- [Water-Quality Monitoring](sonde.md)
- [Event-Based Vision](event_camera.md)
- [Acoustic Sensing](acoustics.md)

## Mission Coordination

Autonomous operations are coordinated through the existing ArduPilot mission execution framework and additional control scripts.

The mission controller extends waypoint-based navigation by introducing mechanisms for triggering and coordinating payload operations at designated stages of a mission.

Depending on the mission requirements, these operations may include instrument deployment, environmental sampling, sensor initialization, and data recording.

The implemented control mechanisms can be adapted to accommodate additional payloads requiring either continuous operation or mission-dependent activation.

Further implementation details are provided in the [Mission Controller](../mission_scripts/mission_controller.md) section.

## System Extensibility

The integrated subsystems represent examples of how the BlueBoat can be extended for scientific and operational applications.

The platform is not limited to the specific sensors and instruments presented in this documentation. Additional devices can be integrated using compatible communication protocols, electrical interfaces, mounting arrangements, and software components.

For example, the instrument deployment mechanism can be adapted to accommodate alternative scientific instruments, while additional network-enabled or serial-based sensors can be incorporated into the onboard communication infrastructure.

The modular architecture allows individual subsystems to be replaced, extended, or operated independently according to the intended application.