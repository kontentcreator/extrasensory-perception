local Geometry=(function()local Geometry={}local SIGNS={Vector3.new(-1,-1,-1),
Vector3.new(1,-1,-1),Vector3.new(-1,1,-1),Vector3.new(1,1,-1),Vector3.new(-1,-1,
1),Vector3.new(1,-1,1),Vector3.new(-1,1,1),Vector3.new(1,1,1)}local EDGES={{1,2}
,{3,4},{5,6},{7,8},{1,3},{2,4},{5,7},{6,8},{1,5},{2,6},{3,7},{4,8}}local NEAR=
0.1 function Geometry.project(camera,bounds,size)local viewport=camera.
ViewportSize if viewport.X<1 or viewport.Y<1 then return nil end local
cameraFrame=camera.CFrame local points=table.create(8)local half=size*0.5 for i,
sign in ipairs(SIGNS)do local world=bounds:PointToWorldSpace(Vector3.new(sign.X*
half.X,sign.Y*half.Y,sign.Z*half.Z))points[i]=cameraFrame:PointToObjectSpace(
world)end local minX,minY,maxX,maxY=math.huge,math.huge,-math.huge,-math.huge
local function include(p)local projected=camera:WorldToViewportPoint(cameraFrame
:PointToWorldSpace(p))minX,minY=math.min(minX,projected.X),math.min(minY,
projected.Y)maxX,maxY=math.max(maxX,projected.X),math.max(maxY,projected.Y)end
for _,p in ipairs(points)do if p.Z<=-NEAR then include(p)end end for _,edge in
ipairs(EDGES)do local a,b=points[edge[1] ],points[edge[2] ]if(a.Z<=-NEAR)~=(b.Z
<=-NEAR)then include(a:Lerp(b,(-NEAR-a.Z)/(b.Z-a.Z)))end end if maxX<0 or maxY<0
or minX>viewport.X or minY>viewport.Y then return nil end if maxX-minX<4 or maxY
-minY<4 then return nil end local center=camera:WorldToViewportPoint(bounds.
Position)if center.Z<=NEAR then return nil end return math.round(minX),math.
round(minY),math.round(maxX-minX),math.round(maxY-minY),center.X,center.Y end
return Geometry end)()local CardThemes=(function()local function rgb(r,g,b)
return Color3.fromRGB(r,g,b)end local function glass(top,bottom,edge,edgeBottom,
muted,transparency)return{Top=rgb(top[1],top[2],top[3]),Bottom=rgb(bottom[1],
bottom[2],bottom[3]),Edge=rgb(edge[1],edge[2],edge[3]),EdgeBottom=rgb(edgeBottom
[1],edgeBottom[2],edgeBottom[3]),Text=rgb(248,249,252),Muted=rgb(muted[1],muted[
2],muted[3]),Transparency=transparency,Glass=true}end return{Default={Top=rgb(12
,12,15),Bottom=rgb(12,12,15),Edge=rgb(65,65,72),EdgeBottom=rgb(65,65,72),Text=
rgb(245,245,245),Muted=rgb(185,185,192),Transparency=0.04,Glass=false},Cobalt=
glass({34,72,139},{13,27,60},{118,174,255},{43,78,141},{183,209,248},0.16),Ember
=glass({132,61,33},{50,24,22},{255,161,96},{137,66,46},{249,200,172},0.16),
Amethyst=glass({91,55,139},{32,20,57},{193,149,255},{93,60,150},{215,194,246},
0.16),Frost=glass({70,114,136},{25,48,68},{183,234,255},{68,113,145},{203,233,
247},0.22),Rose=glass({133,58,91},{54,24,43},{255,157,194},{142,69,108},{249,196
,218},0.16),Mono=glass({72,73,78},{27,28,32},{170,171,181},{78,79,88},{202,203,
211},0.16),Crimson=glass({131,31,46},{49,13,24},{255,105,122},{136,46,63},{248,
188,198},0.16)}end)()local Components=(function()local Components={}local 
function create(class,parent,properties)local object=Instance.new(class)for key,
value in pairs(properties)do object[key]=value end object.Parent=parent return
object end local function frame(parent,name)return create('Frame',parent,{Name=
name,BackgroundTransparency=1,BorderSizePixel=0})end local function round(parent
,radius)return create('UICorner',parent,{CornerRadius=UDim.new(0,radius)})end
local function outline(parent,color,thickness,radius)local shape=frame(parent,
'Outline')round(shape,radius)local stroke=create('UIStroke',shape,{
ApplyStrokeMode=Enum.ApplyStrokeMode.Border,Color=color,Thickness=thickness,
LineJoinMode=Enum.LineJoinMode.Round})return shape,stroke end local function 
label(parent,name,size,align,outlined)return create('TextLabel',parent,{Name=
name,BackgroundTransparency=1,BorderSizePixel=0,Font=Enum.Font.GothamMedium,
TextSize=size,Text='',RichText=false,TextColor3=Color3.fromRGB(245,245,245),
TextXAlignment=align,TextStrokeColor3=Color3.fromRGB(20,20,20),
TextStrokeTransparency=outlined and 0.25 or 1,TextTruncate=Enum.TextTruncate.
AtEnd})end local function applyCardStyle(ui,theme)ui.card.BackgroundColor3=
Color3.new(1,1,1)ui.card.BackgroundTransparency=theme.Transparency ui.
cardGradient.Color=ColorSequence.new(theme.Top,theme.Bottom)ui.cardGradient.
Enabled=theme.Glass if not theme.Glass then ui.card.BackgroundColor3=theme.Top
end ui.cardStroke.Color=theme.Glass and Color3.new(1,1,1)or theme.Edge ui.
cardStroke.Transparency=theme.Glass and 0.15 or 0.25 ui.edgeGradient.Color=
ColorSequence.new(theme.Edge,theme.EdgeBottom)ui.edgeGradient.Enabled=theme.
Glass ui.sheen.Visible=theme.Glass ui.cardName.TextColor3=theme.Text ui.username
.TextColor3=theme.Muted ui.cardWeapon.TextColor3=theme.Muted ui.cardDistance.
TextColor3=theme.Muted end function Components.new(parent,config,themes)local
root=frame(parent,'TargetOverlay')root.Visible=false local box,boxStroke=
outline(root,config.Color,config.Thickness,config.Radius)box.Size=UDim2.
fromScale(1,1)local corners={}for i=1,4 do local clip=frame(root,'Corner'..i)
clip.ClipsDescendants=true local shape,stroke=outline(clip,config.Color,config.
Thickness,config.Radius)corners[i]={clip=clip,shape=shape,stroke=stroke}end
local health=frame(root,'VerticalHealthBar')health.BackgroundTransparency=0.15
health.BackgroundColor3=Color3.fromRGB(30,30,30)round(health,3)local fill=frame(
health,'Fill')fill.BackgroundTransparency=0 fill.AnchorPoint=Vector2.new(0,1)
fill.Position=UDim2.fromScale(0,1)round(fill,3)local name=label(root,
'DisplayName',config.TextSize,Enum.TextXAlignment.Center,true)local distance=
label(root,'Distance',config.TextSize,Enum.TextXAlignment.Center,true)local
weapon=label(root,'Weapon',config.TextSize,Enum.TextXAlignment.Center,true)local
focus=label(root,'Focus',config.TextSize,Enum.TextXAlignment.Center,true)local
card=frame(root,'MetadataCard')card.AnchorPoint=Vector2.new(0.5,1)round(card,16)
local cardGradient=create('UIGradient',card,{Rotation=90})local cardStroke=
create('UIStroke',card,{Thickness=1,ApplyStrokeMode=Enum.ApplyStrokeMode.Border}
)local edgeGradient=create('UIGradient',cardStroke,{Rotation=90})local sheen=
frame(card,'GlassHighlight')sheen.Size=UDim2.fromScale(1,1)sheen.
BackgroundColor3=Color3.new(1,1,1)sheen.BackgroundTransparency=0 round(sheen,16)
create('UIGradient',sheen,{Rotation=90,Transparency=NumberSequence.new({
NumberSequenceKeypoint.new(0,0.89),NumberSequenceKeypoint.new(0.36,0.97),
NumberSequenceKeypoint.new(0.37,1),NumberSequenceKeypoint.new(1,1)})})local
cardName=label(card,'DisplayName',15,Enum.TextXAlignment.Left,false)local
username=label(card,'Username',12,Enum.TextXAlignment.Left,false)local
cardWeapon=label(card,'Weapon',12,Enum.TextXAlignment.Right,false)local
cardDistance=label(card,'Distance',12,Enum.TextXAlignment.Right,false)local bar=
frame(card,'HealthBar')bar.BackgroundTransparency=0.15 bar.BackgroundColor3=
Color3.fromRGB(178,100,100)round(bar,5)local extraRows={}local barFill=frame(bar
,'Fill')barFill.BackgroundTransparency=0 round(barFill,5)local ui={root=root,box
=box,boxStroke=boxStroke,corners=corners,health=health,fill=fill,name=name,
distance=distance,weapon=weapon,focus=focus,card=card,cardName=cardName,username
=username,cardWeapon=cardWeapon,cardDistance=cardDistance,bar=bar,barFill=
barFill,cardGradient=cardGradient,cardStroke=cardStroke,edgeGradient=
edgeGradient,sheen=sheen,extraRows=extraRows,color=nil}applyCardStyle(ui,themes[
config.CardStyle])return ui end function Components.configure(ui,config,themes)
ui.color=nil applyCardStyle(ui,themes[config.CardStyle])local function 
setOutline(shape,stroke)shape:FindFirstChildOfClass('UICorner').CornerRadius=
UDim.new(0,config.Radius)stroke.Thickness=config.Thickness end setOutline(ui.box
,ui.boxStroke)for _,corner in ipairs(ui.corners)do setOutline(corner.shape,
corner.stroke)end ui.name.TextSize=config.TextSize ui.distance.TextSize=config.
TextSize ui.weapon.TextSize=config.TextSize ui.focus.TextSize=config.TextSize
end function Components.layout(ui,x,y,w,h,config,data)local root=ui.root root.
Position=UDim2.fromOffset(x,y)root.Size=UDim2.fromOffset(w,h)local color=data.
Focused and config.FocusColor or config.Color if ui.color~=color then ui.color=
color ui.boxStroke.Color=color for _,corner in ipairs(ui.corners)do corner.
stroke.Color=color end end ui.box.Visible=config.BoxStyle~='None'ui.boxStroke.
Color=config.BoxStyle=='Corners'and config.GuideColor or color ui.boxStroke.
Transparency=config.BoxStyle=='Corners'and 0.6 or 0 for i,corner in ipairs(ui.
corners)do local clip=corner.clip clip.Visible=config.BoxStyle=='Corners'if clip
.Visible then local span=math.max(1,math.min(config.CornerLength,w/2,h/2))local
right,bottom=i==2 or i==4,i>=3 clip.Position=UDim2.fromOffset(right and w-span
or 0,bottom and h-span or 0)clip.Size=UDim2.fromOffset(span,span)local inset=
config.Thickness/2 corner.shape.Position=UDim2.fromOffset((right and span-w or 0
)+inset,(bottom and span-h or 0)+inset)corner.shape.Size=UDim2.fromOffset(math.
max(1,w-inset*2),math.max(1,h-inset*2))end end local ratio=math.clamp(data.
HealthRatio,0,1)local healthColor=config.HighHealthColor ui.health.Visible=
config.HealthStyle=='Vertical'if ui.health.Visible then ui.health.
BackgroundColor3=config.LowHealthColor ui.health.Position=UDim2.fromOffset(-
config.HealthWidth-config.HealthGap,0)ui.health.Size=UDim2.fromOffset(config.
HealthWidth,h)ui.fill.Size=UDim2.fromScale(1,ratio)ui.fill.BackgroundColor3=
healthColor end local textHeight=config.TextSize+5 local labelWidth=math.max(w+
60,120)local stacked=config.LabelStyle=='Stacked'ui.name.Visible=stacked and
config.ShowName ui.distance.Visible=stacked and config.ShowDistance ui.weapon.
Visible=stacked and config.ShowWeapon ui.name.Size=UDim2.fromOffset(labelWidth,
textHeight)ui.distance.Size=UDim2.fromOffset(labelWidth,textHeight)ui.weapon.
Size=UDim2.fromOffset(labelWidth,textHeight)ui.name.Position=UDim2.fromOffset((w
-labelWidth)/2,-textHeight)ui.distance.Position=UDim2.fromOffset((w-labelWidth)/
2,-textHeight*(config.ShowName and 2 or 1))ui.weapon.Position=UDim2.fromOffset((
w-labelWidth)/2,h+2)ui.focus.Visible=data.Focused and config.ShowFocusLabel ui.
focus.Size=UDim2.fromOffset(labelWidth,textHeight)ui.focus.Position=UDim2.
fromOffset((w-labelWidth)/2,-textHeight*((stacked and config.ShowName and 1 or 0
)+(stacked and config.ShowDistance and 1 or 0)+1))ui.focus.Text=config.FocusText
ui.focus.TextColor3=config.FocusColor if ui.name.Text~=data.DisplayName then ui.
name.Text=data.DisplayName end if ui.distance.Text~=data.DistanceText then ui.
distance.Text=data.DistanceText end if ui.weapon.Text~=data.Weapon then ui.
weapon.Text=data.Weapon end local cardVisible=not stacked and(config.ShowName or
config.ShowWeapon or config.ShowDistance or config.HealthStyle=='Horizontal'or#
data.ExtraMetadata>0)ui.card.Visible=cardVisible if cardVisible then local cw=
math.clamp(w+16,180,340)local hasBar=config.HealthStyle=='Horizontal'local extra
=data.ExtraMetadata local ch=(hasBar and 78 or 60)+#extra*18 ui.card.Position=
UDim2.fromOffset(w/2,h+4)ui.card.Size=UDim2.fromOffset(cw,ch)ui.cardName.Visible
=config.ShowName ui.username.Visible=config.ShowName and data.Username~=''ui.
cardWeapon.Visible=config.ShowWeapon ui.cardDistance.Visible=config.ShowDistance
local leftWidth=math.floor((cw-24)*0.57)local rightWidth=cw-24-leftWidth ui.
cardName.Position,ui.cardName.Size=UDim2.fromOffset(12,7),UDim2.fromOffset(
leftWidth,21)ui.username.Position,ui.username.Size=UDim2.fromOffset(12,27),UDim2
.fromOffset(leftWidth,17)ui.cardWeapon.Position,ui.cardWeapon.Size=UDim2.
fromOffset(12+leftWidth,7),UDim2.fromOffset(rightWidth,20)ui.cardDistance.
Position,ui.cardDistance.Size=UDim2.fromOffset(12+leftWidth,27),UDim2.
fromOffset(rightWidth,17)if ui.cardName.Text~=data.DisplayName then ui.cardName.
Text=data.DisplayName end local handle=data.Username==''and''or('@'..data.
Username)if ui.username.Text~=handle then ui.username.Text=handle end if ui.
cardWeapon.Text~=data.Weapon then ui.cardWeapon.Text=data.Weapon end if ui.
cardDistance.Text~=data.DistanceText then ui.cardDistance.Text=data.DistanceText
end for i,row in ipairs(extra)do local pair=ui.extraRows[i]if not pair then pair
={label=label(ui.card,'MetadataLabel'..i,12,Enum.TextXAlignment.Left,false),
value=label(ui.card,'MetadataValue'..i,12,Enum.TextXAlignment.Right,false)}ui.
extraRows[i]=pair end local rowY=44+(i-1)*18 pair.label.Visible,pair.value.
Visible=true,true pair.label.Position,pair.label.Size=UDim2.fromOffset(12,rowY),
UDim2.fromOffset(leftWidth,18)pair.value.Position,pair.value.Size=UDim2.
fromOffset(12+leftWidth,rowY),UDim2.fromOffset(rightWidth,18)pair.label.Text,
pair.value.Text=row.Label,row.Value pair.label.TextColor3,pair.value.TextColor3=
ui.username.TextColor3,ui.cardWeapon.TextColor3 end for i=#extra+1,#ui.extraRows
do ui.extraRows[i].label.Visible,ui.extraRows[i].value.Visible=false,false end
ui.bar.Visible=hasBar if hasBar then ui.bar.BackgroundColor3=config.
LowHealthColor ui.bar.Position,ui.bar.Size=UDim2.fromOffset(12,ch-17),UDim2.
fromOffset(cw-24,8)ui.barFill.Size=UDim2.fromScale(ratio,1)ui.barFill.
BackgroundColor3=healthColor end end end return Components end)()local Renderer=
(function()local Renderer={}Renderer.__index=Renderer local function finite(n)
return type(n)=='number'and n==n and math.abs(n)<math.huge end local function 
applyMetadata(record,patch)assert(type(patch)=='table',
'metadata must be a table')for key,value in pairs(patch)do if key=='DisplayName'
or key=='Username'or key=='Weapon'then assert(type(value)=='string',key..
' must be a string')elseif key=='Focused'or key=='Enabled'then assert(type(value
)=='boolean',key..' must be a boolean')elseif key=='ExtraMetadata'then assert(
type(value)=='table'and#value<=6,
'ExtraMetadata must be an array of up to 6 rows')for _,row in ipairs(value)do
assert(type(row)=='table'and type(row.Label)=='string'and type(row.Value)==
'string','each metadata row requires string Label and Value')end elseif key==
'Health'or key=='MaxHealth'then assert(value==false or(finite(value)and value>=0
),key..' must be a nonnegative number or false')else error(
'unknown metadata field: '..tostring(key),3)end end for key,value in pairs(patch
)do if key=='ExtraMetadata'then local rows={}for _,row in ipairs(value)do table.
insert(rows,{Label=row.Label,Value=row.Value})end record.metadata[key]=rows else
record.metadata[key]=value end end record.dirty=true end local function 
focusConfig(config)local focused=table.clone(config)if config.FocusLayout==
'Card'then focused.LabelStyle='Card'if config.HealthStyle~='None'then focused.
HealthStyle='Horizontal'end end return focused end function Renderer.new(gui,
config,geometry,components,themes)return setmetatable({gui=gui,config=config,
focusedConfig=focusConfig(config),geometry=geometry,components=components,themes
=themes,records={},elapsed=0,stepAge=0},Renderer)end function Renderer:Add(model
,metadata)assert(typeof(model)=='Instance'and(model:IsA('Model')or model:IsA(
'BasePart')),'target must be a Model or BasePart')assert(not self.records[model]
,'target already added')local record={metadata={DisplayName=model.Name,Username=
'',Weapon='',Focused=false,Enabled=true,Health=false,MaxHealth=false,
ExtraMetadata={}},dirty=true,boundsAge=math.huge}applyMetadata(record,metadata
or{})local billboard=Instance.new('BillboardGui')billboard.Name='ApolloESP_'..
model.Name billboard.AlwaysOnTop=self.config.AlwaysOnTop billboard.
LightInfluence=0 billboard.Enabled=false billboard.Parent=self.gui record.
billboard=billboard record.ui=self.components.new(billboard,self.config,self.
themes)self.records[model]=record record.destroying=model.Destroying:Connect(
function()self:Remove(model)end)return model end function Renderer:Update(model,
patch)local record=assert(self.records[model],'target is not registered')
applyMetadata(record,patch)end function Renderer:Remove(model)local record=self.
records[model]if not record then return end self.records[model]=nil if record.
destroying then record.destroying:Disconnect()end if record.attachment then
record.attachment:Destroy()end record.billboard:Destroy()end function Renderer:
Configure(config)self.config=config self.focusedConfig=focusConfig(config)for _,
record in pairs(self.records)do record.billboard.AlwaysOnTop=config.AlwaysOnTop
self.components.configure(record.ui,config,self.themes)record.dirty=true end end
local function hide(record)if record.billboard.Enabled then record.billboard.
Enabled=false end record.wasVisible=false end function Renderer:Step(dt,camera)
self.elapsed+=dt self.stepAge+=dt if self.elapsed<self.config.UpdateInterval
then return end local elapsed=self.stepAge self.elapsed%=self.config.
UpdateInterval self.stepAge=0 if not camera then for _,record in pairs(self.
records)do hide(record)end return end local cameraPosition=camera.CFrame.
Position local config=self.config for model,record in pairs(self.records)do
local meta=record.metadata if not meta.Enabled or not model:IsDescendantOf(
workspace)then hide(record)continue end local isPart=model:IsA('BasePart')local
pivot=isPart and model.CFrame or model:GetPivot()local distance=(pivot.Position-
cameraPosition).Magnitude if distance>config.MaxDistance then hide(record)
continue end record.boundsAge+=elapsed if isPart then record.localBounds=CFrame.
identity record.boundsSize=model.Size record.anchor=model elseif record.
boundsAge>=config.BoundsInterval or not record.localBounds then if not model:
FindFirstChildWhichIsA('BasePart',true)then record.localBounds=nil hide(record)
continue end local bounds,size=model:GetBoundingBox()record.localBounds=pivot:
ToObjectSpace(bounds)record.boundsSize=size record.humanoid=model:
FindFirstChildOfClass('Humanoid')record.boundsAge=0 end if not isPart then local
anchor=record.anchor if not anchor or not anchor:IsDescendantOf(model)then
record.anchor=model.PrimaryPart or model:FindFirstChildWhichIsA('BasePart',true)
end end local anchor=record.anchor if not anchor then hide(record)continue end
if not record.attachment or record.attachment.Parent~=anchor then if record.
attachment then record.attachment:Destroy()end record.attachment=Instance.new(
'Attachment')record.attachment.Name='ApolloESP_Anchor'record.attachment.Parent=
anchor record.billboard.Adornee=record.attachment record.dirty=true end local
bounds=pivot*record.localBounds local localCenter=anchor.CFrame:
PointToObjectSpace(bounds.Position)if record.attachment.Position~=localCenter
then record.attachment.Position=localCenter end local x,y,w,h,centerX,centerY=
self.geometry.project(camera,bounds,record.boundsSize)if not x then hide(record)
continue end local humanoid=record.humanoid local maxHealth=meta.MaxHealth~=
false and meta.MaxHealth or(humanoid and humanoid.MaxHealth or 100)local health=
meta.Health~=false and meta.Health or(humanoid and humanoid.Health or maxHealth)
local ratio=maxHealth>0 and math.clamp(health/maxHealth,0,1)or 0 local
distanceText if config.DistanceUnit=='Meters'then distanceText=tostring(math.
floor(distance/config.StudsPerMeter+0.5))..'m'else distanceText=tostring(math.
floor(distance+0.5))..' studs'end local padX=math.max(100,config.HealthWidth+
config.HealthGap+8)local padTop=(config.TextSize+5)*3+8 local padBottom=math.
max(config.TextSize+10,84+#meta.ExtraMetadata*18)local halfW=math.ceil(math.max(
centerX-x,x+w-centerX)+padX)local halfH=math.ceil(math.max(centerY-y+padTop,y+h-
centerY+padBottom))local canvasW,canvasH=halfW*2,halfH*2 local rootX,rootY=math.
round(x-centerX+halfW),math.round(y-centerY+halfH)if record.canvasW~=canvasW or
record.canvasH~=canvasH then record.billboard.Size=UDim2.fromOffset(canvasW,
canvasH)record.canvasW,record.canvasH=canvasW,canvasH end local changed=record.
dirty or not record.wasVisible or record.w~=w or record.h~=h or record.ratio~=
ratio or record.distanceText~=distanceText if changed then local layoutConfig=
meta.Focused and self.focusedConfig or config self.components.layout(record.ui,
rootX,rootY,w,h,layoutConfig,{DisplayName=meta.DisplayName,Username=meta.
Username,Weapon=meta.Weapon~=''and meta.Weapon or config.EmptyWeaponText,Focused
=meta.Focused,HealthRatio=ratio,DistanceText=distanceText,ExtraMetadata=meta.
ExtraMetadata})record.w,record.h,record.ratio,record.distanceText=w,h,ratio,
distanceText record.dirty=false elseif record.x~=rootX or record.y~=rootY then
record.ui.root.Position=UDim2.fromOffset(rootX,rootY)end record.x,record.y=rootX
,rootY record.ui.root.Visible=true record.billboard.Enabled=true record.
wasVisible=true end end function Renderer:Destroy()local models={}for model in
pairs(self.records)do table.insert(models,model)end for _,model in ipairs(models
)do self:Remove(model)end end return Renderer end)()local ESP=(function()return
function(Geometry,Components,Renderer,CardThemes)local Players=game:GetService(
'Players')local RunService=game:GetService('RunService')local ESP={}ESP.Version=
'2.0.0'ESP.CardStyles=table.freeze({'Default','Cobalt','Ember','Amethyst',
'Frost','Rose','Mono','Crimson'})local defaults={BoxStyle='Corners',LabelStyle=
'Stacked',HealthStyle='Vertical',CardStyle='Default',FocusLayout='Card',Color=
Color3.fromRGB(255,150,75),FocusColor=Color3.fromRGB(255,170,90),GuideColor=
Color3.fromRGB(210,210,215),LowHealthColor=Color3.fromRGB(230,65,65),
HighHealthColor=Color3.fromRGB(75,210,100),Thickness=3,Radius=22,CornerLength=43
,TextSize=13,HealthWidth=4,HealthGap=7,ShowName=true,ShowDistance=true,
ShowWeapon=true,ShowFocusLabel=false,FocusText='FOCUSED',AlwaysOnTop=true,
DistanceUnit='Meters',StudsPerMeter=3.57,MaxDistance=1500,UpdateInterval=1/60,
BoundsInterval=0.25,EmptyWeaponText='None'}local choices={BoxStyle={Corners=true
,Box=true,None=true},LabelStyle={Stacked=true,Card=true},HealthStyle={Vertical=
true,Horizontal=true,None=true},FocusLayout={Card=true,Same=true},DistanceUnit={
Meters=true,Studs=true}}local ranges={Thickness={1,12},Radius={0,80},
CornerLength={4,150},TextSize={9,32},HealthWidth={1,20},HealthGap={0,40},
StudsPerMeter={0.01,1000},MaxDistance={1,100000},UpdateInterval={1/240,2},
BoundsInterval={0.05,10}}local function configure(base,patch)assert(type(patch)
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
'PlayerGui')end local gui=Instance.new('Folder')gui.Name='ApolloESP'gui.Parent=
parent local renderer=Renderer.new(gui,config,Geometry,Components,CardThemes)
local instance={}local destroyed=false local function alive()assert(not
destroyed,'ESP instance has been destroyed')end local connection=RunService.
RenderStepped:Connect(function(dt)renderer:Step(dt,workspace.CurrentCamera)end)
function instance:Add(model,metadata)alive()return renderer:Add(model,metadata)
end function instance:Update(model,patch)alive()renderer:Update(model,patch)end
function instance:SetFocused(model,focused)alive()renderer:Update(model,{Focused
=focused})end function instance:Remove(model)alive()renderer:Remove(model)end
function instance:Configure(patch)alive()config=configure(config,patch)renderer:
Configure(config)end function instance:Destroy()if destroyed then return end
destroyed=true connection:Disconnect()renderer:Destroy()gui:Destroy()end return
instance end return ESP end end)()return ESP(Geometry,Components,Renderer,
CardThemes)
