-- Alpine Industries : program registry
-- Add an entry per program you offer. The CLI reads this for
-- `programs`, `install`, `run`, and tab-completion.
--
--   name        : what users type
--   description : one-liner shown in `programs`
--   path        : where the program lives on the computer
--   url         : raw download URL (GitHub raw, pastebin raw, etc.)
return {
    {
        name        = "shipctl",
        description = "Airship control panel (throttle, heading, altitude)",
        path        = "/alpine/programs/shipctl.lua",
        url         = "https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/shipctl.lua",
    },
    {
        name        = "dockmon",
        description = "Dock & hangar status monitor",
        path        = "/alpine/programs/dockmon.lua",
        url         = "https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/dockmon.lua",
    },
    {
        name        = "fuelwatch",
        description = "Fuel & stress-level monitoring",
        path        = "/alpine/programs/fuelwatch.lua",
        url         = "https://raw.githubusercontent.com/YOUR_USER/YOUR_REPO/main/fuelwatch.lua",
    },
}
