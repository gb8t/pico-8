pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
--main

lines={}
balls={}

camx=0
camy=0

function
line_closest(l,p)
	local a=l.a
	local b=l.b
	local c=b-a
	local dot=(p-a)*c:norm()
	local ang=atan2(c.x,c.y)
	dot=mid(0,dot,c:len())
	return v2(
		a.x+cos(ang)*dot,
		a.y+sin(ang)*dot)
end

function
collide_ball(b1,b2)
	local dir=b2.pos-b1.pos
	local dist=dir:len()
	if(dist>b1.rad+b2.rad)then
		return false
	end
	dir=dir:norm()
	local corr=
		(b1.rad+b2.rad-dist)/2
	b1.pos-=dir*corr
	b2.pos+=dir*corr
	
	local s1=b1.spd*dir
	local s2=b2.spd*dir
	local m1=b1.mass
	local m2=b2.mass
	local e=(b1.rest+b2.rest)/2
	local spd1=
		(s1*m1+s2*m2-m2*(s1-s2)*e)/
		(m1+m2)
	b1.spd+=dir*(spd1-s1)
	local spd2=
		(s1*m1+s2*m2-m1*(s2-s1)*e)/
		(m1+m2)
	b2.spd+=dir*(spd2-s2)
end

function
_init()
	--[[
	for i=0,5 do
		add(lines,{
			a=v2(rnd(128),rnd(128)),
			b=v2(rnd(128),rnd(128)),
		})
	end
	--]]
	
	---[[
	local n=20
	for i=0,n do
		local j=i+1
		local a1=(360/n*i)/360
		local a2=(360/n*j)/360
		local rad=40
		local x=64
		local y=64
		add(lines,{
			a=v2(
				x+cos(a1)*rad,
				y+sin(a1)*rad),
			b=v2(
				x+cos(a2)*rad,
				y+sin(a2)*rad),
		})
	end
	--]]
end

function
_update60()
	camx=0
	camy=0
	
 if(btnp(🅾️))then
		local bal=add(balls,{
			pos=v2(64,64),
			spd=v2(0,0),
			rad=4,
			rest=.8,
			drag=.999,
			mass=1,
			gold=rnd()>.9,
		})
	end
	
	for bal in all(balls) do
		bal.spd+=v2(0,.1)
		bal.spd*=bal.drag
		bal.pos+=bal.spd
		
		local mx=mid(
			bal.rad,
			bal.pos.x,
			127-bal.rad)
		if(bal.pos.x~=mx)then
			bal.pos.x=mx
			bal.spd.x*=-bal.rest
		end
		local my=mid(
			bal.rad,
			bal.pos.y,
			127-bal.rad)
		if(bal.pos.y~=my)then
			bal.pos.y=my
			bal.spd.y*=-bal.rest
		end
		
		for bal2 in all(balls) do
			if(bal~=bal2)then
				collide_ball(bal,bal2)
			end
		end
		
		local close=nil
		local mdist=1000
		for l in all(lines) do
			local c=line_closest(
				l,bal.pos)
			local dir=c-bal.pos
			local dist=dir:len()
			if(dist<mdist)then
				mdist=dist
				close=c
			end
		end
		if(mdist<bal.rad)then
			local dir=bal.pos-close
			dir=dir:norm()
			bal.pos+=dir*(bal.rad-mdist)
		 local v=bal.spd*dir
		 local vnew=abs(v)*bal.rest
		 bal.spd+=dir*(vnew-v)
		end
		
		camx+=bal.pos.x
		camy+=bal.pos.y
	end
	
	if(#balls>0)then
		camx\=#balls
		camy\=#balls
	else
		camx=64
		camy=64
	end
end

_camx=64
_camy=64
function
_draw()
	cls()
	
	_camx=flr(lerp(_camx,camx,.2))
	_camy=flr(lerp(_camy,camy,.2))
	camera(
		_camx-64,
		_camy-64)
	
	for bal in all(balls) do
		local x=bal.pos.x
		local y=bal.pos.y
		if(bal.gold)then
			pal(1,4)
			pal(6,10)
			pal(13,9)
		end
		circfill(x,y,bal.rad,1)
		ovalfill(
			x-bal.rad+1,y-bal.rad+1,
			x+bal.rad-1,y,
			6)
		circ(x,y,bal.rad,13)
		circfill(
			x-bal.rad\3,
			y-bal.rad\3,
			bal.rad\3,7)
		pal()
	end
		
	for l in all(lines) do
		local a=l.a
		local b=l.b
		line(
			a.x,a.y,
			b.x,b.y,
			7)
		pset(a.x,a.y,8)
		pset(b.x,b.y,8)
		
		--[[
		for bal in all(balls) do
			local c=line_closest(
				l,bal.pos)
			circ(c.x,c.y,bal.rad,8)
			line(
				bal.pos.x,
				bal.pos.y,
				c.x,
				c.y,
				8)
		end
		--]]
	end
	
	camera()
end
-->8
--vector

_v2={}
_v2.__index=_v2

function
v2(x,y)
	v={x=x,y=y}
	setmetatable(v,_v2)
	return v
end

function
_v2.__add(a,b)
	return v2(
		a.x+b.x,
		a.y+b.y)
end

function
_v2.__sub(a,b)
	return v2(
		a.x-b.x,
		a.y-b.y)
end

function
_v2.__mul(a,b)
	if(type(b)=="number")then
		return v2(
			a.x*b,
			a.y*b)
	end
	return (a.x*b.x)+(a.y*b.y)
end

function
_v2:len()
	local a=self
	return sqrt(a.x^2+a.y^2)
end

function
_v2:norm()
	local a=self
	local len=a:len()
	if(len==0) return v2(0,0)
	return a*(1/len)
end
-->8
--util

function
lerp(a,b,t)
	return a+t*(b-a)
end
__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00077000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00077000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__sfx__
000100001a7201a7201f7201010010100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
