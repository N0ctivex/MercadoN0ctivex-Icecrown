-- MercadoN0ctivex | Cliente 3.3.5a | GPL v2
local core=CreateFrame("Frame")
local db,market,scope,job,atAH
local seeded,sending,nextAuto=false,false,0
local function initialPrices()
 local base=MercadoN0ctivexBase
 MercadoN0ctivexBase=nil
 if not base or GetRealmName():lower()~="icecrown" then return end
 local data=base[UnitFactionGroup("player")]
 if not data or (scope.last or 0)>=data.t then return end
 local rows={}
 for id,total,stack,n in data.rows:gmatch("(%d+) (%d+) (%d+) (%d+)") do
  local amount,q,count=tonumber(total),tonumber(stack),tonumber(n)
  local r={n=count,t=data.t}
  if q>0 then r.min=amount/q r.total=amount r.stack=q end
  rows[tonumber(id)]=r
 end
 -- La base se vuelve a leer desde el addon, sin duplicarla en SavedVariables.
 if next(rows) then
  scope={last=data.t,data=rows}
  market=rows
  seeded=true
 end
end
local items,ids,hits={}, {}, {}
local spanish=GetLocale():sub(1,2)=="es"
local accents={["á"]="a",["é"]="e",["í"]="i",["ó"]="o",["ú"]="u",["ü"]="u",["ñ"]="n",
 ["Á"]="a",["É"]="e",["Í"]="i",["Ó"]="o",["Ú"]="u",["Ü"]="u",["Ñ"]="n"}
local function norm(s)
 return (s:lower():gsub("\195.",accents):gsub("^%s+",""):gsub("%s+$",""))
end
local function add(id,q,en,es)
 if items[id] then return end
 ids[#ids+1]=id
 items[id]={name=spanish and es~="" and es or en, sort=norm(spanish and es~="" and es or en),key=norm(en.." "..es),q=q}
end
local function money(n)
 if not n then return "|cff909aa7Sin precio|r" end
 local c=math.max(1,math.floor(n+0.5))
 local g,s=math.floor(c/10000),math.floor(c/100)%100
 return (g>0 and ("|cffffd267"..g.."o|r ") or "")..
 ((s>0 or g>0) and ("|cffdce5ed"..s.."p|r ") or "").."|cffe79a65"..(c%100).."c|r"
end
local function age(t)
 local d=math.max(0,time()-t)
 if d<60 then return "ahora" end
 if d<3600 then return math.floor(d/60).." min" end
 if d<86400 then return math.floor(d/3600).." h" end
 return "|cffff9550"..math.floor(d/86400).." d|r"
end
local function idOf(link) return link and tonumber(link:match("item:(%d+)")) end
local function tip(t)
 if not market or t.mnDone then return end
 local _,link=t:GetItem()
 local id=idOf(link)
 if not id then return end
 t.mnDone=true
 local r=market[id]
 t:AddDoubleLine("MercadoN0ctivex  •  unidad",money(r and r.min),1,.81,.36,1,1,1)
 if r and r.min then
  t:AddDoubleLine("Lote a ese precio  x"..r.stack,money(r.total),.74,.82,.88,1,1,1)
  t:AddDoubleLine("Ofertas con compra: "..r.n,age(r.t),.56,.82,.73,.56,.82,.73)
 elseif r then t:AddLine("Solo pujas  •  "..age(r.t),.7,.76,.82)
 else t:AddLine("Sin compra registrada en este mercado",.65,.7,.78) end
end
local function hook(t)
 if not t then return end
 t:HookScript("OnTooltipCleared",function(self) self.mnDone=nil end)
 t:HookScript("OnTooltipSetItem",tip)
end
local function size(f,w,h) f:SetWidth(w) f:SetHeight(h) end
local panel=CreateFrame("Frame","MercadoN0ctivexPanel",UIParent)
size(panel,816,528)
panel:SetScale(math.min(1,UIParent:GetWidth()/830,UIParent:GetHeight()/545))
panel:SetPoint("CENTER",UIParent,"CENTER",0,30)
panel:SetFrameStrata("DIALOG")
panel:SetClampedToScreen(true)
panel:SetMovable(true)
panel:EnableMouse(true)
panel:RegisterForDrag("LeftButton")
panel:SetScript("OnDragStart",function(s) s:StartMoving() end)
panel:SetScript("OnDragStop",function(s) s:StopMovingOrSizing() end)
panel:SetBackdrop({bgFile="Interface\\Buttons\\WHITE8X8",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",
 edgeSize=16,insets={left=4,right=4,top=4,bottom=4}})
panel:SetBackdropColor(.025,.055,.09,.98)
panel:SetBackdropBorderColor(.16,.32,.38,1)
panel:Hide()
tinsert(UISpecialFrames,"MercadoN0ctivexPanel")
local function label(parent,x,y,w,str,font,align)
 local f=parent:CreateFontString(nil,"OVERLAY",font or "GameFontHighlightSmall")
 f:SetPoint("TOPLEFT",parent,"TOPLEFT",x,-y)
 size(f,w,20)
 f:SetJustifyH(align or "LEFT")
 f:SetText(str)
 return f
end
local function rect(p,x,y,w,h,r,g,b,a,layer)
 local t=p:CreateTexture(nil,layer or "BACKGROUND")
 t:SetPoint("TOPLEFT",p,"TOPLEFT",x,-y)
 size(t,w,h)
 t:SetTexture(r,g,b,a or 1)
 return t
end
local gold="|cffffd283"
local mint="|cff5ce6cb"
local muted="|cff9ab0c4"
local function button(x,y,w,str,fn,h)
 local b=CreateFrame("Button",nil,panel)
 size(b,w,h or 26)
 b:SetPoint("TOPLEFT",panel,"TOPLEFT",x,-y)
 b.bg=rect(b,0,0,w,h or 26,.095,.16,.22)
 b.txt=label(b,0,((h or 26)-20)/2,w,str,"GameFontHighlightSmall","CENTER")
 local shine=rect(b,0,0,w,h or 26,.4,.88,.93,.17,"HIGHLIGHT")
 b:SetScript("OnClick",fn)
 return b
end
local function active(b,on)
 if on then b.bg:SetTexture(.045,.34,.33,1) else b.bg:SetTexture(.095,.16,.22,1) end
 b.txt:SetTextColor(on and .58 or .78,on and 1 or .84,on and .9 or .91)
end
local function icon(p,x,y,w,path)
 local t=p:CreateTexture(nil,"ARTWORK")
 size(t,w,w)
 t:SetPoint("TOPLEFT",p,"TOPLEFT",x,-y)
 t:SetTexCoord(.08,.92,.08,.92)
 t:SetTexture(path)
 return t
end
local coinPath="Interface\\Icons\\Spell_Nature_StarFall"
local unknown="Interface\\Icons\\INV_Misc_QuestionMark"
local function texture(id) return (GetItemIcon and GetItemIcon(id)) or unknown end
rect(panel,6,6,804,52,.065,.118,.17)
rect(panel,6,6,804,2,.22,.76,.68,1,"ARTWORK")
icon(panel,20,17,30,coinPath)
label(panel,61,21,230,"Mercado"..mint.."N0ctivex|r","GameFontHighlightLarge")
local realm=label(panel,295,21,298,"",nil,"RIGHT")
button(768,18,28,"X",function() panel:Hide() end)
rect(panel,18,71,321,30,.11,.23,.29)
rect(panel,19,72,319,28,.025,.052,.085,1,"BORDER")
local edit=CreateFrame("EditBox","MercadoN0ctivexBusqueda",panel)
edit:SetFontObject(GameFontHighlight)
size(edit,271,26)
edit:SetPoint("TOPLEFT",panel,"TOPLEFT",29,-73)
edit:SetAutoFocus(false)
edit:SetMaxLetters(120)
edit:SetScript("OnEscapePressed",function(s) s:ClearFocus() end)
edit:SetScript("OnEnterPressed",function(s) s:ClearFocus() end)
local placeholder=label(panel,29,76,270,muted.."Buscar por nombre en español, inglés o ID|r")
button(310,74,26,"x",function() edit:SetText("") edit:SetFocus() end,24)
local info=label(panel,20,496,773,"")
local function status(str) info:SetText(str) end
local progress=rect(panel,18,488,1,3,.25,.86,.72,1,"ARTWORK")
progress:Hide()
rect(panel,18,488,780,3,.12,.2,.26)
local pager=label(panel,92,451,386,"",nil,"CENTER")
local rows,page,delay={},1,nil
local mode,quality,order,ascending,selected=1,-1,"default",true,nil
local count=9
local tabs={}
local search,draw
local qualities={"Común","Poco común","Raro","Épico","Legendario","Artefacto","Reliquia"}
qualities[0]="Pobre"
local function tint(f,q)
 local c=ITEM_QUALITY_COLORS[q] or ITEM_QUALITY_COLORS[1]
 f:SetTextColor(c.r,c.g,c.b)
end
for i,title in ipairs({"Todos","Con precio","Favoritos"}) do
 local n=i
 tabs[i]=button(348+(i-1)*94,71,90,title,function() mode=n search() end,30)
end
local qualityButton=button(634,71,164,"Toda calidad",nil,30)
qualityButton:RegisterForClicks("LeftButtonUp","RightButtonUp")
qualityButton:SetScript("OnClick",function(_,key)
 quality=(key=="RightButton" or quality==7) and -1 or quality+1
 search()
end)
local function sortBy(k)
 if order==k then ascending=not ascending else order=k ascending=true end
 search()
end
local names=button(18,114,267,"Objeto",function() sortBy("name") end,24)
local prices=button(287,114,160,"Precio / unidad",function() sortBy("price") end,24)
local lots=button(449,114,104,"Lotes",function() sortBy("lots") end,24)
local empty=label(panel,25,254,520,"",nil,"CENTER")
local reset=button(211,287,150,"Ver todo",function()
 mode,quality,order,ascending=1,-1,"default",true
 edit:SetText("") search()
end)
-- Ficha del objeto seleccionado
rect(panel,565,114,233,361,.063,.11,.16)
rect(panel,565,114,233,2,.8,.61,.33,1,"ARTWORK")
local detailIcon=icon(panel,580,131,40,unknown)
local title=label(panel,630,124,156,"","GameFontHighlight")
title:SetHeight(53)
local subtitle=label(panel,580,180,205,"")
local favorite=button(580,209,203,"",function()
 if not selected then return end
 db.favorites[selected]=not db.favorites[selected] or nil
 if mode==3 then search() else draw() end
end)
label(panel,580,248,206,muted.."COMPRA DIRECTA / UNIDAD|r")
local unit=label(panel,580,270,209,"","GameFontHighlightLarge")
local stack=label(panel,580,301,208,"")
local total=label(panel,580,324,208,"","GameFontHighlight")
rect(panel,580,357,203,1,.16,.26,.32)
local updated=label(panel,580,368,205,"")
local guidance=label(panel,580,397,202,"")
guidance:SetHeight(65)
local function details()
 local v=items[selected]
 local r=market[selected]
 detailIcon:SetTexture(v and texture(selected) or coinPath)
 title:SetText(v and v.name or "Sin selección")
 tint(title,v and v.q or 1)
 subtitle:SetText(v and (muted.."ID "..selected.."   /   "..(qualities[v.q] or "Especial").."|r") or "")
 if v then
  favorite:Show()
  active(favorite,db.favorites[selected])
  favorite.txt:SetText(db.favorites[selected] and "Quitar de favoritos" or "+ Añadir a favoritos")
 else favorite:Hide() end
 unit:SetText(money(r and r.min))
 stack:SetText(r and r.min and (muted.."Lote más barato por unidad  x"..r.stack.."|r") or "")
 total:SetText(r and r.min and money(r.total) or "")
 updated:SetText(r and (mint..date("%d/%m  %H:%M",r.t).."|r    "..age(r.t)) or "Sin cotización")
 guidance:SetText(muted..(not v and "Busca un objeto o cambia los filtros." or
  (r and r.min and "El precio por unidad se redondea al cobre. Para comprar, paga el lote completo." or
  (r and "Solo hay pujas. No se registró un precio de compra directa." or
  "Escanea en la casa de subastas. Algunos objetos no se pueden vender."))).."|r")
end
local function hover(b)
 if not b.id then return end
 GameTooltip:SetOwner(b,"ANCHOR_LEFT")
 local _,link=GetItemInfo(b.id)
 if link then GameTooltip:SetHyperlink(link) else GameTooltip:SetText(items[b.id].name) end
 GameTooltip:AddLine("Clic: detalles   /   Clic derecho: favoritos",.55,.9,.8)
 GameTooltip:Show()
end
for i=1,count do
 local b=CreateFrame("Button",nil,panel)
 rows[i]=b
 size(b,535,32)
 b:SetPoint("TOPLEFT",panel,"TOPLEFT",18,-140-(i-1)*33)
 b.bg=rect(b,0,0,535,32,.06,.1,.15)
 b.mark=rect(b,0,0,3,32,.3,.92,.78,1,"BORDER")
 rect(b,0,0,535,32,.4,.9,.88,.1,"HIGHLIGHT")
 b.icon=icon(b,8,4,24,unknown)
 b.title=label(b,40,6,227,"","GameFontHighlight")
 b.price=label(b,269,6,148,"",nil,"RIGHT")
 b.lots=label(b,437,6,66,"",nil,"RIGHT")
 b.star=label(b,509,6,22,"","GameFontNormal","CENTER")
 b:RegisterForClicks("LeftButtonUp","RightButtonUp")
 b:SetScript("OnEnter",hover)
 b:SetScript("OnLeave",function() GameTooltip:Hide() end)
 b:SetScript("OnClick",function(s,key)
  selected=s.id
  edit:ClearFocus()
  if key=="RightButton" then
   db.favorites[selected]=not db.favorites[selected] or nil
   if mode==3 then search() return end
  end
  draw()
 end)
 b:Hide()
end
draw=function()
 local pages=math.max(1,math.ceil(#hits/count))
 page=math.max(1,math.min(page,pages))
 pager:SetText(#hits..(#hits==1 and " objeto" or " objetos").."     /     Página "..page.." de "..pages)
 empty:SetText(#hits==0 and (mode==3 and "Sin favoritos visibles. Usa el clic derecho sobre un objeto." or
 (mode==2 and "Sin precios para estos filtros. Revisa el último escaneo." or "No hay coincidencias. Prueba otro nombre o ID.")) or "")
 if #hits==0 then reset:Show() else reset:Hide() end
 for i,b in ipairs(rows) do
  local id=hits[(page-1)*count+i]
  b.id=id
  if id then
   local item,r=items[id],market[id]
   if selected==id then b.mark:Show() b.bg:SetTexture(.055,.225,.245,1)
   else b.mark:Hide() b.bg:SetTexture(.085,.145,.205,i%2==1 and .8 or .42) end
   tint(b.title,item.q)
   local display=item.name
   if #display>33 then display=display:sub(1,30):gsub("[\\194-\\244]$","").."..." end
   b.title:SetText(display)
   b.icon:SetTexture(texture(id))
   b.price:SetText(money(r and r.min))
   b.lots:SetText(r and r.n or "-")
   b.star:SetText(db.favorites[id] and gold.."*|r" or "")
   b:Show()
   if GameTooltip:IsOwned(b) then hover(b) end
  else
   if GameTooltip:IsOwned(b) then GameTooltip:Hide() end
   b:Hide()
  end
 end
 details()
end
local loaded=false
search=function()
 if not market or not loaded then return end
 delay=nil
 for i,b in ipairs(tabs) do active(b,i==mode) end
 qualityButton.txt:SetText(quality<0 and "Toda calidad  >" or qualities[quality].."  >")
 if quality>=0 then tint(qualityButton.txt,quality) else qualityButton.txt:SetTextColor(.8,.9,1) end
 local function arrow(k) return order==k and (ascending and "  (asc.)" or "  (desc.)") or "" end
 names.txt:SetText("Objeto"..arrow("name"))
 prices.txt:SetText("Precio / unidad"..arrow("price"))
 lots.txt:SetText("Lotes"..arrow("lots"))
 local s=norm(edit:GetText())
 local num=idOf(s) or tonumber(s)
 hits={}
 page=1
 local rest={}
 local function consider(id)
  local v,r=items[id],market[id]
  if not v or (quality>=0 and v.q~=quality) or (mode==3 and not db.favorites[id]) then return end
  if not num and s~="" and not v.key:find(s,1,true) then return end
  if r and r.min then hits[#hits+1]=id elseif mode~=2 then rest[#rest+1]=id end
 end
 if num then consider(num) else for _,id in ipairs(ids) do consider(id) end end
 if order=="price" or order=="lots" then
  local key=order=="price" and "min" or "n"
  table.sort(hits,function(a,b)
   local x,y=market[a][key],market[b][key]
   if x==y then return a<b end
   if ascending then return x<y end
   return x>y
  end)
 end
 for _,id in ipairs(rest) do hits[#hits+1]=id end
 if order=="name" then
  table.sort(hits,function(a,b)
   local x,y=items[a].sort,items[b].sort
   if x==y then return a<b end
   if ascending then return x<y end
   return x>y
  end)
 end
 selected=hits[1]
 draw()
end
edit:SetScript("OnTextChanged",function(s)
 if s:GetText()=="" then placeholder:Show() else placeholder:Hide() end
 delay=.18
end)
panel:SetScript("OnHide",function() edit:ClearFocus() end)
local function navigate(d)
 local target=math.max(1,math.min(page+d,math.max(1,math.ceil(#hits/count))))
 if target~=page then page=target selected=hits[(page-1)*count+1] draw() end
end
button(18,448,78,"<  Atrás",function() navigate(-1) end)
button(471,448,82,"Más  >",function() navigate(1) end)
panel:EnableMouseWheel(true)
panel:SetScript("OnMouseWheel",function(_,d) navigate(-d) end)
local function loadCatalog()
 if loaded then return end
 for id,q,en,es in MercadoN0ctivexCatalogo:gmatch("(%d+)\t(%d+)\t([^\t\n]+)\t([^\n]*)\n") do
  add(tonumber(id),tonumber(q),en,es)
 end
 MercadoN0ctivexCatalogo=nil
 for id,r in pairs(market) do add(id,r.q,r.name,"") end
 loaded=true
end
qualityButton:SetScript("OnEnter",function(b)
 GameTooltip:SetOwner(b,"ANCHOR_RIGHT")
 GameTooltip:SetText("Calidad del objeto")
 GameTooltip:AddLine("Clic: siguiente calidad. Clic derecho: todas.",1,1,1)
 GameTooltip:Show()
end)
qualityButton:SetScript("OnLeave",function() GameTooltip:Hide() end)
local function hint()
 if job then return end
 if seeded then
  status("Icecrown   /   Web Auctioneer   /   "..date("%d/%m/%Y %H:%M",scope.last).."     "..(db.manual and "Manual" or "Auto: consulta rápida tras 24 h"))
  return
 end
 status((atAH and "Pulsa Escanear y mantén abierta la subasta." or "Abre la casa de subastas para actualizar.")..
 (scope.last and "   Último escaneo: "..date("%d/%m %H:%M",scope.last) or "   Aún sin escaneos."))
end
panel:SetScript("OnShow",function() loadCatalog() search() hint() end)
local function toggle()
 if panel:IsShown() then panel:Hide() else panel:Show() end
end
-- Solo se sustituye la instantánea al terminar todas las páginas.
local scanButton
local function stop(msg)
 job=nil
 progress:Hide()
 active(scanButton,true)
 scanButton.txt:SetText("Escanear")
 status(msg)
 DEFAULT_CHAT_FRAME:AddMessage("|cffffcf65MercadoN0ctivex|r  "..msg)
end
local function start(paged)
 if job then stop("Escaneo cancelado. Se conservan los datos anteriores.") return end
 if not atAH then status("Habla con un subastador y deja su ventana abierta para escanear.") return end
 local _,fast=CanSendAuctionQuery()
 job={page=0,fast=not paged and fast,stage="ready",next=0,deadline=GetTime()+45,
  data={},seen=0,missing=0,unique=0,priced=0}
 scanButton.bg:SetTexture(.49,.18,.16,1)
 scanButton.txt:SetText("Cancelar")
 progress:SetWidth(2) progress:Show()
 status("Esperando permiso del servidor…")
end
scanButton=button(612,18,142,"Escanear",function() start(IsShiftKeyDown()) end)
active(scanButton,true)
scanButton:SetScript("OnEnter",function(b)
 GameTooltip:SetOwner(b,"ANCHOR_LEFT")
 GameTooltip:SetText(job and "Cancelar escaneo" or "Actualizar precios")
 GameTooltip:AddLine(job and "Los precios anteriores se conservarán." or "Mantén abierta la casa de subastas.",1,1,1)
 if not job then GameTooltip:AddLine("Mayús + clic para consultar por páginas.",.5,.92,.82) end
 GameTooltip:Show()
end)
scanButton:SetScript("OnLeave",function() GameTooltip:Hide() end)
local function fallback(j)
 if j.auto then stop("Consulta rápida no disponible. Se conservan los precios.") return end
 j.fast=false
 j.stage="ready"
 j.next=GetTime()+1
 j.deadline=j.next+45
 status("Consulta rápida no disponible. Iniciando lectura por páginas…")
end
local function finish(j)
 if j.unique==0 or j.missing>j.seen*.01 then
  stop("Lectura vacía o incompleta. Se conservan los precios. Reintenta con /mn paginas.")
  return
 end
 if j.auto and (j.unique<1000 or j.missing>0) then
  stop("Consulta rápida incompleta. Se conservan los precios.") return
 end
 seeded=false
 db.markets[GetRealmName().." / "..(UnitFactionGroup("player") or "Neutral")]=scope
 market=j.data
 scope.data=market
 scope.last=time()
 for id,r in pairs(market) do
  r.t=scope.last
  if loaded then add(id,r.q,r.name,"") end
 end
 stop(j.seen.." subastas leídas. "..j.priced.." objetos con precio."..(j.missing>0 and (" Sin identificar: "..j.missing) or ""))
 if panel:IsShown() then search() end
end
local function collect(j,i)
 local name,_,amount,q,_,_,_,_,buyout=GetAuctionItemInfo("list",i)
 local id=idOf(GetAuctionItemLink("list",i))
 if not id or not name or not amount or amount<1 then return false end
 local r=j.data[id]
 if not r then
  r={name=name,q=q or 1,n=0}
  j.data[id]=r
  j.unique=j.unique+1
 end
 if buyout and buyout>0 then
  local unit=buyout/amount
  r.n=r.n+1
  if not r.min then j.priced=j.priced+1 end
  if not r.min or unit<r.min or (unit==r.min and buyout<r.total) then
   r.min,r.total,r.stack=unit,buyout,amount
  end
 end
 j.seen=j.seen+1
 return true
end
local function step(j,now)
 if now>j.deadline then
  if j.fast and j.stage=="waiting" then fallback(j)
  else stop("Tiempo de espera agotado. Datos anteriores conservados. Prueba /mn paginas.") end
  return
 end
 if now<j.next then return end
 if j.stage=="ready" then
  local allowed,all=CanSendAuctionQuery()
  if not allowed then return end
  if not all and j.auto then fallback(j) return end
  if not all then j.fast=false end
  j.stage="waiting"
  j.deadline=now+45
  status(j.fast and "Consultando todas las subastas…" or ("Leyendo página "..(j.page+1).."…"))
  sending=true
  local ok=pcall(QueryAuctionItems,"",nil,nil,nil,nil,nil,j.page,false,nil,j.fast or false)
  sending=false
  if not ok then stop("Consulta no disponible. Se mantienen los precios.") end
 elseif j.stage=="received" then
  local batch,total=GetNumAuctionItems("list")
  if not batch or batch==0 then
   if j.fast then fallback(j) else stop("Respuesta vacía. Se conservan los datos anteriores.") end
   return
  end
  total=math.max(batch,total or 0)
  if j.fast and (batch<total or batch==50) then fallback(j) return end
  if not j.fast and batch>50 then stop("La respuesta cambió. Vuelve a iniciar el escaneo.") return end
  j.batch,j.total,j.index,j.tries=batch,total,1,0
  j.stage="reading"
  j.deadline=now+120
 elseif j.stage=="reading" then
  if GetNumAuctionItems("list")~=j.batch then stop("La consulta cambió. Escaneo cancelado.") return end
  for i=j.index,math.min(j.index+199,j.batch) do
   if not collect(j,i) then
    if j.tries<12 and j.missing<3 then j.tries=j.tries+1 j.next=now+.25 return end
    j.missing=j.missing+1
   end
   j.index=i+1
   j.tries=0
  end
  progress:SetWidth(math.min(780,math.max(2,780*j.seen/j.total)))
  status("Subastas: "..j.seen.." / "..j.total.."    •    Objetos con precio: "..j.priced)
  if j.index>j.batch then
   if j.fast or j.page*50+j.batch>=j.total then finish(j)
   elseif j.batch<50 then stop("Página incompleta. Se conservan los datos anteriores.")
   else
    j.page=j.page+1
    j.stage="ready"
    j.next=now+.35
    j.deadline=now+45
   end
  end
 end
end
local mini=CreateFrame("Button","MercadoN0ctivexMinimap",Minimap)
size(mini,32,32)
mini:SetFrameStrata("MEDIUM")
mini:SetFrameLevel(Minimap:GetFrameLevel()+8)
mini:RegisterForClicks("LeftButtonUp","RightButtonUp")
mini:RegisterForDrag("LeftButton")
mini:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")
local coin=mini:CreateTexture(nil,"ARTWORK")
size(coin,21,21)
coin:SetPoint("CENTER",mini,"CENTER",0,0)
coin:SetTexture(coinPath)
coin:SetTexCoord(.07,.93,.07,.93)
local rim=mini:CreateTexture(nil,"OVERLAY")
size(rim,54,54)
rim:SetPoint("TOPLEFT",mini,"TOPLEFT",0,0)
rim:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
rim:SetVertexColor(.46,1,.92)
local function place()
 mini:ClearAllPoints()
 mini:SetPoint("CENTER",Minimap,"CENTER",math.cos(db.angle)*(Minimap:GetWidth()/2+5),
 math.sin(db.angle)*(Minimap:GetHeight()/2+5))
end
mini:SetScript("OnDragStart",function(s)
 s:SetScript("OnUpdate",function()
  local x,y=GetCursorPosition()
  local scale=Minimap:GetEffectiveScale()
  local cx,cy=Minimap:GetCenter()
  db.angle=math.atan2(y/scale-cy,x/scale-cx)
  place()
 end)
end)
mini:SetScript("OnDragStop",function(s) s:SetScript("OnUpdate",nil) end)
mini:SetScript("OnClick",function(_,key)
 if key=="RightButton" then panel:Show() if not job then start(false) end else toggle() end
end)
mini:SetScript("OnEnter",function(s)
 GameTooltip:SetOwner(s,"ANCHOR_LEFT")
 GameTooltip:SetText("Mercado"..mint.."N0ctivex|r")
 if realm then GameTooltip:AddLine(realm:GetText(),.65,.75,.84) end
 if job then GameTooltip:AddLine(info:GetText(),.4,.94,.83) end
 GameTooltip:AddLine("Clic: buscar objetos   •   Arrastrar: mover",1,1,1)
 GameTooltip:AddLine("Clic derecho: escanear en la subasta",1,1,1)
 if scope and scope.last then GameTooltip:AddLine("Último escaneo: "..date("%d/%m %H:%M",scope.last),.6,.9,.8) end
 GameTooltip:Show()
end)
mini:SetScript("OnLeave",function() GameTooltip:Hide() end)
core:SetScript("OnUpdate",function(_,dt)
 if delay then
  delay=delay-dt
  if delay<=0 then delay=nil if panel:IsShown() then search() end end
 end
 if job then step(job,GetTime()) end
end)
core:SetScript("OnEvent",function(_,event)
 if event=="PLAYER_LOGIN" then
  MercadoN0ctivexDB=MercadoN0ctivexDB or _G["MercadoNorteDB"] or {angle=-2.45,markets={}}
  db=MercadoN0ctivexDB
  local key=GetRealmName().." / "..(UnitFactionGroup("player") or "Neutral")
  db.markets[key]=db.markets[key] or {data={}}
  scope=db.markets[key]
  market=scope.data
  initialPrices()
  realm:SetText(key)
  db.favorites=db.favorites or {}
  place()
  if hooksecurefunc then
   hooksecurefunc("QueryAuctionItems",function()
    if job and not sending then stop("Otra consulta activa. Se mantienen los precios.") end
   end)
  end
  hook(GameTooltip)
  hook(ItemRefTooltip)
  hook(ShoppingTooltip1)
  hook(ShoppingTooltip2)
  SLASH_MERCADON0CTIVEX1="/mn"
  SLASH_MERCADON0CTIVEX2="/n0x"
  SLASH_MERCADON0CTIVEX3="/mercadon0ctivex"
  SlashCmdList.MERCADON0CTIVEX=function(msg)
   if msg=="auto" then
    db.manual=not db.manual
    if db.manual and job and job.auto then stop("Actualización cancelada.") end
    hint()
    DEFAULT_CHAT_FRAME:AddMessage("MercadoN0ctivex: actualización rápida "..(db.manual and "desactivada" or "activada"))
    return
   end
   if msg=="" then toggle() return end
   panel:Show()
   if msg=="scan" or msg=="paginas" then start(msg=="paginas")
   else mode,quality=1,-1 edit:SetText(msg) edit:ClearFocus() search() end
  end
 elseif event=="AUCTION_HOUSE_SHOW" then
  atAH=true
  hint()
  if not job and not db.manual and GetRealmName():lower()=="icecrown" and time()>=nextAuto
    and time()-(scope.last or 0)>=86400 then
   local allowed,fast=CanSendAuctionQuery()
   if allowed and fast then
    start(false)
    job.auto=true
    job.next=GetTime()+2
    nextAuto=time()+3600
   end
  end
 elseif event=="AUCTION_HOUSE_CLOSED" then
  atAH=false
  if job then stop("Subasta cerrada. Se mantienen los datos anteriores.") else hint() end
 elseif event=="AUCTION_ITEM_LIST_UPDATE" and job and job.stage=="waiting" then
  job.stage="received"
  job.next=GetTime()+.2
 end
end)
for _,event in ipairs({"PLAYER_LOGIN","AUCTION_HOUSE_SHOW","AUCTION_HOUSE_CLOSED","AUCTION_ITEM_LIST_UPDATE"}) do
 core:RegisterEvent(event)
end
