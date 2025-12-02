pico-8 cartridge // http://www.pico-8.com
version 43
__lua__
--main

menus={}

function
_init()
	local m=menu:new{
		x=8,y=8,
		w=32,h=32,
		align={0,0},
		{
			name="attack",
			🅾️=info("you attack!",9),
		},
		{
			name="magic",
			🅾️=menu:new{
				x=42,y=8,
				w=32,h=32,
				align={0,0},
				trans={true,false},
				{
					name="wind",
					🅾️=info("woosh!",6),
				},
				{
					name="fire",
					🅾️=info("shoosh!",8),
				},
				{
					name="blizz",
					🅾️=info("brrr!",12),
				},
				❎=back,
			},
		},
		{
			name="item",
			🅾️=menu:new{
				x=42,y=8,
				w=42,h=48,
				align={0,0},
				trans={false,true},
				{
					name="heal...X3",
				},
				{
					name="revive.X1",
				},
				{
					name="smoke..X2",
				},
				❎=back,
			},
		},
		{
			name="flee",
			🅾️=info("can't run!",2)
		},
	}
	add(menus,m)
end

function
_update60()
	local m=menus[#menus]
	if(m)	m:update()
end

function
_draw()
	cls()
	for m in all(menus) do
		m:draw()
	end
end
-->8
--menu

menu={
	w=8,h=8,
	x=60,y=60,
	sel=1,
	col=3,
	t=0,
	mt=10,
	align={2,2},
	trans={true,true},
}

function
menu:new(o)
	o=o or {}
	setmetatable(o,self)
	self.__index=self
	return o
end

function
menu:update()
	local m=self
	
	if(m.out)then
		if(m.t>0)then
			m.t-=1
		else
			m.out=false
			deli(menus)
		end
		return
	elseif(m.t<m.mt)then
		m.t+=1
		return
	end
	
	if(#m>0)then
		if(btnp(⬆️)) m.sel-=1
		if(btnp(⬇️)) m.sel+=1
		if(m.sel<1) m.sel=#m
		if(m.sel>#m) m.sel=1
	end
	
	local act
	if(btnp(🅾️))then
		if(#m>0)then
			act=m[m.sel].🅾️
		else
			act=m.🅾️
		end
	elseif(btnp(❎))then
		act=m.❎
	end
	if(act)then
		if(type(act)=="table")then
			add(menus,act)
			act.t=0
		else
			local r=act(m)
			if(r)then
				add(menus,r)
				r.t=0
			end
		end
	end
end

function
menu:draw()
	local m=self
	local x,y=m.x,m.y
	local w,h=m.w,m.h
	if(m.trans[1])then
		w=m.w*(m.t/m.mt)\1
	end
	if(m.trans[2])then
		h=m.h*(m.t/m.mt)\1
	end
	if(m.align[1]>0)then
		x+=(m.w-w)/m.align[1]
	end
	if(m.align[2]>0)then
		y+=(m.h-h)/m.align[2]
	end
	rectfill(
		x,y,
		x+w,y+h,
		m.col)
	fillp(0xffff|0b.011)
	rect(
		x+1,y+1,
		x+w+1,y+h+1,
		m.col)
	fillp()
	rect(
		x,y,
		x+w,y+h,
		7)
	local shd=pget(x+1,y+1)
	clip(x+4,y+4,w-6,h-6)
	cursor(m.x+4,m.y+4,7)
	if(m.text)then
		print(
			m.text,
			m.x+4,
			m.y+4,
			7,shd)
	end
	for i,o in ipairs(m) do
		print(
			o.name,
			nil,nil,
			nil,shd)
	end
	clip()
	if(
		#m>0 and
		m.t==m.mt and
		m==menus[#menus]
	)then
		local y=y+4+(m.sel-1)*6
		spr(1,m.x-5,y)
	end
end
-->8
--util

function
info(text,col)
	local w,h=textw(text)+5,12
	return menu:new{
		text=text,
		w=w,
		h=h,
		x=64-w/2,
		y=64-h/2,
		col=col,
		🅾️=back,
		❎=back,
	}
end

function
back()
	local m=menus[#menus]
	m.out=true
end

function
textw(t)
	local w=0
	for c in all(t) do
		w+=ord(c)<128 and 4 or 8
	end
	return w
end

local _print=print
function
print(text,x,y,col,shd)
	x=x or peek(0x5f26)
	y=y or peek(0x5f27)
	col=col or peek(0x5f25)
	shd=shd or 0
	_print(text,x+1,y+1,shd)
	_print(text,x,y,col)
	cursor(x,y+6,col)
end
__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000ddddd0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0070070006d677770000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000770000767776d0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000770000767776d0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0070070006d666d00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000000000ddddd000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
