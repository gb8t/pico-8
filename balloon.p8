pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
rope={}
for i=0,5 do
	r=add(rope,{
		x=128/2,
		y=128/2,
	})
	r.px=r.x
	r.py=r.y
end

bal={x=128/2,y=128/2}
bal.px=bal.x
bal.py=bal.y

function
bind(a,b,mi,ma)
	local dst=dist(
		a.x,a.y,b.x,b.y)
	local dst2=mid(mi,dst,ma)
	if(dst~=dst2)then
		local rot=dir(
			a.x,a.y,b.x,b.y)
		a.x=b.x-cos(rot)*dst2
		a.y=b.y-sin(rot)*dst2
	end
end

function
_update60()
	local r=bal
	local dx=(r.x-r.px)*.9
	local dy=(r.y-r.py)*.9
	r.px=r.x
	r.py=r.y
	r.x+=dx
	r.y+=dy
	
	local x=mid(8,r.x,128-8)
	if(x!=r.x)then
		r.px=r.x
		r.x=x
	end
	local y=mid(8,r.y,128-8)
	if(y!=r.y)then
		r.py=r.y
		r.y=y
	end
	
	if(btn(➡️)) r.x+=.2
	if(btn(⬅️)) r.x-=.2
	if(btn(⬆️)) r.y-=.2
	if(btn(⬇️)) r.y+=.2
			
	local prev=nil
	for i,r in pairs(rope) do
		local dx=(r.x-r.px)*.9
		local dy=(r.y-r.py)*.9
		r.px=r.x
		r.py=r.y
		r.x+=dx
		r.y+=dy
		
		if(prev==nil)then
			bind(r,bal,0,0)
		else
			r.y+=.3
			bind(r,prev,0,8)
		end
		
		r.x=mid(0,r.x,128-1)
		r.y=mid(0,r.y,128-1)
		
		prev=r
	end
end

function
_draw()
	cls()
	
	local prev=nil
	for r in all(rope) do
		if(prev)	then
			line(prev.x,prev.y,r.x,r.y,7)
		end
		//circfill(r.x,r.y,1,8)
		prev=r
	end
	
	local a=dir(
		bal.x,bal.y,
		rope[2].x,
		rope[2].y)
	circfill(bal.x,bal.y,7,8)
	circfill(
		bal.x+cos(a)*4,
		bal.y+sin(a)*4,
		5,8)
	circfill(
		bal.x-3,bal.y-3,2,14)
end
-->8
function
dir(x0,y0,x1,y1)
	return atan2(x1-x0,y1-y0)
end

function
dist(x0,y0,x1,y1)
	return
		sqrt((x1-x0)^2+(y1-y0)^2)
end

__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00077000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00077000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
