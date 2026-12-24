-- Alpine Industries : branding + settings
return {
    company = "ALPINE INDUSTRIES",
    tagline = "Airships & Automation",
    version = "1.1.0",
    prompt  = "alpine> ",

    -- Mountain logo, drawn centered on the splash screen
    logo = {
        "      /\\        ",
        "     /  \\  /\\   ",
        "    /    \\/  \\  ",
        "   /  /\\     \\  ",
    },

    colors = {
        bg         = colors.black,
        fg         = colors.white,
        accent     = colors.cyan,
        accentText = colors.black,
        pressed    = colors.lightBlue,
        dim        = colors.gray,
        good       = colors.lime,
        bad        = colors.red,
        warn       = colors.yellow,
    },
}
