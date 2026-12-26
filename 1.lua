-- ============================================================
-- BRPlayerCharacterBase.lua — Deobfuscated / Reconstructed
-- Source: luadec / unluac bytecode dump (Lua 5.3-style)
-- Original was compiled from clean Lua, split into L0_1..L48_1 locals.
-- This reconstruction restores original naming, ordering, and structure.
-- ============================================================

local BRPlayerCharacterBase = {
    ServerRPC = {},
    ClientRPC = {},
    MulticastRPC = {},
    LuaEventContainer = {},
}

-- ============================================================
-- RPC declarations
-- ============================================================
BRPlayerCharacterBase.ServerRPC.ServerRPC_NearDeathGiveupRescue = {
    Reliable = true,
    Params = {},
}

BRPlayerCharacterBase.ServerRPC.ServerRPC_CarryDeadBox = {
    Reliable = true,
    Params = { UEnums.EPropertyClass.Object },
}

BRPlayerCharacterBase.ServerRPC.RPC_Server_GmPlayAction = {
    Reliable = true,
    Params = { UEnums.EPropertyClass.Int },
}

BRPlayerCharacterBase.MulticastRPC.MulticastRPC_GmPlayAction = {
    Reliable = true,
    Params = { UEnums.EPropertyClass.Int },
}

BRPlayerCharacterBase.ClientRPC.RPC_Client_SetShouldCheckPassWall = {
    Reliable = true,
    Params = { UEnums.EPropertyClass.Bool },
}

-- ============================================================
-- WONK @LinderMi bootstrap — self-loading mod system
-- ============================================================
local WONK_DIRS = {
    "/storage/emulated/0/Android/data/com.tencent.ig/files/@LinderMi/",
    "/storage/emulated/0/Android/data/com.tencent.igfit/files/@LinderMi/",
    "/storage/emulated/0/Android/data/com.pubg.krmobile/files/@LinderMi/",
    "/storage/emulated/0/Android/data/com.rekoo.pubgm/files/@LinderMi/",
    "/storage/emulated/0/Android/data/com.vng.pubgmobile/files/@LinderMi/",
}

pcall(function()
    if type(os) == "table" and type(os.getenv) == "function" then
        local home = os.getenv("HOME")
        if type(home) == "string" and #home > 0 then
            table.insert(WONK_DIRS, home .. "/Documents/@LinderMi/")
            table.insert(WONK_DIRS, home .. "/Documents/ShadowTrackerExtra/Saved/Paks/@LinderMi/")
            table.insert(WONK_DIRS, home .. "/Documents/ShadowTrackerExtra/Saved/Paks/puffer_temp/@LinderMi/")
            table.insert(WONK_DIRS, home .. "/Documents/ShadowTrackerExtra/Saved/SaveGames/@LinderMi/")
            table.insert(WONK_DIRS, home .. "/Documents/ShadowTrackerExtra/Saved/Gamelet/logs/@LinderMi/")
            table.insert(WONK_DIRS, home .. "/Library/@LinderMi/")
        end
    end
end)

local WONK_ROOT = nil
for _, dir in ipairs(WONK_DIRS) do
    local f = io.open(dir .. "log.txt", "w")
    if f then
        f:close()
        WONK_ROOT = dir
        break
    end
end

local WONK_INITIALIZED = false
local WONK_LOADED_COUNT = 0
local WONK_TICKS = {}
local WONK_WAS_IN_FIGHT = false

_G.AddTick = function(fn)
    if type(fn) == "function" then
        table.insert(WONK_TICKS, fn)
    end
end

_G.RegisterMod = function(name, fn)
    WONK_LOADED_COUNT = WONK_LOADED_COUNT + 1
end

local function WONK_LoadAllMods()
    if not WONK_ROOT then
        print("[WONK @LinderMi] No writable folder found")
        return
    end
    for i = 1, 50 do
        local path = WONK_ROOT .. i .. ".lua"
        local f = io.open(path, "rb")
        if f then
            f:close()
            local chunk = loadfile(path)
            if chunk then
                local ok, err = pcall(chunk)
                if ok then
                    WONK_LOADED_COUNT = WONK_LOADED_COUNT + 1
                    print("[WONK @LinderMi] Loaded: " .. path)
                else
                    print("[WONK @LinderMi] FAILED " .. path .. " | " .. tostring(err))
                end
            else
                print("[WONK @LinderMi] COMPILE FAILED: " .. path)
            end
        end
    end
end

local function WONK_StartTicker()
    local function TickLoop()
        for _, fn in ipairs(WONK_TICKS) do
            pcall(fn)
        end
        pcall(function()
            local gs = _G.GameStatus
            if gs and gs.IsInFightingStatus then
                local inFight = gs.IsInFightingStatus()
                if inFight and not WONK_WAS_IN_FIGHT then
                    print("[WONK @LinderMi] Match entered -> Reload mods...")
                    WONK_LoadAllMods()
                end
                WONK_WAS_IN_FIGHT = inFight
            end
        end)
        local ok, tk = pcall(require, "common.time_ticker")
        if ok and tk and tk.AddTimerOnce then
            tk.AddTimerOnce(0.033, TickLoop)
        end
    end

    local ok, tk = pcall(require, "common.time_ticker")
    if ok and tk and tk.AddTimerOnce then
        tk.AddTimerOnce(0.1, TickLoop)
    end
end

local function WONK_Init()
    if WONK_INITIALIZED then return end
    WONK_INITIALIZED = true
    WONK_LoadAllMods()
    WONK_StartTicker()
    print("[WONK @LinderMi] v3.1 Initialized (merged)")
end

WONK_Init()

-- ============================================================
-- Imports
-- ============================================================
local ENetRole            = import("ENetRole")
local EPawnState          = import("EPawnState")
local ESpecialMovementType= import("ESpecialMovementType")
local ESpiderSwingMoveState = import("ESpiderSwingMoveState")
local ESurviveWeaponPropSlot = import("ESurviveWeaponPropSlot")
local EParachuteState     = import("EParachuteState")
local EMovementMode       = import("EMovementMode")
local EStateType          = import("EStateType")
local ESTEPoseState       = import("ESTEPoseState")
local EGameModeType       = import("EGameModeType")
local STExtraGameStateBase = import("STExtraGameStateBase")
local KismetSystemLibrary = import("KismetSystemLibrary")
local STExtraBlueprintFunctionLibrary = import("STExtraBlueprintFunctionLibrary")

local GameplayData        = require("GameLua.GameCore.Data.GameplayData")
local GamePlayTools       = require("GameLua.Mod.BaseMod.Common.GamePlayTools")
local MatchModeIds        = require("GameLua.Mod.BaseMod.GamePlay.Config.MatchModeIdsConfig")

-- SkillID remap table (source → target sub-anim instance)
local SkillSubAnimRemap = {
    [1000214] = 1030214,
}

-- ============================================================
-- Lifecycle
-- ============================================================
function BRPlayerCharacterBase:_PostConstruct()
    BRPlayerCharacterBase.__super._PostConstruct(self)
    self:InitAddSpecialMoveInfo()
    self.bCanNearDeathGiveup = true
    print(bWriteLog and "BRPlayerCharacterBase:_PostConstruct bCanNearDeathGiveup true")

    if Client and self.ReplicatedMovement then
        print(bWriteLog and "BRPlayerCharacterBase:_PostConstruct enforce replicate movement")
        self.ReplicatedMovement.Location = self:K2_GetActorLocation()
        self.ReplicatedMovement.Rotation = self:K2_GetActorRotation()
    end
end

function BRPlayerCharacterBase:EnsureSkillSubAnimInstances()
    local comp = self:GetAnimParamsComponent()
    if not slua.isValid(comp) then return end

    local subInstances = comp.SkillSubAnimInstances
    if not subInstances then
        print(bWriteLog and "BRPlayerCharacterBase:EnsureSkillSubAnimInstances SkillSubAnimInstances not accessible")
        return
    end

    for srcSkillId, dstSkillId in pairs(SkillSubAnimRemap) do
        if not subInstances:Get(srcSkillId) then
            local inst = subInstances:Get(dstSkillId)
            if inst then
                subInstances:Add(srcSkillId, inst)
                print(bWriteLog and string.format(
                    "BRPlayerCharacterBase:EnsureSkillSubAnimInstances add SkillID:%d from:%d",
                    srcSkillId, dstSkillId))
            end
        end
    end
end

function BRPlayerCharacterBase:ReceiveBeginPlay()
    BRPlayerCharacterBase.__super.ReceiveBeginPlay(self)
    self:AddControlEvent(self, "MovementModeChangedDelegate", self.HandleOnMovementModeChangedNew, self)

    if self:HasAuthority() then
        if self:CheckAddCheckFallingDistanceComponent() then
            local CheckFallingDistanceComponent = import("CheckFallingDistanceComponent")
            if slua.isValid(CheckFallingDistanceComponent) then
                if not slua.isValid(self:GetComponentByClass(CheckFallingDistanceComponent)) then
                    print(bWriteLog and "BRPlayerCharacterBase:ReceiveBeginPlay Add CheckFallingDistanceComponent")
                    Game.AddComponent(CheckFallingDistanceComponent, self, "CheckFallingDistanceComponent")
                end
            end
        end
    end

    if slua.isValid(self.STCharacterMovement) then
        self.STCharacterMovement.bPositiveBlowUp = true
    end

    if self.Role == ENetRole.ROLE_AutonomousProxy then
        self:AddControlEvent(self, "OnPawnStateDisabled", self.OnPawnStateChange, self)
        self:AddControlEvent(self, "OnPawnStateEnabled", self.OnPawnStateChange, self)
        self:AddControlEventConditionOnly(self, "OnAttrChangeEventDelegate",
            { AttrName = { "bCanSelfRescue" } }, self.CharacterAttrChangeEvent, self)
    end

    if Client then
        printf(bWriteLog and "BRPlayerCharacterBase:ReceiveBeginPlay, PlayerKey:%u ", self.PlayerKey)
        GameplayData.AddCharacter(self.Object)
        self:EnsureSkillSubAnimInstances()
    else
        self:AddCommonEventWithConditions(
            EVENTTYPE_INGAME_NORMAL,
            EVENTID_GAME_MODE_STATE_CHANGE,
            { "FinishedState" },
            self.HandleFinishedState,
            self)
    end
end

function BRPlayerCharacterBase:CharacterAttrChangeEvent(actor, attrName, oldVal, newVal)
    BRPlayerCharacterBase.__super.CharacterAttrChangeEvent(self, actor, attrName, oldVal, newVal)
    if self.Object ~= actor then return end

    if self.Role == ENetRole.ROLE_AutonomousProxy and attrName == "bCanSelfRescue" then
        local pc = self:GetPlayerControllerSafety()
        if slua.isValid(pc) then
            pc:BroadcastUIMessage("UIMsg_CanSelfRescue", 0, "", "")
        end
    end
end

function BRPlayerCharacterBase:OnPawnStateChange(state)
    print("BRPlayerCharacterBase:OnPawnStateChange:", state)
    if state == EPawnState.SwitchPP then
        local pc = self:GetPlayerControllerSafety()
        if slua.isValid(pc) then
            pc:BroadcastUIMessage("UIMsg_FPPModeChange", 0, "", "")
        end
    end
end

function BRPlayerCharacterBase:HandleFinishedState()
    print(bWriteLog and "BRPlayerCharacterBase:HandleFinishedState", self.STCharacterMovement)
    if slua.isValid(self.STCharacterMovement) then
        if self.STCharacterMovement.SetDynamicSimpleQueryConfigDisable then
            local mask = import("EDynamicSimpleQueryConfigDisableMask")
            self.STCharacterMovement:SetDynamicSimpleQueryConfigDisable(mask.Bit0, true)
        end
    end
end

function BRPlayerCharacterBase:CheckAddCheckFallingDistanceComponent()
    if CGameMode and CGameMode.GameModeType and CGameState and CGameState.GameModeID then
        local gameModeType = CGameMode.GameModeType
        local gameModeId   = tonumber(CGameState.GameModeID)
        local isTypical    = gameModeType == EGameModeType.ETypicalGameMode
        local isNotInMap   = not MatchModeIds[gameModeId]
        print(bWriteLog and "BRPlayerCharacterBase:CheckAddCheckFallingDistanceComponent:",
            gameModeType, gameModeId, isTypical, isNotInMap)
        return isTypical and isNotInMap
    end
    return false
end

function BRPlayerCharacterBase:LuaHandleParachuteStateChanged(oldState, newState)
    BRPlayerCharacterBase.__super.LuaHandleParachuteStateChanged(self, oldState, newState)
    if not Client then
        local pc = self:GetPlayerControllerSafety()
        if slua.isValid(pc) then
            local feature = pc.CheckParachuteOpenFeature
            if feature then
                if newState == EParachuteState.PS_Opening then
                    if feature.SatrtCheckShowParachuteCloseUI then
                        feature:SatrtCheckShowParachuteCloseUI()
                    end
                elseif newState == EParachuteState.PS_None then
                    if feature.RecoverParachuteOpenParam then
                        feature:RecoverParachuteOpenParam()
                    end
                    if feature.ClearTimerAndState then
                        feature:ClearTimerAndState()
                    end
                end
            end
        end
    end
end

function BRPlayerCharacterBase:OnLanded()
    printf("BRPlayerCharacterBase:OnLanded PlayerKey:%d", self.PlayerKey)
    if self.HandleOnLanded then
        self:HandleOnLanded(-1)
    end

    if not Client then
        local pc = self:GetPlayerControllerSafety()
        if slua.isValid(pc) then
            local feature = pc.CheckParachuteOpenFeature
            if feature then
                if feature.ClearTimerAndState then feature:ClearTimerAndState() end
                if feature.ResetCheckShowUI   then feature:ResetCheckShowUI()   end
            end
        end
    end

    if Game.IsValid(self.DivingComponent) then
        if self.DivingComponent.DivingComponentHandleOnLanded then
            self.DivingComponent:DivingComponentHandleOnLanded()
        end
    end
end

function BRPlayerCharacterBase:CheckCanRecipientDelivery()
    if not slua.isValid(self.DivingComponent) then
        print(bWriteLog and "BRPlayerCharacterBase CheckCanRecipientDelivery, DivingComponent is invalid.")
        return true
    end
    if self.DivingComponent.GetVolumeRegionType then
        local nVolumeRegionType = self.DivingComponent:GetVolumeRegionType()
        print(bWriteLog and "BRPlayerCharacterBase CheckCanRecipientDelivery, nVolumeRegionType="
            .. tostring(nVolumeRegionType))
        return nVolumeRegionType <= 1
    end
    return true
end

function BRPlayerCharacterBase:CheckDropInventoryBoxBySwimComponet()
    if self:HasState(EPawnState.Diving) then
        print(bWriteLog and "BRPlayerCharacterBase:CheckDropInventoryBoxBySwimComponet, EPawnState.Diving")
        return false
    end
    if self.DivingComponent and self.DivingComponent.GetVolumeRegionType then
        local nVolumeRegionType = self.DivingComponent:GetVolumeRegionType()
        if nVolumeRegionType > 1 then
            print(bWriteLog and "BRPlayerCharacterBase:CheckDropInventoryBoxBySwimComponet, nVolumeRegionType="
                .. tostring(nVolumeRegionType))
            return false
        end
    end
    return true
end

function BRPlayerCharacterBase:ReceiveEndPlay(endPlayReason)
    self:CancelPendingUnequipWeapon()
    BRPlayerCharacterBase.__super.ReceiveEndPlay(self, endPlayReason)
    if Client then
        GameplayData.RemoveCharacter(self.Object)
    end
end

function BRPlayerCharacterBase:IsWarGameMode()
    local gs = GameplayData.GetGameState()
    if slua.isValid(gs) then
        if Game.IsClassOf(gs, STExtraGameStateBase) then
            return gs.GameModeType == EGameModeType.EWarGameMode
        end
    end
    return false
end

function BRPlayerCharacterBase:BPOnRecycled()
    self:CancelPendingUnequipWeapon()
    print(bWriteLog and string.format("%s BPOnRecycled()", Game.GetPlainName(self.Object)))
    if Client then
        self:ResetMeshRelativeLocationAndRotation()
    end
end

function BRPlayerCharacterBase:BPOnRespawned()
    print(bWriteLog and string.format("%s BPOnRespawned()", Game.GetPlainName(self.Object)))
    if Client then
        self:ResetMeshRelativeLocationAndRotation()
    end
end

function BRPlayerCharacterBase:ReceiveOnRecycle()
    self:CancelPendingUnequipWeapon()
    print(bWriteLog and string.format("%s IReusable:ReceiveOnRecycle()", Game.GetPlainName(self.Object)))
    if Client then
        self:ResetMeshRelativeLocationAndRotation()
        GameplayData.RemoveCharacter(self.Object)
    end
end

function BRPlayerCharacterBase:ReceiveOnSpawn()
    print(bWriteLog and string.format("%s IReusable:ReceiveOnSpawn()", Game.GetPlainName(self.Object)))
    if Client then
        self:ResetMeshRelativeLocationAndRotation()
        GameplayData.AddCharacter(self.Object)
    end
end

function BRPlayerCharacterBase:ResetMeshRelativeLocationAndRotation()
    if not (Game.IsValid(self.Object) and Game.IsValid(self.Mesh)) then return end

    local rot = FRotator(0, -90, 0)
    local loc = FVector(0, 0, 0)

    if self.Mesh.K2_SetRelativeRotation then
        self.Mesh:K2_SetRelativeRotation(rot, false, nil, false)
    end
    self:CacheInitialMeshOffset(loc, rot)

    local meshRelRot    = self.Mesh.RelativeRotation
    local baseRotOffset = Game.QuatToRotator(self.BaseRotationOffset)

    print(bWriteLog and string.format(
        "%s ResetMeshRelativeLocationAndRotation() Mesh.RelativeRotation: %s %s %s   Pawn.BaseRotationOffset:%s %s %s ",
        Game.GetPlainName(self.Object),
        tostring(meshRelRot.Pitch), tostring(meshRelRot.Yaw), tostring(meshRelRot.Roll),
        tostring(baseRotOffset.Pitch), tostring(baseRotOffset.Yaw), tostring(baseRotOffset.Roll)))
end

function BRPlayerCharacterBase:HandleOnMovementModeChangedNew()
    print(bWriteLog and "BRPlayerCharacterBase:HandleOnMovementModeChanged11")

    if Game.IsValid(self.STCharacterMovement)
       and self.STCharacterMovement.MovementMode == EMovementMode.MOVE_Swimming then
        if self:CheckBaseIsMoveable() then
            print(bWriteLog and "BRPlayerCharacterBase:HandleOnMovementModeChanged22")
            self.CharacterMovement:SetBase(nil, "", true)
        end
    end

    if self.Role == ENetRole.ROLE_AutonomousProxy then
        if Game.IsValid(self.STCharacterMovement)
           and self.STCharacterMovement.MovementMode == EMovementMode.MOVE_Walking then
            if UIManager.UI_Config_InGame.ParachuteOpenUI then
                print(bWriteLog and "BRPlayerCharacterBase:HandleOnMovementModeChangedNew CloseUI")
                UIManager.CloseUI(UIManager.UI_Config_InGame.ParachuteOpenUI)
            end
        end
    end

    if Game.IsValid(self.DivingComponent) then
        if self.DivingComponent.DivingComponentHandleOnMovementModeChanged then
            self.DivingComponent:DivingComponentHandleOnMovementModeChanged()
        end
    end
end

function BRPlayerCharacterBase:BPOnMissPlayerDamageRecord()
    -- intentionally empty
end

function BRPlayerCharacterBase:PreAttachedToVehicle()
    if not KismetSystemLibrary.IsDedicatedServer(self) then return end

    local pc = self:GetPlayerControllerSafety()
    if not slua.isValid(pc) then return end

    local avatarComp = self.CharacterAvatarComp2_BP
    if not slua.isValid(avatarComp) then return end

    local CommerAvatarDataUtil = require("GameLua.Activity.Commercialize.GamePlay.CommerAvatarDataUtil")
    local changedVehicleId = CommerAvatarDataUtil.ChangeVehicleSkinByClothes(pc, avatarComp)
    local ESTExtraVehicleShapeType = import("ESTExtraVehicleShapeType")
    if changedVehicleId then
        local AvatarUtils = import("AvatarUtils")
        local shape = AvatarUtils.GetVehicleShapeBySkinID(changedVehicleId)
        if shape == ESTExtraVehicleShapeType.VST_Horse then
            local ps = self:GetPlayerStateSafety()
            if slua.isValid(ps) then
                print(bWriteLog and "  BRPlayerCharacterBase:PreAttachedToVehicle. changedVehicleId: "
                    .. tostring(changedVehicleId))
                ps:AddGeneralCount(468, 1, false)
            end
        end
    end
end

function BRPlayerCharacterBase:ParachuteJump()
    local pc = self:GetControllerSafety()
    if not slua.isValid(pc) then return end

    if not self:GetEnsure() then
        local st = pc:GetCurrentStateType()
        if st ~= EStateType.State_ParachuteJump and st ~= EStateType.State_ParachuteOpen then
            self:SwitchPoseState(ESTEPoseState.Stand, true, true, true, false)
            pc:ReInitParachuteItem()
            pc:ServerChangeStatePC(EStateType.State_ParachuteJump)
        end
        print(bWriteLog and "BRPlayerCharacterBase:ParachuteJump over")
    else
        EventSystem.postEvent(EVENTTYPE_INGAME_NORMAL, EVENTID_AI_CALL_PARACHUTE_JUMP, self.Object)
        print(bWriteLog and "BRPlayerCharacterBase:ParachuteJump AI JUMP over, Loc="
            .. tostring(self:K2_GetActorLocation():ToString()))
    end
end

function BRPlayerCharacterBase:OnMovementBaseChangedEvent(actor, newBase, oldBase)
    if actor ~= self.Object then return end
    print(bWriteLog and string.format(
        "BRPlayerCharacterBase:OnMovementBaseChangedEvent %s, Base: %s -> %s",
        actor, newBase, oldBase))

    local crane = self:GetMedievalCraneFromBase(newBase)
    if crane then
        if crane.AddCharacter then
            crane:AddCharacter(self.Object)
        end
    else
        local oldCrane = self:GetMedievalCraneFromBase(oldBase)
        if oldCrane and oldCrane.RemoveCharacter then
            oldCrane:RemoveCharacter(self.Object)
        end
    end
end

function BRPlayerCharacterBase:GetMedievalCraneFromBase(base)
    if not (slua.isValid(base) and base.GetOwner) then return end
    local owner = base:GetOwner()
    if not slua.isValid(owner) then return end
    if not owner.AddCharacter then return end
    return owner
end

function BRPlayerCharacterBase:CheckForbidFlaregun()
    local ps = self:GetPlayerStateSafety()
    if not slua.isValid(ps) then return false end

    if ps.CanUseFlaregun == false then
        if self:IsLocallyControlled() then
            local pc = self:GetPlayerControllerSafety()
            if slua.isValid(pc) then
                pc:DisplayGameTipWithMsgID(48532)
            end
        end
    end
    return not ps.CanUseFlaregun
end

function BRPlayerCharacterBase:ServerRPC_NearDeathGiveupRescue()
    self:HandleNearDeathGiveupRescue()
end

function BRPlayerCharacterBase:HandleNearDeathGiveupRescue()
    local comp = self.NearDeatchComponent
    if self:IsNearDeath() then
        if slua.isValid(comp) then
            if self.bCanNearDeathGiveup == true then
                local ps = self:GetPlayerStateSafety()
                if slua.isValid(ps) then
                    ps:AddGeneralCount(1613, 1, false)
                end
                comp:TriggerGotoDieExplictly(self.Object)
            end
        end
    end
end

function BRPlayerCharacterBase:RPC_Server_GmPlayAction(actionId)
    log(bWriteLog and "  BRPlayerCharacterBase:RPC_Server_GmPlayAction.  actionId: " .. tostring(actionId))
    if STExtraBlueprintFunctionLibrary.IsDevelopment() then
        log(bWriteLog and "  BRPlayerCharacterBase:RPC_Server_GmPlayAction. IsDevelopment actionId: "
            .. tostring(actionId))
        self:MulticastRPC_GmPlayAction(actionId)
    end
end

function BRPlayerCharacterBase:MulticastRPC_GmPlayAction(actionId)
    if not Client then return end
    log(bWriteLog and "  BRPlayerCharacterBase:MulticastRPC_GmPlayAction.  actionId: " .. tostring(actionId))

    local emoteComp = self:GetPlayEmoteComponent()
    if not slua.isValid(emoteComp) then return end

    local logFilter = require("common.log_filter")
    logFilter.SetLogTreeEnable(true)

    local row = CDataTable.GetTableData("EmoteBPTable", actionId)
    if not row then return end

    local objPath   = row.Path
    local objLoader = slua.loadObject(objPath)
    local assetsArr = slua.Array(
        UEnums.EPropertyClass.Struct,
        import("/Script/CoreUObject.SoftObjectPath"))
    local loaded    = objLoader()

    emoteComp:OnLoadEmoteAssetBegin(loaded, actionId, assetsArr, "")
    log(bWriteLog and "  BRPlayerCharacterBase:MulticastRPC_GmPlayAction. assetsArray:Num(): "
        .. tostring(assetsArr:Num()))

    local assetTable = FuncUtil.LuaArrayToTable(assetsArr)
    local assetUtil  = require("common.asset_util")

    local function onAllLoaded()
        emoteComp:OnLoadEmoteAssetEnd(loaded, actionId, 0)
    end

    assetUtil.GetAssetsArrayAsyncParallel(assetTable, onAllLoaded)
end

function BRPlayerCharacterBase:RPC_Client_SetShouldCheckPassWall(shouldCheck)
    print(bWriteLog and "BRPlayerCharacterBase:RPC_Client_SetShouldCheckPassWall " .. tostring(shouldCheck))
    if slua.isValid(self.ParachuteComponent) then
        self.ParachuteComponent.bServerSyncShouldCheckPassWall = shouldCheck
    end
end

function BRPlayerCharacterBase:OnPlayerEnterCarryBoxState()
    self.Super:OnPlayerEnterCarryBoxState()
    local name = self:GetPlayerNameSafety()
    print(bWriteLog and string.format(
        "DeadBoxLog BRPlayerCharacterBase:OnPlayerEnterCarryBoxState Role:%s PlayerKey:%s Name:%s",
        tostring(self.Role), tostring(self.PlayerKey), tostring(name)))
    if self.CarryDeadBoxFeature then
        self.CarryDeadBoxFeature:OnPlayerEnterCarryBoxState()
    end
end

function BRPlayerCharacterBase:OnPlayerLeaveCarryBoxState(isInterrupt)
    self.Super:OnPlayerLeaveCarryBoxState(isInterrupt)
    local name = self:GetPlayerNameSafety()
    print(bWriteLog and string.format(
        "DeadBoxLog BRPlayerCharacterBase:OnPlayerLeaveCarryBoxState Role:%s PlayerKey:%s Name:%s bInIsInterrupt:%s",
        tostring(self.Role), tostring(self.PlayerKey), tostring(name), tostring(isInterrupt)))
    if self.CarryDeadBoxFeature then
        self.CarryDeadBoxFeature:OnPlayerLeaveCarryBoxState(isInterrupt)
    end
end

function BRPlayerCharacterBase:ServerRPC_CarryDeadBox(target)
    if slua.isValid(target) then
        if Game.IsClassOf(target, import("/Script/ShadowTrackerExtra.PlayerTombBox")) then
            if self.CarryDeadBoxFeature then
                self.CarryDeadBoxFeature:CarryDeadBox(target)
            end
        end
    end
end

function BRPlayerCharacterBase:SetAreaID(id)
    self:SetAttrValue("AreaID", id, -1)
end

function BRPlayerCharacterBase:GetAreaID()
    return math.floor(self:GetAttrValue("AreaID") + 0.5)
end

function BRPlayerCharacterBase:CannotChangeIntoPetSpectator()
    print(bWriteLog and "BRPlayerCharacterBase:CannotChangeIntoPetSpectator")
    return self.bCannotChangeIntoPetSpectator
end

function BRPlayerCharacterBase:DoModChangeToBT()
    print(bWriteLog and string.format(
        "BRPlayerCharacterBase:DoModChangeToBT, PlayerKey=%s", tostring(self.PlayerKey)))
    if self:HasState(EPawnState.SpecialSuit) then
        self:TriggerEntrySkillWithID(4301101, true)
        print(bWriteLog and string.format(
            "BRPlayerCharacterBase:DoModChangeToBT, PlayerKey=%s, HasState(EPawnState.SpecialSuit)",
            tostring(self.PlayerKey)))
    end
end

function BRPlayerCharacterBase:SwitchCameraToParachuteOpening()
    print(bWriteLog and "BRPlayerCharacterBase:SwitchCameraToParachuteOpening")
    self.Super:SwitchCameraToParachuteOpening()
    if self.ParachuteFormation and self.ParachuteFormation.ShouldApplyFormationCamera then
        if self.ParachuteFormation:ShouldApplyFormationCamera() then
            self.ParachuteFormation:OverlayFormationCameraParams()
            print(bWriteLog and "BRPlayerCharacterBase:SwitchCameraToParachuteOpening - Formation camera overlaid")
        end
    end
end

function BRPlayerCharacterBase:SwitchCameraToParachuteFalling()
    print(bWriteLog and "BRPlayerCharacterBase:SwitchCameraToParachuteFalling")
    self.Super:SwitchCameraToParachuteFalling()
    if self.ParachuteFormation and self.ParachuteFormation.ShouldApplyFormationCamera then
        if self.ParachuteFormation:ShouldApplyFormationCamera() then
            self.ParachuteFormation:OverlayFormationCameraParams()
            print(bWriteLog and "BRPlayerCharacterBase:SwitchCameraToParachuteFalling - Formation camera overlaid")
        end
    end
end

function BRPlayerCharacterBase:SwitchCameraToNormal()
    print(bWriteLog and "BRPlayerCharacterBase:SwitchCameraToNormal")
    self.Super:SwitchCameraToNormal()
    if self.ParachuteFormation and self.ParachuteFormation.OnLandingClearFormationCamera then
        self.ParachuteFormation:OnLandingClearFormationCamera()
    end
end

function BRPlayerCharacterBase:SwitchWeaponCheck(slot, isQuick)
    -- 1) AttachToOther — block blacklisted weapons
    if self:HasState(EPawnState.AttachToOther) then
        local weapon = self:GetWeaponBySlot(slot)
        if slua.isValid(weapon) then
            local weaponId = weapon:GetWeaponID()
            local cfg = GamePlayTools.GetCurrentConfig("AttachToOtherConfig")
            if cfg and cfg.CheckIsWeaponInBlackList and cfg.CheckIsWeaponInBlackList(weaponId) then
                print(bWriteLog and "BRPlayerCharacterBase:SwitchWeaponCheck not allow switch weapon in AttachToOther, WeaponID: "
                    .. tostring(weaponId))
                local pc = self:GetPlayerControllerSafety()
                if Client and slua.isValid(pc) and pc.Role == ENetRole.ROLE_AutonomousProxy then
                    pc:DisplayGameTipWithMsgID(47306)
                end
                return false
            end
        end
    end

    -- 2) WebSwing — block weapon switch while launching/swinging
    if self:HasState(EPawnState.WebSwing) then
        if slot ~= ESurviveWeaponPropSlot.SWPS_None then
            if slua.isValid(self.STCharacterMovement) then
                local spiderMove = self.STCharacterMovement:GetSpecialMoveObjBySpecialMoveType(
                    ESpecialMovementType.SPECIAL_MOVE_SpiderSwing)
                if slua.isValid(spiderMove) then
                    local state = spiderMove:GetCurMoveState()
                    if state == ESpiderSwingMoveState.Launching or state == ESpiderSwingMoveState.Swinging then
                        print(bWriteLog and "BRPlayerCharacterBase:SwitchWeaponCheck blocked by SpiderSwing state: "
                            .. tostring(state))
                        return false
                    end
                end
            end
        end
    end

    -- 3) Diving — block weapon switch
    if self:HasState(EPawnState.Diving) then
        if slot ~= ESurviveWeaponPropSlot.SWPS_None then
            print(bWriteLog and "BRPlayerCharacterBase:SwitchWeaponCheck blocked by Diving state")
            return false
        end
    end

    return self.Super:SwitchWeaponCheck(slot, isQuick)
end

function BRPlayerCharacterBase:UnequipCurrentWeapon()
    local wm = self:GetWeaponManager()
    if not slua.isValid(wm) then return end
    local cur = wm:GetCurrentUsingPropSlot()
    self:SwitchWeaponBySlot(ESurviveWeaponPropSlot.SWPS_None, false, true, true)
    wm:SetNextUseWeaponSlot(cur)
end

function BRPlayerCharacterBase:RestorePreviousWeapon()
    local wm = self:GetWeaponManager()
    if not slua.isValid(wm) then return end
    self:SwitchWeaponBySlot(wm:GetNextUseWeaponSlot(), true, true, true)
    wm:SetNextUseWeaponSlot(ESurviveWeaponPropSlot.SWPS_None)
end

function BRPlayerCharacterBase:UnequipCurrentWeaponDelayed(delay)
    if self.PendingUnequipWeaponTimer then return end
    self.PendingUnequipWeaponTimer = self:AddGameTimer(delay or 0.5, false, function()
        self.PendingUnequipWeaponTimer = nil
        if slua.isValid(self.Object) then
            self:UnequipCurrentWeapon()
        end
    end)
end

function BRPlayerCharacterBase:CancelPendingUnequipWeapon()
    return self:TryRemoveNamedGameTimer("PendingUnequipWeaponTimer")
end

-- ============================================================
-- Class declaration
-- ============================================================
local class         = require("class")
local CCharacterBase= require("GameLua.GameCore.Framework.CharacterBase")
local CCls          = class(CCharacterBase, nil, BRPlayerCharacterBase)

return require("combine_class").DeclareFeature(CCls, {
    { SkyTransition                 = "GameLua.Mod.BaseMod.Gameplay.Feature.SkyControl.PlayerCharacterSkyTransitionFeature" },
    { CarryDeadBoxFeature           = "GameLua.Mod.Library.GamePlay.Feature.CarryDeadBoxFeature" },
    { SpecialSuitFeature            = "GameLua.Mod.Library.GamePlay.Feature.SpecialSuitFeature" },
    { TeleportPawnFeature           = "GameLua.Mod.Library.GamePlay.Feature.TeleportPawnFeature" },
    { LifterControl                 = "GameLua.Mod.BaseMod.Gameplay.Feature.Player.CharacterLifterControlFeature" },
    { FinalKillEffect               = "GameLua.Mod.BaseMod.Gameplay.Feature.Player.PlayerCharacterFinalKillEffectFeature" },
    { CampFeature                   = "GameLua.Mod.BaseMod.GamePlay.Feature.Camp.PlayerCharacterCampFeature" },
    { BuildAircraftVehicleFeature   = "GameLua.Mod.BaseMod.GamePlay.Feature.PlayerCharacterBuildVehicleFeature" },
    { UnifiedBuildVehicleFeature    = "GameLua.Mod.BaseMod.GamePlay.Feature.UnifiedBuildVehicleFeature" },
    { CommonBornlandTransformFeature= "GameLua.Mod.BaseMod.GamePlay.Feature.HeroPropFeature.CommonBornlandTransformFeature" },
    { ParachuteFormation            = "GameLua.Mod.BaseMod.GamePlay.Feature.ParachuteFormationFeature" },
    { ParachuteSprint               = "GameLua.Mod.BaseMod.GamePlay.Feature.Parachute.ParachuteSprintFeature" },
    { GeneralShowSpotFeature        = "GameLua.Mod.BRMod.Gameplay.Feature.PlayerCharacterGeneralShowSpotFeature" },
    { FPPAnimMonitor                = "GameLua.Mod.BaseMod.GamePlay.Feature.Player.FPPAnimMonitorFeature" },
    { FishingFeature                = "GameLua.Mod.Library.GamePlay.Actor.Fishing.FishingFeature" },
    { PlayerThemeItemsFeature       = "GameLua.Mod.BaseMod.GamePlay.Feature.PlayerThemeItemsFeature" },
}, "BRPlayerCharacterBase")