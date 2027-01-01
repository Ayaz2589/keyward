local frame = CreateFrame("Frame", nil, UIParent)
local owner = CreateFrame("Frame")
local profiles = {
 right = { I="MOVEFORWARD", K="MOVEBACKWARD", J="TURNLEFT", L="TURNRIGHT", U="STRAFELEFT", O="STRAFERIGHT", P="TOGGLEAUTORUN", H="TARGETNEARESTENEMY", SEMICOLON="INTERACTTARGET", SPACE="JUMP" },
 left = { W="MOVEFORWARD", S="MOVEBACKWARD", A="TURNLEFT", D="TURNRIGHT", Q="STRAFELEFT", E="STRAFERIGHT", R="TOGGLEAUTORUN", TAB="TARGETNEARESTENEMY", F="INTERACTTARGET", SPACE="JUMP" }
}
local keys = {right={"7","8","9","0","Y","B",",",".","/"},left={"1","2","3","4","Z","X","C","V","G"}}
local labels = {}
frame:SetSize(330, 90)
frame:SetPoint("CENTER", UIParent, "CENTER", 0, -180)
local heading = frame:CreateFontString(nil,"OVERLAY","GameFontNormal")
heading:SetPoint("TOP")
for i=1,9 do
 local label=frame:CreateFontString(nil,"OVERLAY","GameFontHighlightSmall")
 label:SetPoint("TOPLEFT",frame,"TOPLEFT", ((i-1)%3)*110, -20-math.floor((i-1)/3)*20)
 labels[i]=label
end
local function apply()
 if InCombatLockdown() then print("Keyward: change profiles after combat."); return end
 ClearOverrideBindings(owner)
 if not KeywardDB.enabled then frame:Hide(); return end
 local profile=KeywardDB.profile
 for key,action in pairs(profiles[profile]) do
  if key=="SEMICOLON" then key=";" end
  SetOverrideBinding(owner,true,key,action)
 end
 for i,key in ipairs(keys[profile]) do
  SetOverrideBinding(owner,true,key,"ACTIONBUTTON"..i)
  SetOverrideBinding(owner,true,"SHIFT-"..key,"MULTIACTIONBAR1BUTTON"..i)
 end
 heading:SetText("Keyward | "..profile.." | Shift: secondary bar")
 frame:Show()
end
local function refresh()
 if not KeywardDB or not KeywardDB.enabled then return end
 for i,key in ipairs(keys[KeywardDB.profile]) do
  local kind,id=GetActionInfo(i)
  local name=kind
  if kind=="spell" and id then
   if C_Spell and C_Spell.GetSpellName then
    name=C_Spell.GetSpellName(id) or kind
   elseif GetSpellInfo then
    name=GetSpellInfo(id) or kind
   end
  end
  labels[i]:SetText(key..": "..(name or "Empty"))
 end
end
frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("ACTIONBAR_SLOT_CHANGED")
frame:RegisterEvent("ACTIONBAR_PAGE_CHANGED")
frame:SetScript("OnEvent",function(_,event)
 if event=="PLAYER_LOGIN" then
  KeywardDB=KeywardDB or {profile="right",enabled=false}
  if not profiles[KeywardDB.profile] then KeywardDB.profile="right" end
  apply()
 end
 refresh()
end)
SLASH_KEYWARD1="/keyward"
SlashCmdList.KEYWARD=function(msg)
 if InCombatLockdown() then print("Keyward: unavailable during combat."); return end
 msg=msg:lower():match("^%s*(.-)%s*$")
 if msg=="off" then KeywardDB.enabled=false
 elseif msg=="on" then KeywardDB.enabled=true
 elseif profiles[msg] then KeywardDB.profile=msg; KeywardDB.enabled=true
 else print("Keyward: /keyward right | left | on | off"); return end
 apply()
 refresh()
end
