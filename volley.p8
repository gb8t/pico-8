pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
objs={}

cam={}

hb={}

function
_init()
	poke(0x5f5c,-1)
	
	cam={
		x=0,y=0,
		fol={}
	}
	
	_char:new(0)
	
	_ball:new(64,64)
	
	for i,o in pairs(objs) do
		add(cam.fol,o)
	end
end

function
_update60()
	for i,o in pairs(objs) do
		if(o.update) o:update()
	end
	
	local tx,ty=0,0
	for f in all(cam.fol) do
		tx+=f.x
		ty+=f.y
		break
	end
	cam.x=lerp(cam.x,tx-64,.2)
	cam.y=lerp(cam.y,ty-64,.2)
	cam.x=mid(cam.x,0,256-128)
	cam.y=min(cam.y,0)
end

function
_draw()
	cls(12)
	
	camera(cam.x,cam.y)
	
	rectfill(-64,64,256,128,15)
	rectfill(
		127,54,
		128,96,
		7)
	
	for i,o in pairs(objs) do
		if(o.draw) o:draw()
	end
	
	for i,h in pairs(hb) do
		rectfill(
			h.x-h.w,
			h.y-h.h,
			h.x+h.w-1,
			h.y+h.h-1,
			11)
		del(hb,h)
	end
	
	camera()
	
	local c=objs[1]
	print(c.state,0,0,7)
	print(c.ground,0,8,7)
	--print(c.jump,0,16,7)
end
-->8
--players

_char={}
_char.__index=_char

function
_char:new(id)
	local c={
		x=64,y=96,
		dx=0,dy=0,
		ground=true,
		state="normal",
		dash={[-1]=0,[1]=0},
	}
	setmetatable(c,self)
	return add(objs,c)
end

function
_char:update()
	local c=self
	
	local m=0
	if(btn(➡️)) m+=1
	if(btn(⬅️)) m-=1

	c.ground=(c.y+c.dy>=96)
	if(c.ground)then
		c.dy=0
		c.y=96
	else
		c.dy+=.12
	end
	
	if(c.state=="normal")then
		c.dx=lerp(c.dx,m*1.5,.2)
		
		if(btnp(🅾️))then
			local a=atan2(c.dx/5,-.75)
			c.dx=cos(a)*3
			c.dy=sin(a)*3
			c.state="jump"
		end
		
		if(m==0)then
			local hbc={
				x=c.x,y=c.y-8,
				w=4,h=8}
			for b in all(objs) do
				if(b.__index==_ball)then
				local hbb={
					x=b.x,y=b.y,
					w=b.r,h=b.r}
					if(
						b.dy>0 and
						touch(hbb,hbc)
					)then
						b.dy=-2.5
					end
				end
			end
		end
		
		if(m~=0 and btnp(❎))then
			c.dx=m*2
			c.dy=-1
			c.state="dash"
		end
	elseif(c.state=="dash")then
		if(c.ground)then
			c.dx*=.9
			if(btnp(🅾️))then
				--c.dx=sgn(c.dx)*1
				c.dy=-1
				c.state="jump"
				c.jump=10
			elseif(abs(c.dx)<.1)then
				c.state="normal"
			end
		end
		local hbc={
			x=c.x,y=c.y-8,
			w=8,h=1}
		for b in all(objs) do
			if(
					b.__index==_ball and
					b.y<c.y-8
			)then
				local hbb={
					x=b.x,y=b.y,
					w=b.r,h=b.r}
				if(touch(hbb,hbc))then
					b.dy=-2
				end
			end
		end
	elseif(c.state=="jump")then
		if(btnp(❎))then
			local hbc={
				x=c.x+8,y=c.y-12,
				w=4,h=4}
			for b in all(objs) do
				if(b.__index==_ball)then
				local hbb={
					x=b.x,y=b.y,
					w=b.r,h=b.r}
					if(touch(hbb,hbc))then
						if(btn(⬆️))then
							b.dy=-2
							b.dx=1
						else
							b.dy=1
							b.dx=3
						end
					end
				end
			end
		end
		if(c.ground)then
			c.state="normal"
		end
	end
	
	c.x+=c.dx
	c.y+=c.dy
	
	c.x=mid(c.x,4,128-4)
	c.y=mid(c.y,4,128-4)
end

function
_char:draw()
	local c=self
	if(c.state=="dash")then
		rectfill(
			c.x-8,c.y-8,
			c.x+7,c.y-1,
			8)
	else
		rectfill(
			c.x-4,c.y-16,
			c.x+3,c.y-1,
			8)
	end
end
-->8
--ball

_ball={}
_ball.__index=_ball

function
_ball:new(x,y)
	local b={
		x=x,y=y,
		dx=0,dy=0,
		r=4,
	}
	setmetatable(b,self)
	return add(objs,b)
end

function
_ball:update()
	local b=self
	b.dy+=.08
	if(b.y+b.dy>96-b.r)then
		b.dy*=-.3
		b.dx*=.5
		b.y=96-b.r
	end
	b.x+=b.dx
	b.y+=b.dy
	
	if(b.y+b.r>=54)then
		if(b.x<128)then
			if(b.x+b.r>=128)then
				b.x=128-b.r
				b.dx*=-1
			end
		else
			if(b.x-b.r<=128)then
				b.x=128+b.r
				b.dx*=-1
			end
		end
	end
end

function
_ball:draw()
	local b=self
	circfill(b.x,b.y,b.r,9)
end
-->8
--util

function
lerp(a,b,t)
	return a+t*(b-a)
end

function
touch(a,b)
	if(not a or not b)then
		return false
	end
	add(hb,a)
	add(hb,b)
	if(
		a.x+a.w<b.x-b.w or
		a.x-a.w>b.x+b.w or
		a.y+a.h<b.y-b.h or
		a.y-a.h>b.y+b.h
	)then
		return false
	end
	return true
end

function
dist(a,b)
	if(not a or not b)then
		return false
	end
	local dx=b.x-a.x
	local dy=b.y-a.y
	return sqrt(dx*dx+dy*dy)
end
__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00077000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00077000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00700700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
