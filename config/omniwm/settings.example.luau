--!strict

-- bin/install.sh link copies this file to settings.luau only when missing.
-- Edit App Rules, Launcher and displays in OmniWM. Edit shared groups in settings-shared.luau.
local shared = require("./settings-shared")

local settings: OmniWMSettings = {
    appRules = {
        {
            bundleId = "com.openai.codex",
            id = "6A31F08A-4051-4354-B439-42F4C71894A3",
            minHeight = 600,
            minWidth = 800,
        },
        {
            bundleId = "com.eltima.cmd1.pro.mas",
            id = "4BA546DA-2875-4BEF-B13F-1539E833B1A0",
            minHeight = 550,
            minWidth = 950,
        },
        {
            bundleId = "com.google.Chrome",
            id = "486CEFA6-69AA-4A3C-AF27-BCD38F4F138B",
            minHeight = 375,
            minWidth = 500,
        },
        {
            bundleId = "com.microsoft.edgemac",
            id = "72877CB9-C721-4940-89C9-E1C82ABD819C",
            minHeight = 400,
            minWidth = 500,
        },
        {
            bundleId = "dev.zed.Zed",
            id = "979F05F4-FFA2-4EDD-B23F-08A9944C759F",
            minHeight = 240,
            minWidth = 360,
        },
        {
            bundleId = "com.apple.Safari",
            id = "81426D13-C1A5-475E-AFBC-00BBA05042D0",
            minHeight = 220,
            minWidth = 574,
        },
        {
            bundleId = "app.zen-browser.zen",
            id = "1CF39647-F30D-4E76-9686-79B551F1B094",
            minHeight = 495,
            minWidth = 500,
        },
        {
            bundleId = "org.mozilla.firefox",
            id = "005C00D3-F665-47F8-BDAE-D80790E9E46B",
            minHeight = 120,
            minWidth = 500,
        },
        {
            bundleId = "company.thebrowser.dia",
            id = "C21156B1-0224-4998-97E3-8F4FA65B9F3B",
            minHeight = 420,
            minWidth = 500,
        },
        {
            bundleId = "com.spotify.client",
            id = "2DE9390B-0DB4-4D0C-9ABA-06F76F1D4EA9",
            minHeight = 600,
            minWidth = 800,
        },
        {
            bundleId = "com.hnc.Discord",
            id = "AF752D95-8497-4844-BE20-4C93E73BAEF2",
            minHeight = 500,
            minWidth = 800,
        },
        {
            bundleId = "com.mitchellh.ghostty",
            id = "7876C9EF-437E-4D4F-9C27-B1B02F4AABCE",
            minHeight = 48,
            minWidth = 90,
        },
        {
            bundleId = "com.microsoft.Outlook",
            id = "8ECAB78B-BCDD-4245-BC25-1609A49B1C86",
            minHeight = 650,
            minWidth = 930,
        },
        {
            bundleId = "com.apple.MobileSMS",
            id = "552FB77D-BF0E-4737-90A6-B5BC6986C579",
            minHeight = 320,
            minWidth = 660,
        },
        {
            bundleId = "org.yuanli.utools",
            id = "2BC93E3C-B44C-4AAB-AC41-6965C098BB37",
            layout = "float",
        },
        {
            assignToWorkspace = "4",
            axRole = "AXWindow",
            axSubrole = "AXStandardWindow",
            bundleId = "com.liguangming.Shadowrocket",
            id = "F2D86102-02A8-41AE-8650-DFF46954751A",
            layout = "float",
        },
        {
            axRole = "AXWindow",
            axSubrole = "AXStandardWindow",
            bundleId = "com.mitchellh.ghostty",
            id = "EB1CF533-50B7-41C8-B0C6-335946102A0D",
            initialContainerPrimarySpan = 0.7,
        },
        {
            bundleId = "com.microsoft.VSCode",
            id = "A704BDB6-4F1F-418B-B107-787302A37A15",
            initialContainerPrimarySpan = 0.7,
        },
    },
    appTheming = shared.appTheming,
    appearance = shared.appearance,
    borders = shared.borders,
    clipboard = shared.clipboard,
    commandPalette = shared.commandPalette,
    dwindle = shared.dwindle,
    focus = shared.focus,
    gaps = shared.gaps,
    general = shared.general,
    gestures = shared.gestures,
    hiddenBar = shared.hiddenBar,
    hotkeys = shared.hotkeys,
    island = shared.island,
    keyboardModes = shared.keyboardModes,
    launcher = {
        appFolders = {},
        cliFolders = {},
        entries = {
            {
                arguments = {},
                command = "nvim",
                id = "D16FA321-3910-4AF0-9134-BBD18B4E264C",
                interpreter = "",
                keywords = "nvim neovim lazyvim projects",
                kind = "command",
                name = "OhMyDotfiles",
                path = "",
                shell = "defaultShell",
                shellExecutable = "",
                terminal = "builtIn",
                workingDirectory = "~/Github/mydotfiles",
            },
        },
        shell = "system",
        shellExecutable = "",
        terminal = "ghostty",
    },
    monitorBarOverrides = {},
    monitorDwindleOverrides = {},
    monitorGapOverrides = {},
    monitorNiriOverrides = {},
    monitorOrientationOverrides = {},
    mouseWarp = shared.mouseWarp,
    niri = shared.niri,
    overview = shared.overview,
    quakeTerminal = shared.quakeTerminal,
    routing = {
        arrangements = {},
        mode = "macOS",
    },
    scratchpads = shared.scratchpads,
    shellPermissions = shared.shellPermissions,
    statusBar = shared.statusBar,
    statusMenu = shared.statusMenu,
    windowSwitcher = shared.windowSwitcher,
    workspaceBar = shared.workspaceBar,
    workspaces = {
        {
            id = "AD36F001-C57E-41A5-AC1D-DF5249D007F0",
            layoutType = "default",
            monitorAssignment = {
                type = "main",
            },
            name = "1",
        },
        {
            id = "454CECD4-5E9D-4ED1-95D7-979D48817F5F",
            layoutType = "default",
            monitorAssignment = {
                type = "main",
            },
            name = "2",
        },
        {
            id = "BEB842B5-E894-4791-9FD1-397C3CDD3538",
            layoutType = "default",
            monitorAssignment = {
                type = "main",
            },
            name = "3",
        },
        {
            id = "248AA883-2261-4D45-943C-79C0E46A232B",
            layoutType = "default",
            monitorAssignment = {
                type = "main",
            },
            name = "4",
        },
        {
            displayName = "Q",
            id = "8B8C45D6-CE9E-41D9-BD50-BE4989D5E3DE",
            layoutType = "default",
            monitorAssignment = {
                type = "secondary",
            },
            name = "5",
        },
        {
            displayName = "W",
            id = "5953F2BF-A378-4266-91B2-287174C4FA4D",
            layoutType = "default",
            monitorAssignment = {
                type = "secondary",
            },
            name = "6",
        },
        {
            displayName = "E",
            id = "A7D5E104-6985-4516-8ED5-07F144F2A33D",
            layoutType = "default",
            monitorAssignment = {
                type = "secondary",
            },
            name = "7",
        },
        {
            displayName = "R",
            id = "B8D6E205-7086-4617-9FD2-408D4DDE464E",
            layoutType = "default",
            monitorAssignment = {
                type = "secondary",
            },
            name = "8",
        },
    },
}

return settings
