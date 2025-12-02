pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
function
lerp(a,b,t)
	return a+t*(b-a)
end

function
tri(pt,col)
	local p1=pt[1]
	local p2=pt[2]
	local p3=pt[3]
	if(p3.y<p2.y)then
		p2=pt[3]
		p3=pt[2]
	end
	for y=p1.y,p2.y do
		local x0=lerp(
			p1.x,p2.x,
			(y-p1.y)/(p2.y-p1.y))
		local x1=lerp(
			p1.x,p3.x,
			(y-p1.y)/(p3.y-p1.y))
		line(x0,y,x1,y,col)
	end
	for y=p2.y,p3.y-1 do
		local x0=lerp(
			p2.x,p3.x,
			(y-p2.y)/(p3.y-p2.y))
		local x1=lerp(
			p1.x,p3.x,
			(y-p1.y)/(p3.y-p1.y))
		line(x0,y,x1,y,col)
	end
	for i,p in ipairs(pt) do
		--circfill(p.x,p.y,2,7)
		--print(i,p.x,p.y,7)
	end
end

local lx,ly=0,0
local lt=0

function
_update60()
	if(lt>0)then
		lt-=1
	else
		lx=rnd(4)-2
		ly=rnd(4)-2
		lt=rnd(10)
	end
end

function
draw_eye(x,y)
	local px=x+lx/4
	local py=y+ly/4
	circfill(x,y,9,14)
	circfill(x,y,8,15)
	circfill(px,py,7,7)
		
	local n=10
	for i=0,n do
		local a=(360/n*i)/360
		a+=t()/10
		line(
			x+cos(a)*8.5,
			y+sin(a)*8.5,
			px+cos(a)*7,
			py+sin(a)*7,
			8)
	end
		
	local px=x+lx
	local py=y+ly
	circfill(px,py,3,12)
	circfill(px,py,2,0)
	circ(px,py,2,1)
	pset(px-2,py-2,7)
end

function
_draw()
	cls()
	local h=40
	local w=24
	local top={x=64,y=64-h*.75}
	local a=t()/2
	local s=3
 a+=t()*60%s*1/s
	local pt={
		{
			x=top.x,
			y=top.y
		},
		{
			x=top.x+cos(a)*w,
			y=top.y+sin(a)*w*.75+h
		},
		{
			x=top.x+cos(a-1/s)*w,
			y=top.y+sin(a-1/s)*w*.75+h
		},
	}
	
	a=(a+.25)%1
	
	draw_eye(
		top.x,
		top.y+h*.75)
	
	local col=8
	if(a>.7) col=14
	if(a>.8) col=7
	if(a<.1) col=14
	tri(pt,col)
	
	if(a>.4 and a<.8)then
		draw_eye(
			top.x,
			top.y+h*.75)
	end
end
__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00077000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00077000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
