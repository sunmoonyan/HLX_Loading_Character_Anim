--[[
 ________  ___  ___  ________   ________  ___  ___  ___     
|\   ____\|\  \|\  \|\   ___  \|\   ____\|\  \|\  \|\  \    
\ \  \___|\ \  \\\  \ \  \\ \  \ \  \___|\ \  \\\  \ \  \   
 \ \_____  \ \  \\\  \ \  \\ \  \ \_____  \ \   __  \ \  \  
  \|____|\  \ \  \\\  \ \  \\ \  \|____|\  \ \  \ \  \ \  \ 
    ____\_\  \ \_______\ \__\\ \__\____\_\  \ \__\ \__\ \__\
   |\_________\|_______|\|__| \|__|\_________\|__|\|__|\|__|
   \|_________|                   \|_________|              
]]--

local PLUGIN = PLUGIN

PLUGIN.name = "Loading Character Anim"
PLUGIN.author = "Sunshi"
PLUGIN.description = "loading animation when loading a character."

if SERVER then 

util.AddNetworkString("characerloadanim")

function PLUGIN:PrePlayerLoadedCharacter(client, character, currentChar)

net.Start("characerloadanim")
if currentChar != nil then 
net.WriteVector(currentChar:GetPlayer():GetPos())
else
net.WriteVector(Vector(0,0,0))
end
net.Send(client)

end


end

if CLIENT then


local calcview = Vector(0,0,0) 
local calcang = Angle(88.670029, 0, 0) 
local campos = Vector(0,0,0) 

local targetAng = Angle(0,0,0)
local glow = 0.4
local smoothglow = 0.65
local smoothspeed = 0.05

local function LoadingZoom(pos,nosound)
    campos = pos
    if not zoomsound then
        zoomsound = CreateSound(LocalPlayer(), "zoom_sound.wav")
    end
    if !nosound then
    zoomsound:Stop() 
    zoomsound:Play()
    smoothglow = 0
    end
end

function CharacerLoadAnim(currentChar,currentCharModel)
    print(currentChar)
    if not IsValid(LocalPlayer()) then return end
    local color = Color(ix.config.Get("color").r,ix.config.Get("color").g,ix.config.Get("color").b)


    local tab = {
        ["$pp_colour_addb"] = color.b/2000,
        ["$pp_colour_addg"] = color.g/2000,
        ["$pp_colour_addr"] = color.r/2000,
        ["$pp_colour_brightness"] = -0.13,
        ["$pp_colour_colour"] = 0.68,
        ["$pp_colour_contrast"] = 1.65,
        ["$pp_colour_mulb"] = 0,
        ["$pp_colour_mulg"] = 0,
        ["$pp_colour_mulr"] = 0,
    }

    local DermaPanel = vgui.Create("DFrame")
    DermaPanel:SetSize(ScrW(), ScrH())
    DermaPanel:Center()
    DermaPanel:SetTitle("")
    DermaPanel:SetDraggable(false)
    DermaPanel:ShowCloseButton(false)
    DermaPanel:MakePopup()
 

    DermaPanel.Paint = function(self, w, h)

        calcview = LerpVector(smoothspeed, calcview,campos)
        smoothglow = Lerp(0.005, smoothglow, glow)
        targetAng = Angle(
                88.6 + math.sin(CurTime() * 0.5),  -- pitch
                math.sin(CurTime() * 0.5),          -- yaw léger
                0
            )
     
    end


    hook.Add("RenderScreenspaceEffects", "CharLoadedFx", function()
        DrawColorModify(tab)
        DrawBloom(smoothglow, 2, 9, 9, 1, 1, 1, 1, 1)
    end)

    hook.Add("CalcView", "CharLoadedZoom", function(ply, pos, angles, fov)
        return {
            origin = calcview,
            angles = targetAng,
            fov = fov,
            drawviewer = true
        }
    end)

    function DermaPanel:OnClose()
        if zoomsound then zoomsound:Stop() end
        hook.Remove("CalcView", "CharLoadedZoom")
        hook.Remove("RenderScreenspaceEffects", "CharLoadedFx")
    end


    if currentChar == Vector(0,0,0) then
    
    timer.Simple(0.1, function()
        if not IsValid(LocalPlayer()) then return end
        local pos = LocalPlayer():GetPos()

        calcview = pos + Vector(0,0,6200)
        LoadingZoom(pos + Vector(0,0,6200))
    end)

    timer.Create("CharLoadedZoom1", 3, 1, function()
       LoadingZoom(LocalPlayer():GetPos() + Vector(0,0,1000))
    end)


    timer.Create("CharLoadedZoom2", 6, 1, function()
        LoadingZoom(LocalPlayer():GetPos() + Vector(0,0,500))
        DermaPanel:Remove()
        hook.Remove("CalcView", "CharLoadedZoom")
        hook.Remove("RenderScreenspaceEffects", "CharLoadedFx")
    end)

    else

       calcview = currentChar + Vector(0,0,500)
       LoadingZoom(currentChar + Vector(0,0,500))
    timer.Create("CharLoadedZoom1", 1, 1, function()
       LoadingZoom(currentChar + Vector(0,0,1000))
    end)
    timer.Create("CharLoadedZoom2", 2, 1, function()
       LoadingZoom(currentChar + Vector(0,0,6200))
    end)

    timer.Create("CharLoadedZoom3", 4, 1, function()
       smoothspeed = 0.025
       LoadingZoom(LocalPlayer():GetPos() + Vector(0,0,6200),true)
    end)


    timer.Create("CharLoadedZoom4", 6, 1, function()
       smoothspeed = 0.05
       LoadingZoom(LocalPlayer():GetPos() + Vector(0,0,3000))
    end)
    timer.Create("CharLoadedZoom5", 7, 1, function()
       LoadingZoom(LocalPlayer():GetPos() + Vector(0,0,1000))
    end)
    
    timer.Create("CharLoadedZoom6", 8, 1, function()
        LoadingZoom(LocalPlayer():GetPos() + Vector(0,0,200))
    end)
    timer.Create("CharLoadedZoom7", 9, 1, function()
        LoadingZoom(LocalPlayer():GetPos() + Vector(0,0,200),true)
        DermaPanel:Remove()
        hook.Remove("CalcView", "CharLoadedZoom")
        hook.Remove("RenderScreenspaceEffects", "CharLoadedFx")
    end)



    end
end

net.Receive("characerloadanim", function()
    local vec = net.ReadVector()
    CharacerLoadAnim(vec)
end)


end


