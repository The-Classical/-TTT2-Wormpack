local plymeta = FindMetaTable("Player")
if SERVER then
	AddCSLuaFile()
	resource.AddWorkshop("653258161")
end

ITEM.hud  = Material("vgui/ttt/perks/hud_worms_jetpack_ttt2.png")
ITEM.EquipMenuData = {
  type = "item_passive",
  name = "Wormpack",
  desc = "Take to the skies!\npress JUMP in midair or hold JUMP during a long jump to activate, then hold jump to fly. lasts until you run out of fuel or hit the ground.\ncan only be used once. make it count.\n\nWhile flying, hold FORWARD to move forwards, BACK to move Backwards, and hold CROUCH to maintain your current height.",
}

ITEM.credits = 1
ITEM.material = "vgui/ttt/icon_wormjetpack"
ITEM.CanBuy = {ROLE_TRAITOR, ROLE_DETECTIVE}
ITEM.corpseDesc = "This Person had a device to take them to the skies!"

---
-- @ignore
function ITEM:Equip(buyer)
    buyer:SetNWBool("wormJetpack", true)
    buyer:SetNWBool("wormJetpackPrimed", false)
    buyer:SetNWBool("wormJetpackActive", false)
    buyer:SetNWBool("wormJetpackSound", false)
    buyer:SetNWFloat("wormJetpackTime", (GetConVar( "ttt_wormpack_fuel" ):GetFloat()) * 60)
    buyer:SetNWFloat("wormJetpackAirTimeStart", -1)
end

-- @ignore
    function ITEM:DrawInfo()
        if LocalPlayer():GetNWBool("wormJetpackActive", false) == false  then
          return LocalPlayer():GetNWBool("wormJetpack") and "status_on" or "status_off"
        else
          return math.ceil(LocalPlayer():GetNWBool("wormJetpackTime") / 60)
        end
    end
    
if SERVER then
    hook.Add( "PlayerDeath", "TTT2WormpackStopsound", function( victim, inflictor, attacker )
        victim:StopSound("class_wormpack/worm_jetloop.wav")
        if victim:GetNWBool("wormJetpackSound", false) == true then
          victim:EmitSound( "class_wormpack/worm_jetpack_end.wav", 1600, 100, 0.7 )
        end
    end )
end

hook.Add("Think", "Worm_jetup", function()
    local CVAR_SUSTAIN          = GetConVar( "ttt_wormpack_sustain" ):GetBool()
    local CVAR_LANDGUARD_THRESH = GetConVar( "ttt_wormpack_landguard_thresh" ):GetFloat()
    local CVAR_AUTOSTART_THRESH = GetConVar( "ttt_wormpack_autostart_thresh" ):GetFloat()
    local CVAR_FLIGHTPOWER      = GetConVar( "ttt_wormpack_flightpower" ):GetFloat()
    local CVAR_ACCELPOWER       = GetConVar( "ttt_wormpack_accelpower" ):GetFloat()

    for k, v in ipairs(player.GetAll()) do
        if v:GetNWBool("wormJetpack") and v:HasEquipmentItem("item_ttt_worm_jetpack") then
            local airTimeStart = v:GetNWFloat("wormJetpackAirTimeStart", -1)

            if v:IsOnGround() then
                -- Landing post-pack
                if v:GetNWBool("wormJetpackActive", false) == true then
                    -- Guy's landguard
                    if CVAR_SUSTAIN or CurTime() - airTimeStart > CVAR_LANDGUARD_THRESH then
                        v:SetNWBool("wormJetpackActive", false)
                        v:SetNWBool("wormJetpackSound", false)
                        v:StopSound("class_wormpack/worm_jetloop.wav")

                        if v:GetNWFloat("wormJetpackTime") > 0 then
                            v:EmitSound( "class_wormpack/worm_jetpack_end.wav", 1600, 100, 0.7 )
                        end
                        if not CVAR_SUSTAIN or v:GetNWFloat("wormJetpackTime") == 0 then
                            v:SetNWBool("wormJetpack", false)
                            if SERVER then
                                v:RemoveEquipmentItem("item_ttt_worm_jetpack")
                            end
                        end

                        -- we only avoid resetting airtime on the ground when pack is active + under safe threshold
                        v:SetNWFloat("wormJetpackAirTimeStart", -1) 
                    else
                        v:StopSound("class_wormpack/worm_jetpack_start.wav")
                    end

                else
                    -- Unprime when not activated
                    if v:GetNWBool("wormJetpackPrimed", false) == true then
                        v:SetNWBool("wormJetpackPrimed", false)
                    end

                    v:SetNWFloat("wormJetpackAirTimeStart", -1)
                end

            else
                if airTimeStart <= 0 then
                    airTimeStart = CurTime()
                    v:SetNWFloat("wormJetpackAirTimeStart", airTimeStart)
                end

                -- Starting pack
                if v:GetNWBool("wormJetpackActive", false) == false then
                    if not v:KeyDown(IN_JUMP) then
                        v:SetNWBool("wormJetpackPrimed", true)
                    end

                     -- Actual jetpack start
                    if ( v:KeyPressed(IN_JUMP) and v:GetNWBool("wormJetpackPrimed", false) == true )
                      or ( v:KeyDown(IN_JUMP) and CurTime() - airTimeStart > CVAR_AUTOSTART_THRESH ) then
                        v:SetNWBool("wormJetpackActive", true)
                        v:SetNWBool("wormJetpackPrimed", true)
                        local vel = v:GetVelocity()
                        if vel.z < 0 then
                            v:SetVelocity(Vector(0, 0, -vel.z * 0.6))
                        end
                        v:EmitSound( "class_wormpack/worm_jetpack_start.wav", 1300, 100, 0.6 )

                        --reset airtime on flight start to make landguard feel more consistent
                        v:SetNWFloat("wormJetpackAirTimeStart", CurTime()) 
                    end

                -- Flying with pack
                elseif v:KeyDown(IN_JUMP) and v:GetNWFloat("wormJetpackTime") > 0 then
                    local forwardaccel = 0.5
                    local upaccel = CVAR_FLIGHTPOWER
                    local jettime = v:GetNWFloat("wormJetpackTime")
                    if v:KeyDown(IN_FORWARD) then
                        forwardaccel = CVAR_ACCELPOWER
                    end
                    if v:KeyDown(IN_BACK) then
                        forwardaccel = CVAR_ACCELPOWER * -0.5
                    end
                    if v:KeyDown(IN_DUCK) then
                        upaccel = 7
                        forwardaccel = forwardaccel / 2
                    end
                    if v:GetVelocity().z < 0 then
                        upaccel = (upaccel * 2) + 5
                    end

                    v:SetVelocity(v:GetUp() * upaccel + v:GetAimVector() * forwardaccel)

                    -- Visual FX
                    if v:GetNWFloat("wormJetpackTime") % 3 == 0 then
                        local effect = EffectData()
                          effect:SetStart(v:GetPos())
                          effect:SetOrigin(v:GetPos())
                          effect:SetScale(1)
                          effect:SetMagnitude(0)

                        util.Effect("ElectricSpark", effect, true, true)
                    end

                    if v:GetNWBool("wormJetpackSound", false) == false then
                        v:EmitSound("class_wormpack/worm_jetloop.wav", 900, 100, 0.45)
                        v:SetNWBool("wormJetpackSound", true)
                    end

                    v:SetNWFloat("wormJetpackTime", jettime - 1)

                    if v:GetNWFloat("wormJetpackTime") == 0 then
                        v:EmitSound( "class_wormpack/worm_jetpack_end.wav", 400 )
                    end

                -- Ending sfx loop post landing
                elseif v:GetNWBool("wormJetpackSound", false) == true then
                    v:StopSound("class_wormpack/worm_jetloop.wav")
                    v:SetNWBool("wormJetpackSound", false)
                end
            end
        end
    end
end)