pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
point={}
stick={}

function
_init()
	for i=0,3 do
		p=add(point,{
			x=64+i%2*16,
			y=64+i\2*16,
		})
		local a=rnd()
		p.px=p.x+cos(a)*5
		p.py=p.y+sin(a)*5
	end
	
	add(stick,{
		p1=point[1],
		p2=point[2],
		len=8,
	})
	add(stick,{
		p1=point[1],
		p2=point[3],
		len=8,
	})
	add(stick,{
		p1=point[3],
		p2=point[4],
		len=8,
	})
	add(stick,{
		p1=point[2],
		p2=point[4],
		len=8,
	})
	add(stick,{
		p1=point[1],
		p2=point[4],
		len=sqrt(64+64),
	})
end

function
constrain_point(p)
	local dx=(p.x-p.px)*.99
	local dy=(p.y-p.py)*.99
	local x=mid(0,p.x,128-1)
	if(x~=p.x)then
		p.x=x
		p.px=x+dx*.8
	end
	local y=mid(0,p.y,128-1)
	if(y~=p.y)then
		p.y=y
		p.py=y+dy*.8
	end
end

function
_update60()
	---[[
	for i,p in pairs(point) do
		local dx=(p.x-p.px)*.99
		local dy=(p.y-p.py)*.99
		p.px=p.x
		p.py=p.y
		p.x+=dx
		p.y+=dy
		p.y+=.1
		
		constrain_point(p)
	end
	--]]
	
	for i,s in pairs(stick) do
		local p1=s.p1
		local p2=s.p2
		for j=0,10 do
			local a=atan2(
				p1.x-p2.x,
				p1.y-p2.y)
			local mx=(p1.x+p2.x)/2
			local my=(p1.y+p2.y)/2
			p1.x=mx+cos(a)*s.len
			p1.y=my+sin(a)*s.len
			p2.x=mx-cos(a)*s.len
			p2.y=my-sin(a)*s.len
			constrain_point(p1)
			constrain_point(p2)
		end
	end
end

function
_draw()
	cls()
	
	for i,p in pairs(point) do
		//circ(p.x,p.y,2,8)
	end
	
	line(7)
	for i,s in pairs(stick) do
		line(
			s.p1.x,s.p1.y,
			s.p2.x,s.p2.y)
	end
end
-->8
--util

function
lerp(x,y,t)
	t=mid(0,t,1)
	return x+t*(y-x)
end

function
smooth(a,b,t)
  t=t*t*t*(t*(t*6-15)+10)
  return a+(b-a)*t
end

function
rrnd(x,y)
	return x+rnd(y-x)
end

function
noise(r,x)
	v0=r[flr(x)]
	v1=r[ceil(x)]
	t=x-flr(x)
	return
		smooth(v0,v1,t)
end

function
dir(x0,y0,x1,y1)
	x1=x1 or 0
	y1=y1 or 0
	return atan2(x1-x0,y1-y0)
end

function
dist(x0,y0,x1,y1)
	x1=x1 or 0
	y1=y1 or 0
	return
		sqrt((x1-x0)^2+(y1-y0)^2)
end

function
side(x0,y0,x1,y1,x,y)
	a=(x1-x0)*(y-y0)-
		 (y1-y0)*(x-x0)
	return (a>0)
end
__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00077000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00077000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
