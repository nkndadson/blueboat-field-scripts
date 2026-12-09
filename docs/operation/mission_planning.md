# Mission Planning

## Overview

Autonomous missions are planned using QGroundControl (QGC) and executed by ArduPilot on the BlueBoat.

Mission planning involves defining navigation waypoints, selecting sampling locations, and configuring the vehicle's movement through the survey area.

For water-quality monitoring, missions can incorporate multiple sampling locations and localized survey patterns to improve spatial coverage.

![Mission planning in QGroundControl](../assets/operation/mission-planning.png)

*Figure 1: Example mission configured in QGroundControl.*

## Prerequisites

Before planning a mission, ensure that:

- QGroundControl is installed on the ground control station (GCS).
- The BlueBoat is configured with ArduRover.
- Communication between QGroundControl and the vehicle is established.
- The mission controller Lua script is installed and configured.
- The relevant payload systems have been tested independently.

Refer to [Getting Started](../getting_started.md) for the initial system configuration.

## Creating a Mission

### 1. Connect to the BlueBoat

Establish communication with the vehicle through QGroundControl.

Verify that the vehicle appears in QGroundControl and that its position and navigation status are available.

### 2. Define the Survey Area

Open the **Plan** view in QGroundControl and navigate to the intended sampling region.

Consider the following when selecting a survey area:

- Water depth and underwater obstructions.
- Distance from the deployment and recovery location.
- Expected wind and current conditions.
- Communication range.
- Available battery capacity.
- Desired spatial coverage.

### 3. Add Navigation Waypoints

Place navigation waypoints along the intended survey path.

The BlueBoat uses these waypoints to navigate autonomously through the selected region.

Waypoint spacing should account for the survey objective and the vehicle's navigation capabilities.

### Survey Patterns

A localized lawnmower pattern can be used to provide systematic coverage of a sampling area.

This approach consists of approximately parallel survey paths connected by turns, allowing the vehicle to traverse the region repeatedly.

![Lawnmower mission pattern](../assets/operation/lawnmower-pattern.png)

*Figure 2: Example lawnmower survey pattern used for environmental data collection.*

For the BlueBoat field deployments, localized lawnmower patterns were used to collect measurements across designated sampling regions.

## Sampling Waypoint Configuration

The mission controller identifies sampling locations directly from the uploaded ArduPilot mission.

In the current implementation, commands matching `MAV_CMD_NAV_WAYPOINT` are selected as sampling locations.

```lua
local MAV_CMD_NAV_WAYPOINT = 16
```

The script stores these commands and monitors the current navigation index during mission execution.

When the active navigation index matches an eligible waypoint that has not already been processed, the controller initiates the sampling sequence.

:::{important}
The current mission controller treats all `MAV_CMD_NAV_WAYPOINT` commands as potential sampling locations.

It does not distinguish between transit waypoints and sampling waypoints.

If the mission contains waypoints intended only for navigation, the waypoint-selection logic must be modified to exclude them.
:::

### Waypoint Activation and Arrival

The controller uses:

```lua
mission:get_current_nav_index()
```

This returns the index of the currently active navigation command.

It does not independently confirm that the vehicle has physically reached the waypoint.

The current script requests `LOITER` mode and initiates sampling when the relevant navigation index becomes active.

Consequently, the existing implementation should not be interpreted as providing distance-based waypoint arrival detection.

For missions requiring sampling at precise geographic locations, an explicit arrival condition should be incorporated into the controller.

## Sampling Depths

Sampling depths are configured in the Arduino winch controller rather than QGroundControl.

The current sampling sequence uses:

| Stage | Depth | Sampling Duration |
|---|---|---|
| 1 | 0.5 m | 60 seconds |
| 2 | 1.0 m | 60 seconds |
| 3 | 2.0 m | 60 seconds |

After the final sampling stage, the instrument is retrieved before the completion sequence is reported to the mission controller.

Refer to [Winch Controller](../mission_scripts/winch_controller.md) for the sampling sequence and depth calibration.

## Uploading the Mission

Once the mission has been configured:

1. Review the waypoint locations and navigation path.
2. Confirm that all intended sampling locations are included.
3. Check the mission's navigation and speed settings.
4. Upload the mission to the BlueBoat.
5. Verify that the uploaded mission matches the planned route.

The Lua mission controller reads the available mission commands during initialization.

:::{note}
The current script identifies sampling waypoints when it first detects an uploaded mission.

If the mission is subsequently replaced or modified, the stored waypoint list is not automatically refreshed.

Reload or restart the mission controller as appropriate to ensure it uses the updated mission.
:::

## Mission Execution Behavior

During operation, the controller coordinates navigation and sampling using the following sequence:

1. Monitor the active navigation command.
2. Identify an eligible sampling waypoint.
3. Request `LOITER` mode.
4. Send the start command to the Arduino.
5. Monitor the sampling sequence through serial responses.
6. Receive the sampling-completion acknowledgment.
7. Mark the waypoint index as processed.
8. Request a return to `AUTO` mode.
9. Continue monitoring subsequent waypoints.

The Lua script prevents repeated triggering of a waypoint index that has already been marked as completed during the same script execution.

## Pre-Mission Review

Before executing an autonomous mission, verify the following:

- [ ] The planned route is clear of known obstacles.
- [ ] Water depth is sufficient for the intended instrument deployment.
- [ ] The mission has been uploaded successfully.
- [ ] All navigation waypoints intended for sampling are correctly configured.
- [ ] The intended mission-controller behavior has been verified.
- [ ] The winch depth configuration is appropriate for the survey location.
- [ ] GPS and vehicle navigation systems are operational.
- [ ] Battery capacity is sufficient for navigation and sampling.
- [ ] A safe intervention and recovery procedure is available.

## Related Documentation

- [Mission Controller](../mission_scripts/mission_controller.md)
- [Winch Controller](../mission_scripts/winch_controller.md)
- [Field Deployment](deployment.md)
- [Troubleshooting](../troubleshooting.md)

## References

- [QGroundControl Documentation](https://docs.qgroundcontrol.com/)
- [ArduPilot Rover Documentation](https://ardupilot.org/rover/)
- [ArduPilot Mission Commands](https://mavlink.io/en/messages/common.html#mav_commands)