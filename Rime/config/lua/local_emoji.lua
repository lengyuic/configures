local faces=require('local_faces')
local convert=Opencc('t2s.json')
return function(input)
 local count=0
 for c in input:iter() do
  yield(c)
  count=count+1
  if count<=3 and (c.type=="phrase" or c.type=="simplified") then
   local key=faces[c.text] and c.text or convert:convert(c.text)
   local e=faces[key]
   if e then
    count=4
    local n=0
    for item in e:gmatch('%S+') do
     if item~=key and item~=c.text then
      yield(Candidate('emoji',c.start,c._end,item,''))
      n=n+1;if n==2 then break end
     end
    end
   end
  end
 end
end
