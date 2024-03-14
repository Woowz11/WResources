AddCSLuaFile()

if SERVER then
	util.AddNetworkString("wresources_openworktableui")
	util.AddNetworkString("wresources_worktablechangevalue_c_to_s")
	util.AddNetworkString("wresources_spawn")
	util.AddNetworkString("wresources_drop")
end

ENT.Base = "wresource_physicobject"
ENT.PrintName = "Верстак"
ENT.Category = "WZ - Workspaces"
ENT.IconOverride = "materials/ez_resource_icons/platinum.png"
ENT.Spawnable = true
ENT.AdminSpawnable = true
ENT.SavePlayer = true

ENT.Model = "models/props_c17/FurnitureTable002a.mdl"
ENT.Mass = 25

--ct - обычный верстак, uct - верстак который может крафтить всё
ENT.CraftingTableType = "ct"

ENT.DynamicPerfSpecExp = {
	["PlayerUse"] = false,
	["Resources"] = {}
}

include("wresource_libbary.lua")

		local ResourcesDataList = file.Read("resources.json","WORKSHOP")
		if ResourcesDataList == nil then
			ResourcesDataList = file.Read("resources.json","THIRDPARTY")
		end
		if ResourcesDataList == nil then
			ResourcesDataList = file.Read("resources.json","GAME")
		end
		ResourcesDataList = util.JSONToTable(ResourcesDataList)
		
		local AddonsList = file.Read("addon_list.json","WORKSHOP")
		if AddonsList == nil then
			AddonsList = file.Read("addon_list.json","THIRDPARTY")
		end
		if AddonsList == nil then
			AddonsList = file.Read("addon_list.json","GAME")
		end
		AddonsList = util.JSONToTable(AddonsList)

if CLIENT then
	function ENT:Draw()
		self:DrawModel()
	end

	net.Receive("wresources_openworktableui",function()
		local input = util.JSONToTable(net.ReadString())
		local ply = player.GetByUniqueID(input[2])
		if !IsValid( ply ) or !ply:Alive() then return end
		
		local function GetResourceName(id, lang, typ)
			if(ResourcesDataList[id]~=nil) then
			if typ == nil then
				typ = "Name"
			end
			if lang=="Rus" then
				return ConvertScryptedTextToRussian(ResourcesDataList[id][1]["Text"]["Rus"][typ])
			else
				return ResourcesDataList[id][1]["Text"]["Eng"][typ]
			end
			else
				print("!!! ["..id.."] RESOURCE NOT FOUND!".." !!!")
				return "ERROR, LOOK CONSOLE!"
			end
		end
		
		local BaseScreenSizeX, BaseScreenSizeY = 1920, 1080
		--[[
			
			960x540
			1024x768
			1200x600
			1440x900
			1600x900
			1600x1200
			1920x1080
			2048x1080
			
		]]
		local ScreenSizeX, ScreenSizeY = ScrW(), ScrH()
		
		local ScreenSizeXModificator,ScreenSizeYModificator = ScreenSizeX/BaseScreenSizeX, ScreenSizeY/BaseScreenSizeY
		
		hook.Add( "OnScreenSizeChanged", "ChangeScreenSize", function( oldWidth, oldHeight )
			ScreenSizeX, ScreenSizeY = ScrW(), ScrH()
			ScreenSizeXModificator,ScreenSizeYModificator = ScreenSizeX/BaseScreenSizeX, ScreenSizeY/BaseScreenSizeY
		end )
		
		DF = vgui.Create ("DFrame")
		local DFSizeX, DFSizeY = ScreenSizeX-(420*ScreenSizeXModificator),ScreenSizeY-(80*ScreenSizeYModificator)
		DF:SetSize (DFSizeX, DFSizeY)
		DF:Center()
		DF:SetIcon("icon16/wrench_orange.png")
		DF:SetVisible(true)
		DF:SetDraggable(true)
		DF:ShowCloseButton(true)
		DF:SetBackgroundBlur(true)
		DF:SetDeleteOnClose(false)
		DF:MakePopup()
		DF.EntityID = tonumber(input[1])
		local ctable = Entity(DF.EntityID)
		DF:SetTitle("Crafting Table") 
		local Resources = input[3]
		table.sort(Resources)
		
		local SelectedRecipe = nil
		local function SetDModelPanelCamera(panel,info)
			if info ~= nil and info~= false and info~= true then
				local Position = info["Position"]
				local Rotation = info["Rotation"]
				local Fov = info["Fov"]
				
				local Position_ = nil
				local Rotation_ = nil
				local RotationBool_ = nil
				local Fov_ = nil
				
				if Position ~= nil and Position ~= false and Position ~= true then
					if panel~=nil then panel:SetCamPos(Vector(Position[1]*10,Position[3]*10,Position[2]*10)) end
					Position_ = Vector(Position[1],Position[2],Position[3])
				else
					Position_ = Vector(-7,0,0)
					if panel~=nil then panel:SetCamPos(Vector(-70,0,0)) end
				end
				
				local angx, angy, angz = 0,0,0
				if Rotation ~= nil and Rotation ~= true and Rotation ~= false then
					
					--[[if Rotation == false then
						if panel~=nil then panel:SetLookAng(Angle(0,0,0)) end
						Rotation_ = Vector(0,0,0)
						RotationBool_ = false
					elseif Rotation == true then
						if panel~=nil then panel:SetLookAt(Vector(0,0,0)) end
						Rotation_ = Vector(0,0,0)
						RotationBool_ = true
					else
						local tocenter = false
						if Rotation[4] ~= nil then
							tocenter = Rotation[4]
						end
						if tocenter then
							if panel~=nil then panel:SetLookAt(Vector(Rotation[1],Rotation[3],Rotation[2])) end
							Rotation_ = Vector(Rotation[1],Rotation[2],Rotation[3])
							RotationBool_ = true
						else
							if panel~=nil then panel:SetLookAng(Angle(Rotation[2],Rotation[3],Rotation[1])) end
							Rotation_ = Vector(Rotation[1],Rotation[2],Rotation[3])
							RotationBool_ = false
						end
					end
				else
					Rotation_ = Vector(0,0,0)
					RotationBool_ = true
					if panel~=nil then panel:SetLookAt(Vector(0,0,0)) end]]
					angx = Rotation[1]
					angy = Rotation[2]
					angz = Rotation[3]
				end
				Rotation_ = Vector(angx, angy, angz)
				RotationBool_ = true
				if panel~=nil then panel:SetLookAng(Angle(angy, angz, angx)) end
				
				
				if Fov ~= nil and Fov ~= false and Fov ~= true then
					if panel~=nil then panel:SetFOV(Fov*10) end
					Fov_ = Fov
				else
					if panel~=nil then panel:SetFOV(70) end
					Fov_ = 7
				end
				
				return {Position_,{Rotation_,RotationBool_},Fov_}
		    else
				if panel~=nil then panel:SetLookAng(Angle(0,0,0))
				panel:SetCamPos(Vector(-70,0,0))
				panel:SetFOV(70) end
				return {Vector(-7,0,0),{Vector(0,0,0),true},7}
			end
		end
		
		local RecipeInfo = vgui.Create("DPanel",DF)
		local RIPX = DFSizeX-280-220
		RecipeInfo:SetPos(RIPX,40)
		RecipeInfo:SetSize(280,900)
		
		local MoreSettings = vgui.Create("DPanel",DF)
		local x,y = RecipeInfo:GetSize()
		MoreSettings:SetSize(x/1.5,y)
		MoreSettings:SetPos(RecipeInfo:GetX()+x+10,RecipeInfo:GetY())
		MoreSettings:SetZPos(100)
		MoreSettings:SetVisible(false)
		
		local NextSloy = 0
		local otstyp = 10
		local CameraPositionX = vgui.Create("DNumberWang",MoreSettings)
		CameraPositionX:SetMin(-1000) CameraPositionX:SetMax(1000) CameraPositionX:SetInterval(0.5)
		local CameraPositionY = vgui.Create("DNumberWang",MoreSettings)
		CameraPositionY:SetMin(-1000) CameraPositionY:SetMax(1000) CameraPositionY:SetInterval(0.5)
		local x1,y1 = CameraPositionX:GetSize()
		CameraPositionY:SetPos(x1,CameraPositionX:GetY())
		local CameraPositionZ = vgui.Create("DNumberWang",MoreSettings)
		CameraPositionZ:SetMin(-1000) CameraPositionZ:SetMax(1000) CameraPositionZ:SetInterval(0.5)
		local x2,y2 = CameraPositionY:GetSize()
		CameraPositionZ:SetPos(x1+x2,CameraPositionX:GetY())
		
		NextSloy = NextSloy + y1 + otstyp
		
		local CameraRotateX = vgui.Create("DNumberWang",MoreSettings)
		CameraRotateX:SetPos(0,NextSloy)
		CameraRotateX:SetMin(-1000) CameraRotateX:SetMax(1000) CameraRotateX:SetInterval(0.5)
		local CameraRotateY = vgui.Create("DNumberWang",MoreSettings)
		CameraRotateY:SetMin(-1000) CameraRotateY:SetMax(1000) CameraRotateY:SetInterval(0.5)
		local x3,y3 = CameraRotateX:GetSize()
		CameraRotateY:SetPos(x3,CameraRotateX:GetY())
		local CameraRotateZ = vgui.Create("DNumberWang",MoreSettings)
		CameraRotateZ:SetMin(-1000) CameraRotateZ:SetMax(1000) CameraRotateZ:SetInterval(0.5)
		local x4,y4 = CameraRotateY:GetSize()
		CameraRotateZ:SetPos(x4+x4,CameraRotateX:GetY())
		
		NextSloy = NextSloy + y3 + otstyp
		
		local CameraRotateLookAtCenter = vgui.Create("DCheckBoxLabel",MoreSettings)
		CameraRotateLookAtCenter:SetPos(0,NextSloy)
		CameraRotateLookAtCenter:SetText("Loot At")
		CameraRotateLookAtCenter.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, Color(0, 0,0, 200 ) )end
		CameraRotateLookAtCenter:SetVisible(false)
		
		local ShowWhoNotHaveIcon = vgui.Create("DCheckBoxLabel",MoreSettings)
		ShowWhoNotHaveIcon:SetPos(0,NextSloy)
		ShowWhoNotHaveIcon:SetText("No IcnDt")
		ShowWhoNotHaveIcon.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, Color(0, 0,0, 200 ) )end
		
		local CameraFov = vgui.Create("DNumberWang",MoreSettings)
		CameraFov:SetPos(CameraRotateLookAtCenter:GetX()+70,NextSloy)
		CameraFov:SetMin(-1000) CameraFov:SetMax(1000) CameraFov:SetInterval(0.5)
		
		local CameraStopRotate = vgui.Create("DCheckBox",MoreSettings)
		CameraStopRotate:SetPos(CameraRotateLookAtCenter:GetX()+70+80,NextSloy)
		
		local function SetCameraSettingsDModel()
			local dat = SetDModelPanelCamera(nil,SelectedRecipe["IconPos"])
			CameraPositionX:SetValue(dat[1][1])
			CameraPositionY:SetValue(dat[1][2])
			CameraPositionZ:SetValue(dat[1][3])
			CameraRotateX:SetValue(dat[2][1][1])
			CameraRotateY:SetValue(dat[2][1][2])
			CameraRotateZ:SetValue(dat[2][1][3])
			CameraRotateLookAtCenter:SetValue(dat[2][2])
			CameraFov:SetValue(dat[3])
		end
		
		if GetConVar("wresources_ct_debug"):GetString() == "1" and GetConVar("wresources_ct_craftonlytype"):GetInt() ~= -1 then
			local OtherSettingsButton = vgui.Create("DButton", DF)
			OtherSettingsButton:SetPos(RecipeInfo:GetX()+350,RecipeInfo:GetY()+900)
			OtherSettingsButton:SetSize(50,50)
			OtherSettingsButton:SetZPos(100)
			OtherSettingsButton:SetText("debug")
			OtherSettingsButton.DoClick = function()
				MoreSettings:SetVisible(not MoreSettings:IsVisible())
				if MoreSettings:IsVisible() then
					SetCameraSettingsDModel()
				end
			end
		end
		
		local IconPosX, IconPosY = RIPX+25, 40+20
		local IconSize = 230
		local Icon = vgui.Create("DModelPanel",DF)
		Icon:SetAmbientLight(Color(255,255,255,255))
		Icon:SetPos(IconPosX,IconPosY)
		Icon:SetSize(IconSize,IconSize)
		Icon:SetModel("models/player/alyx.mdl")
		Icon:SetLookAt(Vector())
		Icon:SetVisible(false)
		
		local RoundCornersUI = 6
		
		local IconImgBackground = vgui.Create("DImage",DF)
		IconImgBackground:SetPos(IconPosX,IconPosY)
		IconImgBackground:SetSize(IconSize,IconSize)
		IconImgBackground.Paint = function( self, w, h ) draw.RoundedBox( RoundCornersUI, 0, 0, w, h, Color(0, 0,0, 50 ) )end
		
		local IconImg = vgui.Create("DImage",DF)
		IconImg:SetPos(IconPosX,IconPosY)
		IconImg:SetSize(IconSize,IconSize)
		
		local RecipeItemName = vgui.Create("DLabel",DF)
		RecipeItemName:SetPos(IconPosX,IconPosY+IconSize+20)
		RecipeItemName:SetTextColor(Color(0,0,0))
		RecipeItemName:SetSize(IconSize,20)
		RecipeItemName.Paint = function( self, w, h ) draw.RoundedBox( RoundCornersUI, 0, 0, w, h, Color(0, 0,0, 50 ) )end
		RecipeItemName:SetText("")
		RecipeItemName:SetContentAlignment(5)
		
		local ItsEntityIcon = vgui.Create("DImage",RecipeItemName)
		ItsEntityIcon:SetPos(IconSize-20,0)
		ItsEntityIcon:SetSize(20,20)
		ItsEntityIcon:SetImage("icon16/bricks.png")
		ItsEntityIcon:SetVisible(false)
		
		local CanRecycleIcon = vgui.Create("DImage",RecipeItemName)
		CanRecycleIcon:SetPos(0,0)
		CanRecycleIcon:SetSize(20,20)
		CanRecycleIcon:SetImage("icon16/arrow_refresh.png")
		CanRecycleIcon:SetVisible(false)
		
		local RecipeItemDesc = vgui.Create("DLabel",DF)
		RecipeItemDesc:SetPos(IconPosX,RecipeItemName:GetY()+25)
		RecipeItemDesc:SetTextColor(Color(0,0,0))
		RecipeItemDesc:SetSize(IconSize,80*ScreenSizeYModificator)
		RecipeItemDesc:SetWrap(true)
		RecipeItemDesc.Paint = function( self, w, h ) draw.RoundedBox( RoundCornersUI, 0, 0, w, h, Color(0, 0,0, 50 ) )end
		RecipeItemDesc:SetText("")
		RecipeItemDesc:SetContentAlignment(7)
		
		local RecipeAddon = vgui.Create("DLabel",DF)
		RecipeAddon:SetPos(IconPosX,RecipeItemDesc:GetY()+(80*ScreenSizeYModificator)+5)
		RecipeAddon:SetTextColor(Color(0,0,0))
		RecipeAddon:SetSize(IconSize,20)
		RecipeAddon.Paint = function( self, w, h ) draw.RoundedBox( RoundCornersUI, 0, 0, w, h, Color(0, 0,0, 50 ) )end
		RecipeAddon:SetText("")
		
		local RecipeID = vgui.Create("DLabel",DF)
		RecipeID:SetPos(IconPosX,RecipeAddon:GetY()+25)
		RecipeID:SetTextColor(Color(0,0,0))
		RecipeID:SetSize(IconSize,20)
		RecipeID.Paint = function( self, w, h ) draw.RoundedBox( RoundCornersUI, 0, 0, w, h, Color(0, 0,0, 50 ) )end
		RecipeID:SetText("")
		if GetConVar("wresources_ui_showid"):GetBool() == false then RecipeID:SetVisible(false) end
		
		local RecipeResources = vgui.Create("DPanel",DF)
		if GetConVar("wresources_ui_showid"):GetBool() == true then RecipeResources:SetPos(IconPosX,RecipeID:GetY()+25) else RecipeResources:SetPos(IconPosX,RecipeAddon:GetY()+25) end
		RecipeResources:SetSize(IconSize,300)
		
		local CraftButton = vgui.Create("DButton",DF)
		CraftButton:SetPos(IconPosX,DFSizeY-50-5)
		CraftButton:SetSize(IconSize,50)
		CraftButton:SetZPos(100)
		CraftButton:SetText("No Crafts!")
		
		local CreateCount = vgui.Create("DNumSlider",DF)
		CreateCount:SetText("Count")
		CreateCount:SetMin(1)
		CreateCount:SetMax(2)
		CreateCount:SetValue(1)
		CreateCount:SetDecimals(0)
		CreateCount:SetPos(IconPosX,CraftButton:GetY()-30)
		CreateCount:SetSize(IconSize,20)
		CreateCount:SetZPos(100)
		CreateCount.Paint = function( self, w, h ) draw.RoundedBox( RoundCornersUI, 0, 0, w, h, Color(0, 0,0, 200 ) )end
		CreateCount:SetVisible(false)
		
		local MoreInfoLabel = vgui.Create("DPanel",MoreSettings)
		local x5,y5 = MoreSettings:GetSize()
		MoreInfoLabel:SetSize(x5,y5/2)
		MoreInfoLabel:SetPos(0,CameraStopRotate:GetY()+30)
		
		local DebugColor = Color(255,0,0,0)
		
		local MIL_NameEng = vgui.Create("DLabel",MoreInfoLabel)
		MIL_NameEng:SetTextColor(Color(0,0,0))
		MIL_NameEng:SetText("English Name")
		MIL_NameEng:SetSize(x5,20)
		MIL_NameEng.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, DebugColor )end
		
		local MIL_NameRus = vgui.Create("DLabel",MoreInfoLabel)
		MIL_NameRus:SetTextColor(Color(0,0,0))
		MIL_NameRus:SetText("Russian Name")
		MIL_NameRus:SetSize(x5,20)
		MIL_NameRus:SetPos(0,20)
		MIL_NameRus.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, DebugColor )end
		
		local MIL_DescEng = vgui.Create("DLabel",MoreInfoLabel)
		MIL_DescEng:SetTextColor(Color(0,0,0))
		MIL_DescEng:SetText("English Description")
		MIL_DescEng:SetSize(x5,80)
		MIL_DescEng:SetContentAlignment(7)
		MIL_DescEng:SetPos(0,40)
		MIL_DescEng.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, DebugColor )end
		MIL_DescEng:SetWrap(true)
		
		local MIL_DescRus = vgui.Create("DLabel",MoreInfoLabel)
		MIL_DescRus:SetTextColor(Color(0,0,0))
		MIL_DescRus:SetText("Russian Description")
		MIL_DescRus:SetSize(x5,80)
		MIL_DescRus:SetContentAlignment(7)
		MIL_DescRus:SetPos(0,40+80)
		MIL_DescRus.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, DebugColor )end
		MIL_DescRus:SetWrap(true)
		
		local MIL_Addon = vgui.Create("DLabel",MoreInfoLabel)
		MIL_Addon:SetTextColor(Color(0,0,0))
		MIL_Addon:SetText("Addon Name [0000000000]")
		MIL_Addon:SetSize(x5,20)
		MIL_Addon:SetPos(0,40+80+80)
		MIL_Addon.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, DebugColor )end
		
		local MIL_Category = vgui.Create("DLabel",MoreInfoLabel)
		MIL_Category:SetTextColor(Color(0,0,0))
		MIL_Category:SetText("Category Name")
		MIL_Category:SetSize(x5,20)
		MIL_Category:SetPos(0,40+80+100)
		MIL_Category.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, DebugColor )end
		
		local MIL_Count = vgui.Create("DLabel",MoreInfoLabel)
		MIL_Count:SetTextColor(Color(0,0,0))
		MIL_Count:SetText("0")
		MIL_Count:SetSize(x5/2,20)
		MIL_Count:SetPos(0,40+100+100)
		MIL_Count.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, DebugColor )end
		
		local MIL_AllResources = vgui.Create("DLabel",MoreInfoLabel)
		MIL_AllResources:SetTextColor(Color(0,0,0))
		MIL_AllResources:SetText("0")
		MIL_AllResources:SetSize(x5/2,20)
		MIL_AllResources:SetPos(x5/2,40+100+100)
		MIL_AllResources.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, DebugColor )end
		
		local MIL_CategoryExtra = vgui.Create("DLabel",MoreInfoLabel)
		MIL_CategoryExtra:SetTextColor(Color(0,0,0))
		MIL_CategoryExtra:SetText("Russian Description")
		MIL_CategoryExtra:SetSize(x5,60)
		MIL_CategoryExtra:SetContentAlignment(7)
		MIL_CategoryExtra:SetPos(0,60+100+100)
		MIL_CategoryExtra.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, DebugColor )end
		MIL_CategoryExtra:SetWrap(true)
		
		local ResourceID = {}
		
		local RotateModel = true
		for i,v in pairs(Resources) do
			if ResourceID[v] ~= nil then
				ResourceID[v] = ResourceID[v] + 1
			else
				ResourceID[v] = 1
			end
		end
		
		local ClientEntities = {}
		local function CloseAndRemove(removed)
				local totalCE = #ClientEntities
				for i = 1,totalCE do
					local ent = ClientEntities[i]
					ClientEntities[i] = nil
					ent:Remove()
				end
			net.Start("wresources_worktablechangevalue_c_to_s")
			if removed == nil then
				removed = false
			end
			net.WriteString(util.TableToJSON({["Table"] = ctable:EntIndex(), ["Value"] = false, ["Removed"] = removed}))
			net.SendToServer()
		end
		local function CloseDF(removed)
			if(IsValid(DF)) then
				CloseAndRemove(removed)
				DF:Remove()
			end
		end
		
		local RecipeCount = 0
		local function UpdateRecipeInfo(craft)
			local entity = craft["Data"]
			local entitycraftcount = 1
			if type(craft["Data"]) ~= "string" then
				entity = craft["Data"][1]
				if craft["Data"][2] ~= nil then
					entitycraftcount = craft["Data"][2]
				end
			end
			local crafttype = craft["Type"]
			local icon = craft["Icon"]
			if icon == false then
				icon = "models/hunter/blocks/cube075x075x075.mdl"
			end
			if string.find(icon,".mdl") then
				Icon:SetModel(icon)
				Icon:SetVisible(true)
				IconImg:SetVisible(false)
				SetDModelPanelCamera(Icon,craft["IconPos"])
				function Icon:LayoutEntity(Entity) 
					if RotateModel then
						local rotate = false
						if craft["IconPos"] == nil or craft["IconPos"] == true or craft["IconPos"] == false then 
							rotate = true
						else
							if craft["IconPos"]["Animation"] ~= nil then
								rotate = craft["IconPos"]["Animation"]
							else
								rotate = true
							end
						end
						if rotate then
							Entity:SetAngles( Angle( 0, RealTime() * 10 % 360, 0 ) )
						else
							Entity:SetAngles( Angle(0,0,0))
						end
					else
						Entity:SetAngles( Angle(0,0,0))
					end
				end
			else
				Icon:SetVisible(false)
				IconImg:SetImage(icon)
				IconImg:SetVisible(true)
			end
			local materials = craft["Recipe"]
			local drop = craft["Drop"]
			local RusName = craft["Text"]["Rus"]["Name"]
			local EngName = craft["Text"]["Eng"]["Name"]
			local RusDesc = craft["Text"]["Rus"]["Desc"]
			local EngDesc = craft["Text"]["Eng"]["Desc"]
			if EngName == false then
				EngName = RusName
			end
			if RusName == false then
				RusName = EngName
			else
				RusName = ConvertScryptedTextToRussian(RusName)
			end
			if EngName == false and RusName == false then EngName = "EngName" RusName = "RusName" end
			if EngDesc == false then
				EngDesc = RusDesc
			end
			if RusDesc == false then
				RusDesc = EngDesc
			else
				RusDesc = ConvertScryptedTextToRussian(RusDesc)
			end
			if EngDesc == false and RusDesc == false then EngDesc = "EngName" RusDesc = "RusName" end
			local Addon = craft["Addon"]
			
			RecipeItemName:SetText(RusName)
			RecipeItemDesc:SetText(RusDesc)
			RecipeAddon:SetText("From "..Addon)
			RecipeID:SetText(craft["ID"])
			
			for i,v in pairs(RecipeResources:GetChildren()) do
				v:Remove()
			end
			local MaterialLabelPos = 0
			local ResourceID_Materials = {}
			for i, v in pairs(materials) do
				if ResourceID_Materials[v] ~= nil then
					ResourceID_Materials[v] = ResourceID_Materials[v] + 1
				else
					ResourceID_Materials[v] = 1
				end
			end
			local HaveCount = 0
			local MaterialsCount = 0
			local ResourceCount = 0
			for i,v in pairs(ResourceID_Materials) do
				local Material = vgui.Create("DLabel",RecipeResources)
				local TotalResources = 0
				local MathResult = 0
				if ResourceID[i] ~= nil then
					TotalResources = ResourceID[i]
					MathResult = (math.floor(100*(TotalResources/v))/100)
				end
				Material:SetText(GetResourceName(i,"Rus").." x"..v)
				Material:SetPos(0,MaterialLabelPos)
				Material:SetTextColor(Color(0,0,0))
				local MaterialYSize = 20*(ScreenSizeYModificator)
				Material:SetSize(IconSize,MaterialYSize)
				
				local MaterialRight = vgui.Create("DLabel",Material)
				MaterialRight:SetText("[Total:"..TotalResources.."] "..MathResult)
				MaterialRight:SetContentAlignment(6)
				MaterialRight:SetTextColor(Color(0,0,0))
				MaterialRight:SetSize(IconSize,20)
				MaterialRight.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, Color(0, 0, 0, 0) )end
				local have = false
				if ResourceID[i] ~= nil then
					if ResourceID[i] >= v then
						have = true
					end
				end
				MaterialsCount = MaterialsCount + 1
				ResourceCount = ResourceCount + v
				if have then
					HaveCount = HaveCount + 1
					Material.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, Color(0, 255,0, 50 ) )end
				else
					Material.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, Color(255, 0,0, 100 ) )end
				end
				
				MaterialLabelPos = MaterialLabelPos + MaterialYSize
			end
			if string.find(entity,".mdl") then
				ItsEntityIcon:SetVisible(false)
			else
				ItsEntityIcon:SetVisible(true)
			end
			if drop == false then
				CanRecycleIcon:SetVisible(false)
			else
				CanRecycleIcon:SetVisible(true)
			end 
			CreateCount:SetVisible(false)
			local countcraft = ""
			local function CanCraftFunction()
				local FreeCraftAddition = ""
				if entitycraftcount ~= 1 then
					countcraft = " x"..entitycraftcount
				end
				local MaxCrafts = GetConVar("wresources_ct_maxcounts"):GetInt()
				
				if GetConVar("wresources_ct_free_craft"):GetBool() == false then
				local CountDivideList = {}
				for i,v in pairs(ResourceID_Materials) do
					CountDivideList[#CountDivideList+1] =  math.floor(ResourceID[i] / v)
				end
					for i,v in pairs(CountDivideList) do
						if v < MaxCrafts then
							MaxCrafts = v
						end
				end
				else
					FreeCraftAddition = "Free "
				end
				
				CraftButton:SetText(FreeCraftAddition.."Craft"..countcraft)
				if MaxCrafts ~= 1 then
					CreateCount:SetVisible(true)
				end
				CreateCount:SetValue(1)
				CreateCount:SetMax(MaxCrafts)
				local function CreateItem()
					net.Start("wresources_spawn")
					net.WriteString(util.TableToJSON({["Table"] = ctable:EntIndex(),["Entity"] = entity, ["Count"] = entitycraftcount, ["Position"] = ctable:GetPos() + Vector(0,0,20), ["Recipe"] = ResourceID_Materials}))
					net.SendToServer()
				end
				CraftButton.DoClick = function()
					for i = 1,CreateCount:GetValue() do
						CreateItem()
					end
					CloseDF()
				end
			end
			if GetConVar("wresources_ct_free_craft"):GetBool() == false then
				if HaveCount == MaterialsCount then
					CanCraftFunction()
				else
					if entitycraftcount ~= 1 then
						countcraft = " (x"..entitycraftcount..")"
					end
					CraftButton:SetText("Not enough resources!"..countcraft)
					CraftButton.DoClick = function()end
				end
			else
				CanCraftFunction()
			end
			
			MIL_NameEng:SetText(EngName)
			MIL_NameRus:SetText(RusName)
			MIL_DescEng:SetText(EngDesc)
			MIL_DescRus:SetText(RusDesc)
			local AddonId = ""
			if Addon ~= "Garry's Mod" then
				AddonId = " ["..AddonsList[Addon].."]"
			end
			MIL_Addon:SetText(Addon..AddonId)
			MIL_Category:SetText(craft["Category"])
			local Position = craft["Position"]
			if Position == nil then
				Position = 1
			end
			MIL_Count:SetText(Position)
			MIL_AllResources:SetText(ResourceCount.." | "..MaterialsCount)
			MIL_CategoryExtra:SetText(craft["CategoryExtra"])
			
			SelectedRecipe = craft
			MoreSettings:SetVisible(false)
		end
		
		local function pairsByKeys(t,f)
			local a = {}
			for n in pairs(t) do table.insert(a, n) end
			table.sort(a, f)
			local i = 0
			local iter = function ()
				i = i + 1
				if a[i] == nil then return nil
				else return a[i], t[a[i]]
				end
			end
			return iter
		end
		
		local DF_ResourcesPosition = 0
		local DF_ResourcesColor = true
		local DF_ResourcesID = 1
		local function RenderResource(i,v,null)
			local obj1 = "DButton"
			if null then
				obj = "DLabel"
			end
			local Text = vgui.Create(obj1)
			Text:SetParent(DF)
			local SizeX,SizeY = 220, 16
			local PosX, PosY = DFSizeX, 40
			Text:SetSize(SizeX, SizeY)
			Text:SetPos((PosX-SizeX),PosY)
			Text:SetFont("HudHintTextLarge")
			Text:SetTextColor(Color(255,255,255))
			if null then Text:SetText("No has resources!") else Text:SetText(GetResourceName(i,"Rus").." x"..v) end
			Text:SetPos(Text:GetX(),Text:GetY()+DF_ResourcesPosition)
			if null then
				Text.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, Color(229, 78, 55, 255 ) )end
			else
				if DF_ResourcesColor then
					Text.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, Color( 255, 162, 48, 255 ) )end
				else
					Text.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, Color( 229, 145, 43, 255 ) )end
				end
				
				if GetConVar("wresources_ct_drop"):GetBool() == true then
					Text.DoClick = function()	
						if GetConVar("wresources_console"):GetBool() == true then print("Resource ["..i.."] dropped!") end
						CloseDF()
						net.Start("wresources_drop")
						net.WriteString(util.TableToJSON({["Position"] = ctable:GetPos() + Vector(0,0,60), ["Resource"] = i, ["Table"] = ctable:EntIndex()}))
						net.SendToServer()
					end
				end
			end
			
			DF_ResourcesColor = not DF_ResourcesColor
			DF_ResourcesPosition = DF_ResourcesPosition + SizeY
			DF_ResourcesID = DF_ResourcesID + 1
		end
		
		local Scroll = vgui.Create("DScrollPanel",DF)
		Scroll:Dock(FILL)
		
		local Grid = Scroll:Add("DGrid")
	
		local ButtonSize = 75
		Grid:SetCols(math.floor((DFSizeX-(DFSizeX-RIPX))/ButtonSize+0.333333))
		Grid:SetColWide(ButtonSize)
		Grid:SetRowHeight(ButtonSize)
		
		GridItems = {}
		
		function ShowWhoNotHaveIcon:OnChange(val)
			for i, v in pairs(GridItems) do
				if v[1][4]=="DModelPanel" then
					if val then
						if v[2]["IconPos"] == nil then
							v[1][1].Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, Color(255,128,128,255))end
						end
					else
						v[1][1].Paint = function( self, w, h ) draw.RoundedBox( v[1][5], 0, 0, w, h, v[1][3])end
					end
				end
			end
		end
		
		local Crafts = {}
		local function RenderCraft(craft)
			if GetConVar("wresources_ct_craft_anything"):GetBool() == false then
				if (craft["Type"] ~= ctable.CraftingTableType) then return end
			end
			local entity = craft["Data"]
			local entitycraftcount = 1
			if type(craft["Data"]) ~= "string" then
				entity = craft["Data"][1]
				if craft["Data"][2] ~= nil then
					entitycraftcount = craft["Data"][2]
				end
			end
			local crafttype = craft["Type"]
			local obj = "DButton"
			local itsmodel = false
			local icon = craft["Icon"]
			if GetConVar("wresources_ui_modelicon"):GetBool() == false then
				if icon ~= false then
					if string.find(icon,".mdl") then
						icon = false
					end
				end
			end
			if icon ~= false then
				if string.find(icon,".mdl") then
					obj = "DModelPanel"
				end
			end
			local materials = craft["Recipe"]
			local drop = craft["Drop"]
			if drop == true then
				drop = materials
			else
				drop = {}
			end
			
			RecipeCount = RecipeCount + 1
			craft["Position"] = RecipeCount
			
			local ButtonBackground = vgui.Create("DImage",DF)
			local ROUND = 20
			ButtonBackground:SetSize(ButtonSize,ButtonSize)
			Grid:AddItem(ButtonBackground)
			local Button = vgui.Create(obj,ButtonBackground)
			Button:SetText("")
			Button:SetName("RecipeButton("..entity..")")
			Button:SetSize(ButtonSize,ButtonSize)
			if obj == "DModelPanel" then
				Button:SetFOV(70) 
				Button:SetLookAt(Vector())
				Button:SetAmbientLight(Color(255,255,255,255))
				Button:SetModel(icon)
				function Button:LayoutEntity(ent) return end
				SetDModelPanelCamera(Button,craft["IconPos"])
				ClientEntities[#ClientEntities+1] = Button.Entity
			else
				Button:SetImage(icon)
				Button.Paint = function( self, w, h ) draw.RoundedBox( 0, 0, 0, w, h, Color( 0, 0, 0, 0 ) )end
			end
			if icon == false then
				Button:SetText(craft["Text"]["Eng"]["Name"])
				Button:SetTextColor(Color(255,255,255))
			end
			Crafts[Button] = {{entity,entitycraftcount,crafttype},icon,{materials,drop}}
			
			Button.DoClick = function()	
				UpdateRecipeInfo(craft)
			end
			
			local CanCraft = false
			local ResourceID_Materials = {}
			for i, v in pairs(materials) do
				if ResourceID_Materials[v] ~= nil then
					ResourceID_Materials[v] = ResourceID_Materials[v] + 1
				else
					ResourceID_Materials[v] = 1
				end
			end
			local HaveCount = 0
			local MaterialsCount = 0
			for i,v in pairs(ResourceID_Materials) do
				local have = false
				if ResourceID[i] ~= nil then
					if ResourceID[i] >= v then
						have = true
					end
				end
				MaterialsCount = MaterialsCount + 1
				if have then
					HaveCount = HaveCount + 1
				end
			end
			local ButtonBackgroundColor = Color( 0, 0, 0, 0 )
			if HaveCount > 0 then
				ButtonBackgroundColor = Color( 255, (200*((HaveCount+1)/MaterialsCount)), 0, (200*(HaveCount/MaterialsCount)) )
			end
			if HaveCount == MaterialsCount then
				CanCraft = true
			end
			if CanCraft then 
				ButtonBackgroundColor = Color( 0, 255, 0, 150 )
			end
			ButtonBackground.Paint = function( self, w, h ) draw.RoundedBox( ROUND, 0, 0, w, h, ButtonBackgroundColor )end
			GridItems[#GridItems + 1] = {{ButtonBackground,Button,ButtonBackgroundColor,obj,ROUND},craft}
		end
		
		if (#Resources)==0 then
			RenderResource(nil,nil,true,nil)
		else
			for i,v in pairsByKeys(ResourceID) do
				if GetConVar("wresources_console"):GetBool() == true then print("Resource["..i.."] amount "..v) end
				RenderResource(i,v,false) 
			end
		end

		local AllRecipesFile = file.Read("recipes.json","WORKSHOP")
		if AllRecipesFile == nil then
			AllRecipesFile = file.Read("recipes.json","THIRDPARTY")
		end
		if AllRecipesFile == nil then
			AllRecipesFile = file.Read("recipes.json","GAME")
		end
		local AllRecipesAddons = util.JSONToTable(AllRecipesFile)

		local AllAddonsBase = engine.GetAddons()
		local AllAddons = {}
		for i,v in pairs(AllAddonsBase) do
			if v["downloaded"] == true and v["mounted"] == true then 
				AllAddons[v["wsid"]] = true
				if GetConVar("wresources_console"):GetBool() == true then print("WResource, Addon ["..v["title"].." ("..v["wsid"]..")] Loaded!") end
			else
				AllAddons[v["wsid"]] = false
			end
		end

		local AllRecipes = {}
		for i,v in pairs(AllRecipesAddons) do
			local yes = false
			if AllAddons[AddonsList[i]]==true then
				yes = true
			end
			
			if i == "Garry's Mod" then yes = true end
			
			if yes then
				for i2,v2 in pairs(v) do
					local make = true
					local objtype = "Entity"
					local data = v2["Data"]
					if type(data)~="string" then
						data = data[1]
					end
					if string.find(data,".mdl") then objtype = "Model" end
					if (GetConVar("wresources_ct_craftonlytype"):GetInt() == -1) or (GetConVar("wresources_ct_craftonlytype"):GetInt() == 1 and objtype=="Model") or (GetConVar("wresources_ct_craftonlytype"):GetInt() == 2 and objtype=="Entity") then make = false end
					if make then
					v2["Addon"] = i
					v2["ID"] = v2["ID"] or string.lower( string.gsub(v2["Text"]["Eng"]["Name"]," ","_").."_"..string.gsub(string.gsub(v2["Addon"]," ","_"),"'",""))
					AllRecipes[#AllRecipes+1] = v2
				end end
			end
		end
		local id_i = 0
		local AllRecipesSort = {}
		for i = 1, #AllRecipes do
			local category = "aentity_llllllllllllllllllll"
			id_i = id_i + 1
			local data = AllRecipes[i]["Data"]
			if type(data) ~= "string" then
				data = data[1]
			end
			if string.find(data,".mdl") then
				category = "physicobj_llllllllllllllllllll"
			end
			if AllRecipes[i]["Category"] ~= nil then
				category = AllRecipes[i]["Category"]
			else
				AllRecipes[i]["Category"] = category
			end
			local id = category.."_"..AllRecipes[i]["Addon"].."_"..AllRecipes[i]["Text"]["Eng"]["Name"].."_"..id_i
			if GetConVar("wresources_ct_crafts_randomize"):GetBool() == true then
				id = math.Rand(0,10000)
			end
			AllRecipes[i]["CategoryExtra"] = id
			AllRecipesSort[id] = AllRecipes[i]
		end
		local ids = table.GetKeys(AllRecipesSort)
		table.sort(ids)
		
		local firstRender = false
		for i,id in pairs(ids) do
			local v = AllRecipesSort[id]
				if firstRender==false then
					UpdateRecipeInfo(v)
					firstRender = true
				end
				RenderCraft(v)
		end
		
		function ctable:OnRemove()
			CloseDF(true)
		end
		
		function DF:OnClose()
			CloseAndRemove()
		end
		
		DF.OnKeyCodeReleased = function(_,k)
			if k == 70 then CloseDF() end
		end
		DF.OnKeyCodePressed = function(_,k)
			if k == 57 or k == 13 or k == 27 or k == 92 then CloseDF() end
		end
		
		function DF:Think()--Update
			if (!IsValid( ply ) or !ply:Alive()) then CloseDF() end
			
			if MoreSettings:IsVisible() and SelectedRecipe~=nil then
				SetDModelPanelCamera(Icon,{["Position"]={CameraPositionX:GetValue(),CameraPositionY:GetValue(),CameraPositionZ:GetValue()},["Rotation"]={CameraRotateX:GetValue(),CameraRotateY:GetValue(),CameraRotateZ:GetValue(),--[[CameraRotateLookAtCenter:GetChecked()]]false},["Fov"]=CameraFov:GetValue()})
			end
			
			RotateModel = not CameraStopRotate:GetChecked()
		end
	end )
elseif SERVER then
			function ENT:PhysicsCollide(data, physobj)
			if GetConVar("wresources_enabled"):GetBool() == false or GetConVar("wresources_enabled_input_resources"):GetBool() == false then return end
			if self.Loaded then return end
				if (string.find(tostring(data.HitEntity),"wresource_")) then
					local resource = data.HitEntity:GetClass()
					resource = resource:gsub("wresource_","")
					if ResourcesDataList[resource] ~= nil then
						if IsValid(data.HitEntity) and not self.DynamicPerfSpecExp["PlayerUse"] and self.LastDetectedMaterial~=data.HitEntity then
							if GetConVar("wresources_console"):GetBool() == true then print("resource ("..resource..") detected") end
							self.LastDetectedMaterial = data.HitEntity
							data.HitEntity:Remove()
							self.DynamicPerfSpecExp["Resources"][#self.DynamicPerfSpecExp["Resources"]+1] = resource
							sound.Play("buttons/button1.wav",self:GetPos())
						end
					end
				end
			end
		local function RemoveResourceFromAllResources(self,resource,count)
			local NewList = {}
			local ostalos = count
			for pos, v in pairs(self.DynamicPerfSpecExp["Resources"]) do
				if v == resource and ostalos ~= 0 then
					ostalos = ostalos - 1
				else
					NewList[#NewList+1] = v
				end
			end
			self.DynamicPerfSpecExp["Resources"] = NewList
		end
		net.Receive("wresources_spawn", function(ln, ply) 
			local input = util.JSONToTable(net.ReadString())
			local entitydata = "prop_physics"
			local countent = input["Count"]
			local ItsProp = false
			if string.find(input["Entity"],".mdl") then
				ItsProp = true
			else
				entitydata = input["Entity"]
			end
			for i=1,countent do
				local DataEntity = ents.Create(entitydata)
				local NeedResources = input["Recipe"]
				if(not IsValid(DataEntity)) then return end
				for i,v in pairs(NeedResources) do
					if GetConVar("wresources_ct_free_craft"):GetBool() == false then
						RemoveResourceFromAllResources(Entity(input["Table"]),i,v)
					end
				end
				DataEntity:SetPos(input["Position"])
		
				if ItsProp then
					DataEntity:SetModel(input["Entity"])
					if GetConVar("wresources_randomskins"):GetBool() == true then
						if DataEntity:SkinCount()~= 0 and DataEntity:SkinCount()~= 1 then
							DataEntity:SetSkin(math.floor(math.Rand(0,1)*DataEntity:SkinCount()))
						end
					end
				end
		
				DataEntity:Spawn()
			end
		end)
		net.Receive("wresources_worktablechangevalue_c_to_s", function(ln, ply) 
			local input = util.JSONToTable(net.ReadString())
			if input["Removed"] ~= true then
				Entity(input["Table"]).DynamicPerfSpecExp["PlayerUse"] = input["Value"]
			end
		end)
		net.Receive("wresources_drop", function(ln, ply) 
			local input = util.JSONToTable(net.ReadString())
			local resource = input["Resource"]
			RemoveResourceFromAllResources(Entity(input["Table"]),resource,1)
			local pos = input["Position"]
			local resourceent = ents.Create("wresource_"..resource)
			resourceent:SetPos(pos)
			resourceent:Spawn()
		end)
		function ENT:Use(activator)
			if GetConVar("wresources_enabled"):GetBool() == false or GetConVar("wresources_enabled_crafting"):GetBool() == false  then return end
			if GetConVar("wresources_ct_onlyowner"):GetBool() == true then if activator ~= self.SavedPlayer then return end end

			if self.DynamicPerfSpecExp["PlayerUse"] ~= true then
				self.DynamicPerfSpecExp["PlayerUse"] = true
				net.Start("wresources_openworktableui")
				net.WriteString(util.TableToJSON({self:EntIndex(),activator:UniqueID(),self.DynamicPerfSpecExp["Resources"]}, true ))
				net.Send(activator)
			end
		end
end
