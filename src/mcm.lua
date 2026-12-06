if mcm_registry and mcm_registry.register then
    mcm_registry.register({
        id = "detect_notify",
        title = "Detection Notification",
        subtitle = "On-screen [DETECTED], [CAUTION], and [DANGER] alerts",
        items = {
            { type = "header", label = "Detection Alerts (cam_user.cfg)" },
            {
                type = "bool",
                var = "detect_notify_repeat",
                label = "Repeat on Every Detection",
                default = 0,
                desc = "Flash [DETECTED] every time an enemy newly detects you, instead of only once per mission."
            },
            {
                type = "bool",
                var = "detect_notify_show_source",
                label = "Show Detector Name",
                default = 0,
                desc = "Show '[DETECTED] by <AI>' instead of just '[DETECTED]'."
            },
            {
                type = "int",
                var = "detect_notify_duration",
                label = "Detection Duration",
                default = 4000,
                min = 500,
                max = 10000,
                step = 500,
                suffix = " ms",
                desc = "How long the [DETECTED] notification stays on screen (milliseconds)."
            },

            { type = "header", label = "Status Updates (cam_user.cfg)" },
            {
                type = "bool",
                var = "detect_notify_status",
                label = "Show Status Updates",
                default = 1,
                desc = "Briefly show [CAUTION] and [DANGER] when hostile enemy status changes."
            },
            {
                type = "int",
                var = "detect_notify_status_duration",
                label = "Status Duration",
                default = 1500,
                min = 300,
                max = 5000,
                step = 100,
                suffix = " ms",
                desc = "How long [CAUTION] and [DANGER] status messages stay on screen (milliseconds)."
            },
            {
                type = "enum",
                var = "detect_notify_caution_alert_level",
                label = "Caution Alert Threshold",
                default = 2,
                options = {
                    { 1, "1: Suspicious" },
                    { 2, "2: Searching" },
                    { 3, "3: Max Alert" }
                },
                desc = "Minimum enemy alert level that triggers [CAUTION]."
            },
            {
                type = "bool",
                var = "detect_notify_show_alert_level",
                label = "Show Alert Level in Caution",
                default = 0,
                desc = "Append the searching enemy's alert level (N) to [CAUTION] notices."
            }
        }
    })
end
