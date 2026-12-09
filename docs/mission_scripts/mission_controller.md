# Mission Controller

The mission controller coordinates autonomous navigation and instrument deployment on the BlueBoat. Implemented as an ArduPilot Lua script, it monitors mission execution, identifies designated sampling waypoints, and communicates with an Arduino responsible for controlling the instrument deployment mechanism.

The controller also manages vehicle operating modes, monitors deployment progress, and resumes autonomous navigation following completion of a sampling sequence.

**Source:** [winch_control_main.lua](https://github.com/Stein-NKND/blueboat-field-scripts)

## Overview

The mission controller operates within the ArduPilot scripting environment on the BlueBoat's Navigator flight controller.

Its primary responsibilities include:

- Monitoring mission execution and vehicle operating modes.
- Identifying navigation waypoints designated for data collection.
- Switching between autonomous navigation and position-holding modes.
- Initiating instrument deployment through serial communication.
- Monitoring the Arduino's reported operational state.
- Handling communication timeouts and command retransmission.
- Resuming autonomous navigation after data collection.
- Supporting simulated waypoint sequences for debugging.

The Lua script handles mission coordination, while the Arduino firmware manages the physical deployment and retrieval operations.

<!-- ![Mission controller workflow](../assets/mission-controller-workflow.png) -->

*Figure 1: High-level workflow of the mission controller and its interaction with ArduPilot and the Arduino.*

## Mission Initialization

When the script starts, it initializes the communication interface and checks whether a mission has been uploaded to ArduPilot.

The Arduino communication interface is configured as follows:

```lua
local ARDUINO_BAUD_RATE = 115200
local arduino_port = serial:find_serial(0)

arduino_port:begin(uint32_t(ARDUINO_BAUD_RATE))
arduino_port:set_flow_control(0)
```

The controller uses the first configured ArduPilot scripting serial port, with a baud rate of `115200` and flow control disabled.

If the port cannot be found, the script reports an error and terminates.

Once serial communication is established, the controller waits for a mission to become available.

```lua
local function wait_for_mission()
    local num_mission_commands = mission:num_commands()

    if num_mission_commands > 0 then
        winch_waypoints = get_data_collection_points()
        return operation_loop, 100
    else
        return wait_for_mission, 5000
    end
end
```

The controller periodically checks the number of uploaded mission commands. Once a mission is detected, it identifies the waypoints eligible for instrument deployment and begins the main operation loop.

> **Note:** The waypoint list is generated when the mission is initially loaded. The current implementation does not automatically rebuild this list if the mission is subsequently modified while the script remains active.

## Sampling Waypoint Identification

The controller identifies sampling locations by examining the uploaded mission and selecting commands classified as navigation waypoints.

```lua
local MAV_CMD_NAV_WAYPOINT = 16
```

The `get_data_collection_points()` function iterates through the mission commands and collects those matching `MAV_CMD_NAV_WAYPOINT`.

```lua
local function get_data_collection_points()
    local mission_commands = mission:num_commands()
    local data_collection_points = {}

    for i = 0, mission_commands - 1 do
        local command = mission:get_item(i)

        if command:command() == MAV_CMD_NAV_WAYPOINT then
            table.insert(data_collection_points, command)
        end
    end

    return data_collection_points
end
```

This allows sampling locations to be derived directly from the uploaded mission rather than being individually hardcoded into the controller.

### Waypoint Tracking

Two internal tables are used to track sampling locations:

| Variable | Purpose |
|---|---|
| `winch_waypoints` | Stores navigation waypoints identified from the uploaded mission. |
| `locations_collected` | Records mission indices where the sampling sequence has been completed. |

Before initiating data collection, the controller checks whether the current navigation index corresponds to an eligible sampling waypoint and whether that location has already been processed.

This prevents repeated sampling of the same mission index during normal execution.

:::{important}
The current implementation uses `mission:get_current_nav_index()` to determine which navigation waypoint is active.

An active waypoint is not necessarily a waypoint the vehicle has physically reached. The controller does not independently evaluate waypoint distance, arrival radius, or mission-item completion before initiating sampling.

Consequently, deployment timing depends on when ArduPilot activates the corresponding navigation command. Mission configuration and the behavior of this trigger should be verified before field operation.
:::

## Vehicle Mode Management

The controller uses two principal ArduRover operating modes during autonomous sampling.

| Mode | Value | Function |
|---|---|---|
| `AUTO` | 10 | Executes the uploaded navigation mission. |
| `LOITER` | 5 | Maintains position during the sampling sequence. |

The script considers a mission active when the vehicle is operating in either mode and the current navigation index is greater than zero.

```lua
local function active_mission()
    return (
        vehicle:get_mode() == MODE_AUTO
        or vehicle:get_mode() == MODE_LOITER
    ) and current_nav_index() > 0
end
```

### Starting Data Collection

When the controller identifies an eligible, unprocessed sampling waypoint, it requests `LOITER` mode and sends a start command to the Arduino.

```lua
vehicle:set_mode(MODE_LOITER)
arduino_port:write(22)
```

The Arduino then performs the instrument deployment sequence according to its firmware configuration.

The Lua controller remains responsible for monitoring the Arduino's responses.

### Resuming Navigation

After the Arduino reports that data collection has stopped, the controller records the completed sampling index.

If the vehicle is currently in `LOITER`, the controller requests a return to `AUTO`.

```lua
if vehicle:get_mode() == MODE_LOITER then
    vehicle:set_mode(MODE_AUTO)
end
```

ArduPilot can then continue executing the uploaded mission.

> **Note:** The script requests mode changes but does not explicitly verify that each request succeeded. Vehicle mode and navigation status should therefore be monitored during operation.

## Arduino Communication

The mission controller communicates with the Arduino using a simple byte-based serial protocol.

Commands and responses are represented by integer values corresponding to operational states.

### Communication Protocol

| Value | State | Description |
|---|---|---|
| `21` | Idle | Controller requests or reports the idle state. |
| `22` | Starting Data Collection | Initiates the sampling sequence. |
| `23` | Collecting Data | Indicates that the sampling operation is in progress. |
| `24` | Data Collection Complete | Indicates completion of the collection sequence. |
| `25` | Stopped Data Collection | Stop command or acknowledgment. |
| `26` | Error | Indicates an error reported by the Arduino. |

The mission controller sends commands using:

```lua
arduino_port:write(command)
```

Incoming responses are processed using:

```lua
arduino_port:read()
```

The script interprets received values using its predefined state mapping.

### Communication Sequence

Under normal operation, communication follows this sequence:

| Step | Direction | Value | Action |
|---|---|---|---|
| 1 | Lua → Arduino | `22` | Request data collection. |
| 2 | Arduino → Lua | `22` | Acknowledge the start of data collection. |
| 3 | Arduino → Lua | `23` | Report ongoing collection. |
| 4 | Arduino → Lua | `24` | Report completion. |
| 5 | Lua → Arduino | `25` | Send stop command. |
| 6 | Arduino → Lua | `25` | Acknowledge stopping. |
| 7 | Lua → ArduPilot | — | Request return to `AUTO`. |

The Lua controller does not manage individual deployment depths or sampling durations. These operations are delegated to the Arduino firmware.

See [Winch Controller](winch_controller.md) for the implementation of the deployment sequence.

## State Management

The controller uses several internal variables to track the sampling process.

| Variable | Description |
|---|---|
| `STARTED_RECORDING` | Indicates that a sampling sequence has been initiated. |
| `WAITING_FOR_MESSAGE` | Indicates that the controller is expecting serial responses. |
| `winch_state` | Stores the most recently received Arduino state. |
| `last_command` | Stores the most recently transmitted command. |
| `retry_count` | Tracks communication timeout iterations. |
| `collection_heartbeat` | Tracks progress-message intervals. |
| `mission_was_active` | Tracks whether the mission was active during the previous operation cycle. |

These variables help prevent repeated start commands and maintain communication throughout the sampling sequence.

### Handling Incoming Messages

Incoming serial messages are processed by `drain_serial()`.

The function reads available bytes while the controller is waiting for a response and dispatches recognized states to their respective handlers.

```lua
local state_handlers = {
    [22] = handle_start_data_collection,
    [23] = handle_collecting_data,
    [24] = handle_data_collection_complete,
    [25] = handle_stop_data_collection,
    [26] = handle_error
}
```

Each handler performs the corresponding state-management operations.

For example, receiving `24` causes the controller to send command `25`, while receiving `25` completes the sampling sequence and allows navigation to resume.

## Timing and Communication Timeouts

The controller executes its primary operation loop at a fixed interval.

The current configuration uses:

```lua
local WINCH_RUN_INTERVAL_MS = 500
local TIMEOUT_MS = 270000
local HEARTBEAT_INTERVAL = 30000
```

| Parameter | Value | Purpose |
|---|---|---|
| `WINCH_RUN_INTERVAL_MS` | 500 ms | Main operation loop interval. |
| `TIMEOUT_MS` | 270,000 ms | Nominal response timeout duration. |
| `HEARTBEAT_INTERVAL` | 30,000 ms | Interval used for collection-status reporting. |
| `ARDUINO_BAUD_RATE` | 115200 | Serial communication speed. |

### Timeout Handling

When the controller is waiting for an Arduino response, it increments a retry counter during operation-loop iterations that receive no serial data.

If the counter exceeds the configured threshold, the controller retransmits the most recently issued command.

```lua
if retry_count > MAX_RETRIES and last_command then
    gcs:send_text(6, "Arduino Response Timeout")

    retry_count = 0
    collection_heartbeat = 0

    arduino_port:write(last_command)
end
```

The timeout mechanism is intended to recover from missing responses without immediately abandoning the sampling operation.

:::{caution}
Command retransmission assumes that the receiving firmware can safely handle repeated commands.

The current implementation does not enforce a maximum total number of retransmissions. A persistent communication failure may therefore result in repeated attempts until the mission state changes or the script is interrupted.

Additionally, the nominal timeout is based on loop iterations rather than independently measured elapsed time.
:::

### Status Reporting

While collection is ongoing, the Arduino may report state `23`.

The controller maintains a heartbeat counter and periodically sends a status message to the ground control station.

These messages provide feedback that the sampling sequence is still active.

## Mission Interruption

If the vehicle leaves the expected mission modes or the navigation index becomes invalid, the controller treats the mission as inactive.

When transitioning from an active to an inactive mission, it sends the Arduino an idle command.

```lua
arduino_port:write(21)
```

It also resets relevant communication and sampling state variables.

This prevents the controller from continuing its normal sampling logic after mission execution is interrupted.

:::{warning}
The idle command is sent when the script detects a transition from an active to an inactive mission.

The Lua script does not independently verify the physical position of the instrument or confirm that the winch has completed a safe retrieval. The Arduino's handling of the idle command must be considered when evaluating interruption and recovery behavior.
:::

## Debug Mode

The script includes a debug mode for testing its serial communication and state transitions without executing a normal navigation mission.

Debug mode is controlled using:

```lua
local DEBUG = false
```

When enabled, the controller simulates a sequence of sampling locations.

The default configuration is:

```lua
local DEBUG_START_DELAY_MS = 3000
local DEBUG_WAYPOINT_INDEX = 1
local DEBUG_LAST_WAYPOINT_INDEX = 3
```

After the configured startup delay, the controller sends command `22` to the Arduino.

Once the Arduino reports that the sampling sequence has stopped, the controller advances to the next simulated waypoint.

This continues until the configured final debug waypoint has been processed.

:::{warning}
Debug mode bypasses normal navigation requirements, but it still sends real commands to the Arduino.

If the motor driver and winch are connected, enabling debug mode may initiate physical instrument movement.

Only use this mode when the deployment mechanism is in a safe testing configuration.
:::

## Operational Sequence

The complete mission-controller workflow can be summarized as follows:

1. **Initialization:** Establish serial communication with the Arduino.
2. **Mission loading:** Wait for an uploaded mission and identify navigation waypoints.
3. **Mission monitoring:** Check the current vehicle mode and navigation index.
4. **Sampling trigger:** Identify an eligible, unprocessed waypoint index.
5. **Position holding:** Request `LOITER` mode.
6. **Deployment:** Send the start command to the Arduino.
7. **Monitoring:** Process Arduino state messages throughout data collection.
8. **Completion:** Receive the collection-complete state and issue the stop command.
9. **Navigation resumption:** Record the completed location and request `AUTO` mode.
10. **Continuation:** Repeat the sequence for subsequent eligible waypoints.

## Implementation Considerations

The current implementation makes several assumptions that should be considered when adapting the controller to other missions.

### Sampling Waypoints

All mission commands identified as `MAV_CMD_NAV_WAYPOINT` are treated as eligible sampling locations.

The controller does not distinguish between transit waypoints and sampling waypoints using additional mission metadata.

If a mission contains navigation waypoints that should not trigger deployment, the waypoint-selection logic must be adapted.

### Mission Changes

The sampling waypoint list is generated when the mission is first detected.

Uploading or editing a mission after initialization does not automatically refresh the stored waypoint list.

### Arrival Verification

The sampling trigger is based on the active navigation index rather than an explicit waypoint-arrival condition.

For missions requiring deployment only after confirmed arrival, the trigger should incorporate additional navigation information or an appropriate mission-completion mechanism.

### Hardware Independence

Although the current controller was developed for the motorized winch, its overall structure can be adapted to coordinate other instruments.

The Arduino communication interface can be replaced or extended to trigger different sampling mechanisms, provided that the associated command protocol and completion handling are updated.
