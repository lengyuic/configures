local M={}
local function chars(s)
 local a={}
 for _,c in utf8.codes(s) do a[#a+1]=utf8.char(c) end
 return a
end
local function chinese(n,money)
 local d=chars(money and '零壹貳參肆伍陸柒捌玖' or '零一二三四五六七八九')
 local u=money and {'','拾','佰','仟'} or {'','十','百','千'}
 local group={'','萬','億','兆'}
 local s,f=n:match('^(%d+)%.?(%d*)$')
 if not s or #s>16 or (money and #f>2) then return end
 local out,zero,active='',false,false
 for i=1,#s do
  local p=#s-i
  local v=tonumber(s:sub(i,i))
  if v==0 then zero=out~=''
  else
   if zero then out=out..'零' end
   zero=false
   active=true
   if money or v~=1 or p%4~=1 or out~='' then out=out..d[v+1] end
   out=out..u[p%4+1]
  end
  if p%4==0 and active then out=out..group[p//4+1];active=false end
 end
 if out=='' then out='零' end
 if money then
  local a,b=tonumber((f..'00'):sub(1,1)),tonumber((f..'00'):sub(2,2))
  out=out..'元'
  if a+b==0 then return out..'整' end
  if a>0 then out=out..d[a+1]..'角' elseif out~='零元' then out=out..'零' end
  if b>0 then out=out..d[b+1]..'分' end
 elseif f~='' then out=out..'點'..f:gsub('%d',function(v)return d[tonumber(v)+1] end) end
 return out
end

-- Parse arithmetic only. Never evaluate input as Lua.
local function calc(s)
 local i=1
 local prec={['+']=1,['-']=1,['*']=2,['/']=2,['%']=2,['^']=4}
 local function expr(level)
  local x,c=nil,s:sub(i,i)
  if c=='(' then i=i+1;x=expr(1);assert(s:sub(i,i)==')');i=i+1
  elseif c=='-' or c=='+' then i=i+1;x=expr(3)*(c=='-' and -1 or 1)
  else
   local n=s:sub(i):match('^%d*%.?%d+')
   x=assert(tonumber(n))+0.0;i=i+#n
  end
  while true do
   local op=s:sub(i,i)
   local p=prec[op]
   if not p or p<level then return x end
   i=i+1
   local y=expr(op=='^' and p or p+1)
   if op=='+' then x=x+y elseif op=='-' then x=x-y elseif op=='*' then x=x*y
   elseif op=='/' then x=x/y elseif op=='%' then x=x%y else x=x^y end
   assert(math.abs(x)<math.huge)
  end
 end
 local x=expr(1);assert(i>#s)
 return string.format('%.15g',x)
end
function M.init(env)
 env.db=ReverseDb('lua/lunar.db')
end
function M.func(input,seg,env)
 if seg.start~=0 then return end
 local function add(s,label)
  if not s or s=='' then return end
  local c=Candidate('local_tool',seg.start,seg._end,s,label or '')
  c.quality=100
  yield(c)
 end
 local function lunar(date)
  local a,b,c,d=env.db:lookup(date):match('^([^-]+)%-([^-]+)%-([^-]+)%-([^-]+)')
  if a then add((a..'年'..b..c):gsub('龙','龍'):gsub('马','馬'):gsub('鸡','雞'):gsub('猪','豬'):gsub('闰','閏'):gsub('腊','臘'),'農曆') end
 end
 if input=='vsx' or input=='vjt' then
  for _,v in ipairs(chars(input=='vsx' and '±×÷≈≠≤≥∞√π∑∫∂∇∈∉∩∪⊂⊃' or '←→↑↓↔↕↖↗↘↙⇒⇐⇔➜')) do add(v) end
 elseif input=='rq' then add(os.date('%Y-%m-%d'));add(os.date('%Y年%m月%d日'))
 elseif input=='sj' then add(os.date('%H:%M:%S'));add(os.date('%H:%M'))
 elseif input=='xq' then add('星期'..chars('日一二三四五六')[os.date('*t').wday])
 elseif input=='nl' then lunar(os.date('%Y%m%d'))
 elseif input=='uuid' then
  local file=io.open('/dev/urandom','rb')
  if file then
   local bytes=file:read(16);file:close()
   local i=0
   add(('xxxxxxxx-xxxx-4xxx-yxxx-xxxxxxxxxxxx'):gsub('[xy]',function(c)
    i=i+1;local n=bytes:byte((i+1)//2)
    n=i%2==1 and n//16 or n%16
    return ('%x'):format(c=='y' and 8+n%4 or n)
   end),'UUID')
  end
 elseif input:match('^U%x+$') and #input<=7 then
  local n=tonumber(input:sub(2),16)
  if n>=32 and n<=0x10ffff and (n<0xd800 or n>0xdfff) and (n<127 or n>159) then add(utf8.char(n),'Unicode') end
 elseif input:match('^u[a-z]+$') then
  local r=require('local_parts')[input:sub(2)]
  if r then for _,c in utf8.codes(r) do add(utf8.char(c),'拆字') end end
 elseif input:match('^v[%d.+*/%%^()%-]+$') and #input<=100 then
  local s=input:sub(2)
  if s:match('^%d+%.?%d*$') then
   if #s==8 and s:match('^%d+$') then
    local y,m,d=tonumber(s:sub(1,4)),tonumber(s:sub(5,6)),tonumber(s:sub(7))
    if y>=1900 and y<=2100 and os.date('%Y%m%d',os.time{year=y,month=m,day=d})==s then
     add(('%d年%d月%d日'):format(y,m,d));lunar(s)
    end
   end
   add(chinese(s,false),'數字');add(chinese(s,true),'金額')
  else
   local ok,value=pcall(calc,s)
   if ok then add(value,'計算') end
  end
 end
end
return M
