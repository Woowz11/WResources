AddCSLuaFile()
WResources = WResources or {}
if CLIENT then
	print("CLIENT WRESOURCES LOADED!")
elseif SERVER then
	print("SERVER WRESOURCES LOADED!")
end

hook.Add("Initialize","CreateWResourcesOptions",function()
	if !ConVarExists("wresources_enabled") then
		CreateConVar("wresources_enabled", 1, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Is the 'WResource' mod enabled? 0 - Disabled, 1 - Enabled")
		CreateConVar("wresources_enabled_crafting", 1, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Can use the workbench? 0 - Disabled, 1 - Enabled")
		CreateConVar("wresources_enabled_input_resources", 1, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Can put resources in the workbench? 0 - Disabled, 1 - Enabled")
		CreateConVar("wresources_enabled_recyling", 1, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Can use the 'Reprocessing Tool'? 0 - Disabled, 1 - Enabled")
		CreateConVar("wresources_ct_craft_anything", 0, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Allows you to craft anything (Some recipes are locked, it unlocks them). 0 - Disabled, 1 - Enabled")
		CreateConVar("wresources_ct_free_craft", 0, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Allows you to craft objects without expending resources. 0 - Disabled, 1 - Enabled")
		CreateConVar("wresources_console", 0, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Shows different information about the addon in the console. 0 - Disabled, 1 - Enabled")
		CreateConVar("wresources_ct_debug", 0, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Show the debug in the workbench. 0 - Disabled, 1 - Enabled")
		CreateConVar("wresources_ui_modelicon", 1, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Makes icons using models. 0 - Disabled, 1 - Enabled")
		CreateConVar("wresources_ct_maxcounts", 5, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Maximum number of objects that can be crafted.")
		CreateConVar("wresources_ct_onlyowner", 0, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Only the creator of the crafting table can open it. 0 - Disabled, 1 - Enabled")
		CreateConVar("wresources_randomskins", 1, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Random object skins when crafting. 0 - Disabled, 1 - Enabled")
		CreateConVar("wresources_ct_drop", 1, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Ability to get resources out of the crafting table. 0 - Disabled, 1 - Enabled")
		CreateConVar("wresources_ct_craftonlytype", 0, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Affects the ability to craft entities or models. -1 - None, 0 - Entities and models, 1 - Only entities, 2 - Only models")
		CreateConVar("wresources_list_crafts_type", 0, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, " 0 - Blacklist, 1 - Whitelist")
		CreateConVar("wresources_ct_crafts_randomize", 0, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Randomization of the position of the crafts. 0 - Disabled, 1 - Enabled")
		CreateConVar("wresources_ui_showid", 0, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "0 - Disabled, 1 - Enabled")
		CreateConVar("wresources_reprocessing_speed", 1, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Speed multiplier reprocessing")
	end
end)

if CLIENT then
	local function cpanelCreateWBList(cpanel)
			local WBListChekcBox = cpanel:CheckBox("Blacklist crafts", "wresources_list_crafts_type")
			function WBListChekcBox:OnChange(val)
				if val then WBListChekcBox:SetText("Whitelist crafts") else WBListChekcBox:SetText("Blacklist crafts") end
			end
			local WBListBase = vgui.Create("DPanel")
			local x = WBListBase:GetSize()
			WBListBase:SetSize(x,300)
			local WBList = vgui.Create("DListView",WBListBase)
			WBList:Dock(FILL)
			WBList:SetMultiSelect(true)
			WBList:AddColumn("Object"):ResizeColumn(10)
			WBList:AddColumn("Type"):ResizeColumn(0)
			WBList:AddColumn("Have"):ResizeColumn(-10)
			WBList:AddColumn("Addon"):ResizeColumn(0)
			
			local function AddElement(input)
				local a = WResourceConfigCraftList[input]
				if input~= nil and input ~= "" and WResourceConfigCraftList[input] == nil then
					WResourceConfigCraftList[input] = true
					WBList:AddLine(input,"test","false","Garry's Mod")
				end
			end
			
			WResourceConfigCraftList = {}
			for i = 1, 50 do 
				AddElement(tostring(i))
			end
			
			WBList:SetZPos(100)
			WBList.OnRowSelected = function(lst, index, pnl)

				WResourceConfigSelectedCraft = {}
				
				--[[local list1 = {}
				list1[1] = WBList:GetSelectedLine()
				for i,v in pairs(WBList:GetSelected()) do
					list1[#list1+1] = v
				end]]
				--I DON'T KNOW HOW THE FUCK TO FIX IT THAT ONE MORE ELEMENT DOESN'T COME OUT! I'M TOO FUCKING LAZY TO FIGURE IT OUT, SO I'LL LEAVE IT AS IT IS
				for i, v in pairs(WBList:GetSelected()) do
					--print(i,v)
					for i2,v2 in pairs(WBList:GetLines()) do
						if v2 == v then
							WResourceConfigSelectedCraft[i--[[+1]]] = {v:GetColumnText(1),v:GetColumnText(2),v:GetColumnText(3),v:GetColumnText(4),v,i2}
						end
					end
				end
			end
			
			local WBListScroll = vgui.Create("DScrollPanel",WBListBase)
			WBListScroll:Dock(FILL)
			WBList:DockPadding(0,0,0,20)
			WBListScroll:DockPadding(0,0,0,20)
			
			local WBListButtons = vgui.Create("DPanel",WBListBase)
			WBListButtons:Dock(BOTTOM)
			
			local butpos = 0
			local y = 25
			local function CreateButton(icon,func)
				local But = vgui.Create("DButton",WBListButtons)
				But:SetSize(y,y)
				But:SetText("")
				But:SetPos(butpos,0)
				But:SetImage("icon16/"..icon..".png")
				But.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, Color(0,0,0,0))end
				But.DoClick = func or function()end
				butpos = butpos + y + 3
			end
			
			local function DeleteElement(e)
				if e ~= nil then
					print(e[1])
					WResourceConfigSelectedCraft[e[1]]:Remove()
					WBList:RemoveLine(e[6])
				end
			end
			
			CreateButton("exclamation",function() for i=1,#WBList:GetLines() do DeleteElement({WBList:GetLine(i):GetColumnText(1),WBList:GetLine(i):GetColumnText(2),WBList:GetLine(i):GetColumnText(3),WBList:GetLine(i):GetColumnText(4),WBList:GetLine(i),i}) end end)
			CreateButton("delete",function() for i,v in pairs(WResourceConfigSelectedCraft) do DeleteElement(v) end end)
			local inputtext = nil
			CreateButton("add",function() AddElement(inputtext:GetValue()) end)
			inputtext = vgui.Create("DTextEntry",WBListButtons)
			inputtext:SetPos(butpos,0)
			inputtext:SetSize(150,y)
			
			cpanel:AddItem(WBListBase)
	end
    hook.Add("PopulateToolMenu", "CreateWResourcesOptionsPanel", function()
        spawnmenu.AddToolMenuOption("Options", "Woowz11", "Woowz11WResourceConfig", "Crafting Config", "", "", function(cpanel)
			
			cpanel:Help("Mod Base"):SetFont("DermaLarge")
            cpanel:CheckBox("Mod Enabled", "wresources_enabled")
			cpanel:CheckBox("Crafts Enabled", "wresources_enabled_crafting")
			cpanel:CheckBox("Inputing Resources Enabled", "wresources_enabled_input_resources")
			cpanel:CheckBox("Only Admin Can Spawn (Need Restart)", "wresources_admin")
			cpanel:Help("Crafting Table"):SetFont("DermaLarge")
			cpanel:CheckBox("Craft Anything", "wresources_ct_craft_anything")
			cpanel:CheckBox("Free Crafts", "wresources_ct_free_craft")
			cpanel:NumSlider("Max Crafts Count","wresources_ct_maxcounts",1,30,0)
			cpanel:CheckBox("Only Owner", "wresources_ct_onlyowner")
			cpanel:CheckBox("Get Resources", "wresources_ct_drop")
			local combobox = cpanel:ComboBox("Craft Only Type","wresources_ct_craftonlytype")
			combobox:AddChoice("All",0)
			combobox:AddChoice("Entities",1)
			combobox:AddChoice("Models",2)
			combobox:AddChoice("None",-1)
			cpanel:Help("Reprocessing"):SetFont("DermaLarge")
			cpanel:CheckBox("Recyling Objects Enabled", "wresources_enabled_recyling")
			cpanel:NumSlider("Multiplier Speed","wresources_reprocessing_speed",0,100,1)
			cpanel:Help("Objects"):SetFont("DermaLarge")
			cpanel:CheckBox("Random Skins", "wresources_randomskins")
			cpanel:Help("GUI"):SetFont("DermaLarge")
			cpanel:CheckBox("Show Craft ID", "wresources_ui_showid")
			cpanel:CheckBox("Icons with Models", "wresources_ui_modelicon")
			cpanel:Help("Other"):SetFont("DermaLarge")
			cpanel:CheckBox("Information to Console", "wresources_console")
			cpanel:CheckBox("Crafting Table Debug", "wresources_ct_debug")
			cpanel:Help("Funny"):SetFont("DermaLarge")
			cpanel:CheckBox("Randomize Crafts", "wresources_ct_crafts_randomize")
			cpanel:Help("")
			--cpanelCreateWBList(cpanel)
        end)
    end)
end


--[[
Physics Sounds

ArmorFlesh.BulletImpact
BaseEntity.EnterWater
BaseEntity.ExitWater
Boulder.ImpactHard
Boulder.ImpactSoft
Boulder.ScrapeRough
Boulder.ScrapeSmooth
Bounce.Concrete
Bounce.Flesh
Bounce.Glass
Bounce.Metal
Bounce.Shell
Bounce.ShotgunShell
Bounce.Shrapnel
Bounce.Wood
Breakable.Ceiling
Breakable.Computer
Breakable.Concrete
Breakable.Crate
Breakable.Flesh
Breakable.Glass
Breakable.MatConcrete
Breakable.MatFlesh
Breakable.MatGlass
Breakable.MatMetal
Breakable.MatWood
Breakable.Metal
Breakable.Spark
Canister.ImpactHard
Canister.ImpactSoft
Canister.Roll
Canister.ScrapeRough
Canister.ScrapeSmooth
Cardboard.Break
Cardboard.BulletImpact
Cardboard.ImpactHard
Cardboard.ImpactSoft
Cardboard.ScrapeRough
Cardboard.ScrapeSmooth
Cardboard.Shake
Cardboard.StepLeft
Cardboard.StepRight
Cardboard.Strain
Carpet.BulletImpact
Carpet.Impact
Carpet.Scrape
ceiling_tile.Break
ceiling_tile.BulletImpact
ceiling_tile.ImpactHard
ceiling_tile.ImpactSoft
ceiling_tile.ScrapeRough
ceiling_tile.ScrapeSmooth
ceiling_tile.StepLeft
ceiling_tile.StepRight
Chain.BulletImpact
Chain.ImpactHard
Chain.ImpactSoft
Chain.ScrapeRough
Chain.ScrapeSmooth
ChainLink.BulletImpact
ChainLink.ImpactHard
ChainLink.ImpactSoft
ChainLink.ScrapeRough
ChainLink.ScrapeSmooth
ChainLink.StepLeft
ChainLink.StepRight
Computer.BulletImpact
Computer.ImpactHard
Computer.ImpactSoft
Concrete.BulletImpact
Concrete.ImpactHard
Concrete.ImpactSoft
Concrete.ScrapeRough
Concrete.ScrapeSmooth
Concrete.StepLeft
Concrete.StepRight
Concrete_Block.ImpactHard
Default.BulletImpact
Default.ImpactHard
Default.ImpactSoft
Default.ScrapeRough
Default.ScrapeSmooth
Default.StepLeft
Default.StepRight
Dirt.BulletImpact
Dirt.Impact
Dirt.Scrape
Dirt.StepLeft
Dirt.StepRight
drywall.ImpactHard
drywall.ImpactSoft
drywall.StepLeft
drywall.StepRight
Flesh.Break
Flesh.BulletImpact
Flesh.ImpactHard
Flesh.ImpactSoft
Flesh.ScrapeRough
Flesh.ScrapeSmooth
Flesh.StepLeft
Flesh.StepRight
Flesh.Strain
Flesh_Bloody.ImpactHard
Glass.Break
Glass.BulletImpact
Glass.ImpactHard
Glass.ImpactSoft
Glass.ScrapeRough
Glass.ScrapeSmooth
Glass.StepLeft
Glass.StepRight
Glass.Strain
GlassBottle.Break
GlassBottle.BulletImpact
GlassBottle.ImpactHard
GlassBottle.ImpactSoft
GlassBottle.ScrapeRough
GlassBottle.ScrapeSmooth
GlassBottle.StepLeft
GlassBottle.StepRight
Grass.StepLeft
Grass.StepRight
Gravel.StepLeft
Gravel.StepRight
Grenade.ImpactHard
Grenade.ImpactSoft
Grenade.Roll
Grenade.ScrapeRough
Grenade.ScrapeSmooth
Grenade.StepLeft
Grenade.StepRight
Gunship.Impact
Gunship.Scrape
ItemSoda.Bounce
Ladder.StepLeft
Ladder.StepRight
Metal.SawbladeStick
Metal_Barrel.BulletImpact
Metal_Barrel.ImpactHard
Metal_Barrel.ImpactSoft
Metal_Barrel.Roll
Metal_Box.Break
Metal_Box.BulletImpact
Metal_Box.ImpactHard
Metal_Box.ImpactSoft
Metal_Box.ScrapeRough
Metal_Box.ScrapeSmooth
Metal_Box.StepLeft
Metal_Box.StepRight
Metal_Box.Strain
Metal_SeafloorCar.BulletImpact
MetalGrate.BulletImpact
MetalGrate.ImpactHard
MetalGrate.ImpactSoft
MetalGrate.ScrapeRough
MetalGrate.ScrapeSmooth
MetalGrate.StepLeft
MetalGrate.StepRight
MetalVehicle.ImpactHard
MetalVehicle.ImpactSoft
MetalVehicle.ScrapeRough
MetalVehicle.ScrapeSmooth
MetalVent.ImpactHard
MetalVent.StepLeft
MetalVent.StepRight
Mud.StepLeft
Mud.StepRight
Paintcan.ImpactHard
Paintcan.ImpactSoft
Paintcan.Roll
Papercup.Impact
Papercup.Scrape
Physics.WaterSplash
Plastic_Barrel.Break
Plastic_Barrel.BulletImpact
Plastic_Barrel.ImpactHard
Plastic_Barrel.ImpactSoft
Plastic_Barrel.Roll
Plastic_Barrel.ScrapeRough
Plastic_Barrel.ScrapeSmooth
Plastic_Barrel.StepLeft
Plastic_Barrel.StepRight
Plastic_Barrel.Strain
Plastic_Box.Break
Plastic_Box.BulletImpact
Plastic_Box.ImpactHard
Plastic_Box.ImpactSoft
Plastic_Box.ScrapeRough
Plastic_Box.ScrapeSmooth
Plastic_Box.StepLeft
Plastic_Box.StepRight
Plastic_Box.Strain
Popcan.BulletImpact
Popcan.ImpactHard
Popcan.ImpactSoft
Popcan.ScrapeRough
Popcan.ScrapeSmooth
Pottery.Break
Pottery.BulletImpact
Pottery.ImpactHard
Pottery.ImpactSoft
Rock.ImpactHard
Rock.ImpactSoft
Roller.Impact
Rubber.BulletImpact
Rubber.ImpactHard
Rubber.ImpactSoft
Rubber.StepLeft
Rubber.StepRight
Rubber_Tire.BulletImpact
Rubber_Tire.ImpactHard
Rubber_Tire.ImpactSoft
Rubber_Tire.Strain
Sand.BulletImpact
Sand.StepLeft
Sand.StepRight
SlipperySlime.StepLeft
SlipperySlime.StepRight
SolidMetal.BulletImpact
SolidMetal.ImpactHard
SolidMetal.ImpactSoft
SolidMetal.ScrapeRough
SolidMetal.ScrapeSmooth
SolidMetal.StepLeft
SolidMetal.StepRight
SolidMetal.Strain
Strider.Impact
Strider.Scrape
Tile.BulletImpact
Tile.StepLeft
Tile.StepRight
Tst11
Tst22
Tst44
Tst448
TstADPCM
TstMusic
Tstpitch11
Tstpitch22
Tstpitch44
Tstpitch448
Tstpitch44l
TstPitchADPCM
TstPitchADPCMl
TstPitchMusic
TstPitchMusicl
Underwater.BulletImpact
Wade.StepLeft
Wade.StepRight
Water.BulletImpact
Water.StepLeft
Water.StepRight
Watermelon.BulletImpact
Watermelon.Impact
Watermelon.Scrape
weapon.BulletImpact
weapon.ImpactHard
weapon.ImpactSoft
weapon.ScrapeRough
weapon.ScrapeSmooth
weapon.StepLeft
weapon.StepRight
Wood.Break
Wood.BulletImpact
Wood.ImpactHard
Wood.ImpactSoft
Wood.ScrapeRough
Wood.ScrapeSmooth
Wood.StepLeft
Wood.StepRight
Wood.Strain
Wood_Box.Break
Wood_Box.BulletImpact
Wood_Box.ImpactHard
Wood_Box.ImpactSoft
Wood_Box.ScrapeRough
Wood_Box.ScrapeSmooth
Wood_Box.StepLeft
Wood_Box.StepRight
Wood_Box.Strain
Wood_Crate.Break
Wood_Crate.ImpactHard
Wood_Crate.ImpactSoft
Wood_Crate.ScrapeRough
Wood_Crate.ScrapeSmooth
Wood_Crate.StepLeft
Wood_Crate.StepRight
Wood_Crate.Strain
Wood_Furniture.Break
Wood_Furniture.ImpactSoft
Wood_Furniture.Strain
Wood_Panel.Break
Wood_Panel.BulletImpact
Wood_Panel.ImpactHard
Wood_Panel.ImpactSoft
Wood_Panel.ScrapeRough
Wood_Panel.ScrapeSmooth
Wood_Panel.StepLeft
Wood_Panel.StepRight
Wood_Panel.Strain
Wood_Plank.Break
Wood_Plank.BulletImpact
Wood_Plank.ImpactHard
Wood_Plank.ImpactSoft
Wood_Plank.ScrapeRough
Wood_Plank.ScrapeSmooth
Wood_Plank.Strain
Wood_Solid.Break
Wood_Solid.BulletImpact
Wood_Solid.ImpactHard
Wood_Solid.ImpactSoft
Wood_Solid.ScrapeRough
Wood_Solid.ScrapeSmooth
Wood_Solid.Strain
--]]