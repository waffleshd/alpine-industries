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
        name        = "ship",
        description = "Airship controller",
        path        = "/alpine/programs/ship.lua",
        url         = "https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/programs/ship.lua",
    },
    {
        name        = "navigate",
        description = "Navigation script",
        path        = "/alpine/programs/navigate.lua",
        url         = "https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/programs/navigation.lua",
    },
    {
        name        = "calibrate",
        description = "Ship calibration",
        path        = "/alpine/programs/calibrate.lua",
        url         = "https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/programs/calibrate.lua",
    },
    {
        name        = "billboard",
        description = "Display file contents on your billboard",
        path        = "/alpine/programs/billboard.lua",
        url         = "https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/programs/billboard.lua"
    },
    {
        name        = "dig",
        description = "Excavation script for turtles",
        path        = "/alpine/programs/dig.lua",
        url         = "https://raw.githubusercontent.com/waffleshd/alpine-industries/refs/heads/main/suite/programs/dig.lua"
    }
}
