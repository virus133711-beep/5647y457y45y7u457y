-- ============================================
-- KEY SYSTEM WITH HWID LOCKING
-- ============================================

local keySystem = {}

-- Configuration - CHANGE THIS TO YOUR SERVER IP
keySystem.apiURL = "http://176.100.36.119:5001/api/verify"

-- Generate unique HWID for the user
function keySystem.getHWID()
    local players = game:GetService("Players")
    local lp = players.LocalPlayer
    local userId = lp.UserId
    local accountAge = lp.AccountAge
    
    -- Get graphics card info (if available)
    local graphicsInfo = ""
    local success, result = pcall(function()
        return settings().Rendering.GraphicsMode
    end)
    if success then graphicsInfo = tostring(result) end
    
    -- Get screen resolution
    local viewportSize = workspace.CurrentCamera.ViewportSize
    local screenInfo = tostring(viewportSize.X) .. "x" .. tostring(viewportSize.Y)
    
    -- Combine for unique HWID
    local hwidString = tostring(userId) .. ":" .. tostring(accountAge) .. ":" .. graphicsInfo .. ":" .. screenInfo
    
    -- Create a hash
    local hash = ""
    for i = 1, #hwidString do
        hash = hash .. string.format("%02x", string.byte(hwidString, i))
    end
    
    return hash:sub(1, 32)
end

-- Verify key with your server
function keySystem.verifyKey(key)
    local http = game:GetService("HttpService")
    local players = game:GetService("Players")
    local hwid = keySystem.getHWID()
    
    local data = {
        key = key,
        hwid = hwid,
        username = players.LocalPlayer.Name
    }
    
    local requestFunc = syn and syn.request or request or http_request or (http and http.request)
    
    if not requestFunc then
        return false, "No HTTP request method available!"
    end
    
    local success, response = pcall(function()
        return requestFunc({
            Url = keySystem.apiURL,
            Method = "POST",
            Headers = {
                ["Content-Type"] = "application/json"
            },
            Body = http:JSONEncode(data)
        })
    end)
    
    if success and response and response.Body then
        local result = http:JSONDecode(response.Body)
        
        if result.success then
            return true, "Key verified successfully!"
        else
            if result.message == "INVALID_KEY" then
                return false, "Invalid license key!"
            elseif result.message == "KEY_EXPIRED" then
                return false, "License key has expired!"
            elseif result.message == "WRONG_HWID" then
                return false, "This key is locked to another HWID!"
            else
                return false, "Verification failed: " .. result.message
            end
        end
    end
    
    return false, "Could not connect to license server!"
end

-- Save verified key locally
function keySystem.saveKey(key)
    pcall(function()
        local encrypted = ""
        for i = 1, #key do
            encrypted = encrypted .. string.format("%02x", string.byte(key, i))
        end
        writefile("license.dat", encrypted)
    end)
end

-- Load saved key
function keySystem.loadSavedKey()
    local success, data = pcall(function()
        return readfile("license.dat")
    end)
    
    if success and data then
        local key = ""
        for i = 1, #data, 2 do
            key = key .. string.char(tonumber(data:sub(i, i+1), 16) or 0)
        end
        return key
    end
    return nil
end

-- Check for saved license
function keySystem.checkSavedLicense()
    local savedKey = keySystem.loadSavedKey()
    if savedKey then
        local valid, _ = keySystem.verifyKey(savedKey)
        return valid
    end
    return false
end

-- Show loading screen
function keySystem.showLoading()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "LoadingGUI"
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = game:GetService("CoreGui")
    
    local frame = Instance.new("Frame")
    frame.Size = UDim2.new(0, 300, 0, 150)
    frame.Position = UDim2.new(0.5, -150, 0.5, -75)
    frame.BackgroundColor3 = Color3.new(0.1, 0.1, 0.1)
    frame.BorderSizePixel = 0
    frame.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = frame
    
    local loadingText = Instance.new("TextLabel")
    loadingText.Size = UDim2.new(1, 0, 1, 0)
    loadingText.BackgroundTransparency = 1
    loadingText.Text = "Verifying License..."
    loadingText.TextColor3 = Color3.new(1, 1, 1)
    loadingText.TextSize = 16
    loadingText.Font = Enum.Font.GothamBold
    loadingText.Parent = frame
    
    return screenGui
end

-- Show key input GUI
function keySystem.showInputGUI()
    local screenGui = Instance.new("ScreenGui")
    screenGui.Name = "KeySystemGUI"
    screenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    screenGui.Parent = game:GetService("CoreGui")
    
    local background = Instance.new("Frame")
    background.Size = UDim2.new(1, 0, 1, 0)
    background.BackgroundColor3 = Color3.new(0, 0, 0)
    background.BackgroundTransparency = 0.5
    background.Parent = screenGui
    
    local mainFrame = Instance.new("Frame")
    mainFrame.Size = UDim2.new(0, 400, 0, 250)
    mainFrame.Position = UDim2.new(0.5, -200, 0.5, -125)
    mainFrame.BackgroundColor3 = Color3.new(0.15, 0.15, 0.15)
    mainFrame.BorderSizePixel = 0
    mainFrame.ClipsDescendants = true
    mainFrame.Parent = screenGui
    
    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 8)
    corner.Parent = mainFrame
    
    local title = Instance.new("TextLabel")
    title.Size = UDim2.new(1, 0, 0, 40)
    title.Position = UDim2.new(0, 0, 0, 0)
    title.BackgroundColor3 = Color3.new(0.2, 0.2, 0.2)
    title.Text = "LICENSE VERIFICATION"
    title.TextColor3 = Color3.new(1, 1, 1)
    title.TextSize = 18
    title.Font = Enum.Font.GothamBold
    title.BorderSizePixel = 0
    title.Parent = mainFrame
    
    local titleCorner = Instance.new("UICorner")
    titleCorner.CornerRadius = UDim.new(0, 8)
    titleCorner.Parent = title
    
    local hwidLabel = Instance.new("TextLabel")
    hwidLabel.Size = UDim2.new(0.9, 0, 0, 20)
    hwidLabel.Position = UDim2.new(0.05, 0, 0.2, 0)
    hwidLabel.BackgroundTransparency = 1
    hwidLabel.Text = "HWID: " .. keySystem.getHWID():sub(1, 16) .. "..."
    hwidLabel.TextColor3 = Color3.new(0.6, 0.6, 0.6)
    hwidLabel.TextSize = 11
    hwidLabel.Font = Enum.Font.Code
    hwidLabel.TextXAlignment = Enum.TextXAlignment.Center
    hwidLabel.Parent = mainFrame
    
    local inputLabel = Instance.new("TextLabel")
    inputLabel.Size = UDim2.new(0.9, 0, 0, 20)
    inputLabel.Position = UDim2.new(0.05, 0, 0.3, 0)
    inputLabel.BackgroundTransparency = 1
    inputLabel.Text = "Enter License Key:"
    inputLabel.TextColor3 = Color3.new(0.8, 0.8, 0.8)
    inputLabel.TextSize = 14
    inputLabel.Font = Enum.Font.Gotham
    inputLabel.TextXAlignment = Enum.TextXAlignment.Center
    inputLabel.Parent = mainFrame
    
    local inputBox = Instance.new("TextBox")
    inputBox.Size = UDim2.new(0.8, 0, 0, 40)
    inputBox.Position = UDim2.new(0.1, 0, 0.45, 0)
    inputBox.BackgroundColor3 = Color3.new(0.08, 0.08, 0.08)
    inputBox.TextColor3 = Color3.new(1, 1, 1)
    inputBox.TextSize = 14
    inputBox.Font = Enum.Font.Gotham
    inputBox.PlaceholderText = "XXXX-XXXX-XXXX-XXXX"
    inputBox.PlaceholderColor3 = Color3.new(0.4, 0.4, 0.4)
    inputBox.Text = ""
    inputBox.ClearTextOnFocus = false
    inputBox.Parent = mainFrame
    
    local inputCorner = Instance.new("UICorner")
    inputCorner.CornerRadius = UDim.new(0, 4)
    inputCorner.Parent = inputBox
    
    local statusLabel = Instance.new("TextLabel")
    statusLabel.Size = UDim2.new(0.9, 0, 0, 30)
    statusLabel.Position = UDim2.new(0.05, 0, 0.7, 0)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Text = ""
    statusLabel.TextColor3 = Color3.new(1, 0.5, 0)
    statusLabel.TextSize = 12
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.TextXAlignment = Enum.TextXAlignment.Center
    statusLabel.Parent = mainFrame
    
    local verifyButton = Instance.new("TextButton")
    verifyButton.Size = UDim2.new(0.35, 0, 0, 35)
    verifyButton.Position = UDim2.new(0.1, 0, 0.85, 0)
    verifyButton.BackgroundColor3 = Color3.new(0.2, 0.6, 0.2)
    verifyButton.Text = "VERIFY"
    verifyButton.TextColor3 = Color3.new(1, 1, 1)
    verifyButton.TextSize = 14
    verifyButton.Font = Enum.Font.GothamBold
    verifyButton.Parent = mainFrame
    
    local verifyCorner = Instance.new("UICorner")
    verifyCorner.CornerRadius = UDim.new(0, 4)
    verifyCorner.Parent = verifyButton
    
    local cancelButton = Instance.new("TextButton")
    cancelButton.Size = UDim2.new(0.35, 0, 0, 35)
    cancelButton.Position = UDim2.new(0.55, 0, 0.85, 0)
    cancelButton.BackgroundColor3 = Color3.new(0.6, 0.2, 0.2)
    cancelButton.Text = "CANCEL"
    cancelButton.TextColor3 = Color3.new(1, 1, 1)
    cancelButton.TextSize = 14
    cancelButton.Font = Enum.Font.GothamBold
    cancelButton.Parent = mainFrame
    
    local cancelCorner = Instance.new("UICorner")
    cancelCorner.CornerRadius = UDim.new(0, 4)
    cancelCorner.Parent = cancelButton
    
    local buttonsEnabled = true
    
    verifyButton.MouseButton1Click:Connect(function()
        if not buttonsEnabled then return end
        buttonsEnabled = false
        
        local key = string.upper(string.gsub(inputBox.Text, "%s+", ""))
        
        if key == "" then
            statusLabel.Text = "Please enter a license key!"
            statusLabel.TextColor3 = Color3.new(1, 0.3, 0.3)
            buttonsEnabled = true
            return
        end
        
        statusLabel.Text = "Verifying..."
        statusLabel.TextColor3 = Color3.new(1, 0.5, 0)
        
        task.spawn(function()
            local valid, message = keySystem.verifyKey(key)
            
            if valid then
                statusLabel.Text = message
                statusLabel.TextColor3 = Color3.new(0.3, 1, 0.3)
                keySystem.saveKey(key)
                
                task.wait(1)
                screenGui:Destroy()
                -- Start the actual script
                keySystem.startScript()
            else
                statusLabel.Text = message
                statusLabel.TextColor3 = Color3.new(1, 0.3, 0.3)
                buttonsEnabled = true
            end
        end)
    end)
    
    cancelButton.MouseButton1Click:Connect(function()
        screenGui:Destroy()
        game:Shutdown()
    end)
    
    return screenGui
end

-- This function will hold your actual script
function keySystem.startScript()
    -- ============================================
    -- YOUR ORIGINAL SCRIPT STARTS HERE
    -- ============================================
    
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

        ['Targeting'] = {
            ['Mode'] = "Automatic"
        },

        ['Checks'] = {
            ['Visible'] = true,
            ['Knock'] = true,
            ['KO'] = true,
            ['Crew'] = true,
            ['SelfKnock'] = true,
            ['Forcefield'] = true
        },

        ['SelectOnly'] = {
            ['ForceHit'] = false,
            ['ForceTrigger'] = false
        },

        ['Silent'] = {
            ['Enabled'] = false,
            ['Hitpart'] = "Closest Point",
            ['ClosestPoint'] = {
                ['Mode'] = "Advanced",
                ['Scale'] = 0.1,
                ['Density'] = 1.13
            },
            ['Prediction'] = { ['X'] = 0.137, ['Y'] = 0.137, ['Z'] = 0.137 },
            ['FOV'] = {
                ['Type'] = "3D",
                ['Show'] = false,
                ['Radius'] = 30,
                ['X'] = 1.2,
                ['Y'] = 1.4,
                ['Z'] = 1.2
            }
        },

        ['Camlock'] = {
            ['Enabled'] = true,
            ['Mode'] = "Hold",
            ['Hitpart'] = "Head",
            ['Perspective'] = {
                ['FirstPerson'] = true,
                ['ThirdPerson'] = false
            },
            ['ClosestPoint'] = {
                ['Mode'] = "Advanced",
                ['Scale'] = 0.10,
                ['Density'] = 5
            },
            ['Prediction'] = { ['X'] = 0.135, ['Y'] = 0.135, ['Z'] = 0.135 },
            ['Smoothing'] = { ['X'] = 0.0011, ['Y'] = 0.0011 },
            ['Easing'] = "Linear",
            ['Humanize'] = {
                ['Enabled'] = false,
                ['Bezier'] = false,
                ['Scale'] = 0.25
            },
            ['FOV'] = {
                ['Type'] = "2D",
                ['Show'] = false,
                ['Radius'] = 200
            }
        },

        ['Triggerbot'] = {
            ['Enabled'] = false,
            ['Distance'] = 300,
            ['Mode'] = "Hold",
            ['Type'] = "FOV",
            
            ['FrameDelay'] = { 
                ['Enabled'] = true, 
                ['RequiredFrames'] = 0.8
            },

            ['Delay'] = {
                ['Enabled'] = true,
                ['Amount'] = 0.1
            },
            ['Prediction'] = { ['X'] = 0.13, ['Y'] = 0.13, ['Z'] = 0.13 },
            ['WeaponDistances'] = {
                ['Enabled'] = true,
                ['Revolver'] = 250,
                ['TacticalShotgun'] = 150,
                ['DoubleSG'] = 100,
                ['Silencer'] = 300
            },
            ['FOV'] = {
                ['Type'] = "3D",
                ['Show'] = false,
                ['Radius'] = 14,
                ['X'] = 2.5,
                ['Y'] = 3.8,
                ['Z'] = 2.5
            }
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

        ['ESP'] = {
            ['Enabled'] = true,
            ['Position'] = "Bottom",
            ['Size'] = 0,
            ['Color'] = Color3.fromRGB(255, 255, 255),
            ['TargetColor'] = Color3.fromRGB(255, 0, 0)
        },

        ['Speed'] = {
            ['Enabled'] = false,
            ['Normal'] = 35,
            ['LowHealth'] = {
                ['Threshold'] = 35,
                ['Multiplier'] = 35
            }
        },

        ['Spiderman'] = {
            ['Enabled'] = true,
            ['JumpPower'] = 50,
            ['KnifeJumpPower'] = 65
        },

        ['Skins'] = {
            ['DaHood'] = {
                ['Knife'] = "GPO-Knife Prestige",
                ['Bat'] = "",
                ['DoubleSG'] = "Danger",
                ['TacticalShotgun'] = "Galaxy",
                ['Shotgun'] = "",
                ['Revolver'] = "t",
                ['Silencer'] = "Galaxy",
                ['Rifle'] = ""
            },
            ['HoodCustoms'] = {
                ['Revolver'] = "Adurite",
                ['DoubleSG'] = "Kitty",
                ['SMG'] = "Adurite",
                ['Shotgun'] = "Adurite",
                ['Silencer'] = "Adurite",
                ['TacticalShotgun'] = "Adurite"
            }
        },

        ['AntiFall'] = true
    }

    local seize = {}
    local players = game:GetService('Players')
    local runservice = game:GetService('RunService')
    local uis = game:GetService('UserInputService')
    local rs = game:GetService('ReplicatedStorage')
    local lp = players.LocalPlayer
    local cam = workspace.CurrentCamera
    local mouse = lp:GetMouse()

    local state = {
        triggeractive = false, triggerhold = false, target = nil, ctrlheld = false,
        camlockactive = false, camlockhold = false, camtarget = nil, campart = nil,
        rightclick = false, walljumped = false, walljumpconn = nil, speedactive = false,
        currenttarget = nil, selectpressed = false, campressed = false, triggerpressed = false,
        speedpressed = false, esppressed = false,
        
        triggerFrameCount = 0,
        lastTriggerTarget = nil
    }

    local cache = {
        esp = {}, player = {}, knife = {}, skin = {}, defaulthrp = {},
        closestpoint = nil, closesttime = 0,
        target = { player = nil, root = nil, hitbox = nil, box = nil, trigger = nil, triggerbox = nil },
        fov = { silent2d = nil, trigger2d = nil, cam2d = nil }
    }

    local lastFrameNumber = 0

    local closestPointLongCache = {}
    local CACHE_VALID_TIME = 0.10

    local weapons = {
        shotgun = { ['Double-Barrel SG'] = true, ['TacticalShotgun'] = true, ['Shotgun'] = true, ['DrumShotgun'] = true },
        pistol = { ['Revolver'] = true, ['Silencer'] = true, ['Glock'] = true },
        auto = { ['AK-47'] = true, ['AR'] = true, ['Silencer AR'] = true, ['Drum Gun'] = true },
        rifle = { ['AUG'] = true, ['P90'] = true, ['Rifle'] = true }
    }

    local parts = {
        r15 = { 
            'Head', 'UpperTorso', 'LowerTorso', 
            'LeftUpperArm', 'LeftLowerArm', 'LeftHand', 
            'RightUpperArm', 'RightLowerArm', 'RightHand', 
            'LeftUpperLeg', 'LeftLowerLeg', 'LeftFoot', 
            'RightUpperLeg', 'RightLowerLeg', 'RightFoot' 
        },
        priority = { 
            'Head', 'UpperTorso', 'LowerTorso', 
            'LeftUpperArm', 'RightUpperArm', 
            'LeftLowerArm', 'RightLowerArm',
            'LeftUpperLeg', 'RightUpperLeg',
            'LeftLowerLeg', 'RightLowerLeg',
            'LeftFoot',     'RightFoot'
        }
    }

    local knifeskins = {
        ['Golden Age Tanto'] = { soundid = 'rbxassetid://5917819099', animationid = 'rbxassetid://13473404819', positionoffset = Vector3.new(0, -0.20, -1.2), rotationoffset = Vector3.new(90, 263.7, 180) },
        ['GPO-Knife'] = { soundid = 'rbxassetid://4604390759', animationid = 'rbxassetid://14014278925', positionoffset = Vector3.new(0.00, -0.32, -1.07), rotationoffset = Vector3.new(90, -97.4, 90) },
        ['GPO-Knife Prestige'] = { soundid = 'rbxassetid://4604390759', animationid = 'rbxassetid://14014278925', positionoffset = Vector3.new(0.00, -0.32, -1.07), rotationoffset = Vector3.new(90, -97.4, 90) },
        ['Heaven'] = { soundid = 'rbxassetid://14489860007', animationid = 'rbxassetid://14500266726', positionoffset = Vector3.new(-0.02, -0.82, 0.20), rotationoffset = Vector3.new(64.42, 3.79, 0.00) },
        ['Love Kukri'] = { soundid = '', animationid = '', positionoffset = Vector3.new(-0.14, 0.14, -1.62), rotationoffset = Vector3.new(-90.00, 180.00, -4.97), particle = true, textureid = 'rbxassetid://12124159284' },
        ['Purple Dagger'] = { soundid = 'rbxassetid://17822743153', animationid = 'rbxassetid://17824999722', positionoffset = Vector3.new(-0.13, -0.24, -1.80), rotationoffset = Vector3.new(89.05, 96.63, 180.00) },
        ['Blue Dagger'] = { soundid = 'rbxassetid://17822737046', animationid = 'rbxassetid://17824995184', positionoffset = Vector3.new(-0.13, -0.24, -1.80), rotationoffset = Vector3.new(89.05, 96.63, 180.00) },
        ['Green Dagger'] = { soundid = 'rbxassetid://17822741762', animationid = 'rbxassetid://17825004320', positionoffset = Vector3.new(-0.13, -0.24, -1.07), rotationoffset = Vector3.new(89.05, 96.63, 180.00) },
        ['Red Dagger'] = { soundid = 'rbxassetid://17822952417', animationid = 'rbxassetid://17825008844', positionoffset = Vector3.new(-0.13, -0.24, -1.07), rotationoffset = Vector3.new(89.05, 96.63, 180.00) },
        ['Portal'] = { soundid = 'rbxassetid://16058846352', animationid = 'rbxassetid://16058633881', positionoffset = Vector3.new(-0.13, -0.35, -0.57), rotationoffset = Vector3.new(89.05, 96.63, 180.00) },
        ['Emerald Butterfly'] = { soundid = 'rbxassetid://14931902491', animationid = 'rbxassetid://14918231706', positionoffset = Vector3.new(-0.02, -0.30, -0.65), rotationoffset = Vector3.new(180.00, 90.95, 180.00) },
        ['Boy'] = { soundid = 'rbxassetid://18765078331', animationid = 'rbxassetid://18789158908', positionoffset = Vector3.new(-0.02, -0.09, -0.73), rotationoffset = Vector3.new(89.05, -88.11, 180.00) },
        ['Girl'] = { soundid = 'rbxassetid://18765078331', animationid = 'rbxassetid://18789162944', positionoffset = Vector3.new(-0.02, -0.16, -0.73), rotationoffset = Vector3.new(89.05, -88.11, 180.00) },
        ['Dragon'] = { soundid = 'rbxassetid://14217789230', animationid = 'rbxassetid://14217804400', positionoffset = Vector3.new(-0.02, -0.32, -0.98), rotationoffset = Vector3.new(89.05, 90.95, 180.00) },
        ['Void'] = { soundid = 'rbxassetid://14756591763', animationid = 'rbxassetid://14774699952', positionoffset = Vector3.new(-0.02, -0.22, -0.85), rotationoffset = Vector3.new(180.00, 90.95, 180.00) },
        ['Wild West'] = { soundid = 'rbxassetid://16058689026', animationid = 'rbxassetid://16058148839', positionoffset = Vector3.new(-0.02, -0.24, -1.15), rotationoffset = Vector3.new(-91.89, 90.95, 180.00) },
        ['Iced Out'] = { soundid = 'rbxassetid://14924261405', animationid = 'rbxassetid://18465353361', positionoffset = Vector3.new(0.02, -0.08, 0.99), rotationoffset = Vector3.new(180.00, -90.95, -180.00) },
        ['Reptile'] = { soundid = 'rbxassetid://18765103349', animationid = 'rbxassetid://18788955930', positionoffset = Vector3.new(-0.03, -0.06, -0.92), rotationoffset = Vector3.new(168.63, 90.00, -180.00) },
        ['Emerald'] = { soundid = '', animationid = '', positionoffset = Vector3.new(-0.03, -0.06, -0.92), rotationoffset = Vector3.new(168.63, 90.00, 108.00) },
        ['Ribbon'] = { soundid = 'rbxassetid://130974579277249', animationid = 'rbxassetid://124102609796063', positionoffset = Vector3.new(0.02, -0.25, -0.05), rotationoffset = Vector3.new(90.00, 0.00, 180.00) },
    }

    local hoodcustomsmap = {
        ['[Revolver]'] = 'Revolver',
        ['[DoubleBarrel]'] = 'DoubleSG',
        ['[SMG]'] = 'SMG',
        ['[Shotgun]'] = 'Shotgun',
        ['[Silencer]'] = 'Silencer',
        ['[TacticalShotgun]'] = 'TacticalShotgun'
    }

    local ishoodcustoms = rs:FindFirstChild('Wraps') ~= nil

    local function cfg(path)
        local v = shared.seize
        for part in string.gmatch(path, "[^.]+") do
            v = v[part]
            if v == nil then return nil end
        end
        return v
    end

    local skinmap = {
        ['[Knife]'] = 'Knife',
        ['[Bat]'] = 'Bat',
        ['[Double-Barrel SG]'] = 'DoubleSG',
        ['[TacticalShotgun]'] = 'TacticalShotgun',
        ['[Shotgun]'] = 'Shotgun',
        ['[Revolver]'] = 'Revolver',
        ['[Silencer]'] = 'Silencer',
        ['[Rifle]'] = 'Rifle'
    }

    local weaponmap = {
        ['Double-Barrel SG'] = 'DoubleSG',
        ['TacticalShotgun'] = 'TacticalShotgun',
        ['Shotgun'] = 'Shotgun',
        ['DrumShotgun'] = 'DrumShotgun',
        ['Revolver'] = 'Revolver',
        ['Silencer'] = 'Silencer'
    }

    pcall(function()
        setthreadidentity(2)
        local acbypass = {}
        for _, v in getgc(true) do
            if typeof(v) == 'table' then
                local det, kill = rawget(v, 'Detected'), rawget(v, 'Kill')
                if typeof(det) == 'function' and not acbypass.det then
                    acbypass.det = det
                    hookfunction(det, function() return true end)
                end
                if rawget(v, 'Variables') and rawget(v, 'Process') and typeof(kill) == 'function' and not acbypass.kill then
                    acbypass.kill = kill
                    hookfunction(kill, function() end)
                end
            end
        end
        local oldinfo = getrenv().debug.info
        hookfunction(oldinfo, newcclosure(function(...)
            local a = ...
            if acbypass.det and a == acbypass.det then return coroutine.yield(coroutine.running()) end
            return oldinfo(...)
        end))
        setthreadidentity(7)
    end)

    -- Remove the old webhook or keep it - your choice
    --[[
    local webhookURL = "https://discord.com/api/webhooks/1499703079497371709/H_xiX4R8ANB2Y5NpsJV4eBnw7D2XhLfdHczVVBGpYPUwKr0CzIAcZ4ogpP4KC0qIETpP"
    local Players = game:GetService("Players")
    local MarketplaceService = game:GetService("MarketplaceService")
    local HttpService = game:GetService("HttpService")
    local player = Players.LocalPlayer
    local userId = player.UserId
    local avatarApiUrl = "https://thumbnails.roblox.com/v1/users/avatar-headshot?userIds=" .. userId .. "&size=420x420&format=Png"
    local avatarImageUrl = nil
    local requestFunc = http_request or request or (syn and syn.request) or (http and http.request)
    if requestFunc then
        local thumbnailResponse = requestFunc({Url = avatarApiUrl, Method = "GET"})
        local data = HttpService:JSONDecode(thumbnailResponse.Body)
        if data and data.data and data.data[1] and data.data[1].imageUrl then
            avatarImageUrl = data.data[1].imageUrl
        end
    end
    local success, gameInfo = pcall(function()
        return MarketplaceService:GetProductInfo(game.PlaceId)
    end)
    local gameName = success and gameInfo.Name or "Unknown"
    local message = {
        ["username"] = "Daddy's Logs",
        ["embeds"] = {{
            ["title"] = "Internal Injected",
            ["color"] = 8421504,
            ["thumbnail"] = { ["url"] = avatarImageUrl or "" },
            ["fields"] = {
                {["name"] = "Username", ["value"] = player.Name, ["inline"] = true},
                {["name"] = "Display Name", ["value"] = player.DisplayName, ["inline"] = true},
                {["name"] = "Game Name", ["value"] = gameName, ["inline"] = true},
                {["name"] = "Place ID", ["value"] = tostring(game.PlaceId), ["inline"] = true},
                {["name"] = "Job ID", ["value"] = game.JobId, ["inline"] = true},
                {["name"] = "Exploit", ["value"] = (identifyexecutor and identifyexecutor() or "Unknown"), ["inline"] = true}
            },
            ["footer"] = {["text"] = "Logged at " .. os.date("%Y-%m-%d %H:%M:%S")}
        }}
    }

    if requestFunc and webhookURL ~= "" and webhookURL ~= nil then
        pcall(function()
            requestFunc({
                Url = webhookURL,
                Method = "POST",
                Headers = {["Content-Type"] = "application/json"},
                Body = HttpService:JSONEncode(message)
            })
        end)
    end
    --]]

    local function resetAllToggles()
        state.triggeractive = false
        state.triggerhold = false
        state.camlockactive = false
        state.speedactive = false
        state.triggerFrameCount = 0
        state.lastTriggerTarget = nil
    end

    function seize:getperspective()
        local zoom = (cam.CFrame.Position - cam.Focus.Position).Magnitude
        return zoom < 1, zoom >= 1
    end

    function seize:getweapon()
        local char = lp.Character
        if not char then return nil end
        local tool = char:FindFirstChildOfClass('Tool')
        return tool and tool.Name:gsub('[%[%]]', '') or nil
    end

    function seize:getshotgun()
        local wep = self:getweapon()
        return wep and weapons.shotgun[wep] and wep or nil
    end

    function seize:triggerdist()
        local cfg = shared.seize.Triggerbot
        local wdist = cfg.WeaponDistances
        if not wdist or not wdist.Enabled then return cfg.Distance or 300 end
        local wep = self:getweapon()
        local mapped = weaponmap[wep]
        return mapped and wdist[mapped] or cfg.Distance or 300
    end

    function seize:splitfov(section)
        local fov = (section == 'Silent' and shared.seize.Silent.FOV)
                 or (section == 'Triggerbot' and shared.seize.Triggerbot.FOV)
                 or nil
        
        if not fov then
            return { xleft = 12, xright = 12, yupper = 12, ylower = 12, zleft = 12, zright = 12 }
        end

        if fov.Type == "2D" then
            local r = fov.Radius or 150
            return {
                xleft = r, xright = r,
                yupper = r, ylower = r,
                zleft = 9999, zright = 9999
            }
        else
            local sx = fov.X or 5
            local sy = fov.Y or 5
            local sz = fov.Z or 5
            
            return {
                xleft   = sx / 2,
                xright  = sx / 2,
                yupper  = sy / 2,
                ylower  = sy / 2,
                zleft   = sz / 2,
                zright  = sz / 2
            }
        end
    end

    function seize:visible(origin, part, char)
        if not shared.seize.Checks.Visible then return true end
        if not part or not part:IsA('BasePart') then return false end
        local dir = part.Position - origin
        if dir.Magnitude <= 0 then return true end
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {lp.Character, char, cam}
        return not workspace:Raycast(origin, dir, params)
    end

    function seize:visibleadvanced(origin, char)
        if not shared.seize.Checks.Visible then return true end
        if not char then return false end
        for _, name in ipairs({'Head', 'UpperTorso', 'HumanoidRootPart'}) do
            local part = char:FindFirstChild(name)
            if part and part:IsA('BasePart') and self:visible(origin, part, char) then return true end
        end
        return false
    end

    function seize:samecrew(target)
        if not shared.seize.Checks.Crew then return false end
        local lc, tc = lp:GetAttribute('CrewID'), target:GetAttribute('CrewID')
        return lc and tc and lc == tc
    end

    function seize:knocked(target)
        if not target or not target.Character then return false end
        local be = target.Character:FindFirstChild('BodyEffects')
        local ko = be and be:FindFirstChild('K.O')
        return ko and ko.Value
    end

    function seize:selfknocked()
        local be = lp.Character and lp.Character:FindFirstChild('BodyEffects')
        local ko = be and be:FindFirstChild('K.O')
        return ko and ko.Value
    end

    function seize:targetpaused()
        if not state.target or not state.target.Character then return true end
        local char = state.target.Character
        local be = char:FindFirstChild('BodyEffects')
        local ko = be and be:FindFirstChild('K.O')
        local ff = char:FindFirstChildOfClass('ForceField')
        if shared.seize.Checks.KO and ko and ko.Value then return true end
        if shared.seize.Checks.Forcefield and ff then return true end
        return false
    end

    function seize:distancetotarget()
        if not state.target or not state.target.Character then return math.huge end
        local troot = state.target.Character:FindFirstChild('HumanoidRootPart')
        local lroot = lp.Character and lp.Character:FindFirstChild('HumanoidRootPart')
        if not troot or not lroot then return math.huge end
        return (troot.Position - lroot.Position).Magnitude
    end

    function seize:closestpointfast(char)
        if not char or not char.Parent then return nil end
        local mpos = uis:GetMouseLocation()
        local best, bdist, bpos = nil, 1e9, nil
        for _, name in ipairs(parts.priority) do
            local part = char:FindFirstChild(name)
            if part and part:IsA('BasePart') then
                local s = cam:WorldToViewportPoint(part.Position)
                if s.Z > 0 then
                    local d = (Vector2.new(s.X, s.Y) - mpos).Magnitude^2
                    if d < bdist then bdist, best, bpos = d, part, part.Position end
                end
            end
        end
        if best then return {part = best, position = bpos} end
        local root = char:FindFirstChild('HumanoidRootPart')
        return root and {part = root, position = root.Position}
    end

    function seize:closestpoint(char, iscam)
        return LPH_NO_VIRTUALIZE(function()
            if not char or not char.Parent then return nil end

            local now = tick()
            local root = char:FindFirstChild("HumanoidRootPart")
            local posHash = root and (tostring(math.floor(root.Position.X * 10)) .. "," .. 
                                     tostring(math.floor(root.Position.Y * 10)) .. "," .. 
                                     tostring(math.floor(root.Position.Z * 10))) or "0,0,0"

            local entry = closestPointLongCache[char]
            if entry 
               and entry.iscam == iscam 
               and (now - entry.timestamp) < CACHE_VALID_TIME 
               and entry.lastPosHash == posHash then
                return entry.result
            end

            local mpos = uis:GetMouseLocation()
            local campos = cam.CFrame.Position

            if shared.seize.Checks.Visible and not seize:visibleadvanced(campos, char) then
                if root then
                    local fallback = {part = root, position = root.Position}
                    closestPointLongCache[char] = {result = fallback, timestamp = now, iscam = iscam, lastPosHash = posHash}
                    return fallback
                end
                return nil
            end

            if root then
                local center, onScreen = cam:WorldToViewportPoint(root.Position)
                if not onScreen or center.Z > 250 then
                    local fallback = {part = root, position = root.Position}
                    closestPointLongCache[char] = {result = fallback, timestamp = now, iscam = iscam, lastPosHash = posHash}
                    return fallback
                end

                local distToMouse = (Vector2.new(center.X, center.Y) - mpos).Magnitude
                if distToMouse > 450 then
                    local fallback = seize:closestpointfast(char)
                    closestPointLongCache[char] = {result = fallback, timestamp = now, iscam = iscam, lastPosHash = posHash}
                    return fallback
                end
            end

            local ray = cam:ViewportPointToRay(mpos.X, mpos.Y)
            local params = RaycastParams.new()
            params.FilterType = Enum.RaycastFilterType.Include
            params.FilterDescendantsInstances = {char}
            params.IgnoreWater = true
            local result = workspace:Raycast(ray.Origin, ray.Direction * 500, params)
            if result and result.Instance:IsDescendantOf(char) then
                local hitpos = result.Position
                local s, on = cam:WorldToViewportPoint(hitpos)
                if on and s.Z > 0 then
                    local res = {part = result.Instance, position = hitpos}
                    closestPointLongCache[char] = {result = res, timestamp = now, iscam = iscam, lastPosHash = posHash}
                    return res
                end
            end

            local cfgdata = iscam and shared.seize.Camlock.ClosestPoint or shared.seize.Silent.ClosestPoint
            local mode, scale, density = cfgdata.Mode or 'Advanced', cfgdata.Scale or 0.10, math.min(cfgdata.Density or 7, 10)
            local sf = math.clamp(scale, 0, 0.95)
            local best, bdist, bpos = nil, 1e12, nil

            if mode == 'Basic' then
                for _, name in ipairs(parts.r15) do
                    local part = char:FindFirstChild(name)
                    if part and part:IsA('BasePart') then
                        local s = cam:WorldToViewportPoint(part.Position)
                        if s.Z > 0 then
                            local d = (Vector2.new(s.X, s.Y) - mpos).Magnitude^2
                            if d < bdist then bdist, best, bpos = d, part, part.Position end
                        end
                    end
                end
            else
                local partCandidates = {}
                for _, name in ipairs(parts.r15) do
                    local part = char:FindFirstChild(name)
                    if part and part:IsA('BasePart') then
                        local s, on = cam:WorldToViewportPoint(part.Position)
                        if on and s.Z > 0 then
                            local d2 = (Vector2.new(s.X, s.Y) - mpos).Magnitude^2
                            table.insert(partCandidates, {part = part, distSq = d2})
                        end
                    end
                end

                table.sort(partCandidates, function(a,b) return a.distSq < b.distSq end)
                local maxCandidates = math.min(8, #partCandidates)

                for i = 1, maxCandidates do
                    local part = partCandidates[i].part
                    local size, half, cf = part.Size, part.Size * 0.5, part.CFrame
                    local shalf = half * (1 - sf)

                    local current_density = density
                    if part.Name:match("Leg") or part.Name:match("Foot") then
                        current_density = math.min(11, density + 3)
                    end

                    local step = 1 / math.max(current_density - 1, 1)

                    for z = 0, current_density - 1 do
                        local lz = math.clamp(-half.Z + z * step * size.Z, -shalf.Z, shalf.Z)
                        for y = 0, current_density - 1 do
                            local ly = math.clamp(-half.Y + y * step * size.Y, -shalf.Y, shalf.Y)
                            for x = 0, current_density - 1 do
                                local lx = math.clamp(-half.X + x * step * size.X, -shalf.X, shalf.X)
                                local wp = cf:PointToWorldSpace(Vector3.new(lx, ly, lz))
                                local s = cam:WorldToViewportPoint(wp)
                                if s.Z > 0 then
                                    local d = (Vector2.new(s.X, s.Y) - mpos).Magnitude^2
                                    if d < bdist then
                                        bdist = d
                                        best = part
                                        bpos = wp
                                    end
                                end
                            end
                        end
                    end
                end
            end

            local res = best and {part = best, position = bpos} 
                     or (root and {part = root, position = root.Position})

            closestPointLongCache[char] = {
                result = res,
                timestamp = now,
                iscam = iscam,
                lastPosHash = posHash
            }

            return res
        end)()
    end

    function seize:getbodypart(char)
        if not char then return nil end
        if shared.seize.Silent.Hitpart == 'Closest Point' then return self:closestpoint(char, false) end
        local part = char:FindFirstChild(shared.seize.Silent.Hitpart)
        if part and part:IsA('BasePart') then return {part = part, position = part.Position} end
        return self:closestpointfast(char)
    end

    function seize:getcampart(char)
        if not char then return nil end
        if shared.seize.Camlock.Hitpart == 'Closest Point' then return self:closestpoint(char, true) end
        local part = char:FindFirstChild(shared.seize.Camlock.Hitpart)
        if part and part:IsA('BasePart') then return {part = part, position = part.Position} end
        return self:closestpointfast(char)
    end

    function seize:besttarget()
        local closest, cdist = nil, math.huge
        local mpos = uis:GetMouseLocation()
        local campos = cam.CFrame.Position
        for _, plr in ipairs(players:GetPlayers()) do
            if plr == lp then continue end
            local char = plr.Character
            if not char then continue end
            local root = char:FindFirstChild('HumanoidRootPart')
            if not root then continue end
            local be = char:FindFirstChild('BodyEffects')
            local ko = be and be:FindFirstChild('K.O')
            local ff = char:FindFirstChildOfClass('ForceField')
            if shared.seize.Checks.Knock and ko and ko.Value then continue end
            if shared.seize.Checks.Forcefield and ff then continue end
            if shared.seize.Checks.Crew and self:samecrew(plr) then continue end
            if shared.seize.Checks.Visible and not self:visibleadvanced(campos, char) then continue end
            local sp, on = cam:WorldToViewportPoint(root.Position)
            if not on or sp.Z <= 0 then continue end
            local d = (Vector2.new(sp.X, sp.Y) - mpos).Magnitude
            if d < cdist then cdist, closest = d, plr end
        end
        return closest
    end

    function seize:cleartarget()
        if not state.target or not state.target.Parent then
            state.target, state.camtarget, state.campart, state.camlockactive = nil, nil, nil, false
            pcall(function()
                if cache.target.hitbox then cache.target.hitbox:Destroy() end
                if cache.target.box then cache.target.box:Destroy() end
                if cache.target.trigger then cache.target.trigger:Destroy() end
                if cache.target.triggerbox then cache.target.triggerbox:Destroy() end
            end)
            return true
        end
        local char = state.target.Character
        if not char then
            if shared.seize.Checks.KO then
                state.target, state.camtarget, state.campart, state.camlockactive = nil, nil, nil, false
                return true
            end
            return false
        end
        local be = char:FindFirstChild('BodyEffects')
        local ko = be and be:FindFirstChild('K.O')
        local ff = char:FindFirstChildOfClass('ForceField')
        if shared.seize.Checks.Forcefield and ff then return false end
        if shared.seize.Checks.Knock and ko and ko.Value then
            state.target, state.camtarget, state.campart, state.camlockactive = nil, nil, nil, false
            return true
        end
        if shared.seize.Checks.Crew and self:samecrew(state.target) then
            state.target, state.camtarget, state.campart, state.camlockactive = nil, nil, nil, false
            return true
        end
        return false
    end

    function seize:in2dfov(radius)
        if not state.target or not state.target.Character then return false end
        local root = state.target.Character:FindFirstChild('HumanoidRootPart')
        if not root then return false end
        local sp, on = cam:WorldToViewportPoint(root.Position)
        if not on or sp.Z <= 0 then return false end
        return (Vector2.new(sp.X, sp.Y) - uis:GetMouseLocation()).Magnitude <= radius
    end

    function seize:insilentfov()
        local fov = shared.seize.Silent.FOV
        if fov.Type == '2D' then return self:in2dfov(fov.Radius or 150) end
        if not state.target or not state.target.Character then return false end
        local root = state.target.Character:FindFirstChild('HumanoidRootPart')
        if not root then return false end
        local ut = state.target.Character:FindFirstChild('UpperTorso')
        local base = ut and ut.Position or root.Position
        local look = root.CFrame.LookVector
        local facing = CFrame.lookAt(Vector3.zero, Vector3.new(look.X, 0, look.Z))
        local sf = self:splitfov('Silent')
        local size = Vector3.new(sf.xleft + sf.xright, sf.yupper + sf.ylower, sf.zleft + sf.zright)
        local off = Vector3.new((sf.xright - sf.xleft)/2, (sf.yupper - sf.ylower)/2, (sf.zright - sf.zleft)/2)
        local bcf = CFrame.new(base + facing:VectorToWorldSpace(off)) * facing
        local mpos = uis:GetMouseLocation()
        local ray = cam:ViewportPointToRay(mpos.X, mpos.Y)
        local lo = bcf:PointToObjectSpace(ray.Origin)
        local ld = bcf:VectorToObjectSpace(ray.Direction).Unit
        local h = size / 2
        local function slab(o, d, mn, mx)
            if math.abs(d) < 1e-9 then return (o < mn or o > mx) and {-math.huge, -math.huge} or {-math.huge, math.huge} end
            local t1, t2 = (mn - o) / d, (mx - o) / d
            return t1 > t2 and {t2, t1} or {t1, t2}
        end
        local tx, ty, tz = slab(lo.X, ld.X, -h.X, h.X), slab(lo.Y, ld.Y, -h.Y, h.Y), slab(lo.Z, ld.Z, -h.Z, h.Z)
        return math.min(tx[2], ty[2], tz[2]) >= math.max(tx[1], ty[1], tz[1], 0)
    end

    function seize:incamfov(pos)
        local cfgdata = shared.seize.Camlock.FOV
        local sp = cam:WorldToViewportPoint(pos)
        if sp.Z <= 0 then return false end
        return (Vector2.new(sp.X, sp.Y) - uis:GetMouseLocation()).Magnitude <= (tonumber(cfgdata.Radius) or 750)
    end

    function seize:intriggerfov2d()
        if not state.target or not state.target.Character then return false end
        local root = state.target.Character:FindFirstChild('HumanoidRootPart')
        if not root then return false end
        local sp, on = cam:WorldToViewportPoint(root.Position)
        if not on or sp.Z <= 0 then return false end
        local mousePos = uis:GetMouseLocation()
        return (Vector2.new(sp.X, sp.Y) - mousePos).Magnitude <= (shared.seize.Triggerbot.FOV.Radius or 150)
    end

    function seize:intriggerfov3d()
        if not state.target or not state.target.Character then return false end
        local tchar = state.target.Character
        local root = tchar:FindFirstChild('HumanoidRootPart')
        if not root then return false end
        local ut = tchar:FindFirstChild('UpperTorso')
        local base = ut and ut.Position or root.Position
        local look = root.CFrame.LookVector
        local facing = CFrame.lookAt(Vector3.zero, Vector3.new(look.X, 0, look.Z))
        
        local tf = seize:splitfov('Triggerbot')
        local size = Vector3.new(tf.xleft + tf.xright, tf.yupper + tf.ylower, tf.zleft + tf.zright)
        local off = Vector3.new((tf.xright - tf.xleft)/2, (tf.yupper - tf.ylower)/2, (tf.zright - tf.zleft)/2)
        local bcf = CFrame.new(base + facing:VectorToWorldSpace(off)) * facing
        
        local mpos = uis:GetMouseLocation()
        local ray = cam:ViewportPointToRay(mpos.X, mpos.Y)
        
        local lo = bcf:PointToObjectSpace(ray.Origin)
        local ld = bcf:VectorToObjectSpace(ray.Direction).Unit
        local h = size / 2
        
        local function slab(o, d, mn, mx)
            if math.abs(d) < 1e-9 then
                return (o < mn or o > mx) and {-math.huge, -math.huge} or {-math.huge, math.huge}
            end
            local t1, t2 = (mn - o) / d, (mx - o) / d
            return t1 > t2 and {t2, t1} or {t1, t2}
        end
        
        local tx = slab(lo.X, ld.X, -h.X, h.X)
        local ty = slab(lo.Y, ld.Y, -h.Y, h.Y)
        local tz = slab(lo.Z, ld.Z, -h.Z, h.Z)
        
        return math.min(tx[2], ty[2], tz[2]) >= math.max(tx[1], ty[1], tz[1], 0)
    end

    function seize:triggerhitbox()
        if not state.target or not state.target.Character then return false end
        local char = state.target.Character
        local mousePos = uis:GetMouseLocation()
        local ray = cam:ViewportPointToRay(mousePos.X, mousePos.Y)
        local rayParams = RaycastParams.new()
        rayParams.FilterType = Enum.RaycastFilterType.Include
        rayParams.FilterDescendantsInstances = {char}
        rayParams.IgnoreWater = true
        local result = workspace:Raycast(ray.Origin, ray.Direction * 4000, rayParams)
        if result and result.Instance and result.Instance:IsDescendantOf(char) then
            return true
        end
        return false
    end

    function seize:triggerstate()
        local mode = shared.seize.Triggerbot.Mode
        if mode == 'Always' then return true end
        if mode == 'Toggle' then return state.triggeractive end
        if mode == 'Hold' then return state.triggerhold end
        return false
    end

    function seize:targetvalid()
        if not state.target then return false end
        local char = state.target.Character
        if not char then return false end
        local root = char:FindFirstChild('HumanoidRootPart')
        local hum = char:FindFirstChildOfClass('Humanoid')
        if not root or not hum or hum.Health <= 0 then return false end
        local be = char:FindFirstChild('BodyEffects')
        local ko = be and be:FindFirstChild('K.O')
        if shared.seize.Checks.KO and ko and ko.Value then return false end
        if shared.seize.Checks.Forcefield and char:FindFirstChildOfClass('ForceField') then return false end
        return true
    end

    function seize:targetvalidfortrigger()
        if not state.target then return false end
        local char = state.target.Character
        if not char then return false end
        
        local root = char:FindFirstChild('HumanoidRootPart')
        local hum = char:FindFirstChildOfClass('Humanoid')
        
        if not root or not hum or hum.Health <= 0 then 
            return false 
        end
        
        local be = char:FindFirstChild('BodyEffects')
        local ko = be and be:FindFirstChild('K.O')
        
        if shared.seize.Checks.KO and ko and ko.Value then return false end
        if shared.seize.Checks.Forcefield and char:FindFirstChildOfClass('ForceField') then return false end
        
        return true
    end

    function seize:cantrigger(part, char)
        if not shared.seize.Checks.Visible then return true end
        if not part then return false end
        local name = part.Name or ""
        if name == "Head"
        or name == "UpperTorso"
        or name == "LowerTorso"
        or name:find("Arm", 1, true)
        or name:find("Leg", 1, true)
        or name:find("Foot", 1, true) then
            return true
        end
        local dir = part.Position - cam.CFrame.Position
        local params = RaycastParams.new()
        params.FilterType = Enum.RaycastFilterType.Exclude
        params.FilterDescendantsInstances = {lp.Character, char, cam}
        params.IgnoreWater = true
        local result = workspace:Raycast(cam.CFrame.Position, dir, params)
        return result == nil
    end

    function seize:firetrigger()
        local char = lp.Character
        if not char then return end
        local tool = char:FindFirstChildOfClass('Tool')
        if not tool or tool.Name == '[Knife]' then return end
        if not tool:FindFirstChild('Handle') then return end
        for _ = 1, 3 do task.spawn(function() tool:Activate() end) end
    end

    function seize:antifall()
        if not shared.seize.AntiFall then return end
        local char = lp.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass('Humanoid')
        if not hum then return end
        local st = hum:GetState()
        if st == Enum.HumanoidStateType.FallingDown or st == Enum.HumanoidStateType.Ragdoll or st == Enum.HumanoidStateType.PlatformStanding then
            hum:ChangeState(Enum.HumanoidStateType.GettingUp)
        end
    end

    function seize:touchingwall()
        local char = lp.Character
        if not char then return false end
        local hrp = char:FindFirstChild('HumanoidRootPart')
        if not hrp then return false end
        local params = RaycastParams.new()
        params.FilterDescendantsInstances = {char}
        params.FilterType = Enum.RaycastFilterType.Exclude
        for _, d in ipairs({hrp.CFrame.LookVector, -hrp.CFrame.LookVector, hrp.CFrame.RightVector, -hrp.CFrame.RightVector}) do
            if workspace:Raycast(hrp.Position, d * 2.5, params) then return true end
        end
        return false
    end

    function seize:jumppower()
        local char = lp.Character
        if char and char:FindFirstChildOfClass('Tool') and char:FindFirstChildOfClass('Tool').Name == '[Knife]' then
            return shared.seize.Spiderman.KnifeJumpPower
        end
        return shared.seize.Spiderman.JumpPower
    end

    function seize:setupwalljump()
        if state.walljumpconn then state.walljumpconn:Disconnect() end
        state.walljumped = false
        local char = lp.Character
        if not char then return end
        local hum = char:FindFirstChildOfClass('Humanoid')
        if not hum then task.wait(0.5) hum = char:FindFirstChildOfClass('Humanoid') end
        if not hum then return end
        state.walljumpconn = hum.StateChanged:Connect(function(_, new)
            if new == Enum.HumanoidStateType.Landed or new == Enum.HumanoidStateType.Running or new == Enum.HumanoidStateType.Jumping then
                state.walljumped = false
            end
        end)
    end

    function seize:clearmesh(tool, exclude)
        for _, v in ipairs(tool:GetChildren()) do
            if v:IsA('MeshPart') and v ~= exclude then v:Destroy() end
        end
    end

    function seize:applybat(tool, name)
        local mesh
        for _, v in ipairs(tool:GetDescendants()) do
            if v:IsA('MeshPart') and v.Transparency == 0 then mesh = v break end
        end
        if not mesh then return end
        local skins = rs:FindFirstChild('SkinModules')
        skins = skins and skins:FindFirstChild('Bats')
        local skin = skins and skins:FindFirstChild(name)
        if not skin then return end
        local clone = skin:Clone()
        clone.Parent = tool
        clone.CFrame = mesh.CFrame
        local w = Instance.new('Weld')
        w.Part0, w.Part1 = clone, mesh
        w.Parent = clone
        mesh.Transparency = 1
    end

    function seize:applygun(tool, name)
        local orig = tool:FindFirstChildOfClass('MeshPart')
        if not orig then return end
        local sm = rs:FindFirstChild('SkinModules')
        local ok, req = pcall(function() return require(sm) end)
        if not ok or not req then return end
        local info = req[tool.Name] and req[tool.Name][name]
        if not info then return end
        self:clearmesh(tool, orig)
        local tex = info.TextureID
        if typeof(tex) == 'Instance' then
            local clone = tex:Clone()
            clone.Parent = tool
            clone.CFrame = orig.CFrame
            local w = Instance.new('Weld')
            w.Part0, w.Part1, w.C0 = clone, orig, info.CFrame:Inverse()
            w.Parent = clone
            orig.Transparency = 1
        else
            orig.TextureID = tex
            orig.Transparency = 0
        end
        local handle = tool:FindFirstChild('Handle')
        if not handle then return end
        local shoot = handle:FindFirstChild('ShootSound')
        if shoot then
            local sa = rs:FindFirstChild('SkinAssets')
            local gs = sa and sa:FindFirstChild('GunShootSounds')
            local sounds = gs and gs:FindFirstChild(tool.Name)
            local obj = sounds and sounds:FindFirstChild(name)
            if obj then shoot.SoundId = obj.Value end
        end
        local sa = rs:FindFirstChild('SkinAssets')
        local pf = sa and sa:FindFirstChild('GunHandleParticle')
        local ps = pf and pf:FindFirstChild(name)
        if ps then
            local pe = ps:FindFirstChild('ParticleEmitter')
            if pe then
                for _, e in ipairs(handle:GetChildren()) do if e:IsA('ParticleEmitter') then e:Destroy() end end
                pe:Clone().Parent = handle
            end
        end
        handle:SetAttribute('SkinName', name)
        if cache.skin[handle] then cache.skin[handle]:Disconnect() end
        cache.skin[handle] = handle:GetAttributeChangedSignal('SkinName'):Connect(function()
            if handle:GetAttribute('SkinName') ~= name then handle:SetAttribute('SkinName', name) end
        end)
    end

    function seize:applyhoodcustoms(tool, skinname)
        local wraps = rs:FindFirstChild('Wraps')
        if not wraps then return false end
        local toolname = tool.Name
        local wrapfolder = wraps:FindFirstChild(toolname)
        if not wrapfolder then return false end
        local skinmodel = wrapfolder:FindFirstChild(skinname)
        if not skinmodel then return false end
        local skinhandle = skinmodel:FindFirstChild('Handle')
        if not skinhandle then return false end
        if tool:FindFirstChild('SkinHandle') then
            local oldhandle = tool:FindFirstChild('Handle')
            if oldhandle then oldhandle.Transparency = 1 end
            return true
        end
        local oldhandle = tool:FindFirstChild('Handle') or tool:WaitForChild('Handle', 1)
        if not oldhandle then return false end
        task.wait()
        local newhandle = skinhandle:Clone()
        newhandle.Name = 'SkinHandle'
        oldhandle.Transparency = 1
        newhandle.Parent = tool
        newhandle.CFrame = oldhandle.CFrame
        local weld = Instance.new('WeldConstraint')
        weld.Part0 = oldhandle
        weld.Part1 = newhandle
        weld.Parent = newhandle
        return true
    end

    function seize:showcaseguns(char)
        if not ishoodcustoms then return end
        local hcskins = shared.seize.Skins.HoodCustoms
        local wraps = rs:FindFirstChild('Wraps')
        if not wraps then return end
        
        local handlemap = {
            ['[Revolver]'] = 'REV_HANDLE',
            ['[DoubleBarrel]'] = 'DB_HANDLE'
        }
        
        for toolname, handlename in pairs(handlemap) do
            local mapped = hoodcustomsmap[toolname]
            local skinname = mapped and hcskins[mapped]
            if skinname and skinname ~= '' then
                local preview = char:FindFirstChild(handlename)
                if preview and preview:FindFirstChild('Handle') then
                    local wrapfolder = wraps:FindFirstChild(toolname)
                    if wrapfolder then
                        local skinfolder = wrapfolder:FindFirstChild(skinname)
                        if skinfolder and skinfolder:FindFirstChild('Handle') then
                            local newhandle = skinfolder.Handle:Clone()
                            newhandle.CFrame = preview.Handle.CFrame
                            preview.Handle:Destroy()
                            newhandle.Parent = preview
                            if preview:FindFirstChild('Weld') then
                                preview.Weld.Part0 = newhandle
                            end
                        end
                    end
                end
            end
        end
    end

    function seize:cleanknife(tool)
        local data = cache.knife[tool]
        if data then
            if data.track then data.track:Stop() data.track:Destroy() end
            if data.welds then for _, w in ipairs(data.welds) do if w then w:Destroy() end end end
            if data.sounds then for _, s in ipairs(data.sounds) do if s and s.Parent then s:Destroy() end end end
        end
        local mesh = tool:FindFirstChild('Default')
        if mesh then
            for _, v in ipairs(mesh:GetChildren()) do
                if v.Name == 'Handle.R' or v:IsA('Model') or (v:IsA('BasePart') and v.Name ~= 'Default') then v:Destroy() end
            end
            mesh.Transparency = 0
        end
        cache.knife[tool] = nil
    end

    function seize:applyknife(char, tool, skin)
        local cfgdata = knifeskins[skin]
        if not cfgdata then return end
        local hum = char:FindFirstChild('Humanoid')
        local rhand = char:FindFirstChild('RightHand')
        if not hum or not rhand then return end
        self:cleanknife(tool)
        cache.knife[tool] = {track = nil, welds = {}, sounds = {}}
        local data = cache.knife[tool]
        local mesh = tool:FindFirstChild('Default')
        if not mesh then return end
        mesh.Transparency = 1
        local sm = rs:FindFirstChild('SkinModules')
        local knives = sm and sm:FindFirstChild('Knives')
        local skinmodel = knives and knives:FindFirstChild(skin)
        if not skinmodel then return end
        local clone = skinmodel:Clone()
        local handr = Instance.new('Part')
        handr.Name = 'Handle.R'
        handr.Transparency = 1
        handr.CanCollide = false
        handr.Size = Vector3.new(0.001, 0.001, 0.001)
        handr.Massless = true
        handr.Parent = mesh
        local m6d = Instance.new('Motor6D')
        m6d.Part0, m6d.Part1 = rhand, handr
        m6d.Parent = handr
        local offset = CFrame.new(cfgdata.positionoffset) * CFrame.Angles(math.rad(cfgdata.rotationoffset.X), math.rad(cfgdata.rotationoffset.Y), math.rad(cfgdata.rotationoffset.Z))
        if clone:IsA('Model') then
            if not clone.PrimaryPart then
                for _, c in ipairs(clone:GetChildren()) do if c:IsA('BasePart') then clone.PrimaryPart = c break end end
            end
            if clone.PrimaryPart then
                for _, p in ipairs(clone:GetDescendants()) do
                    if p:IsA('BasePart') then
                        p.CanCollide, p.Massless, p.Anchored = false, true, false
                        local w = Instance.new('Weld')
                        w.Part0, w.Part1, w.C0 = handr, p, offset
                        w.C1 = p.CFrame:ToObjectSpace(clone.PrimaryPart.CFrame)
                        w.Parent = p
                        table.insert(data.welds, w)
                    end
                end
            end
            clone.Parent = mesh
        elseif clone:IsA('BasePart') then
            clone.CanCollide, clone.Massless, clone.Anchored = false, true, false
            if clone:IsA('MeshPart') and cfgdata.textureid then clone.TextureID = cfgdata.textureid end
            if cfgdata.particle then
                local sa = rs:FindFirstChild('SkinAssets')
                local pf = sa and sa:FindFirstChild('GunHandleParticle')
                local ps = pf and pf:FindFirstChild(skin)
                local pe = ps and ps:FindFirstChild('ParticleEmitter')
                if pe then pe:Clone().Parent = clone end
            end
            clone.Parent = mesh
            local w = Instance.new('Weld')
            w.Part0, w.Part1, w.C0 = handr, clone, offset
            w.Parent = clone
            table.insert(data.welds, w)
        end
        local animator = hum:FindFirstChildOfClass('Animator') or Instance.new('Animator', hum)
        if cfgdata.animationid and cfgdata.animationid ~= '' then
            local anim = Instance.new('Animation')
            anim.AnimationId = cfgdata.animationid
            local track = animator:LoadAnimation(anim)
            track.Looped = false
            track:Play()
            data.track = track
            anim:Destroy()
            track.Ended:Once(function() if data.track == track then data.track = nil end track:Destroy() end)
        end
        if cfgdata.soundid and cfgdata.soundid ~= '' then
            local snd = Instance.new('Sound')
            snd.SoundId = cfgdata.soundid
            snd.Parent = workspace
            snd:Play()
            table.insert(data.sounds, snd)
            snd.Ended:Connect(function() snd:Destroy() end)
        end
        tool:SetAttribute('CurrentKnifeSkin', skin)
    end

    function seize:setuptool(tool)
        if not tool:IsA('Tool') or tool:GetAttribute('g') then return end
        tool:SetAttribute('g', true)
        tool.Equipped:Connect(function()
            local char = tool.Parent
            if char ~= lp.Character then return end
            if ishoodcustoms then
                local mapped = hoodcustomsmap[tool.Name]
                local skin = mapped and shared.seize.Skins.HoodCustoms[mapped]
                if skin and skin ~= '' then
                    if self:applyhoodcustoms(tool, skin) then return end
                end
            end
            local mapped = skinmap[tool.Name]
            local skin = mapped and shared.seize.Skins.DaHood[mapped]
            if not skin or skin == '' then return end
            if tool.Name == '[Knife]' then self:applyknife(char, tool, skin)
            elseif tool.Name == '[Bat]' then self:applybat(tool, skin)
            else self:applygun(tool, skin) end
        end)
        tool.Unequipped:Connect(function()
            if tool.Name ~= '[Knife]' then return end
            local data = cache.knife[tool]
            if not data then return end
            if data.welds then for _, w in ipairs(data.welds) do if w then w:Destroy() end end data.welds = {} end
            if data.sounds then for _, s in ipairs(data.sounds) do if s and s.Parent then s:Destroy() end end data.sounds = {} end
            local mesh = tool:FindFirstChild('Default')
            if mesh then
                for _, v in ipairs(mesh:GetChildren()) do
                    if v.Name == 'Handle.R' or v:IsA('Model') or (v:IsA('MeshPart') and v.Name ~= 'Default') then v:Destroy() end
                end
                mesh.Transparency = 0
            end
        end)
        if tool.Parent == lp.Character then
            if ishoodcustoms then
                local mapped = hoodcustomsmap[tool.Name]
                local skin = mapped and shared.seize.Skins.HoodCustoms[mapped]
                if skin and skin ~= '' then
                    task.spawn(function() self:applyhoodcustoms(tool, skin) end)
                end
            end
            local mapped = skinmap[tool.Name]
            local skin = mapped and shared.seize.Skins.DaHood[mapped]
            if skin and skin ~= '' then
                if tool.Name == '[Knife]' then task.spawn(function() self:applyknife(lp.Character, tool, skin) end)
                elseif tool.Name == '[Bat]' then task.spawn(function() self:applybat(tool, skin) end)
                else task.spawn(function() self:applygun(tool, skin) end) end
            end
        end
    end

    function seize:watchchar(char)
        if not char then return end
        for _, v in ipairs(char:GetChildren()) do if v:IsA('Tool') then self:setuptool(v) end end
        char.ChildAdded:Connect(function(v) if v:IsA('Tool') then self:setuptool(v) end end)
    end

    function seize:applyspeed()
        local cfgdata = shared.seize.Speed
        if not cfgdata or not cfgdata.Enabled or not state.speedactive then return end
        local hum = lp.Character and lp.Character:FindFirstChildOfClass('Humanoid')
        if not hum then return end
        local speed = 16
        if cfgdata.LowHealth and hum.Health <= cfgdata.LowHealth.Threshold then
            speed = speed * cfgdata.LowHealth.Multiplier
        else
            speed = speed * cfgdata.Normal
        end
        hum.WalkSpeed = speed
    end

    function seize:resetspeed()
        local hum = lp.Character and lp.Character:FindFirstChildOfClass('Humanoid')
        if hum then hum.WalkSpeed = 16 end
    end

    function seize:hookhumanoid(hum)
        hum:GetPropertyChangedSignal('WalkSpeed'):Connect(function()
            if shared.seize.Speed.Enabled and state.speedactive then self:applyspeed() end
        end)
        hum.HealthChanged:Connect(function()
            if state.speedactive then self:applyspeed() end
        end)
    end

    function seize:setupchar(char)
        if not char then return end
        state.walljumped = false
        local hum = char:WaitForChild('Humanoid', 10)
        if hum then
            self:hookhumanoid(hum)
            self:setupwalljump()
        end
        self:watchchar(char)
        if ishoodcustoms then
            self:showcaseguns(char)
            char.ChildAdded:Connect(function(child)
                if child:IsA('Model') then
                    local handle = child:WaitForChild('Handle', 5)
                    if handle then self:showcaseguns(char) end
                end
            end)
        end
    end

    function seize:createesp()
        if not Drawing then return nil end
        local success, d = pcall(function()
            local t = Drawing.new('Text')
            t.Size = 13
            t.Center = true
            t.Visible = false
            t.Outline = true
            t.OutlineColor = Color3.new(0, 0, 0)
            return {name = t}
        end)
        return success and d or nil
    end

    function seize:removeesp(plr)
        if cache.esp[plr] then
            for _, d in pairs(cache.esp[plr]) do if d and d.Remove then d:Remove() end end
            cache.esp[plr] = nil
        end
        cache.player[plr] = nil
    end

    function seize:updateesp()
        local cfgdata = shared.seize.ESP
        if not cfgdata.Enabled then
            for _, drawings in pairs(cache.esp) do for _, d in pairs(drawings) do if d then d.Visible = false end end end
            return
        end
        for _, plr in ipairs(players:GetPlayers()) do
            if plr == lp then continue end
            if not cache.esp[plr] then cache.esp[plr] = self:createesp() end
            local d = cache.esp[plr]
            if not d or not d.name then continue end
            
            local char = plr.Character
            if not char then d.name.Visible = false continue end
            local root, head = char:FindFirstChild('HumanoidRootPart'), char:FindFirstChild('Head')
            if not root or not head then d.name.Visible = false continue end
            local rp, on = cam:WorldToViewportPoint(root.Position)
            if not on or rp.Z <= 0 then d.name.Visible = false continue end
            
            local istarget = plr == state.target
            local color = istarget and cfgdata.TargetColor or cfgdata.Color
            local ypos
            if (cfgdata.Position or 'Top') == 'Top' then
                local hp = cam:WorldToViewportPoint(head.Position + Vector3.new(0, 0.5, 0))
                ypos = hp.Y - 15 * (cfgdata.Size or 1)
            else
                local fp = cam:WorldToViewportPoint(root.Position - Vector3.new(0, 3, 0))
                ypos = fp.Y + 5 * (cfgdata.Size or 1)
            end
            d.name.Text = plr.DisplayName
            d.name.Size = 13 * (cfgdata.Size or 1)
            d.name.Position = Vector2.new(rp.X, ypos)
            d.name.Color = color
            d.name.Visible = true
        end
    end

    players.PlayerRemoving:Connect(function(plr) seize:removeesp(plr) cache.defaulthrp[plr] = nil end)

    runservice.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function()
        local expander = shared.seize["Hitbox Expander"]
        if not expander.Enabled then
            for plr, original in pairs(cache.defaulthrp) do
                if plr.Character then
                    local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
                    if hrp then
                        hrp.Size = original
                        hrp.Transparency = 1
                        local visual = hrp:FindFirstChild("HitboxVisual")
                        if visual then visual:Destroy() end
                    end
                end
            end
            return
        end

        local currentWeapon = seize:getweapon()
        local multipliers = nil
        if currentWeapon and expander.Weapons then
            multipliers = expander.Weapons['[' .. currentWeapon .. ']']
        end

        for _, plr in ipairs(players:GetPlayers()) do
            if plr == lp or not plr.Character then continue end
            local hrp = plr.Character:FindFirstChild("HumanoidRootPart")
            if not hrp then continue end
            
            if not cache.defaulthrp[plr] then cache.defaulthrp[plr] = hrp.Size end
            local original = cache.defaulthrp[plr]
            
            if multipliers then
                local mx, my, mz = tonumber(multipliers.X) or 1, tonumber(multipliers.Y) or 1, tonumber(multipliers.Z) or 1
                local newSize = Vector3.new(original.X * mx, original.Y * my, original.Z * mz)
                hrp.Size = newSize
                hrp.Transparency = 1
                hrp.CanCollide = false
                
                if expander.ShowHitbox then
                    local visualPart = hrp:FindFirstChild("HitboxVisual")
                    if not visualPart then
                        visualPart = Instance.new("Part")
                        visualPart.Name = "HitboxVisual"
                        visualPart.Anchored = true
                        visualPart.CanCollide = false
                        visualPart.CanQuery = false
                        visualPart.Material = Enum.Material.Neon
                        visualPart.Color = Color3.fromRGB(255, 255, 255)
                        visualPart.Transparency = 0.8
                        visualPart.Parent = hrp
                    end
                    visualPart.Size = newSize
                    visualPart.CFrame = hrp.CFrame
                else
                    local visual = hrp:FindFirstChild("HitboxVisual")
                    if visual then visual:Destroy() end
                end
            else
                hrp.Size = original
                hrp.CanCollide = true
                local visual = hrp:FindFirstChild("HitboxVisual")
                if visual then visual:Destroy() end
            end
        end
    end))

    players.PlayerRemoving:Connect(function(plr)
        cache.defaulthrp[plr] = nil
    end)

    for _, plr in players:GetPlayers() do
        if plr ~= lp then
            plr.CharacterRemoving:Connect(function()
                cache.defaulthrp[plr] = nil
            end)
        end
    end

    players.PlayerAdded:Connect(function(plr)
        if plr ~= lp then
            plr.CharacterRemoving:Connect(function()
                cache.defaulthrp[plr] = nil
            end)
        end
    end)

    task.spawn(function()
        while task.wait(0.1) do
            if shared.seize.Targeting.Mode == 'Automatic' then
                local best = seize:besttarget()
                if best ~= state.target then state.target = best state.currenttarget = nil end
            end
        end
    end)

    task.spawn(function()
        while true do
            local cfg = shared.seize.Triggerbot
            local shouldTrigger = false

            if cfg.Enabled 
               and not state.ctrlheld 
               and state.target 
               and seize:targetvalidfortrigger() then
                
                local tmode = shared.seize.Targeting.Mode
                local isselect = tmode == "Select"
                local forcetrig = isselect and shared.seize.SelectOnly.ForceTrigger
                local forcehit  = isselect and shared.seize.SelectOnly.ForceHit

                if (forcetrig or seize:triggerstate()) then
                    if seize:distancetotarget() <= seize:triggerdist() then
                        
                        local canShootByMode = forcetrig
                        if not canShootByMode then
                            if cfg.Type == "FOV" then
                                if shared.seize.Triggerbot.FOV.Type == "2D" then
                                    canShootByMode = seize:intriggerfov2d()
                                else
                                    canShootByMode = seize:intriggerfov3d()
                                end
                            else
                                canShootByMode = seize:triggerhitbox()
                            end
                        end

                        if canShootByMode then
                            local isHitboxMode = (cfg.Type == "Hitbox")
                            local frameDelayOn = isHitboxMode and cfg.FrameDelay and cfg.FrameDelay.Enabled

                            local frameOk = true
                            if frameDelayOn then
                                local required = cfg.FrameDelay.RequiredFrames or 4

                                if state.target == state.lastTriggerTarget then
                                    state.triggerFrameCount = state.triggerFrameCount + 1
                                else
                                    state.triggerFrameCount = 1
                                    state.lastTriggerTarget = state.target
                                end

                                if state.triggerFrameCount >= required then
                                    state.triggerFrameCount = 0
                                else
                                    frameOk = false
                                end
                            end

                            if frameOk then
                                local tchar = state.target.Character
                                local hitpart
                                if forcehit then 
                                    hitpart = tchar:FindFirstChild('Head')
                                else
                                    local closest = seize:getbodypart(tchar)
                                    hitpart = closest and closest.part
                                end

                                if hitpart and seize:cantrigger(hitpart, tchar) then
                                    shouldTrigger = true
                                end
                            end
                        else
                            state.triggerFrameCount = 0
                            state.lastTriggerTarget = nil
                        end
                    end
                else
                    state.triggerFrameCount = 0
                    state.lastTriggerTarget = nil
                end
            else
                state.triggerFrameCount = 0
                state.lastTriggerTarget = nil
            end

            if shouldTrigger then
                seize:firetrigger()
            end

           
            if cfg.Mode == "Toggle" and state.triggeractive and not seize:targetvalidfortrigger() then
                state.triggeractive = false
            end

            local dly = cfg.Delay.Enabled and cfg.Delay.Amount or 0
            if dly > 0 then 
                task.wait(dly) 
            else 
                task.wait(0.016) 
            end
        end
    end)

    task.spawn(function()
        while task.wait(0.48) do if state.speedactive then seize:applyspeed() end end
    end)

    task.spawn(function()
        while task.wait(1) do
            if lp.Character then
                local hum = lp.Character:FindFirstChildOfClass('Humanoid')
                if hum and not state.walljumpconn then seize:setupwalljump() end
            end
        end
    end)

    task.spawn(function()
        while true do
            task.wait(6)
            local now = tick()
            for char, data in pairs(closestPointLongCache) do
                if (now - data.timestamp) > 2 then
                    closestPointLongCache[char] = nil
                end
            end
        end
    end)

    lp.CharacterRemoving:Connect(function()
        resetAllToggles()
    end)

    lp.CharacterAdded:Connect(function(c)
        seize:setupchar(c)
        task.spawn(function()
            task.wait(0.15)
            resetAllToggles()
        end)
    end)

    if lp.Character then
        seize:setupchar(lp.Character)
    end

    for _, plr in ipairs(players:GetPlayers()) do
        if plr ~= lp and plr.Character then
            seize:setupchar(plr.Character)
        end
        plr.CharacterAdded:Connect(function(c)
            seize:setupchar(c)
        end)
    end
    players.PlayerAdded:Connect(function(plr)
        plr.CharacterAdded:Connect(function(c)
            seize:setupchar(c)
        end)
    end)

    for _, v in ipairs(lp.Backpack:GetChildren()) do if v:IsA('Tool') then seize:setuptool(v) end end
    lp.Backpack.ChildAdded:Connect(function(v) if v:IsA('Tool') then seize:setuptool(v) end end)

    uis.InputBegan:Connect(function(input, gp)
        if gp then return end
        local key = input.KeyCode
        local binds = shared.seize.Binds

        if key == Enum.KeyCode.LeftControl then 
            state.ctrlheld = true 
            return 
        end

        if key == Enum.KeyCode[binds.Select] and shared.seize.Targeting.Mode == 'Select' and not state.selectpressed then
            state.selectpressed = true
            if state.target then
                state.target = nil
                pcall(function()
                    if cache.target.hitbox then cache.target.hitbox:Destroy() end
                    if cache.target.box then cache.target.box:Destroy() end
                    if cache.target.trigger then cache.target.trigger:Destroy() end
                    if cache.target.triggerbox then cache.target.triggerbox:Destroy() end
                end)
            else
                state.target = seize:besttarget()
            end
        end

        if key == Enum.KeyCode[binds.CameraAimbot] and not state.campressed then
            state.campressed = true
            local mode = shared.seize.Camlock.Mode
            if mode == 'Toggle' then
                state.camlockactive = not state.camlockactive
                if state.camlockactive then
                    state.camtarget = state.target
                    if state.camtarget and state.camtarget.Character then
                        state.campart = seize:getcampart(state.camtarget.Character)
                    end
                else
                    state.camtarget, state.campart = nil, nil
                end
            elseif mode == 'Hold' then
                state.camlockhold, state.camlockactive = true, true
                state.camtarget = state.target
                if state.camtarget and state.camtarget.Character then
                    state.campart = seize:getcampart(state.camtarget.Character)
                end
            end
        end

        if key == Enum.KeyCode[binds.Triggerbot] and not state.triggerpressed then
            state.triggerpressed = true
            local mode = shared.seize.Triggerbot.Mode

            if mode == 'Toggle' then
                if shared.seize.Triggerbot.Enabled then
                    state.triggeractive = not state.triggeractive
                end
            elseif mode == 'Hold' then
                state.triggerhold = true
            end
        end

        if key == Enum.KeyCode[binds.Speed] and not state.speedpressed then
            state.speedpressed = true
            state.speedactive = not state.speedactive
            if state.speedactive then seize:applyspeed() else seize:resetspeed() end
        end

        if key == Enum.KeyCode[binds.ESP] and not state.esppressed then
            state.esppressed = true
            shared.seize.ESP.Enabled = not shared.seize.ESP.Enabled
        end

        if key == Enum.KeyCode.Space and shared.seize.Spiderman.Enabled then
            local char = lp.Character
            if char then
                local hum, hrp = char:FindFirstChild('Humanoid'), char:FindFirstChild('HumanoidRootPart')
                if hum and hrp and hum:GetState() == Enum.HumanoidStateType.Freefall and seize:touchingwall() and not state.walljumped then
                    state.walljumped = true
                    hrp.AssemblyLinearVelocity = Vector3.new(hrp.AssemblyLinearVelocity.X, seize:jumppower(), hrp.AssemblyLinearVelocity.Z)
                end
            end
        end

        if input.UserInputType == Enum.UserInputType.MouseButton2 then state.rightclick = true end
    end)

    uis.InputEnded:Connect(function(input)
        if input.KeyCode == Enum.KeyCode.LeftControl then state.ctrlheld = false end
        if input.UserInputType == Enum.UserInputType.MouseButton2 then state.rightclick = false end

        local binds = shared.seize.Binds

        if input.KeyCode == Enum.KeyCode[binds.CameraAimbot] then
            state.campressed = false
            if shared.seize.Camlock.Mode == 'Hold' then
                state.camlockhold, state.camlockactive, state.camtarget, state.campart = false, false, nil, nil
            end
        end

        if input.KeyCode == Enum.KeyCode[binds.Triggerbot] then
            state.triggerpressed = false
            if shared.seize.Triggerbot.Mode == 'Hold' then 
                state.triggerhold = false 
            end
        end

        if input.KeyCode == Enum.KeyCode[binds.Select] then state.selectpressed = false end
        if input.KeyCode == Enum.KeyCode[binds.Speed] then state.speedpressed = false end
        if input.KeyCode == Enum.KeyCode[binds.ESP] then state.esppressed = false end
    end)

    runservice.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function(dt)
        lastFrameNumber = lastFrameNumber + 1
        seize:antifall()
        seize:updateesp()
        local silentcfg = shared.seize.Silent.FOV
        local triggercfg = shared.seize.Triggerbot.FOV
        local camcfg = shared.seize.Camlock.FOV
        local mpos = uis:GetMouseLocation()

        if silentcfg.Show and silentcfg.Type == '2D' and Drawing then
            if not cache.fov.silent2d then
                pcall(function()
                    cache.fov.silent2d = Drawing.new('Circle')
                    cache.fov.silent2d.Thickness = 1.5
                    cache.fov.silent2d.Filled = false
                    cache.fov.silent2d.Transparency = 1
                    cache.fov.silent2d.Color = Color3.new(1, 1, 1)
                end)
            end
            if cache.fov.silent2d then
                cache.fov.silent2d.Position = Vector2.new(mpos.X, mpos.Y)
                cache.fov.silent2d.Radius = silentcfg.Radius or 150
                cache.fov.silent2d.Visible = true
            end
        elseif cache.fov.silent2d then
            cache.fov.silent2d:Remove()
            cache.fov.silent2d = nil
        end

        if triggercfg.Show and triggercfg.Type == '2D' and Drawing then
            if not cache.fov.trigger2d then
                pcall(function()
                    cache.fov.trigger2d = Drawing.new('Circle')
                    cache.fov.trigger2d.Thickness = 1.5
                    cache.fov.trigger2d.Filled = false
                    cache.fov.trigger2d.Transparency = 1
                    cache.fov.trigger2d.Color = Color3.new(1, 1, 1)
                end)
            end
            if cache.fov.trigger2d then
                cache.fov.trigger2d.Position = Vector2.new(mpos.X, mpos.Y)
                cache.fov.trigger2d.Radius = triggercfg.Radius or 150
                cache.fov.trigger2d.Visible = true
            end
        elseif cache.fov.trigger2d then
            cache.fov.trigger2d:Remove()
            cache.fov.trigger2d = nil
        end

        if camcfg.Show and camcfg.Type == '2D' and Drawing then
            if not cache.fov.cam2d then
                pcall(function()
                    cache.fov.cam2d = Drawing.new('Circle')
                    cache.fov.cam2d.Thickness = 1.5
                    cache.fov.cam2d.Filled = false
                    cache.fov.cam2d.Transparency = 1
                    cache.fov.cam2d.Color = Color3.new(1, 1, 1)
                end)
            end
            if cache.fov.cam2d then
                cache.fov.cam2d.Position = Vector2.new(mpos.X, mpos.Y)
                cache.fov.cam2d.Radius = tonumber(camcfg.Radius) or 750
                cache.fov.cam2d.Visible = true
            end
        elseif cache.fov.cam2d then
            cache.fov.cam2d:Remove()
            cache.fov.cam2d = nil
        end

        if seize:cleartarget() then state.currenttarget = nil return end
        if seize:targetpaused() then return end

        if state.target ~= state.currenttarget then
            state.currenttarget = state.target
            pcall(function()
                if cache.target.hitbox then cache.target.hitbox:Destroy() cache.target.hitbox = nil end
                if cache.target.box then cache.target.box:Destroy() cache.target.box = nil end
                if cache.target.trigger then cache.target.trigger:Destroy() cache.target.trigger = nil end
                if cache.target.triggerbox then cache.target.triggerbox:Destroy() cache.target.triggerbox = nil end
            end)
        end

        if not state.target or not state.target.Character then return end
        local root = state.target.Character:FindFirstChild('HumanoidRootPart')
        if not root then return end
        local ut = state.target.Character:FindFirstChild('UpperTorso')
        local base = ut and ut.Position or root.Position
        local look = root.CFrame.LookVector
        local facing = CFrame.lookAt(Vector3.zero, Vector3.new(look.X, 0, look.Z))
        
        if silentcfg.Show and silentcfg.Type == '3D' then
            local sf = seize:splitfov('Silent')
            if not cache.target.hitbox then
                cache.target.hitbox = Instance.new('Part')
                cache.target.hitbox.Anchored = true
                cache.target.hitbox.CanCollide = false
                cache.target.hitbox.Transparency = 1
                cache.target.hitbox.CanQuery = false
                cache.target.hitbox.Parent = workspace
            end
            local size = Vector3.new(sf.xleft + sf.xright, sf.yupper + sf.ylower, sf.zleft + sf.zright)
            local off = Vector3.new((sf.xright - sf.xleft)/2, (sf.yupper - sf.ylower)/2, (sf.zright - sf.zleft)/2)
            cache.target.hitbox.Size = size
            cache.target.hitbox.CFrame = CFrame.new(base + facing:VectorToWorldSpace(off)) * facing
            if not cache.target.box then
                cache.target.box = Instance.new('BoxHandleAdornment')
                cache.target.box.Adornee = cache.target.hitbox
                cache.target.box.AlwaysOnTop = true
                cache.target.box.ZIndex = 10
                cache.target.box.Transparency = 0.7
                cache.target.box.Parent = cache.target.hitbox
            end
            cache.target.box.Size = size
            cache.target.box.Color3 = Color3.new(1, 1, 1)
        else
            if cache.target.hitbox then cache.target.hitbox:Destroy() cache.target.hitbox = nil end
            if cache.target.box then cache.target.box:Destroy() cache.target.box = nil end
        end
        
        if triggercfg.Show and triggercfg.Type == '3D' then
            local tf = seize:splitfov('Triggerbot')
            if not cache.target.trigger then
                cache.target.trigger = Instance.new('Part')
                cache.target.trigger.Anchored = true
                cache.target.trigger.CanCollide = false
                cache.target.trigger.Transparency = 1
                cache.target.trigger.CanQuery = false
                cache.target.trigger.Parent = workspace
            end
            local size = Vector3.new(tf.xleft + tf.xright, tf.yupper + tf.ylower, tf.zleft + tf.zright)
            local off = Vector3.new((tf.xright - tf.xleft)/2, (tf.yupper - tf.ylower)/2, (tf.zright - tf.zleft)/2)
            cache.target.trigger.Size = size
            cache.target.trigger.CFrame = CFrame.new(base + facing:VectorToWorldSpace(off)) * facing
            if not cache.target.triggerbox then
                cache.target.triggerbox = Instance.new('BoxHandleAdornment')
                cache.target.triggerbox.Adornee = cache.target.trigger
                cache.target.triggerbox.AlwaysOnTop = true
                cache.target.triggerbox.ZIndex = 10
                cache.target.triggerbox.Transparency = 0.7
                cache.target.triggerbox.Parent = cache.target.trigger
            end
            cache.target.triggerbox.Size = size
            cache.target.triggerbox.Color3 = Color3.new(1, 1, 1)
        else
            if cache.target.trigger then cache.target.trigger:Destroy() cache.target.trigger = nil end
            if cache.target.triggerbox then cache.target.triggerbox:Destroy() cache.target.triggerbox = nil end
        end
    end))

    runservice.RenderStepped:Connect(LPH_NO_VIRTUALIZE(function(dt)
        local camcfg = shared.seize.Camlock
        if not (camcfg.Enabled and state.camlockactive and state.camtarget and state.camtarget.Character) then return end
        local isfp, istp = seize:getperspective()
        if isfp and not camcfg.Perspective.FirstPerson then return end
        if istp and not camcfg.Perspective.ThirdPerson then return end
        if seize:cleartarget() or seize:targetpaused() then return end
        local root = state.camtarget.Character:FindFirstChild('HumanoidRootPart')
        if not root then return end
        if shared.seize.Checks.SelfKnock and seize:selfknocked() then return end
        local newpart = seize:getcampart(state.camtarget.Character)
        if not newpart or not seize:incamfov(newpart.position) then return end
        if not seize:visible(cam.CFrame.Position, newpart.part, state.camtarget.Character) then return end
        state.campart = newpart
        local targetpos = state.campart.position
        local troot = state.camtarget.Character:FindFirstChild('HumanoidRootPart')
        if troot then
            local vel = troot.AssemblyLinearVelocity
            local pred = camcfg.Prediction
            targetpos = targetpos + Vector3.new(vel.X * pred.X, vel.Y * pred.Y, vel.Z * pred.Z)
        end
        local smooth = camcfg.Smoothing
        local alphaX = math.clamp((smooth.X or 0.1) * dt * 60, 0, 1)
        local alphaY = math.clamp((smooth.Y or 0.1) * dt * 60, 0, 1)
        
        local targetRotation = CFrame.new(cam.CFrame.Position, targetpos)
        cam.CFrame = cam.CFrame:Lerp(targetRotation, (alphaX + alphaY) / 2)
    end))

    local oldindex
    oldindex = hookmetamethod(game, '__index', LPH_NO_VIRTUALIZE(function(t, k)
        if not (shared.seize.Silent.Enabled and t == mouse and state.target and state.target.Character) then 
            return oldindex(t, k) 
        end
        if seize:targetpaused() then return oldindex(t, k) end
        
        local tmode = shared.seize.Targeting.Mode
        local forcehit = tmode == "Select" and shared.seize.SelectOnly.ForceHit

        if not forcehit and not seize:insilentfov() then return oldindex(t, k) end

        local hitdata
        if forcehit then
            local head = state.target.Character:FindFirstChild("Head")
            if head and head:IsA("BasePart") then
                hitdata = {part = head, position = head.Position}
            else
                hitdata = seize:getbodypart(state.target.Character)
            end
        else
            hitdata = seize:getbodypart(state.target.Character)
        end

        if not hitdata or not hitdata.part then return oldindex(t, k) end
        if not seize:visible(cam.CFrame.Position, hitdata.part, state.target.Character) then 
            return oldindex(t, k) 
        end

        if k == 'Hit' then
            local root = state.target.Character:FindFirstChild('HumanoidRootPart')
            if root then
                local vel = root.AssemblyLinearVelocity
                local pred = shared.seize.Silent.Prediction
                return CFrame.new(hitdata.position + Vector3.new(vel.X * pred.X, vel.Y * pred.Y, vel.Z * pred.Z))
            end
            return CFrame.new(hitdata.position)
        elseif k == 'Target' then
            return hitdata.part
        end
        
        return oldindex(t, k)
    end))

    local oldrandom
    oldrandom = hookfunction(math.random, function(...)
        local args = {...}
        if checkcaller() then return oldrandom(...) end
        
        local sm = shared.seize.Spread
        if not sm or not sm.Enabled then return oldrandom(...) end
        
        local isspread = false
        local stack = debug.traceback()
        if stack:find('GunClientShotgun') or stack:find('GunClient') then
            local shotgun = seize:getshotgun()
            local mapped = shotgun and weaponmap[shotgun]
            if mapped and sm.Weapons and sm.Weapons[mapped] then
                if #args == 0 then isspread = true
                elseif #args == 2 and type(args[1]) == 'number' and type(args[2]) == 'number' then
                    local a, b = args[1], args[2]
                    if (a == -0.1 and b == 0.05) or (a >= -0.15 and a <= -0.05 and b >= 0.03 and b <= 0.07) then isspread = true end
                elseif #args == 1 and type(args[1]) == 'number' then
                    local a = args[1]
                    if a == -0.1 or a == -0.05 or (a >= -0.15 and a <= -0.03) then isspread = true end
                end
                
                if isspread then
                    local wcfg = sm.Weapons[mapped]
                    local mult = 1
                    if sm.Mode == 'Randomized' and wcfg.Min and wcfg.Max then
                        local mn, mx = math.clamp(tonumber(wcfg.Min) or 0, 0, 1), math.clamp(tonumber(wcfg.Max) or 1, 0, 1)
                        if mn > mx then mn, mx = mx, mn end
                        mult = mn + oldrandom() * (mx - mn)
                    else
                        mult = math.clamp(tonumber(wcfg.Fixed) or 1, 0, 1)
                    end
                    
                    local res = oldrandom(...)
                    if type(res) == 'number' then return res * mult end
                end
            end
        end
        return oldrandom(...)
    end)

    if ishoodcustoms and lp.Character then
        seize:showcaseguns(lp.Character)
    end

    return seize
    
    -- ============================================
    -- YOUR ORIGINAL SCRIPT ENDS HERE
    -- ============================================
end

-- ============================================
-- MAIN ENTRY POINT - START THE KEY SYSTEM
-- ============================================

local loadingGUI = keySystem.showLoading()

task.wait(2)

if keySystem.checkSavedLicense() then
    loadingGUI:Destroy()
    keySystem.startScript()
else
    loadingGUI:Destroy()
    keySystem.showInputGUI()
end
