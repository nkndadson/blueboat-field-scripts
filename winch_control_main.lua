-- ardupilot lua scripting: https://ardupilot.org/rover/docs/common-lua-scripts.html#mavlink-commands
--                          https://github.com/ArduPilot/ardupilot/blob/867e70e2366d0d2f9bfed7325e7094fd53bff0d8/libraries/AP_Scripting/docs/docs.lua
--                          https://github.com/ArduPilot/ardupilot/blob/master/libraries/AP_Scripting/generator/description/bindings.desc
--                          https://ardupilot.org/copter/docs/common-lua-binding-syntax.html

-- External devices. https://bluerobotics.com/learn/connecting-your-device-with-navigator-and-blueos/

-- https://ardupilot.org/rover/docs/parameters.html#servo14-function-servo-output-function

-- mission() stuff: https://github.com/ArduPilot/ardupilot/blob/master/libraries/AP_Scripting/docs/docs.lua

-- MAVLink Messages https://mavlink.io/en/messages/ardupilotmega.html

-- Debug
local DEBUG = false
local DEBUG_START_DELAY_MS = 3000
local DEBUG_STARTED = false
local DEBUG_WAYPOINT_INDEX = 1
local DEBUG_LAST_WAYPOINT_INDEX = 3
local DEBUG_COMPLETE = false

-- Script Parameters
local WINCH_RUN_INTERVAL_MS = 500
local TIMEOUT_MS = 270000
local MAX_RETRIES = math.ceil(TIMEOUT_MS / WINCH_RUN_INTERVAL_MS)
local retry_count = 0
local collection_heartbeat = 0
local HEARTBEAT_INTERVAL = 30000
local MAX_COLLECTION_HEARTBEAT = math.ceil(HEARTBEAT_INTERVAL / WINCH_RUN_INTERVAL_MS)
local SCRIPT_START_MS = 0

-- MAVLink Parameters
-- https://github.com/ArduPilot/mavlink/blob/master/message_definitions/v1.0/common.xml#L1008https://github.com/ArduPilot/mavlink/blob/master/message_definitions/v1.0/common.xml#L1008
local MAV_CMD_NAV_WAYPOINT = 16

-- Vehicle Modes
local MODE_MANUAL = 0
local MODE_HOLD = 4
local MODE_LOITER = 5
local MODE_AUTO = 10

-- State
local STARTED_RECORDING = false
local WAITING_FOR_MESSAGE = false
local winch_state = 0
local last_command = nil

-- Message Mapping
local arduino_states = {
    [21] = "Idle",
    [22] = "Starting Data Collection",
    [23] = "Collecting Data",
    [24] = "Data Collection Complete",
    [25] = "Stopped Data Collection",
    [26] = "Error"
}

local mission_was_active = false


-- Arduino Serial Setup
local ARDUINO_BAUD_RATE = 115200
local arduino_port = serial:find_serial(0)

if arduino_port == nil then
    gcs:send_text(6, "No serial port found")
    return
end

arduino_port:begin(uint32_t(ARDUINO_BAUD_RATE))
arduino_port:set_flow_control(0)

gcs:send_text(6, "Arduino Port Established at " .. tostring(arduino_port))

-- Mission Specifics
local winch_waypoints = {}
local locations_collected = {}

-- -- Get current time in ms
-- local function millis()
--     return AP_HAL.millis()
-- end

-- Get the current mission index, or return debug index if in debug mode
local function current_nav_index()
    if DEBUG then
        return DEBUG_WAYPOINT_INDEX
    end
    return mission:get_current_nav_index()
end

-- Get the data collection points from the mission
local function get_data_collection_points()

    local mission_commands = mission:num_commands()
    local data_collection_points = {}

    for i=0, mission_commands-1 do
        -- Retrieve current MAV command
        local command = mission:get_item(i)

        -- Check if the command is a navigation waypoint
        if command:command() == MAV_CMD_NAV_WAYPOINT then
            table.insert(data_collection_points, command)
        end
    end

    gcs:send_text(6, "Waypoints: " .. #data_collection_points)
    return data_collection_points
end

-- Check if the mission is running or paused
local function active_mission()
    return (vehicle:get_mode() == MODE_AUTO or vehicle:get_mode() == MODE_LOITER) and current_nav_index() > 0
end

-- Advance debug waypoint index
local function advance_debug_waypoint()
    if not DEBUG then return end
    if DEBUG_WAYPOINT_INDEX < DEBUG_LAST_WAYPOINT_INDEX then
        DEBUG_WAYPOINT_INDEX = DEBUG_WAYPOINT_INDEX + 1
        gcs:send_text(6, string.format(
            "[DEBUG] Advanced to waypoint %d",
            DEBUG_WAYPOINT_INDEX
        ))
    else
        DEBUG_COMPLETE = true
        gcs:send_text(6, "[DEBUG] Completed all waypoints")
    end
end

local function lower_winch_at_current_waypoint()
    local current_index = current_nav_index()

    for _, done_idx in ipairs(locations_collected) do
        if done_idx == current_index then
            return false
        end
    end

    for _, waypoint_idx in ipairs(winch_waypoints) do
        if waypoint_idx:seq() == current_index then
            return true
        end
    end

    return false
end

local function handle_start_data_collection()
    gcs:send_text(6, "Collecting data at waypoint " .. current_nav_index())   
    WAITING_FOR_MESSAGE = true
    retry_count = 0
    collection_heartbeat = 0 
end

local function handle_collecting_data()
    WAITING_FOR_MESSAGE = true
    collection_heartbeat = collection_heartbeat + 1
    if collection_heartbeat > MAX_COLLECTION_HEARTBEAT then
        gcs:send_text(6, string.format(
            "Still collecting at waypoint %d",
            current_nav_index()
        ))
        collection_heartbeat = 0
    end

end

local function handle_data_collection_complete()
    gcs:send_text(6, "Collection complete. Sending stop command")
    arduino_port:write(25)
    last_command = 25
    retry_count = 0
    collection_heartbeat = 0 

    WAITING_FOR_MESSAGE = true

end

local function handle_stop_data_collection()
    gcs:send_text(6, "Stop acknowledged")
    table.insert(locations_collected, current_nav_index())

    if DEBUG then
        advance_debug_waypoint()
        DEBUG_STARTED = false
    else

        if vehicle:get_mode() == MODE_LOITER then
            vehicle:set_mode(MODE_AUTO)
        end
    end 
    WAITING_FOR_MESSAGE = false
    STARTED_RECORDING = false
end

local function handle_error()
    gcs:send_text(6, "Error")
end

local state_handlers = {
    [22] = handle_start_data_collection,
    [23] = handle_collecting_data,
    [24] = handle_data_collection_complete,
    [25] = handle_stop_data_collection,
    [26] = handle_error
}

local function handle_state()
    local handler = state_handlers[winch_state]
    if handler then handler() end
end

-- local last_state = nil

local function drain_serial()
    local bytes_in_serial = arduino_port:available()
    local got_message = false

    while bytes_in_serial > 0 and WAITING_FOR_MESSAGE do
        local serial_byte = arduino_port:read()
        winch_state = serial_byte
        retry_count = 0
        got_message = true

        if DEBUG then
            gcs:send_text(6, string.format(
                "[DEBUG] %d (%s)",
                winch_state,
                arduino_states[winch_state] or "Unknown"
            ))
        end

        gcs:send_text(6, string.format(
            "[SERIAL LOG] Got: 0x%02X",
            winch_state))
        handle_state()
        bytes_in_serial = arduino_port:available()
    end
    return got_message
end

local function operation_loop()
    local mission_is_active = active_mission()

    if mission_is_active then
        mission_was_active = true
        winch_loop()
    else
        if mission_was_active then
            arduino_port:write(21)
            last_command = 21
            gcs:send_text(6, "Mission paused or ended. Sending idle command to Arduino.")
        end
        mission_was_active = false
        WAITING_FOR_MESSAGE = false
        retry_count = 0
        collection_heartbeat = 0 
        STARTED_RECORDING = false
    end
    return operation_loop, WINCH_RUN_INTERVAL_MS
end

local function run_mission()
    if lower_winch_at_current_waypoint() and not STARTED_RECORDING then
        vehicle:set_mode(MODE_LOITER)
        arduino_port:write(22)
        last_command = 22
        WAITING_FOR_MESSAGE = true
        STARTED_RECORDING = true
        gcs:send_text(6, "Collecting data at waypoint " .. current_nav_index())
        return
    end
end

local function run_debug()
    if DEBUG_COMPLETE then
        return
    end
    
    if DEBUG_STARTED or STARTED_RECORDING or WAITING_FOR_MESSAGE then
        return
    end

    -- if (millis() - SCRIPT_START_MS) < DEBUG_START_DELAY_MS then
    --     return
    -- end
    
    gcs:send_text(6, string.format(
            "[DEBUG] Simulating arrival at waypoint %d",
            DEBUG_WAYPOINT_INDEX
        ))
    arduino_port:write(22)
    last_command = 22
    WAITING_FOR_MESSAGE = true
    STARTED_RECORDING = true
    DEBUG_STARTED = true
    gcs:send_text(6, "[DEBUG] Sent 22")

end

function winch_loop()
    local received = drain_serial()

    if received then
        return winch_loop, WINCH_RUN_INTERVAL_MS
    end

    if WAITING_FOR_MESSAGE then
        retry_count = retry_count + 1
        if retry_count > MAX_RETRIES and last_command then
            gcs:send_text(6, "Arduino Response Timeout")
            retry_count = 0
            collection_heartbeat = 0
            arduino_port:write(last_command)
            gcs:send_text(6, "Timeout, resending cmd "..tostring(last_command))
        end
    end

    if DEBUG then
        run_debug()
    else
        run_mission()
    end

    return winch_loop, WINCH_RUN_INTERVAL_MS
end

local function wait_for_mission()
    local num_mission_commands = mission:num_commands()
    if num_mission_commands > 0 then
      gcs:send_text(6, "Mission loaded, "..num_mission_commands.." waypoints")
      winch_waypoints = get_data_collection_points()
    --   last_state = nil
      return operation_loop, 100
    else
      gcs:send_text(6, "Waiting for mission upload...")
      return wait_for_mission, 5000
    end
end


function main()
    -- SCRIPT_START_MS = millis()
    gcs:send_text(6, "Started Winch Controller")

    if DEBUG then
        gcs:send_text(6, "[DEBUG] Auto-starting in " .. tostring(DEBUG_START_DELAY_MS) .. " ms...")
        return winch_loop, DEBUG_START_DELAY_MS
    end


    gcs:send_text(6, "Waiting for mission upload...")
    return wait_for_mission, 1000
end

return main, 5000


-- random references
-- https://github.com/vshie/luascript_library_BlueRobotics/tree/main