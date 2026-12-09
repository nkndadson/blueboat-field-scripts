# Winch Controller

## Overview

The winch controller is an Arduino-based system responsible for controlling the deployment and retrieval of underwater instruments attached to the BlueBoat.

It receives commands from the ArduPilot Lua mission controller and translates them into motor movements using a TB6600 stepper motor driver.

The Arduino handles low-level motor control, deployment positioning, and the sampling sequence, while the Lua controller coordinates these operations with the vehicle's autonomous navigation mission.

This separation allows the motor control system to operate independently of the navigation controller.

For the physical assembly and electrical integration, refer to [Winch Integration](../integrations/winch.md).

## Hardware Interface

The controller uses an Arduino connected to a NEMA 23 stepper motor through a TB6600 motor driver.

An encoder is included to provide rotational feedback.

### Pin Configuration

| Arduino Pin | Function |
|---|---|
| D7 | Step pulse (PUL) |
| D5 | Motor direction (DIR) |
| D2 | Motor enable (ENA) |
| D8 | Encoder channel A |
| D9 | Encoder channel B |

The Arduino generates step and direction signals according to the desired motor movement.

The direction signal determines whether the instrument is deployed or retrieved, while the step pulses determine the commanded motor displacement.

## Serial Communication

The Arduino communicates with the ArduPilot Lua controller through a serial interface.

The configured baud rate is:

```cpp
115200
```

The communication protocol uses single-byte commands and responses to represent the current sampling operation.

### Command and Response Protocol

| Value | State | Description |
|---|---|---|
| `21` | Idle | Request or report the idle state |
| `22` | Starting Data Collection | Initiate or acknowledge the sampling sequence |
| `23` | Collecting Data | Report ongoing sampling |
| `24` | Data Collection Complete | Report completion of the sampling sequence |
| `25` | Stopped Data Collection | Stop command or stop acknowledgment |
| `26` | Error | Report an error condition |

These values correspond to the protocol used by the mission controller.

The Arduino is expected to send its operational state back to ArduPilot, allowing the Lua script to determine when data collection has started, is progressing, or has completed.

:::{important}
The communication protocol uses raw byte values rather than their ASCII representations.

For example, the value `22` corresponds to the hexadecimal byte `0x16`, not the characters `"22"`.

The Arduino firmware and Lua script must use the same representation.
:::

## Control Architecture

The Arduino acts as the low-level controller for the deployment mechanism.

```text
       ArduPilot Lua
      Mission Controller
             |
        Serial Command
             |
           Arduino
             |
      Deployment Logic
             |
      Step / Direction
             |
        TB6600 Driver
             |
       Stepper Motor
             |
        Winch Spool
             |
     Underwater Instrument
```

The controller performs the motor movements associated with the sampling sequence and communicates its operational state to ArduPilot.

## Depth Control

Deployment depth is controlled using a calibrated relationship between motor steps and cable displacement.

The Arduino converts a desired deployment distance into the corresponding number of motor steps.

For the current winch configuration, the calibrated positions are:

| Deployment Depth | Motor Steps |
|---|---:|
| 0.5 m | 2,088 |
| 1.0 m | 4,177 |
| 2.0 m | 8,354 |

These values are specific to the motor, gearbox, spool, and microstepping configuration used in this project.

### Step-to-Depth Conversion

The approximate relationship between motor steps and deployed cable length is:

\[
N = \frac{d N_r}{\pi D}
\]

where:

- \(N\) is the number of commanded motor steps.
- \(d\) is the desired cable deployment distance.
- \(N_r\) is the effective number of motor steps per spool revolution, including microstepping and gearbox reduction.
- \(D\) is the effective spool diameter.

In other words, the required number of motor steps is determined by the desired cable length and the distance released during each spool revolution.

Because the effective spool diameter may change as the cable is wound or unwound, the experimentally calibrated values are preferred.

### Positioning Considerations

The calibrated values represent positions relative to the initial deployment reference.

For sequential deployment, movement between depths should account for the current position.

For example, if the instrument is already at 0.5 m, moving to 1.0 m requires only the additional displacement rather than another full 1.0 m of cable.

The controller implementation should maintain a consistent position reference throughout deployment and retrieval.

> **Note:** Step-based position control does not necessarily represent the actual vertical depth of the instrument. Cable angle, mechanical slippage, and changing spool diameter can introduce positioning errors.

## Sampling Sequence

The winch is configured to deploy the instrument to multiple depths during a single sampling operation.

The field configuration uses three sampling depths with a holding duration of 60 seconds at each depth.

| Stage | Target Depth | Holding Duration |
|---|---|---|
| 1 | 0.5 m | 60 seconds |
| 2 | 1.0 m | 60 seconds |
| 3 | 2.0 m | 60 seconds |
| 4 | Retract | Until the starting position is reached |

The general sequence is:

1. Receive a start command from the Lua mission controller.
2. Deploy the instrument to the first target depth.
3. Hold the position for the configured sampling duration.
4. Continue to the next target depth.
5. Repeat until all configured depths have been sampled.
6. Retrieve the instrument to its starting position.
7. Report completion to the Lua controller.
8. Process the final stop command and return to the idle state.

The Arduino controls the timing and motor movement for this sequence.

The water-quality sonde records measurements independently through its VuLink logging interface.

### Sampling Workflow

![Winch sampling sequence](../assets/winch/winch-sequence.png)

*Figure 1: Automated deployment, sampling, and retrieval sequence.*

## Motor Control

The stepper motor is operated through the TB6600 driver.

The Arduino provides:

- **Step pulses:** Determine the commanded motor rotation.
- **Direction signals:** Select deployment or retrieval.
- **Enable control:** Manages the driver's enabled state according to the firmware configuration.

The motor speed is determined by the timing of the generated step pulses.

### Direction Control

The motor direction is reversed to alternate between deployment and retrieval.

The relationship between the direction signal and physical movement depends on the motor wiring and mechanical assembly.

Verify the direction of rotation during initial testing before attaching the instrument.

### Encoder Feedback

The encoder provides rotational measurements through two channels.

These signals can be used to monitor motor or spool movement, depending on where the encoder is mounted.

The current system also uses calibrated motor steps for commanded positioning.

:::{note}
The presence of an encoder does not automatically imply closed-loop position control.

Whether encoder measurements are used for active correction, position monitoring, or diagnostics depends on the Arduino firmware implementation.
:::

## Controller States

The winch control workflow can be represented using the following operational states.

| State | Description |
|---|---|
| Idle | Awaiting a sampling command |
| Starting | Initializing the deployment sequence |
| Collecting | Deploying or holding the instrument during the sampling sequence |
| Complete | Sampling and retrieval sequence completed |
| Stopped | Stop command processed |
| Error | An abnormal condition was reported |

The precise internal state transitions are implemented in the Arduino firmware.

### Starting a Sampling Operation

During an autonomous mission, the Lua controller sends byte `22` to request data collection.

The Arduino then begins its configured sampling operation.

### Reporting Progress

During deployment and sampling, the Arduino can report state `23` to indicate that data collection remains active.

These messages allow the mission controller to monitor the operation without directly controlling individual motor movements.

### Completing a Sampling Operation

After the Arduino completes the sampling sequence, it reports byte `24`.

The Lua controller responds by sending byte `25` and waits for the corresponding acknowledgment.

Once the stop acknowledgment is received, the mission controller can mark the location as processed and request a return to autonomous navigation.

### Handling Interruptions

The Lua controller sends the idle command `21` when it detects that the mission has transitioned out of its active operating state.

The Arduino firmware must define how this command is handled if the instrument is already deployed.

:::{warning}
A mission interruption does not necessarily mean that the instrument has been retrieved.

Before resuming navigation, verify that the instrument and deployment cable are in a safe position. The handling of idle and interruption commands should be validated against the Arduino firmware.
:::

## Firmware Configuration

The Arduino firmware contains the motor-control parameters and sampling sequence configuration.

The following parameters are particularly important when reproducing or modifying the system.

| Parameter | Purpose |
|---|---|
| Step pulse pin | Output used to command motor steps |
| Direction pin | Controls motor rotation direction |
| Enable pin | Controls the motor driver |
| Encoder pins | Read rotational feedback |
| Serial baud rate | Communication with ArduPilot |
| Steps per depth | Converts deployment distance to motor movement |
| Motor speed | Determines deployment and retrieval speed |
| Sampling duration | Time spent at each target depth |
| Deployment positions | Defines the sequence of sampling depths |

The exact variable names and firmware functions should be taken from the source implementation.

### Modifying Sampling Depths

To use different sampling depths:

1. Determine the required deployment distances.
2. Recalculate or experimentally calibrate the corresponding motor steps.
3. Update the depth positions in the Arduino firmware.
4. Verify the movement between consecutive positions.
5. Test the complete deployment and retrieval sequence.

Changes to the spool geometry, gearbox ratio, or motor-driver microstepping configuration require recalibration.

## Uploading and Testing the Firmware

The firmware can be uploaded using the Arduino IDE or an appropriate command-line tool.

### Initial Setup

1. Connect the Arduino to the development computer.
2. Open the winch controller firmware.
3. Select the appropriate Arduino board and serial port.
4. Verify the motor-control pin assignments.
5. Confirm the configured baud rate.
6. Upload the firmware.

### Standalone Testing

Before connecting the controller to ArduPilot:

1. Secure the winch mechanism.
2. Verify the motor-driver electrical connections.
3. Confirm that the motor moves in the expected direction.
4. Test short deployment and retrieval movements.
5. Verify the calibrated deployment distances.
6. Check that the instrument returns to its starting position.

Use the firmware's supported test or command interface to perform these operations.

:::{warning}
Do not perform the initial motor tests with an unsecured instrument or obstructed cable path.

Keep hands and loose objects away from the spool and moving mechanical components.
:::

## Integrated Testing

Once standalone operation has been verified, connect the Arduino to the BlueBoat's onboard system.

The corresponding Lua mission controller uses:

```lua
local ARDUINO_BAUD_RATE = 115200
local arduino_port = serial:find_serial(0)
```

Ensure that the appropriate scripting serial port is configured in ArduPilot.

Verify the following:

1. The Lua controller establishes communication with the Arduino.
2. A start command initiates the sampling sequence.
3. Progress messages are received during data collection.
4. The Arduino completes all configured sampling depths.
5. The instrument is retrieved successfully.
6. The Lua controller receives the completion and stop acknowledgment.
7. The vehicle resumes its autonomous mission as expected.

For details on the mission-level logic, see [Mission Controller](mission_controller.md).

## Troubleshooting

Common issues include:

| Issue | Possible Cause |
|---|---|
| Motor does not respond | Driver power, wiring, or enable configuration |
| Incorrect deployment direction | Motor direction configuration |
| Incorrect deployment distance | Calibration error or cable slippage |
| Motor stalls | Excessive load or insufficient torque |
| No Arduino response | Serial connection or baud-rate mismatch |
| Sampling sequence does not complete | Mechanical obstruction or interrupted operation |
| Incorrect return position | Missed steps or loss of position reference |

Additional diagnostic procedures are available in [Troubleshooting](../troubleshooting.md).

## Related Documentation

- [Winch Integration](../integrations/winch.md)
- [Mission Controller](mission_controller.md)
- [Sonde Integration](../integrations/sonde.md)
- [Mission Planning](../operation/mission_planning.md)
- [Troubleshooting](../troubleshooting.md)