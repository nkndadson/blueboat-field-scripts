# Sonde

## Overview

The BlueBoat incorporates an In-Situ Aqua TROLL 700 multiparameter sonde for collecting water-quality measurements at predefined locations and depths.

The sonde is deployed using the custom motorized winch and connected to a VuLink telemetry device for instrument communication, data logging, and remote access to measurements.

Although the Aqua TROLL 700 was selected for monitoring environmental conditions associated with harmful algal blooms (HABs), the deployment system can support other compatible instruments.

![Aqua TROLL 700 installation](../assets/sonde/sonde-installation.jpg)

*Figure 1: Aqua TROLL 700 integrated with the BlueBoat deployment system.*

## Hardware Components

The sensing configuration consists of the following components:

| Component | Function |
|---|---|
| Aqua TROLL 700 | Multiparameter water-quality measurements |
| VuLink | Sensor communication, logging, and telemetry |
| Motorized winch | Controlled-depth deployment and retrieval |
| Slip ring | Maintains electrical continuity during spool rotation |
| Deployment cable | Supports the instrument and carries electrical connections |

The Aqua TROLL is connected to the VuLink through the deployment cable and slip ring. This allows the instrument to remain powered and operational while the winch rotates.

## Sensor Configuration

The Aqua TROLL 700 supports interchangeable sensors for measuring different water-quality parameters.

For this project, the instrument was configured to monitor environmental indicators relevant to algal bloom development.

The primary installed sensors include:

- Nitrate
- Chlorophyll-a
- Blue-Green Algae Phycocyanin (BGA-PC)
- Temperature
- Turbidity
- Fluorescent Dissolved Organic Matter (FDOM)

Additional parameters are provided directly or derived from the available sensor measurements.

### Recorded Parameters

| Parameter | Description |
|---|---|
| Chlorophyll-a | Fluorescence-based indicator of algal biomass |
| BGA-PC | Phycocyanin fluorescence associated with cyanobacteria |
| Nitrate | Nutrient concentration |
| Temperature | Water temperature |
| Turbidity | Optical measure of water clarity |
| FDOM | Fluorescent dissolved organic matter |
| Conductivity | Electrical conductivity of water |
| Salinity | Estimated salt concentration |
| Resistivity | Resistance to electrical conduction |
| Density | Estimated water density |
| Total Dissolved Solids | Estimated dissolved solids concentration |
| Pressure | Measured water pressure |
| Depth | Depth derived from pressure measurements |
| Barometric Pressure | Atmospheric pressure measurement |
| Voltage | Instrument supply voltage |

> **Note:** The availability of individual parameters depends on the installed sensors, instrument configuration, and derived measurement capabilities.

## VuLink Integration

The VuLink provides the interface between the Aqua TROLL sonde and its data logging and telemetry system.

In the current configuration, the VuLink is responsible for:

- Supplying power to the sonde.
- Communicating with the connected instrument.
- Recording water-quality measurements.
- Transmitting measurements to the associated cloud platform when cellular connectivity is available.
- Providing access to recorded measurements after deployment.

The VuLink operates independently of the BlueBoat's navigation controller. This allows water-quality measurements to be collected without requiring the ArduPilot mission script to directly communicate with the sonde.

### Connection Through the Winch

The Aqua TROLL is connected to the VuLink through the winch assembly.

A slip ring is used to maintain the electrical connection between the rotating deployment cable and the stationary VuLink interface.

![Sonde electrical connection](../assets/sonde/sonde-connection.png)

*Figure 2: Connection between the Aqua TROLL, slip ring, and VuLink.*

The connection follows this general arrangement:

```text
Aqua TROLL 700
      |
Deployment Cable
      |
   Slip Ring
      |
    VuLink
      |
Data Logging / Cellular Telemetry
```

The slip ring must support the electrical and communication requirements of the connected instrument.

When reproducing this configuration, verify conductor continuity and insulation before connecting the sonde to the VuLink.

> **Important:** Follow the manufacturer's wiring specifications for the Aqua TROLL and VuLink. Incorrect conductor assignments or connections may prevent communication or damage the equipment.

## Instrument Configuration

The Aqua TROLL and VuLink should be configured using the appropriate In-Situ software and device-management interfaces.

### Initial Setup

1. Connect the Aqua TROLL to the VuLink using the appropriate instrument cable.
2. Verify that the instrument is detected.
3. Confirm that the installed sensors are recognized.
4. Configure the desired measurement parameters.
5. Set the logging interval.
6. Verify the instrument clock and timestamp configuration.
7. Confirm that measurements are being recorded.

For the BlueBoat field configuration, measurements were collected at approximately one-minute intervals.

### Sensor Calibration

Before field deployment, confirm that the installed sensors have been calibrated according to the manufacturer's recommendations.

Calibration requirements vary depending on the sensor type.

Particular attention should be given to:

- Turbidity calibration.
- Chlorophyll-a and BGA-PC sensor condition.
- FDOM sensor condition.
- Conductivity calibration.
- Pressure and depth reference settings.
- Nitrate sensor calibration and maintenance requirements.

Calibration procedures and reference standards should follow the manufacturer's documentation.

## Integration with the Motorized Winch

The Aqua TROLL is lowered and retrieved using the BlueBoat's motorized winch.

During an autonomous sampling operation, the mission controller initiates the deployment sequence, while the Arduino controls the physical movement of the instrument.

The initial sampling configuration uses three deployment depths:

| Sampling Position | Deployment Depth | Holding Duration |
|---|---|---|
| 1 | 0.5 m | 60 seconds |
| 2 | 1.0 m | 60 seconds |
| 3 | 2.0 m | 60 seconds |

These depths and holding durations are configured through the winch controller rather than the sonde itself.

The VuLink continues recording measurements according to its configured logging interval throughout the deployment.

> **Note:** The winch's commanded deployment distance is based on calibrated cable movement. The sonde's pressure-derived depth can be used to independently assess its actual position in the water.

See [Winch Integration](winch.md) for details on the deployment mechanism and its calibration.

## Data Collection and Retrieval

Measurements collected by the Aqua TROLL are recorded through the VuLink.

When cellular connectivity is available, measurements can also be transmitted to the associated In-Situ cloud platform.

This enables remote access to water-quality measurements during field operations.

### Retrieving Measurements

After a mission:

1. Access the VuLink data through the supported In-Situ interface.
2. Select the relevant deployment or recording period.
3. Export the recorded measurements.
4. Verify that the dataset contains the expected parameters and timestamps.
5. Preserve the original exported data for subsequent processing.

CSV exports can be used for analysis and visualization in Python or other data-processing tools.

### Associating Measurements with Mission Data

The sonde records measurements independently of the ArduPilot navigation logs.

To associate water-quality measurements with their corresponding sampling locations, timestamps from the sonde and vehicle navigation logs must be aligned.

This enables measurements to be associated with:

- Geographic location.
- Sampling waypoint.
- Deployment depth.
- Collection time.

> **Important:** Ensure that timestamps from the VuLink and BlueBoat are interpreted using a consistent time reference. Differences between device clocks or time zones can introduce errors when combining datasets.

## Pre-Deployment Checks

Before conducting a field mission:

1. Inspect the sonde and sensors for contamination or physical damage.
2. Verify that the instrument is securely attached to the deployment cable.
3. Check the slip ring and electrical connections.
4. Confirm communication between the Aqua TROLL and VuLink.
5. Verify the logging interval and available storage.
6. Confirm that the sensors are reporting reasonable measurements.
7. Test a short winch deployment and retrieval sequence.
8. Ensure that the instrument can be deployed without contacting the BlueBoat hull or propulsion system.

## Maintenance and Considerations

After deployment, inspect the instrument for fouling, sediment accumulation, or damage.

Rinse, clean, and store the instrument according to the manufacturer's recommendations, taking care to follow the requirements of the individual sensors.

For repeated deployments, periodically verify:

- Sensor calibration.
- Cable and connector condition.
- Slip ring continuity.
- Data logging functionality.
- Depth measurement consistency.
- Sensor stability and response.

Environmental conditions such as turbidity, biofouling, and suspended material may influence sensor performance and maintenance requirements.

## Adapting the System to Other Instruments

The winch is not restricted to the Aqua TROLL 700.

Other underwater instruments can be integrated provided their mechanical, electrical, and operational requirements are compatible with the deployment system.

When using another instrument, consider:

- Instrument weight and dimensions.
- Required deployment depth.
- Cable diameter and minimum bending radius.
- Power and communication requirements.
- Slip ring compatibility.
- Data logging and acquisition methods.

The mission controller and winch mechanism can remain largely unchanged if the replacement instrument does not require additional deployment commands.

## Related Documentation

- [Motorized Winch](winch.md)
- [Mission Controller](../mission_scripts/mission_controller.md)
- [Winch Controller](../mission_scripts/winch_controller.md)
- [Field Deployment](../operation/deployment.md)
- [Troubleshooting](../troubleshooting.md)

## References

- [In-Situ Official Website](https://in-situ.com/)
- [In-Situ Support and Documentation](https://in-situ.com/en/support)