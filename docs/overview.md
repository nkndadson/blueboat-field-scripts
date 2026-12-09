# Overview

The project focuses on the integration of sensing, instrument deployment, and autonomous mission control systems on a Blue Robotics BlueBoat platform.

The system was developed primarily for aquatic environmental monitoring, with an emphasis on modularity, reproducibility, and autonomous data collection. The integrated platform enables environmental measurements at designated sampling locations and depths while incorporating complementary sensing modalities for aquatic observations.

:::{figure} ../assets/images/jenny_campus_ground.jpg
:label: fig-jenny-campus
:align: center
:width: 100%
:class: text-center

BlueBoat platform with integrated sensing and deployment systems.
:::

## Project Objectives

- Enable autonomous environmental monitoring and data collection.
- Facilitate water-quality measurements at designated depths and sampling locations.
- Integrate complementary sensing modalities on a single robotic platform.
- Reduce the need for manual intervention during field operations.
- Maintain a modular and reproducible system that can be adapted to different research applications.

## System Features

The platform incorporates the following features:

- **Autonomous Navigation:** ArduPilot-based waypoint navigation and mission execution.
- **Instrument Deployment:** Custom motorized winch for controlled-depth sensor deployment.
- **Water-Quality Monitoring:** Multiparameter sonde for environmental measurements.
- **Event-Based Vision:** Neuromorphic camera with dedicated onboard processing.
- **Acoustic Sensing:** Side-scan sonar for underwater observations.
- **Mission Automation:** Custom scripts coordinating navigation, sensing, and instrument deployment.

## System Architecture

The platform follows a modular architecture in which individual sensing and actuation subsystems are integrated with the vehicle's navigation and mission control systems.

A detailed description of the hardware architecture, communication interfaces, and subsystem interactions is provided in the [System Architecture](integrations/system_overview.md) section.