end return Renderer end)()local ESP=(function()return function(Geometry,
Components,Renderer,CardThemes)local Players=game:GetService('Players')local
RunService=game:GetService('RunService')local ESP={}ESP.Version='1.1.0'ESP.
CardStyles=table.freeze({'Default','Cobalt','Ember','Amethyst','Frost','Rose',
'Mono','Crimson'})local defaults={BoxStyle='Corners',LabelStyle='Stacked',
HealthStyle='Vertical',CardStyle='Default',Color=Color3.fromRGB(190,190,195),
FocusColor=Color3.fromRGB(255,150,75),LowHealthColor=Color3.fromRGB(230,65,65),
HighHealthColor=Color3.fromRGB(75,210,100),Thickness=2,Radius=14,CornerLength=34
,TextSize=13,HealthWidth=4,HealthGap=7,ShowName=true,ShowDistance=true,
ShowWeapon=true,ShowFocusLabel=true,FocusText='FOCUSED',DistanceUnit='Meters',
StudsPerMeter=3.57,MaxDistance=1500,UpdateInterval=1/60,BoundsInterval=0.25,
EmptyWeaponText='None'}local choices={BoxStyle={Corners=true,Box=true,None=true}
,LabelStyle={Stacked=true,Card=true},HealthStyle={Vertical=true,Horizontal=true,
None=true},DistanceUnit={Meters=true,Studs=true}}local ranges={Thickness={1,12},
Radius={0,80},CornerLength={4,150},TextSize={9,32},HealthWidth={1,20},HealthGap=
{0,40},StudsPerMeter={0.01,1000},MaxDistance={1,100000},UpdateInterval={1/240,2}
,BoundsInterval={0.05,10}}local function configure(base,patch)assert(type(patch)
=='table','configuration must be a table')local result=table.clone(base)for key,
value in pairs(patch)do assert(defaults[key]~=nil,
'unknown configuration field: '..tostring(key))if key=='CardStyle'then assert(
type(value)=='string'and CardThemes[value],'invalid CardStyle')elseif choices[
key]then assert(choices[key][value],'invalid '..key)elseif ranges[key]then local
range=ranges[key]assert(type(value)=='number'and value>=range[1]and value<=range
[2],'invalid '..key)else assert(typeof(value)==typeof(defaults[key]),
'invalid type for '..key)end result[key]=value end assert(result.HealthStyle~=
'Horizontal'or result.LabelStyle=='Card',
'Horizontal health requires Card labels')return result end function ESP.new(
options,parent)assert(RunService:IsClient(),'ESP must be created on the client')
local config=configure(defaults,options or{})if not parent then local player=
assert(Players.LocalPlayer,'LocalPlayer unavailable')parent=player:WaitForChild(
'PlayerGui')end local gui=Instance.new('ScreenGui')gui.Name='ApolloESP'gui.
ResetOnSpawn=false gui.IgnoreGuiInset=true gui.ScreenInsets=Enum.ScreenInsets.
None gui.ClipToDeviceSafeArea=false gui.ZIndexBehavior=Enum.ZIndexBehavior.
Sibling gui.Parent=parent local renderer=Renderer.new(gui,config,Geometry,
Components,CardThemes)local instance={}local destroyed=false local function 
alive()assert(not destroyed,'ESP instance has been destroyed')end local
connection=RunService.RenderStepped:Connect(function(dt)renderer:Step(dt,
workspace.CurrentCamera)end)function instance:Add(model,metadata)alive()return
renderer:Add(model,metadata)end function instance:Update(model,patch)alive()
renderer:Update(model,patch)end function instance:SetFocused(model,focused)
alive()renderer:Update(model,{Focused=focused})end function instance:Remove(
model)alive()renderer:Remove(model)end function instance:Configure(patch)alive()
config=configure(config,patch)renderer:Configure(config)end function instance:
Destroy()if destroyed then return end destroyed=true connection:Disconnect()
renderer:Destroy()gui:Destroy()end return instance end return ESP end end)()
return ESP(Geometry,Components,Renderer,CardThemes)
