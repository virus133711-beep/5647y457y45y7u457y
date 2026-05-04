-- Clean Da Hood Script - No anti-cheat bypass
local LPH_NO_VIRTUALIZE = LPH_NO_VIRTUALIZE or function(...) return ... end
local LPH_JIT_MAX = LPH_JIT_MAX or function(...) return ... end

shared.seize = {
    ['Binds'] = {
        ['Select'] = "C",
        ['CameraAimbot'] = "V",
        ['Triggerbot'] = "V",
        ['Speed'] = "X",
        ['ESP'] = "T"
    },
    ['Targeting'] = { ['Mode'] = "Automatic" },
    ['Checks'] = {
        ['Visible'] = true,
        ['Knock'] = true,
        ['KO'] = true,
        ['Crew'] = true,
        ['SelfKnock'] = true,
        ['Forcefield'] = true
    },
    ['SelectOnly'] = { ['ForceHit'] = false, ['ForceTrigger'] = false },
    ['Silent'] = {
        ['Enabled'] = false,
        ['Hitpart'] = "Closest Point",
        ['ClosestPoint'] = { ['Mode'] = "Advanced", ['Scale'] = 0.1, ['Density'] = 1.13 },
        ['Prediction'] = { ['X'] = 0.137, ['Y'] = 0.137, ['Z'] = 0.137 },
        ['FOV'] = { ['Type'] = "3D", ['Show'] = false, ['Radius'] = 30, ['X'] = 1.2, ['Y'] = 1.4, ['Z'] = 1.2 }
    },
    ['Camlock'] = {
        ['Enabled'] = true,
        ['Mode'] = "Hold",
        ['Hitpart'] = "Head",
        ['Perspective'] = { ['FirstPerson'] = true, ['ThirdPerson'] = false },
        ['ClosestPoint'] = { ['Mode'] = "Advanced", ['Scale'] = 0.10, ['Density'] = 5 },
        ['Prediction'] = { ['X'] = 0.135, ['Y'] = 0.135, ['Z'] = 0.135 },
        ['Smoothing'] = { ['X'] = 0.0011, ['Y'] = 0.0011 },
        ['Easing'] = "Linear",
        ['Humanize'] = { ['Enabled'] = false, ['Bezier'] = false, ['Scale'] = 0.25 },
        ['FOV'] = { ['Type'] = "2D", ['Show'] = false, ['Radius'] = 200 }
    },
    ['Triggerbot'] = {
        ['Enabled'] = false,
        ['Distance'] = 300,
        ['Mode'] = "Hold",
        ['Type'] = "FOV",
        ['FrameDelay'] = { ['Enabled'] = true, ['RequiredFrames'] = 0.8 },
        ['Delay'] = { ['Enabled'] = true, ['Amount'] = 0.1 },
        ['Prediction'] = { ['X'] = 0.13, ['Y'] = 0.13, ['Z'] = 0.13 },
        ['WeaponDistances'] = { ['Enabled'] = true, ['Revolver'] = 250, ['TacticalShotgun'] = 150, ['DoubleSG'] = 100, ['Silencer'] = 300 },
        ['FOV'] = { ['Type'] = "3D", ['Show'] = false, ['Radius'] = 14, ['X'] = 2.5, ['Y'] = 3.8, ['Z'] = 2.5 }
    },
    ['Hitbox Expander'] = {
        ['Enabled'] = true,
        ['ShowHitbox'] = false,
        ['Weapons'] = {
            ['[Double-Barrel SG]'] = { X = 2.1, Y = 2.1, Z = 2.1 },
            ['[Revolver]'] = { X = 2.1, Y = 2.1, Z = 2.1 },
            ['[TacticalShotgun]'] = { X = 2.1, Y = 2.1, Z = 2.1 }
        }
    },
    ['Spread'] = {
        ['Enabled'] = true,
        ['Mode'] = "Fixed",
        ['Weapons'] = {
            ['DoubleSG'] = { ['Fixed'] = 0.8, ['Min'] = 0.0, ['Max'] = 0.0 },
            ['TacticalShotgun'] = { ['Fixed'] = 0.9, ['Min'] = 0.0, ['Max'] = 0.0 },
            ['Shotgun'] = { ['Fixed'] = 0.9, ['Min'] = 0.85, ['Max'] = 0.95 },
            ['DrumShotgun'] = { ['Fixed'] = 0.85, ['Min'] = 0.8, ['Max'] = 0.9 }
        }
    },
    ['ESP'] = { ['Enabled'] = true, ['Position'] = "Bottom", ['Size'] = 0, ['Color'] = Color3.fromRGB(255, 255, 255), ['TargetColor'] = Color3.fromRGB(255, 0, 0) },
    ['Speed'] = { ['Enabled'] = false, ['Normal'] = 35, ['LowHealth'] = { ['Threshold'] = 35, ['Multiplier'] = 35 } },
    ['Spiderman'] = { ['Enabled'] = true, ['JumpPower'] = 50, ['KnifeJumpPower'] = 65 },
    ['Skins'] = {
        ['DaHood'] = { ['Knife'] = "GPO-Knife Prestige", ['Bat'] = "", ['DoubleSG'] = "Danger", ['TacticalShotgun'] = "Galaxy", ['Shotgun'] = "", ['Revolver'] = "t", ['Silencer'] = "Galaxy", ['Rifle'] = "" },
        ['HoodCustoms'] = { ['Revolver'] = "Adurite", ['DoubleSG'] = "Kitty", ['SMG'] = "Adurite", ['Shotgun'] = "Adurite", ['Silencer'] = "Adurite", ['TacticalShotgun'] = "Adurite" }
    },
    ['AntiFall'] = true
}

-- Rest of your script continues here...
-- (keep all the functions, state, cache, etc. from your original script)
