# Troubleshooting

This section covers common issues that may arise when configuring, operating, or maintaining the system.

The procedures assume that the hardware integrations, mission scripts, and software configurations described in this documentation have been followed.

Before troubleshooting, verify that the relevant hardware is powered, connected, and operating under the expected conditions.

<!-- > **Warning:** Disable the winch motor driver before inspecting the cable, spool, or deployment mechanism. Do not attempt to clear obstructions while the motor is energized. -->

---

## ArduPilot and Navigation

### Lua script fails to initialize

**Possible causes:**
- Script file is missing or cannot be accessed.
- Scripting serial param

**Resolution:**

1. Verify that the script exists in the appropriate `sssss` directory.
2. Confirm that scripting is enabled through the `SCR_ENABLE` parameter.
3. param

See [Mission Controller](mission_scripts/mission_controller.md) for the expected mission configuration.

### Vehicle does not begin the mission

**Possible causes:**
- GPS position or navigation estimates are not sufficiently reliable.
- Vehicle is not armed or in the expected operating mode.
- A pre-arm check has failed.
- A configured failsafe prevents mission execution.

**Resolution:**

1. Check the vehicle status and pre-arm messages in QGroundControl.
2. Confirm that GPS and navigation estimates are valid.
3. Verify that the mission has been uploaded successfully.
4. Confirm that the vehicle is armed and operating in `AUTO` mode.
5. Investigate any reported failsafe or pre-arm errors before attempting another mission.

Do not disable safety checks simply to allow the mission to proceed.

### Vehicle drifts during stationary sampling

The BlueBoat may experience position deviations while holding near a sampling location.

**Possible causes:**
- Wind or water currents.
- GPS positioning errors.
- Insufficient thrust authority under the current environmental conditions.
- Navigation controller tuning.

**Resolution:**

1. Check GPS positioning quality.
2. Observe the vehicle's ability to maintain position before deploying the instrument.
3. Avoid sampling during conditions that exceed the vehicle's station-keeping capabilities.
4. Review relevant navigation-controller parameters if significant deviations occur consistently.

> **Note:** Some position variation is expected. The acceptable deviation depends on the sampling requirements and surrounding obstacles.

### Mission interrupted by a failsafe

**Possible causes:**
- Low battery voltage.
- Loss of communication.
- GPS or navigation estimation problems.
- Other configured ArduPilot failsafe conditions.

**Resolution:**

1. Identify the active failsafe through QGroundControl or the vehicle logs.
2. Check battery voltage and remaining capacity.
3. Verify communication and GPS status.
4. Resolve the underlying condition before restarting the mission.
5. Confirm that the winch and deployed instrument are in a safe state before allowing the vehicle to resume navigation.

---

## Winch and Instrument Deployment

### Arduino is not detected

**Possible causes:**
- USB connection failure.
- Insufficient power.
- USB device enumeration changes after reconnection.
- Damaged USB cable or connector.

**Resolution:**

1. Verify that the Arduino is powered.
2. Check the USB connection to the onboard computer.
3. Inspect detected serial devices:

   ```bash
   ls /dev/ttyACM* /dev/ttyUSB* 2>/dev/null
   ```

4. If connected to a Linux host, inspect recent USB messages:

   ```bash
   dmesg | tail -n 30
   ```

5. If the Arduino is not detected, reconnect the device and inspect the cable.

> **Note:** Serial device names may change after reconnection. Check the expected interface before modifying any configuration.

### Motor does not respond

The deployment command is issued, but the winch motor does not move.

**Possible causes:**
- Motor driver is not powered.
- Loose motor or control wiring.
- Motor driver is disabled or in a fault state.
- Insufficient supply voltage.
- Mechanical resistance preventing rotation.

**Resolution:**

1. Disable motor power before inspecting connections.
2. Verify the motor-driver power supply.
3. Inspect the connections between the Arduino, TB6600 driver, and stepper motor.
4. Confirm that the driver enable and control signals are connected as documented.
5. Check for mechanical obstructions.
6. Perform a short deployment test under controlled conditions.

Avoid repeatedly commanding movement when the motor is stalled.

### Deployment depth is inaccurate

The actual deployment distance differs from the commanded depth.

**Possible causes:**
- Cable slipping on the spool.
- Changes in the effective spool diameter as cable is wound or unwound.
- Stepper motor losing steps under load.
- Mechanical wear or changes to the deployment assembly.

**Resolution:**

1. Inspect the cable and spool for slippage.
2. Verify that the cable is wound consistently.
3. Perform a controlled deployment using a known reference distance.
4. Compare the measured distance with the commanded distance.
5. Recalibrate the deployment conversion if the mechanical configuration has changed.

Refer to [Winch Integration](integrations/winch.md) for the mechanical configuration and calibration procedure.

### Motor stalls or skips steps

**Possible causes:**
- Excessive load from the attached instrument.
- Cable entanglement.
- Insufficient motor torque.
- Excessive mechanical friction.
- Inadequate motor-driver current configuration.

**Resolution:**

1. Stop the deployment.
2. Disable motor power before inspecting the mechanism.
3. Check the cable path and spool for obstructions.
4. Verify that the instrument load is within the mechanism's operating capacity.
5. Inspect the gearbox and mechanical transmission.
6. Check the motor-driver current settings against the motor specifications.

If the motor has lost steps, verify the deployment reference before attempting another automated sequence.

### Instrument does not retract completely

**Possible causes:**
- Cable entanglement or uneven winding.
- Mechanical obstruction.
- Motor stalling during retrieval.
- Loss of the expected deployment position.

**Resolution:**

1. Stop the winch and inspect the cable.
2. Remove any obstruction with the motor disabled.
3. Check for uneven cable winding.
4. Verify the deployment position before restarting the sequence.
5. Perform a controlled retrieval.

> **Warning:** Do not command repeated automatic retractions when the instrument is mechanically obstructed. This may damage the cable, gearbox, or attached equipment.

---

## Event Camera and Jetson

### Event camera is not detected

**Possible causes:**
- USB connection failure.
- Insufficient USB power or unstable connection.
- Incorrect device permissions.
- Camera or host initialization failure.

**Resolution:**

1. Verify that the camera is connected to the Jetson.
2. Check whether the USB device is detected:

   ```bash
   lsusb
   ```

3. Inspect recent USB-related system messages:

   ```bash
   dmesg | tail -n 30
   ```

4. Verify that the Metavision environment is available.
5. Test camera access using:

   ```bash
   metavision_viewer
   ```

6. If the device is detected but cannot be opened, check permissions and whether another application is accessing it.

See [Event Camera Integration](integrations/event_camera.md) for the expected software environment.

### Metavision compatibility issues

Metavision applications may fail after modifying or updating the software environment.

**Possible causes:**
- Python version mismatch.
- Incompatible Metavision SDK components.
- Missing runtime dependencies.
- Environment variables referencing an incorrect installation.

**Resolution:**

1. Verify the installed SDK version.
2. Confirm that the active Python environment matches the documented configuration.
3. Check that the required Metavision Python bindings are available.
4. Avoid mixing dependencies from different SDK installations.
5. Restore the documented software environment if an update introduced the issue.

> **Note:** A working SDK installation does not necessarily mean that its Python bindings are available in every virtual environment or container.

### Recording fails or produces incomplete files

**Possible causes:**
- Insufficient available storage.
- Write-permission errors.
- USB connection interruption.
- Unexpected termination of the recording process.
- Power loss during acquisition.

**Resolution:**

1. Verify available storage:

   ```bash
   df -h
   ```

2. Confirm that the recording destination exists and is writable.
3. Check whether another application is accessing the camera.
4. Test a short recording before beginning a field mission.
5. Confirm that the resulting file can be opened using the appropriate Metavision tools.

Do not assume that a recording was successful solely because the acquisition script started without reporting an error.

### Excessive background event activity

The event stream contains substantial activity unrelated to the intended scene.

**Possible causes:**
- Rapid illumination changes.
- Reflections from the water surface.
- Sensor noise.
- Inappropriate camera bias settings.
- Camera movement or vibration.
- Suspended particles or other environmental motion.

**Resolution:**

1. Inspect the event stream using `metavision_viewer`.
2. Determine whether the activity is concentrated in particular image regions or distributed throughout the sensor.
3. Check the camera housing and mounting stability.
4. Evaluate illumination and environmental conditions.
5. Adjust supported camera bias or event-filtering settings if necessary.

> **Note:** Activity caused by suspended particles is not necessarily unwanted noise. Its relevance depends on the intended application and subsequent event-processing method.

---

## Networking and Onboard Computing

### SSH connection fails

**Possible causes:**
- Target device is not powered or has not completed startup.
- Ethernet or wireless network interruption.
- Incorrect IP address.
- SSH service is unavailable.
- Devices are connected to different network subnets.

**Resolution:**

1. Verify that the target device is powered and connected.
2. Confirm its current IP address.
3. Test network connectivity:

   ```bash
   ping <device-ip>
   ```

4. Attempt an SSH connection:

   ```bash
   ssh <username>@<device-ip>
   ```

5. If the device responds to ping but rejects SSH connections, check its SSH service and authentication settings.

### Raspberry Pi and Jetson cannot communicate

**Possible causes:**
- Ethernet cable disconnection.
- Incorrect network interface configuration.
- IP address changes.
- Subnet or routing mismatch.
- Device startup or power failure.

**Resolution:**

1. Confirm that both devices are powered.
2. Check the physical Ethernet connection.
3. Inspect network interfaces:

   ```bash
   ip addr
   ```

4. Check routing information:

   ```bash
   ip route
   ```

5. Test connectivity between the devices using `ping`.
6. Verify that the configured device addresses match those used by the relevant scripts.

If the network configuration has been changed, restore the documented addressing scheme before modifying application code.

### Scripts fail after reboot

A script that works when executed manually may fail after a system restart.

**Possible causes:**
- Required hardware is not initialized when the script starts.
- Network interfaces are not ready.
- Missing environment variables.
- Incorrect working directory.
- Required services have not started.
- Device permissions differ from the interactive session.

**Resolution:**

1. Verify that the script still works when executed manually.
2. Inspect the logs of the process responsible for starting it.
3. If managed by `systemd`, use:

   ```bash
   systemctl status <service-name>
   ```

   ```bash
   journalctl -u <service-name> -b
   ```

4. Confirm that the required devices, network interfaces, and dependencies are available.
5. Review the startup configuration if the script depends on another service.

Prefer explicit service dependencies or readiness checks over arbitrary startup delays.

---

## Sensor Data and Field Operations

### Missing or incomplete sensor measurements

**Possible causes:**
- Sensor logging was not active.
- Insufficient storage.
- Power or communication interruption.
- Logging stopped before the sampling sequence was completed.
- Incomplete data export.

**Resolution:**

1. Confirm that the sensor or logger is operating.
2. Verify that logging is enabled.
3. Check the available storage.
4. Inspect the recorded timestamps and expected sampling intervals.
5. Confirm that the exported dataset covers the complete mission.

For the Aqua TROLL configuration, refer to [Sonde Integration](integrations/sonde.md).

### Sensor timestamps are misaligned

Measurements from different systems do not correspond to the expected observation times.

**Possible causes:**
- Unsynchronized device clocks.
- Differences between local time and UTC.
- Incorrect timestamp interpretation during data export.
- Logging intervals that differ between instruments.

**Resolution:**

1. Identify the timestamp format used by each device.
2. Confirm whether timestamps represent UTC or local time.
3. Check the clock configuration of each recording system.
4. Convert timestamps to a common reference before combining datasets.
5. Account for differing sampling rates when associating measurements with navigation data.

> **Tip:** Preserve original timestamps in exported datasets. Apply time conversions during postprocessing rather than overwriting the raw values.

### Unexpected sensor readings

**Possible causes:**
- Calibration drift.
- Sensor fouling.
- Air bubbles around the sensing elements.
- Incomplete sensor stabilization.
- Environmental interference.
- Incorrect measurement units.

**Resolution:**

1. Inspect the sensor for contamination or physical damage.
2. Check calibration status.
3. Confirm that the instrument has stabilized before interpreting measurements.
4. Verify the measurement units.
5. Compare suspicious readings with nearby measurements or independent references when available.

Do not automatically discard unusual readings without determining whether they represent sensor errors or genuine environmental conditions.

### Deployment obstructed by environmental conditions

**Possible causes:**
- Submerged vegetation.
- Floating debris.
- Cable entanglement.
- Shallow water or unexpected bottom contact.
- Strong currents affecting cable position.

**Resolution:**

1. Stop the deployment immediately if an obstruction is suspected.
2. Avoid further motor movement until the cable condition is assessed.
3. Inspect the instrument and deployment mechanism when safe.
4. Relocate the vehicle or adjust the sampling location if necessary.
5. Verify the deployment reference before resuming automated operation.

---

## General Diagnostic Checklist

When an issue cannot immediately be identified, the following checks can help isolate the affected subsystem.

| Check | Purpose |
|---|---|
| Power supply | Confirm that the affected device receives adequate power. |
| Physical connections | Identify disconnected, damaged, or loose cables. |
| Device detection | Verify that the operating system recognizes connected hardware. |
| Network connectivity | Confirm communication between onboard computers. |
| Software environment | Check that the documented dependencies and versions are being used. |
| Runtime logs | Identify reported errors, warnings, or unexpected process termination. |
| Independent subsystem test | Determine whether the issue occurs outside the autonomous mission. |
| Short-duration test | Verify functionality before attempting a complete mission. |

For issues affecting multiple subsystems, troubleshoot each component independently before repeating an integrated mission.

## Reporting Issues

If a problem persists after following the relevant troubleshooting steps, open an issue in the project repository:

[GitHub Issues](https://github.com/Stein-NKND/blueboat-field-scripts/issues)

When reporting an issue, include:

- A description of the observed behavior.
- The subsystem involved.
- Relevant hardware and software versions.
- Steps required to reproduce the problem.
- Error messages or relevant log excerpts.
- Troubleshooting steps already attempted.

Remove credentials, private network information, and other sensitive data before sharing logs.