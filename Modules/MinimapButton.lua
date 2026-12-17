local _, ns = ...

local L = ns.L
local Constants = ns.Constants
local Database = ns.Database
local SettingsUI = ns.SettingsUI

local MinimapButton = {}
ns.MinimapButton = MinimapButton

local buttonFrame = nil
local pendingPositionUpdate = false
local pendingVisibilityUpdate = false

-- Entkoppelter UIParent-Secure-Hover-Proxy:
-- Hält BetterClickCastingMinimapButton und den Quick-Tools-Button zu 100 % ungeschützt (IsProtected() == false),
-- damit Drittanbieter-Sammler wie MinimapButtonButton, HidingBar oder MBB den Minimap-Button normal gruppieren.
-- Sobald der Mauszeiger außerhalb des Kampfes über einem registrierten Öffnen-Button schwebt, legt sich dieser
-- auf UIParent geankerte SecureActionButtonTemplate-Proxy per Bildschirmkoordinaten darüber und führt den
-- Linksklick nativ über Blizzards lokalisiertes SLASH_CLICKCASTING1 aus (ohne MultiActionBar_ShowAllGrids,
-- MainActionBar.snappedFrames oder ActionBarButtonUpdateFrame.frames zu tainten).
local secureOpenProxy = nil
local proxyOwner = nil
local proxyOwnerOpts = nil

local function GetNativeClickCastSlashCommand()
	if type(SLASH_CLICKCASTING1) == "string" and SLASH_CLICKCASTING1 ~= "" then
		return SLASH_CLICKCASTING1
	end
	return "/clickcasting"
end

local function SyncProxyMacroAttribute(proxy)
	if not proxy or (InCombatLockdown and InCombatLockdown()) then
		return
	end
	if Constants.IsGamepadUIActive and Constants.IsGamepadUIActive() then
		proxy:SetAttribute("type1", nil)
		proxy:SetAttribute("macrotext1", nil)
	else
		proxy:SetAttribute("type1", "macro")
		proxy:SetAttribute("macrotext1", "/stopmacro [combat]\n" .. GetNativeClickCastSlashCommand())
	end
end

local function SyncProxyRectToOwner(proxy, owner)
	if not proxy or not owner or (InCombatLockdown and InCombatLockdown()) then
		return false
	end
	local left, bottom, width, height = owner:GetRect()
	local ownerScale = owner:GetEffectiveScale()
	local uiScale = UIParent and UIParent:GetEffectiveScale() or 1
	if not left or not bottom or not width or not height or width <= 0 or height <= 0 or not ownerScale or not uiScale or uiScale <= 0 then
		return false
	end
	local factor = ownerScale / uiScale
	proxy:ClearAllPoints()
	proxy:SetPoint("BOTTOMLEFT", UIParent, "BOTTOMLEFT", left * factor, bottom * factor)
	proxy:SetSize(width * factor, height * factor)
	local strata = owner:GetFrameStrata() or "MEDIUM"
	if strata == "BACKGROUND" or strata == "LOW" then
		strata = "MEDIUM"
	end
	proxy:SetFrameStrata(strata)
	proxy:SetFrameLevel(math.min(9999, (owner:GetFrameLevel() or 10) + 15))
	return true
end

local function ReleaseOwnerHoverVisuals(owner, opts)
	if not owner then
		return
	end
	if owner.UnlockHighlight then
		owner:UnlockHighlight()
	end
	if opts and type(opts.onHoverLeave) == "function" then
		opts.onHoverLeave(owner)
	end
end

function MinimapButton.DeactivateSecureProxy(forceTooltipHide)
	local prevOwner = proxyOwner
	local prevOpts = proxyOwnerOpts
	proxyOwner = nil
	proxyOwnerOpts = nil
	if secureOpenProxy and secureOpenProxy:IsShown() and not (InCombatLockdown and InCombatLockdown()) then
		secureOpenProxy:Hide()
	end
	if prevOwner then
		ReleaseOwnerHoverVisuals(prevOwner, prevOpts)
	end
	if forceTooltipHide and GameTooltip then
		GameTooltip:Hide()
	end
end

function MinimapButton.IsSecureProxyOwnedBy(frame)
	return frame ~= nil and proxyOwner == frame and secureOpenProxy ~= nil and secureOpenProxy:IsShown()
end

function MinimapButton.GetSecureProxyFrame()
	return secureOpenProxy
end

function MinimapButton.ToggleClickCastingWindow()
	if Constants.IsGamepadUIActive and Constants.IsGamepadUIActive() then
		if DEFAULT_CHAT_FRAME then
			DEFAULT_CHAT_FRAME:AddMessage(L["CHAT_GAMEPAD_STANDBY"])
		end
		return
	end
	-- Schutz vor UI-Taint und ADDON_ACTION_BLOCKED im Kampf
	if InCombatLockdown and InCombatLockdown() then
		if UIErrorsFrame and ERR_NOT_IN_COMBAT then
			UIErrorsFrame:AddMessage(ERR_NOT_IN_COMBAT, 1.0, 0.1, 0.1, 1.0)
		end
		return
	end
	if not (ClickBindingFrame and ClickBindingFrame:IsShown()) and ns.ClickBindingUI and ns.ClickBindingUI.EnsureSpellBookTabForClickBinding then
		ns.ClickBindingUI.EnsureSpellBookTabForClickBinding()
	end
	if ToggleClickBindingFrame then
		ToggleClickBindingFrame()
	elseif ClickBindingFrame_Toggle then
		ClickBindingFrame_Toggle()
	end
end

local function UpdatePosition(overrideAngleDeg)
	if not buttonFrame or not Minimap then
		return
	end
	if InCombatLockdown and InCombatLockdown() then
		pendingPositionUpdate = true
		return
	end
	pendingPositionUpdate = false
	local angleDeg = overrideAngleDeg or Database.Get("minimapAngle") or 225
	local angleRad = math.rad(angleDeg)
	local radius = (math.max(Minimap:GetWidth() or 140, 140) / 2) + 5
	local x = math.cos(angleRad) * radius
	local y = math.sin(angleRad) * radius

	buttonFrame:ClearAllPoints()
	buttonFrame:SetPoint("CENTER", Minimap, "CENTER", x, y)
end

MinimapButton.UpdatePosition = UpdatePosition

local function StopDraggingButton(self)
	if not self then
		return
	end
	self:SetScript("OnUpdate", nil)
	self:UnlockHighlight()
	self.isDragging = false
	if self.Icon then
		self.Icon:SetPoint("CENTER", 0, 1)
	end
	if self.pendingAngle ~= nil then
		Database.Set("minimapAngle", self.pendingAngle)
		self.pendingAngle = nil
	end
end

local function OnDragUpdate(self)
	if not Minimap then
		return
	end
	if InCombatLockdown and InCombatLockdown() then
		StopDraggingButton(self)
		pendingPositionUpdate = true
		return
	end
	local mx, my = Minimap:GetCenter()
	local cx, cy = GetCursorPosition()
	local scale = Minimap:GetEffectiveScale()
	if not mx or not my or not scale or scale == 0 then
		return
	end
	cx = cx / scale
	cy = cy / scale

	local angleRad = math.atan2(cy - my, cx - mx)
	local angleDeg = math.deg(angleRad)
	if angleDeg < 0 then
		angleDeg = angleDeg + 360
	end

	-- Während des Ziehens lokal zwischenspeichern und beim Loslassen über Database.Set
	-- sowohl für Account- als auch für Charakter-Profile (useCharSettings) persistieren.
	self.pendingAngle = math.floor(angleDeg * 10 + 0.5) / 10
	UpdatePosition(angleDeg)
end

local function StartDraggingMinimapButton(btn)
	if not btn or (InCombatLockdown and InCombatLockdown()) then
		return
	end
	-- Nur am echten Minimap-Rand ziehen, nicht wenn MinimapButtonButton den Button in ein eigenes Fach gruppiert hat
	if Minimap and btn:GetParent() ~= Minimap then
		return
	end
	btn.isDragging = true
	btn:LockHighlight()
	if btn.Icon then
		btn.Icon:SetPoint("CENTER", 0, 1)
	end
	if GameTooltip then
		GameTooltip:Hide()
	end
	btn:SetScript("OnUpdate", OnDragUpdate)
end

local function ShowMinimapTooltip(anchorFrame)
	if not GameTooltip or not anchorFrame then
		return
	end
	GameTooltip:SetOwner(anchorFrame, "ANCHOR_LEFT")
	GameTooltip_SetTitle(GameTooltip, L["ADDON_TITLE"])
	GameTooltip:AddLine(L["MINIMAP_TOOLTIP_SUBTITLE"], 0.6, 0.85, 1.0)
	GameTooltip:AddLine(" ")
	GameTooltip:AddLine(L["MINIMAP_HINT_LEFT"], 0.25, 1.0, 0.25)
	GameTooltip:AddLine(L["MINIMAP_HINT_RIGHT"], 1.0, 0.82, 0.0)
	if anchorFrame == buttonFrame and Minimap and buttonFrame:GetParent() == Minimap then
		GameTooltip:AddLine(L["MINIMAP_HINT_DRAG"], 0.75, 0.75, 0.75)
	end
	GameTooltip:Show()
end

local function EnsureSecureOpenProxy()
	if secureOpenProxy then
		return secureOpenProxy
	end
	if InCombatLockdown and InCombatLockdown() then
		return nil
	end

	-- Wichtig: Auf UIParent erstellt und niemals an den Ziel-Button geankert,
	-- damit Ziel-Buttons (wie BetterClickCastingMinimapButton) nicht implizit geschützt werden.
	local proxy = CreateFrame("Button", nil, UIParent, "SecureActionButtonTemplate")
	proxy:SetSize(31, 31)
	proxy:SetAttribute("useOnKeyDown", false)
	proxy:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	proxy:RegisterForDrag("LeftButton")
	proxy:RegisterEvent("PLAYER_REGEN_DISABLED")
	SyncProxyMacroAttribute(proxy)
	proxy:Hide()

	proxy:SetScript("OnEvent", function(self, event)
		if event == "PLAYER_REGEN_DISABLED" then
			-- Feuert unmittelbar vor aktivem InCombatLockdown, sodass :Hide() zu 100 % legal läuft
			local prevOwner = proxyOwner
			local prevOpts = proxyOwnerOpts
			proxyOwner = nil
			proxyOwnerOpts = nil
			self:Hide()
			if prevOwner then
				ReleaseOwnerHoverVisuals(prevOwner, prevOpts)
			end
		end
	end)

	proxy:SetScript("OnEnter", function()
		if not proxyOwner then
			return
		end
		if proxyOwner.LockHighlight then
			proxyOwner:LockHighlight()
		end
		if proxyOwnerOpts and type(proxyOwnerOpts.onHoverEnter) == "function" then
			proxyOwnerOpts.onHoverEnter(proxyOwner)
		end
		if proxyOwnerOpts and type(proxyOwnerOpts.showTooltip) == "function" then
			proxyOwnerOpts.showTooltip(proxyOwner)
		end
	end)

	proxy:SetScript("OnLeave", function()
		if buttonFrame and buttonFrame.isDragging then
			return
		end
		MinimapButton.DeactivateSecureProxy(true)
	end)

	proxy:SetScript("OnMouseDown", function(_, mouseButton)
		if proxyOwner and proxyOwnerOpts and type(proxyOwnerOpts.onMouseDown) == "function" then
			proxyOwnerOpts.onMouseDown(proxyOwner, mouseButton)
		end
	end)

	proxy:SetScript("OnMouseUp", function(_, mouseButton)
		if proxyOwner and proxyOwnerOpts and type(proxyOwnerOpts.onMouseUp) == "function" then
			proxyOwnerOpts.onMouseUp(proxyOwner, mouseButton)
		end
	end)

	proxy:SetScript("OnDragStart", function()
		if proxyOwner == buttonFrame and buttonFrame and (not Minimap or buttonFrame:GetParent() == Minimap) then
			if not (InCombatLockdown and InCombatLockdown()) then
				StartDraggingMinimapButton(buttonFrame)
			end
		end
	end)

	proxy:SetScript("OnDragStop", function()
		if buttonFrame and buttonFrame.isDragging then
			StopDraggingButton(buttonFrame)
			if proxyOwner == buttonFrame and not (InCombatLockdown and InCombatLockdown()) then
				SyncProxyRectToOwner(proxy, buttonFrame)
			end
		end
	end)

	-- PostClick läuft NACH Blizzards nativem SecureActionButton_OnClick, sodass Linksklick zu 100 % [SECURE] bleibt.
	proxy:SetScript("PostClick", function(_, mouseButton)
		local owner = proxyOwner
		local opts = proxyOwnerOpts
		if buttonFrame and buttonFrame.isDragging then
			return
		end
		if Constants.IsGamepadUIActive and Constants.IsGamepadUIActive() then
			if DEFAULT_CHAT_FRAME then
				DEFAULT_CHAT_FRAME:AddMessage(L["CHAT_GAMEPAD_STANDBY"])
			end
			return
		end
		if mouseButton == "RightButton" then
			if opts and type(opts.onRightClick) == "function" then
				opts.onRightClick(owner)
			end
		elseif opts and type(opts.onAfterLeftClick) == "function" then
			opts.onAfterLeftClick(owner)
		end
	end)

	local syncElapsed = 0
	proxy:SetScript("OnUpdate", function(self, elapsed)
		if InCombatLockdown and InCombatLockdown() then
			return
		end
		if not proxyOwner or not proxyOwner:IsVisible() or (Constants.IsGamepadUIActive and Constants.IsGamepadUIActive()) then
			MinimapButton.DeactivateSecureProxy(false)
			return
		end
		syncElapsed = syncElapsed + (elapsed or 0)
		if syncElapsed >= 0.05 then
			syncElapsed = 0
			if not (buttonFrame and buttonFrame.isDragging) then
				SyncProxyRectToOwner(self, proxyOwner)
			end
		end
	end)

	secureOpenProxy = proxy
	return proxy
end

function MinimapButton.ActivateSecureProxy(owner, opts)
	if not owner or not owner:IsVisible() then
		return false
	end
	if (InCombatLockdown and InCombatLockdown()) or (Constants.IsGamepadUIActive and Constants.IsGamepadUIActive()) then
		return false
	end
	local proxy = EnsureSecureOpenProxy()
	if not proxy then
		return false
	end
	if proxyOwner and proxyOwner ~= owner then
		ReleaseOwnerHoverVisuals(proxyOwner, proxyOwnerOpts)
	end
	proxyOwner = owner
	proxyOwnerOpts = opts
	SyncProxyMacroAttribute(proxy)
	if not SyncProxyRectToOwner(proxy, owner) then
		proxyOwner = nil
		proxyOwnerOpts = nil
		proxy:Hide()
		return false
	end
	if owner.LockHighlight then
		owner:LockHighlight()
	end
	if opts and type(opts.onHoverEnter) == "function" then
		opts.onHoverEnter(owner)
	end
	proxy:Show()
	return true
end

-- Verbindet einen beliebigen ungeschützten UI-Button (z. B. Quick-Tools "Open Click Cast") mit dem UIParent-Secure-Proxy
function MinimapButton.AttachSecureClickCastProxy(targetButton, opts)
	if not targetButton or not targetButton.HookScript then
		return
	end
	opts = opts or {}
	targetButton:HookScript("OnEnter", function(self)
		MinimapButton.ActivateSecureProxy(self, opts)
	end)
	targetButton:HookScript("OnHide", function(self)
		if proxyOwner == self then
			MinimapButton.DeactivateSecureProxy(false)
		end
	end)
end

function MinimapButton.UpdateVisibility()
	if not buttonFrame then
		return
	end
	if InCombatLockdown and InCombatLockdown() then
		pendingVisibilityUpdate = true
		return
	end
	pendingVisibilityUpdate = false
	local shouldShow = Database.Get("showMinimapButton") and true or false
	if not shouldShow and proxyOwner == buttonFrame then
		MinimapButton.DeactivateSecureProxy(true)
	end
	buttonFrame:SetShown(shouldShow)
end

function MinimapButton.UpdateSecureAttributes()
	if Constants.IsGamepadUIActive and Constants.IsGamepadUIActive() then
		MinimapButton.DeactivateSecureProxy(false)
	end
	if secureOpenProxy and not (InCombatLockdown and InCombatLockdown()) then
		SyncProxyMacroAttribute(secureOpenProxy)
	end
end

function MinimapButton.OnCombatEnded()
	if pendingPositionUpdate then
		UpdatePosition()
	end
	if pendingVisibilityUpdate then
		MinimapButton.UpdateVisibility()
	end
	if secureOpenProxy then
		SyncProxyMacroAttribute(secureOpenProxy)
	end
end

function MinimapButton.Init()
	if buttonFrame or not Minimap then
		return
	end

	-- Regulärer (ungeschützter) Minimap-Button, damit Minimap-Sammler wie MinimapButtonButton oder HidingBar
	-- den Button automatisch erkennen und sauber einsortieren können (geschützte Frames werden dort ignoriert).
	local btn = CreateFrame("Button", "BetterClickCastingMinimapButton", Minimap)
	btn:SetSize(31, 31)
	btn:SetFrameStrata("MEDIUM")
	btn:SetFrameLevel(8)
	btn:RegisterForClicks("LeftButtonUp", "RightButtonUp")
	btn:RegisterForDrag("LeftButton")
	btn:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight", "ADD")

	local bg = btn:CreateTexture(nil, "BACKGROUND")
	bg:SetSize(24, 24)
	bg:SetPoint("CENTER", 0, 1)
	bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
	btn.Background = bg

	local icon = btn:CreateTexture(nil, "ARTWORK")
	icon:SetSize(20, 20)
	icon:SetPoint("CENTER", 0, 1)
	icon:SetAtlas(Constants.ICON_ATLAS)
	btn.Icon = icon

	local border = btn:CreateTexture(nil, "OVERLAY")
	border:SetSize(53, 53)
	border:SetPoint("TOPLEFT", 0, 0)
	border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
	btn.Border = border

	local minimapProxyOpts = {
		showTooltip = function(owner)
			ShowMinimapTooltip(owner)
		end,
		onMouseDown = function(owner)
			if owner and owner.Icon then
				owner.Icon:SetPoint("CENTER", 1, 0)
			end
		end,
		onMouseUp = function(owner)
			if owner and owner.Icon then
				owner.Icon:SetPoint("CENTER", 0, 1)
			end
		end,
		onHoverLeave = function(owner)
			if owner and owner.Icon then
				owner.Icon:SetPoint("CENTER", 0, 1)
			end
		end,
		onRightClick = function(owner)
			SettingsUI.OpenSettingsMenu(owner)
		end,
	}

	btn:SetScript("OnMouseDown", function(self)
		self.Icon:SetPoint("CENTER", 1, 0)
	end)

	btn:SetScript("OnMouseUp", function(self)
		self.Icon:SetPoint("CENTER", 0, 1)
	end)

	btn:SetScript("OnDragStart", function(self)
		StartDraggingMinimapButton(self)
	end)

	btn:SetScript("OnDragStop", function(self)
		StopDraggingButton(self)
	end)

	-- Fallback-OnClick (greift im Kampf für die Fehlermeldung, im Gamepad-Standby oder für Rechtsklick im Kampf)
	btn:SetScript("OnClick", function(self, mouseButton)
		if self.isDragging then
			return
		end
		if Constants.IsGamepadUIActive and Constants.IsGamepadUIActive() then
			if DEFAULT_CHAT_FRAME then
				DEFAULT_CHAT_FRAME:AddMessage(L["CHAT_GAMEPAD_STANDBY"])
			end
			return
		end
		if mouseButton == "RightButton" then
			SettingsUI.OpenSettingsMenu(self)
		else
			MinimapButton.ToggleClickCastingWindow()
		end
	end)

	btn:SetScript("OnEnter", function(self)
		if self.isDragging then
			return
		end
		ShowMinimapTooltip(self)
		MinimapButton.ActivateSecureProxy(self, minimapProxyOpts)
	end)

	btn:SetScript("OnLeave", function(self)
		if MinimapButton.IsSecureProxyOwnedBy(self) then
			return
		end
		GameTooltip:Hide()
	end)

	buttonFrame = btn
	EnsureSecureOpenProxy()
	MinimapButton.UpdateSecureAttributes()
	UpdatePosition()
	MinimapButton.UpdateVisibility()
end

--------------------------------------------------------------------------------
-- Native AddonCompartment Callbacks (aus BetterClickCasting.toc)
--------------------------------------------------------------------------------

function BetterClickCasting_OnAddonCompartmentClick(_, mouseButton)
	if Constants.IsGamepadUIActive and Constants.IsGamepadUIActive() then
		if DEFAULT_CHAT_FRAME then
			DEFAULT_CHAT_FRAME:AddMessage(L["CHAT_GAMEPAD_STANDBY"])
		end
		return
	end
	if mouseButton == "RightButton" then
		SettingsUI.OpenSettingsMenu(AddonCompartmentFrame or Minimap)
	else
		MinimapButton.ToggleClickCastingWindow()
	end
end

function BetterClickCasting_OnAddonCompartmentEnter(_, menuButtonFrame)
	local anchor = menuButtonFrame or AddonCompartmentFrame or UIParent
	local function showCompartmentTip()
		GameTooltip:SetOwner(anchor, "ANCHOR_LEFT")
		GameTooltip_SetTitle(GameTooltip, L["ADDON_TITLE"])
		GameTooltip:AddLine(L["MINIMAP_TOOLTIP_SUBTITLE"], 0.6, 0.85, 1.0)
		GameTooltip:AddLine(" ")
		GameTooltip:AddLine(L["MINIMAP_HINT_LEFT"], 0.25, 1.0, 0.25)
		GameTooltip:AddLine(L["MINIMAP_HINT_RIGHT"], 1.0, 0.82, 0.0)
		GameTooltip:Show()
	end
	showCompartmentTip()
	if menuButtonFrame and menuButtonFrame.GetRect then
		MinimapButton.ActivateSecureProxy(menuButtonFrame, {
			showTooltip = showCompartmentTip,
			onRightClick = function()
				SettingsUI.OpenSettingsMenu(AddonCompartmentFrame or Minimap)
			end,
		})
	end
end

function BetterClickCasting_OnAddonCompartmentLeave(_, menuButtonFrame)
	if menuButtonFrame and MinimapButton.IsSecureProxyOwnedBy(menuButtonFrame) then
		return
	end
	GameTooltip:Hide()
end

-- Rückwärtskompatible Alias-Namen
BetterClickCastings_OnAddonCompartmentClick = BetterClickCasting_OnAddonCompartmentClick
BetterClickCastings_OnAddonCompartmentEnter = BetterClickCasting_OnAddonCompartmentEnter
BetterClickCastings_OnAddonCompartmentLeave = BetterClickCasting_OnAddonCompartmentLeave
