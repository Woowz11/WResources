AddCSLuaFile()

local AllResourcesList = file.Read("resources.json","WORKSHOP")
if AllResourcesList == nil then
	AllResourcesList = file.Read("resources.json","THIRDPARTY")
end
if AllResourcesList == nil then
	AllResourcesList = file.Read("resources.json","GAME")
end
AllResourcesList = util.JSONToTable(AllResourcesList)
	
		local function Replace(str,one,two,alt)
			if alt==nil then alt=false end
			if alt then
				return str:gsub(two,one)
			else
				return str:gsub(one,two)
			end
		end
		function ConvertScryptedTextToRussian(text)
			local alt = false
			text = Replace((Replace(text,"/q","ʮ",alt)),"/Q","ʯ",alt)
			text = Replace((Replace(text,"/w","ʩ",alt)),"/W","ʪ",alt)
			text = Replace((Replace(text,"/e","ʫ",alt)),"/E","ʬ",alt)
			text = Replace((Replace(text,"/r","ʭ",alt)),"/R","ʨ",alt)
			text = Replace((Replace(text,"/t","ʘ",alt)),"/T","ʠ",alt)
			text = Replace((Replace(text,"/y","ʊ",alt)),"/Y","ʀ",alt)
			text = Replace((Replace(text,"/u","ʁ",alt)),"/U","ʍ",alt)
			text = Replace((Replace(text,"/i","ʌ",alt)),"/I","ʎ",alt)
			text = Replace((Replace(text,"/o","ʏ",alt)),"/O","ɸ",alt)
			text = Replace((Replace(text,"/p","ɷ",alt)),"/P","ɶ",alt)
			text = Replace((Replace(text,"/a","ɨ",alt)),"/A","ɠ",alt)
			text = Replace((Replace(text,"/s","ɐ",alt)),"/S","ʰ",alt)
			text = Replace((Replace(text,"/d","ʱ",alt)),"/D","ʲ",alt)
			text = Replace((Replace(text,"/f","ʳ",alt)),"/F","ʴ",alt)
			text = Replace((Replace(text,"/g","ʵ",alt)),"/G","ʶ",alt)
			text = Replace((Replace(text,"/h","ʷ",alt)),"/H","ʸ",alt)
			text = Replace((Replace(text,"/j","˯",alt)),"/J","˰",alt)
			text = Replace((Replace(text,"/k","˱",alt)),"/K","˲",alt)
			text = Replace((Replace(text,"/l","˳",alt)),"/L","˴",alt)
			text = Replace((Replace(text,"/z","˵",alt)),"/Z","˶",alt)
			text = Replace((Replace(text,"/x","˷",alt)),"/X","˸",alt)
			text = Replace((Replace(text,"/c","˹",alt)),"/C","˺",alt)
			text = Replace((Replace(text,"/v","˻",alt)),"/V","˼",alt)
			text = Replace((Replace(text,"/b","˽",alt)),"/B","˾",alt)
			text = Replace((Replace(text,"/n","˿",alt)),"/N","ˮ",alt)
			text = Replace((Replace(text,"/m","˭",alt)),"/M","ˬ",alt)
		
			text = text:gsub("a","а"):gsub("A","А")
			text = text:gsub("b","б"):gsub("B","Б")
			text = text:gsub("v","в"):gsub("V","В")
			text = text:gsub("g","г"):gsub("G","Г")
			text = text:gsub("d","д"):gsub("D","Д")
			text = text:gsub("e","е"):gsub("E","Е")
			text = text:gsub("ë","ё"):gsub("Ë","Ё")
			text = text:gsub("b","б"):gsub("B","Б")
			text = text:gsub("j","ж"):gsub("J","Ж")
			text = text:gsub("z","з"):gsub("Z","З")
			text = text:gsub("i","и"):gsub("I","И")
			text = text:gsub("w","й"):gsub("W","Й")
			text = text:gsub("k","к"):gsub("K","К")
			text = text:gsub("l","л"):gsub("L","Л")
			text = text:gsub("m","м"):gsub("M","М")
			text = text:gsub("n","н"):gsub("N","Н")
			text = text:gsub("o","о"):gsub("O","О")
			text = text:gsub("p","п"):gsub("P","П")
			text = text:gsub("r","р"):gsub("R","Р")
			text = text:gsub("c","с"):gsub("C","С")
			text = text:gsub("t","т"):gsub("T","Т")
			text = text:gsub("y","у"):gsub("Y","У")
			text = text:gsub("f","ф"):gsub("F","Ф")
			text = text:gsub("h","х"):gsub("H","Х")
			text = text:gsub("q","ц"):gsub("Q","Ц")
			text = text:gsub("á","ч"):gsub("Á","Ч")
			text = text:gsub("s","ш"):gsub("S","Ш")
			text = text:gsub("ð","щ"):gsub("Ð","Щ")
			text = text:gsub("ä","ъ"):gsub("Ä","Ъ")
			text = text:gsub("ï","ы"):gsub("Ï","Ы")
			text = text:gsub("ç","ь"):gsub("Ç","Ь")
			text = text:gsub("ñ","э"):gsub("Ñ","Э")
			text = text:gsub("u","ю"):gsub("U","Ю")
			text = text:gsub("æ","я"):gsub("Æ","Я")
		
			alt = true
			text = Replace((Replace(text,"q","ʮ",alt)),"Q","ʯ",alt)
			text = Replace((Replace(text,"w","ʩ",alt)),"W","ʪ",alt)
			text = Replace((Replace(text,"e","ʫ",alt)),"E","ʬ",alt)
			text = Replace((Replace(text,"r","ʭ",alt)),"R","ʨ",alt)
			text = Replace((Replace(text,"t","ʘ",alt)),"T","ʠ",alt)
			text = Replace((Replace(text,"y","ʊ",alt)),"Y","ʀ",alt)
			text = Replace((Replace(text,"u","ʁ",alt)),"U","ʍ",alt)
			text = Replace((Replace(text,"i","ʌ",alt)),"I","ʎ",alt)
			text = Replace((Replace(text,"o","ʏ",alt)),"O","ɸ",alt)
			text = Replace((Replace(text,"p","ɷ",alt)),"P","ɶ",alt)
			text = Replace((Replace(text,"a","ɨ",alt)),"A","ɠ",alt)
			text = Replace((Replace(text,"s","ɐ",alt)),"S","ʰ",alt)
			text = Replace((Replace(text,"d","ʱ",alt)),"D","ʲ",alt)
			text = Replace((Replace(text,"f","ʳ",alt)),"F","ʴ",alt)
			text = Replace((Replace(text,"g","ʵ",alt)),"G","ʶ",alt)
			text = Replace((Replace(text,"h","ʷ",alt)),"H","ʸ",alt)
			text = Replace((Replace(text,"j","˯",alt)),"J","˰",alt)
			text = Replace((Replace(text,"k","˱",alt)),"K","˲",alt)
			text = Replace((Replace(text,"l","˳",alt)),"L","˴",alt)
			text = Replace((Replace(text,"z","˵",alt)),"Z","˶",alt)
			text = Replace((Replace(text,"x","˷",alt)),"X","˸",alt)
			text = Replace((Replace(text,"c","˹",alt)),"C","˺",alt)
			text = Replace((Replace(text,"v","˻",alt)),"V","˼",alt)
			text = Replace((Replace(text,"b","˽",alt)),"B","˾",alt)
			text = Replace((Replace(text,"n","˿",alt)),"N","ˮ",alt)
			text = Replace((Replace(text,"m","˭",alt)),"M","ˬ",alt)
			
			return text
		end	

if !ConVarExists("wresources_admin") then CreateConVar("wresources_admin", 0, { FCVAR_REPLICATED, FCVAR_ARCHIVE }, "Only admin can spawn entities. 0 - Disabled, 1 - Enabled") end	
	
function LoadResourceCONFIG(ENT, resource, info)
	ENT.Base = "wresource"
	ENT.ResourceInfo = resource
	ENT.Category = "WZ - Resources"
	ENT.PrintName = ConvertScryptedTextToRussian(AllResourcesList[resource][1]["Text"]["Rus"]["Name"])
	ENT.IconOverride = "materials/ez_resource_icons/platinum.png"
	ENT.Spawnable = true
	ENT.AdminSpawnable = true
	if GetConVar("wresources_admin"):GetBool() == true then
		ENT.AdminOnly = true
	end
	
	if info["Model"]~=nil then ENT.Model = info["Model"] end
	if info["Material"]~=nil then ENT.Material = info["Material"] end
	if info["SpawnHeight"]~=nil then ENT.SpawnHeight = info["SpawnHeight"] end
	if info["Color"]~=nil then ENT.Color = info["Color"] end
	if info["ModelScale"]~=nil then ENT.ModelScale = info["ModelScale"] end
	if info["Mass"]~=nil then ENT.Mass = info["Mass"] end
	
	print("Resource ["..resource.."] Data Loaded")
end