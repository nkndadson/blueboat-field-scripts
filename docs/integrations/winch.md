# Winch

## Overview

A custom motorized winch was developed for the BlueBoat to enable automated deployment and retrieval of underwater instruments at predefined depths.

The system was initially designed to deploy an In-Situ Aqua TROLL 700 multiparameter sonde for water-quality measurements. However, the mechanism is not specific to this instrument and can accommodate other compatible sensors, provided their weight, dimensions, cable requirements, and deployment constraints are considered.

The assembly uses a stepper motor, gearbox, cable spool, motor driver, and Arduino microcontroller. The winch is integrated with the BlueBoat's onboard computing and navigation system, allowing instrument deployment to be coordinated with autonomous missions.

![Winch assembly](../../assets/images/winchphys.jpg)

*Figure 1: Motorized winch assembly mounted on the BlueBoat.*

## Hardware Components

The primary components used in the winch assembly are listed below.

| Component | Description |
|---|---|
| Stepper motor | NEMA 23 |
| Motor driver | TB6600 |
| Gearbox | 5:1 reduction |
| Microcontroller | Arduino |
| Power supply | BlueBoat onboard power system |
| Voltage converter | DC-DC boost converter |
| Position feedback | Rotary encoder |
| Cable interface | Slip ring |
| Mechanical assembly | Cable spool, mounting frame, and motor coupling |

The motor and deployment mechanism are mounted to the BlueBoat's payload structure, while the control electronics are housed separately.

## Mechanical Assembly

The winch consists of a cable spool driven by a NEMA 23 stepper motor through a reduction gearbox.

The deployment cable is wound around the spool, allowing the instrument to be lowered or retrieved by controlling the motor's direction and rotation.

A 5:1 reduction gearbox was incorporated to increase the available output torque. This was necessary to reliably lift, lower, and hold the suspended instrument.

The assembly is mounted to the BlueBoat's payload frame, with the cable positioned to descend into the water without interfering with the vehicle's propulsion or other installed instruments.

![Winch mechanical assembly](../assets/winch/winch-mechanical.jpg)

*Figure 2: Winch motor, gearbox, spool, and mounting arrangement.*

### Design Considerations

When modifying or reproducing the assembly, consider:

- **Instrument weight:** The motor and gearbox must provide sufficient torque to lift and hold the attached payload.
- **Cable length:** The spool must accommodate the intended maximum deployment depth.
- **Spool diameter:** The effective diameter determines the relationship between motor rotation and deployed cable length.
- **Cable routing:** The deployment path should minimize friction and avoid interference with other vehicle components.
- **Water exposure:** Mechanical and electrical components should be protected from water intrusion and corrosion.

The spool geometry and mechanical mounting arrangement can be modified to accommodate different instruments.

## Power Configuration

Initial testing showed that operating the stepper motor using the available 15 V supply did not provide sufficient torque for reliable deployment.

A DC-DC boost converter was introduced to increase the supply voltage to approximately 35 V at the motor driver. Although this improved motor performance, it did not provide a satisfactory balance between torque and deployment speed.

The addition of a 5:1 reduction gearbox increased the available output torque, allowing the system to operate with a reduced supply-voltage requirement while maintaining sufficient lifting capability.

![Winch electronics](../assets/winch/winch-electronics.jpg)

*Figure 3: Control electronics and power distribution.*

### Electrical Considerations

The TB6600 driver receives power from the configured motor supply and generates the phase currents required by the stepper motor.

When reproducing the electrical configuration:

1. Verify the operating voltage and current requirements of the selected motor driver.
2. Configure the driver's current limit according to the motor specifications.
3. Ensure that the DC-DC converter can supply the required input and output power.
4. Provide a common signal reference between the Arduino and driver where required by the selected wiring configuration.
5. Verify all connections before energizing the motor.

> **Warning:** Disconnect motor power before modifying the wiring. The motor driver and power converter should not be adjusted while the deployment mechanism is operating.

## Arduino and Motor Driver

The Arduino is responsible for generating the control signals required by the TB6600 driver.

The driver uses three principal control inputs:

- **PUL:** Step pulse input.
- **DIR:** Motor rotation direction.
- **ENA:** Driver enable input.

The Arduino controls the number and direction of motor steps based on the requested deployment position.

### Pin Configuration

The Arduino firmware uses the following pin assignments:

| Arduino Pin | Function | Connected Component |
|---|---|---|
| D7 | Step pulse | TB6600 PUL |
| D5 | Direction | TB6600 DIR |
| D2 | Enable | TB6600 ENA |
| D8 | Encoder channel A | Encoder EA |
| D9 | Encoder channel B | Encoder EB |

These assignments describe the signal functions used by the firmware. The corresponding positive and negative terminals on the driver and encoder must be wired according to their respective electrical specifications.

![Winch wiring diagram](../assets/winch/winch-wiring.png)

*Figure 4: Electrical connections between the Arduino, TB6600, motor, and encoder.*

### Encoder

A rotary encoder is included in the assembly to provide rotational feedback.

The encoder's A and B channels are connected to Arduino digital pins 8 and 9, respectively.

The encoder can be used to monitor movement and compare actual rotation against commanded displacement, depending on the controller implementation.

> **Note:** Encoder feedback alone does not guarantee an accurate deployment depth. Cable slippage and variations in spool diameter can introduce errors between measured rotation and actual cable displacement.

## Slip Ring Integration

A slip ring is incorporated to maintain electrical continuity between the rotating cable assembly and the stationary electronics.

For the Aqua TROLL installation, this allows the sonde to remain connected to its VuLink communication and logging interface while the spool rotates.

The slip ring prevents the electrical conductors from twisting as the cable is wound or unwound.

When adapting the winch to another instrument, ensure that the slip ring supports the required number of electrical connections, signal characteristics, and operating current.

See [Sonde Integration](sonde.md) for the Aqua TROLL and VuLink configuration.

## Depth Calibration

The Arduino converts requested deployment distances into motor steps using a calibrated relationship.

For a spool with a constant effective diameter, the approximate deployment distance is

\[
d = \frac{N}{N_r}\pi D
\]

where:

- \(d\) is the deployed cable length.
- \(N\) is the number of motor steps commanded.
- \(N_r\) is the effective number of motor steps per spool revolution, accounting for microstepping and gearbox reduction.
- \(D\) is the effective spool diameter.

In other words, the deployed distance is the number of spool revolutions multiplied by the cable length released per revolution.

Because the effective spool diameter can change as cable is wound or unwound, experimental calibration is recommended.

### Existing Calibration

The following step counts were established for the current winch configuration:

| Deployment Depth | Motor Steps |
|---|---:|
| 0.5 m | 2,088 |
| 1.0 m | 4,177 |
| 2.0 m | 8,354 |

These values are specific to the existing motor, gearbox, driver configuration, and spool geometry.

They should not be assumed valid for a modified assembly.

### Calibration Procedure

1. Position the instrument at a known reference height.
2. Command a small, controlled deployment.
3. Measure the actual cable displacement.
4. Compare the measured distance with the commanded motor steps.
5. Repeat at several deployment distances.
6. Update the step-to-depth conversion in the Arduino firmware if necessary.
7. Verify that the instrument returns to the reference position after retrieval.

Calibration should be repeated whenever the spool, gearbox, motor-driver microstepping configuration, or cable arrangement changes.

## Integration with the BlueBoat

The winch is coordinated through an ArduPilot Lua script running on the BlueBoat's navigation system.

The Lua controller communicates with the Arduino over a serial interface configured at 115200 baud.

The responsibilities are divided as follows:

| System | Responsibility |
|---|---|
| ArduPilot | Autonomous navigation and vehicle operating modes |
| Lua mission controller | Sampling coordination and deployment commands |
| Arduino | Deployment sequence and motor actuation |
| TB6600 | Stepper motor electrical control |
| Winch assembly | Physical deployment and retrieval |

This separation allows the Arduino to perform timing-sensitive motor control independently of the mission-management logic.

During autonomous operation, the mission controller issues a command to initiate the sampling sequence. The Arduino executes the configured deployment routine and reports its operational state to the Lua controller.

Once the sampling sequence is complete, the mission controller can resume autonomous navigation.

Refer to [Mission Controller](../mission_scripts/mission_controller.md) for the mission-level implementation and [Winch Controller](../mission_scripts/winch_controller.md) for the Arduino firmware.

## Initial Testing

Before integrating the winch into an autonomous mission, verify its operation independently.

### Motor Test

1. Secure the winch assembly and ensure the cable path is clear.
2. Verify the electrical connections.
3. Power the Arduino and motor driver.
4. Command a short movement in the deployment direction.
5. Verify that the motor rotates smoothly.
6. Repeat the test in the retrieval direction.
7. Confirm that the motor can hold and retrieve the intended instrument load.

### Deployment Test

With the instrument attached:

1. Establish a known starting position.
2. Deploy the instrument to a short reference distance.
3. Verify the measured displacement.
4. Retrieve the instrument.
5. Confirm that it returns to its starting position.
6. Repeat for the intended deployment depths.

### Integrated Test

After independent operation has been verified:

1. Connect the Arduino to the BlueBoat's onboard system.
2. Verify serial communication with the mission controller.
3. Trigger a sampling sequence under controlled conditions.
4. Observe the deployment, holding, and retrieval operations.
5. Confirm that the Arduino reports completion.
6. Verify that the mission controller processes the completion response.

> **Warning:** The winch should not be operated unattended during initial testing. Keep hands, clothing, and loose objects clear of the moving spool and cable.

## Maintenance and Limitations

The winch should be inspected before and after field deployment.

Particular attention should be given to:

- Cable wear, tangling, and uneven spool winding.
- Motor and gearbox mounting.
- Electrical connectors and signs of corrosion.
- Slip ring connections.
- Motor-driver temperature.
- Changes in deployment accuracy.

The current depth-control approach relies on calibrated rotational displacement. It does not directly measure the vertical position of the submerged instrument.

Consequently, cable angle, current-induced displacement, spool winding, and mechanical slippage may affect the difference between deployed cable length and actual sensor depth.

Where precise sensor depth is required, measurements from an instrument-mounted depth or pressure sensor can provide an independent reference.

## Related Documentation

- [System Overview](system_overview.md)
- [Sonde Integration](sonde.md)
- [Mission Controller](../mission_scripts/mission_controller.md)
- [Winch Controller](../mission_scripts/winch_controller.md)
- [Troubleshooting](../troubleshooting.md)