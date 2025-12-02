pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
--main

--constants
map_w=800
map_h=320
theme=rnd{1,2,3}

function
_init()
	--init map
	new_map()
	--globals
	view=nil
	viewx=map_w/2
	viewy=0
	flash=0
	turn=0
	wind=0
	ttime=0
	holes={}
	--objects
	objs={
		tank={},
		shot={},
		debris={},
		misc={},
	}
	--players
	local t1=add(objs.tank,
		_tank:new(64,0))
	local t2=add(objs.tank,
		_tank:new(map_w-64,0))
	t2.col=12
	t2.aim*=-1
	t2.rev=true
	--barrels
	for i=0,rnd(10) do
		local x=flr(rnd(map_w))
		add(objs.misc,{
			x=x,y=height[x]-7,
			red=rnd{true,false},
			draw=function(s)
				local x=s.x-viewx
				local y=s.y-viewy
				if(s.red)then
					spr(1,x-4,y)
				else
					spr(2,x-4,y)
				end
			end,
			explode=function(s)
				destroy(s)
				explode(s.x,s.y,16)
				if(s.red)then
					explode(s.x,s.y,20)
				else
				end
			end,
		})
	end
	--decor
	decor={}
	for i=0,rnd(10) do
		local x=10+rnd(map_w-10)
		local h1=height[flr(x-4)]
		local h2=height[flr(x+4)]
		local sp
		if(theme==1)then
			sp=rnd{13,14,15}
		elseif(theme==3)then
			sp=rnd{29,29,30}
		end
		if(sp)then
			add(decor,{
				x=x,y=max(h2,h1),
				sp=sp,
				fh=h2<h1,
			})
		end
	end
end

function
_update60()
	--update objects
	for i,_ in pairs(objs) do
		for o in all(_) do
			if(
				o.update and
				o.active!=false
			)then
				o:update()
			end
		end
	end
	--update view
	if(
		view and
		not view.destroy
	)then
		viewx=smooth(
			viewx,view.x-64,views)
		viewy=smooth(
			viewy,view.y-64,views)
	else
		--change turn
		if(#objs.debris==0)then
			--change wind
			wind=
				flr(rnd(3))*rnd{-1,0,1}
			--spawn crates
			if(crate and rnd{0,1}>0)then
				local x=rnd(map_w)
				new_crate(x,-16)
				crate=false
			else
				local i=1+turn%#objs.tank
				local t=objs.tank[i]
				if(t)then
					t.active=true
					view=t
					views=.2
					ttime=10
					crate=true
				else
					view=nil
				end
			end
		end
	end
	viewx=mid(0,viewx,map_w-128)
	viewy=mid(-map_h-128,viewy,0)
	--turn time
	if(ttime>0)then
		ttime-=1/60
	elseif(ttime>-1)then
		local i=1+turn%#objs.tank
		local t=objs.tank[i]
		if(t)then
			t.active=false
		end
		turn+=1
		view=nil
	end
end

function
_draw()
	--flashing
	if(flash>0)then
		flash-=1
		if(flash%2>0)then
			cls(7)
			return
		end
	end
	--sky
	cls(0)
	--effects
	if(theme==2)then
		draw_snow()
	end
	--
	--camera(viewx,viewy)
	--decor
	for d in all(decor) do
		spr(d.sp,
			d.x-viewx-4,
			d.y-viewy-7,
			1,1,d.fh)
	end
	--terrain
	for x=0,map_w do
		tline(
			x-viewx,
			height[x]+1-viewy,
			x-viewx,
			128-viewy,
			theme-1+x%8/8,0,
			0,1/8)
	end
	--holes
	for h in all(holes) do
		circfill(
			h.x-viewx,
			h.y-viewy,
			h.r,sky)
	end
	--objects
	for i,_ in pairs(objs) do
		for o in all(_) do
			if(o.draw) o:draw()
		end
	end
	--
	--camera()

	--hud
	color(7)
	local str={}
	--[[ turn
	add(str,"turn")
	add(str,tostr(turn))
	--]]
	---[[ wind
	add(str,"wind")
	add(str,"")
	if(wind==0)then
		str[#str]=str[#str].."-"
	else
		local c=wind<0 and
			"<" or ">"
		for i=0,abs(wind) do
			str[#str]=str[#str]..c
		end
	end
	--]] time
	if(ttime>0)then
		add(str,"time")
		add(str,ceil(ttime).."S")
	end
	for i,s in ipairs(str) do
		print(s,
			64-2*#s,
			2+(i-1)*6,
			7)
	end
	--
	local i=1+turn%#objs.tank
	local t=objs.tank[i]
	if(t and t.active)then
		local str={}
		add(str,"player "..i)
		add(str,t.wpn.name)
		if(t.ammo)then
			str[#str]=
				str[#str].."X"..t.ammo
		end
		local i=1+turn%#objs.tank
		local t=objs.tank[i]
		if(turn%2>0)then
			for i,s in ipairs(str) do
				print(s,
					128-2-#s*4,
					2+(i-1)*6,
					7,t.col)
			end
		else
			for i,s in ipairs(str) do
				print(s,
					2,
					2+(i-1)*6,
					7,t.col)
			end
		end
	end
	---[[ debug
	local y=127
	for i,_ in pairs(objs) do
		y-=6
		?i..":"..#_,2,y,7
	end
	--]]
end
-->8
--terrain

function
new_map()
	height={}
	for i=0,map_w do
		height[i]=128-16
	end
	add_noise(100,64)
	add_noise(50,16)
	add_noise(25,8)
end

function
add_noise(scale,mag)
	local vals={}
	for i=0,map_w\scale+1 do
		vals[i]=rnd(mag)
	end
	for i=0,map_w do
		height[i]-=smooth(
			vals[i\scale],
			vals[i\scale+1],
			i%scale/scale)
	end
end
-->8
--tank
_tank={}
_tank.__index=_tank

function
_tank:new(x,y)
	local wpn=rnd(weapons)
	--local wpn=weapons[1]
	local t={
		col=8,
		aim=-.15,
		tilt=0,
		flash=0,
		active=false,
		wpn=wpn,
		ammo=wpn.ammo,
	}
	t.x=flr(x)
	t.y=height[t.x]
	local h1=height[t.x-4]
	local h2=height[t.x+4]
	t.tilt=atan2(8,h2-h1)
	return setmetatable(t,self)
end

function
_tank:explode()
	local t=self
	destroy(t)
	explode(t.x,t.y,16)
end

function
_tank:update()
	local t=self
	--wait teleport
	if(t.tele)then
		t.tele-=1
		if(t.tele<0)then
			t.tele=nil
			t.active=false
			view=nil
		end
		return
	end
	--charge
	if(t.charge)then
		if(btn(🅾️))then
			local a=t.charge_t
			t.charge=(1-cos(a))/2
			t.charge_t+=.01
		else
			--shoot
			local a=t.tilt+.25+t.aim
			local bx=t.x+sin(a)*3
			local by=t.y-cos(a)*3
			local b=t.wpn.shoot(t,
				bx+cos(a)*8,
				by+sin(a)*8,
				a,t.charge)
			if(b)then
				view=b
				views=1
			end
			t.active=false
			t.charge=nil
			if(t.ammo)then
				t.ammo-=1
				if(t.ammo<=0)then
					t.wpn=weapons[1]
					t.ammo=nil
				end
			end
			turn+=1
			flash=5
			sfx(1)
		end
		return
	end
	--reset charge
	if(btnp(🅾️))then
		t.charge=0
		t.charge_t=0
		ttime=-1
	end
	--move
	local px=t.x
	local move=0
	if(btn(⬅️)) move-=1
	if(btn(➡️)) move+=1
	if(move!=0)then
		t.x+=move*cos(t.tilt)*.75
		for h in all(holes) do
			if(
				inside(
					t.x-h.x,
					t.y-h.y,
					h.r+1)
			)then
				t.x=px
				break
			end
		end
	end
	t.x=mid(5,t.x,map_w-5)
	t.y=height[flr(t.x)]
	--ground angle
	local h1=height[flr(t.x-4)]
	local h2=height[flr(t.x+4)]
	t.tilt=atan2(8,h2-h1)
	--aim
	local aim=0
	if(btn(⬆️)) aim+=1
	if(btn(⬇️)) aim-=1
	if(t.rev)then
		t.aim-=aim*.01
	else
		t.aim+=aim*.01
	end
	t.aim=mid(-.25,t.aim,.25)
	--skip turn
	if(btnp(❎))then
		t.active=false
		turn+=1
		view=nil
	end
end

function
_tank:draw()
	local t=self
	local x=t.x-viewx
	local y=t.y-viewy
	local a=t.tilt
	local c=t.col
	if(t.flash>0)then
		t.flash-=1
		if(t.flash%2>0) c=7
	end
	--body
	local bx=x+sin(a)*3
	local by=y-cos(a)*3
	circfill(bx,by,3,c)
	--arm
	local a2=a+.25+t.aim
	line(c)
	line(bx,by)
	line(
		bx+cos(a2)*8,
		by+sin(a2)*8)
	--charge
	if(t.charge)then
		line(7)
		local len=ceil(t.charge*16)
		for i=0,len,4 do
			pset(
				bx+cos(a2)*(i+12),
				by+sin(a2)*(i+12))
		end
	end
	--
	x+=sin(a)
	y-=cos(a)
	--tracks
	for i=-5,5 do
		fillp(0xffff|0b.011)
		circfill(
			x+cos(a)*i,
			y+sin(a)*i,
			1,
			c)
		fillp()
	end
	--wheels
	for i=-4,4,2 do
		pset(
			x+cos(a)*i,
			y+sin(a)*i,
			c)
	end 	
end
-->8
--ball
_ball={}
_ball.__index=_ball

function
_ball:new(x,y,r)
	local b={
		x=x,y=y,
		r=flr(r),
		dx=0,dy=0,
		fric=.8,
		damp=.8,
		grav=0.05,
		col=7,
		holes={},
	}
	return setmetatable(b,self)
end

function
_ball:bounce(a)
	local b=self
 local nx=-sin(a)
 local ny=cos(a)
 local dot=b.dx*nx+b.dy*ny
 local spd=atan2(b.dx,b.dy)
 if(dot<=0) return false
 b.dx=b.dx-(b.damp+1)*dot*nx
 b.dy=b.dy-(b.damp+1)*dot*ny
 b.dx*=b.fric
 b.dy*=b.fric
 if(
 	b.sound and
 	abs(spd)>.3
 )then
 	--sfx(4)
 end
	return true
end

function
_ball:update()
	local b=self
	--
	if(b.tick) b:tick()
	--previous overlapping holes
	local lh=b.holes[#b.holes]
	--update position
	b.dy+=b.grav
	b.dx+=wind/200
	b.x+=b.dx
	b.y+=b.dy
	--collide with sides
	if(
		b.x<b.r or
	 b.x>map_w-b.r
	)then
		destroy(b)
		return
	end
	--check overlapping holes
	for h in all(holes) do
		if(
			inside(
				b.x-h.x,
				b.y-h.y,
				h.r-b.r)
		)then
			local new=true
			for bh in all(b.holes) do
				if(bh==h)then
					new=false
					break
				end
			end
			if(new) add(b.holes,h)
		else
			del(b.holes,h)
		end
	end
	--
	local h=height[flr(b.x)]
	if(b.y+b.r<h)then
		return
	end
	--collide with holes
	if(lh)then
		if(#b.holes==0)then
			local dx=lh.x-b.x
			local dy=lh.y-b.y
			local a=atan2(dx,dy)
		 if(b:bounce(a-.25))then
				b.x=lh.x-cos(a)*(lh.r-b.r)
				b.y=lh.y-sin(a)*(lh.r-b.r)
				add(b.holes,lh)
				if(b.hit) b:hit()
			end
		end
	else
		--collide with terrain
		local h1=height[flr(b.x-1)]
		local h2=height[flr(b.x+1)]
		local a=atan2(2,h2-h1)
	 if(b:bounce(a))then
			b.y=h-b.r
			if(b.hit) b:hit()
		end
	end
end

function
_ball:draw()
	local b=self
	local x=b.x-viewx
	local y=b.y-viewy
	if(flr(b.r)==1)then
		fillp(0xffff|0b.011)
		rectfill(
			x-1,y-1,
			x+1,y+1,
			b.col)
		fillp()
	end
	circfill(x,y,b.r,b.col)
end
-->8
--util
_print=print
function
print(...)
	local args={...}
	local c=
		args[4] or peek(0x5f25)
	args[4]=args[5] or 13
	_print(unpack(args))
	if(args[2])then
		args[2]-=1
	else
		args[2]=peek(0x5f26)-1
	end
	if(args[3])then
		args[3]-=1
	else
		args[3]=peek(0x5f27)-1
	end
	args[4]=c
	_print(unpack(args))
end

function
destroy(o)
	o.destroy=true
	for i,_ in pairs(objs) do
		if(del(_,o)==o) return
	end
end

function
lerp(a,b,t)
	return a+t*(b-a)
end

function
smooth(a,b,t)
	t=t*t*t*(t*(t*6-15)+10)
	return a+(b-a)*t
end

function
inside(x,y,d)
	if(
		abs(x)>=d or
		abs(y)>=d
	)then
		return false
	end
	x/=d
	y/=d
	return x*x+y*y<1
end

function
explode(x,y,r)
	sfx(0)
	local h=add(holes,{
		x=x,y=y,r=r})
	local e=add(objs.misc,{
		x=x,y=y,r=r,t=10,
		draw=function(s)
			s.t-=1
			if(s.t<0) destroy(s)
			if(s.t%2>0) return
			local pt={░,▒,█}
			circfill(
				s.x-viewx,
				s.y-viewy,
				s.r,7)
		end
	})
	for i=0,r*2 do
		if(#objs.debris>128) break
		local b=_ball:new(x,y,rnd(2))
		local a=rnd()
		local spd=rnd(1)+1
		b.dx=cos(a)*spd
		b.dy=sin(a)*spd
		b.fric=.2
		if(theme==2)then
			b.col=rnd{1,13}
		elseif(theme==3)then
			b.col=rnd{4,9,10}
		else
			b.col=rnd{2,4}
		end
		b.holes={h}
		---[[
		b.bounces=rnd(50)
		b.hit=function(b)
			b.bounces-=1
			if(b.bounces<0)then
				destroy(b)
			end
		end
		--]]
		---[[
		b.draw=function(b)
			circfill(
				b.x-viewx,
				b.y-viewy,
				b.r,
				b.col)
		end
		--]]
		add(objs.debris,b)
	end
	for i,_ in pairs(objs) do
		for o in all(_) do
			if(
				o.explode and
				inside(o.x-x,o.y-y,r+8)
			)then
				o:explode()
			end
		end
	end
	flash=10
end

function
new_crate(x,y)
	local s={
		x=x,
		y=y,
		t=0,
	}
	s.drop=_ball:new(x,y,3)
	s.fric=0
	s.damp=0
	function
	s.drop.hit(s)
		if(not s.rest)then
			s.rest=true
			s.time=20
		end
	end
	function
	s.drop.tick(s)
		if(view==s and s.time)then
			s.time-=1
			if(s.time<0)then
				view=nil
			end
		end
		if(s.rest)then
			s.dx,s.dy=0,0
		end
		local t
		for _t in all(objs.tank) do
			if(inside(
				_t.x-s.x,
				_t.y-s.y,
				8)
			)then
				t=_t
				break
			end
		end
		if(not t) return
		sfx(2)
		local wpn=t.wpn
		while(true)do
			t.wpn=rnd(weapons)
			if(t.wpn!=weapons[1])then
				break
			end
		end
		if(t.wpn!=wpn)then
			t.ammo=0
		end
		t.ammo+=t.wpn.ammo
		t.flash=10
		destroy(s)
	end
	function
	s.drop.draw(s)
		spr(4,
		s.x-4-viewx,
		s.y-4-viewy)
	end
	function
	s.update(s)
		s.y+=.2
		s.t+=1/200
		local a=sin(s.t)/10-.25
		s.drop.x=s.x+cos(a)*8
		s.drop.y=s.y+sin(a)*8-8
		local h=height[s.x\1]
		if(s.y>h-64)then
			view=s.drop
			add(objs.misc,s.drop)
			destroy(s)
		end
	end
	function
	s.draw(s)
		local a=sin(s.t)/10-.25
		local sp=19
		local f=false
		if(a>-.2)then
			sp=20
		elseif(a<-.3)then
			sp=20
			f=true
		end
		spr(sp,
			s.x-4-viewx,
			s.y-11-viewy,
			1,1,f)
		s.drop:draw()
	end
	view=s
	views=.2
	return add(objs.misc,s)
end
-->8
--fx

function
draw_snow()
	snow=snow or {}
	local col={7,6,13,1,0}
	local num=50
	local t=time()+100
	for i=0,num do
		if(not snow[i]) snow[i]=rnd()
		local s=snow[i]+.5
		local x=i*(128/num)
		local y=0
		x+=t*10*wind*4
		y+=t*20*s
		x+=cos(t/2+s)*5*s
		y+=sin(t/4+s)*5*s
		x=(x-viewx*s/2)%128
		y=(y-viewy*s/2)%128
		local c=cos(t/3+s)/2+.5
		pset(x,y,col[1+flr(c*#col)])
	end
end
-->8
--weapons
weapons={}

add(weapons,{
	name="missile",
	shoot=function(t,x,y,a,f)
		local b=_ball:new(x,y,3)
		local spd=1+f*4
		b.dx=cos(a)*spd
		b.dy=sin(a)*spd
		b.hit=function(b)
			destroy(b)
			explode(b.x,b.y,16)
		end
		b.draw=function(b)
			local x=b.x-viewx
			local y=b.y-viewy
			local a=atan2(b.dx,b.dy)
			line(3)
			for i=-1,1,2 do
				line(
					x+cos(a)*i*b.r,
					y+sin(a)*i*b.r)
			end
			for i=0,b.r-1 do
				circfill(
					x+cos(a)*i,
					y+sin(a)*i,
					1,3)
			end
			line(3)
			for i=-1,1,2 do
				line(
					x-cos(a)*b.r-sin(a)*i,
					y-sin(a)*b.r+cos(a)*i)
			end
		end
		add(objs.shot,b)
		return b
	end,
})

add(weapons,{
	name="grenade",
	ammo=3,
	shoot=function(t,x,y,a,f)
		local b=_ball:new(x,y,1)
		local spd=1+f*3
		b.dx=cos(a)*spd
		b.dy=sin(a)*spd
		b.sound=true
		b.col=11
		b.bounces=2
		b.hit=function(b)
			if(b.bounces>0)then
				b.bounces-=1
				return
			end
			destroy(b)
			explode(b.x,b.y,10)
		end
		add(objs.shot,b)
		return b
	end,
})

add(weapons,{
	name="split",
	ammo=2,
	shoot=function(t,x,y,a,f)
		local b=_ball:new(x,y,1)
		local spd=1+f*3
		b.dx=cos(a)*spd
		b.dy=sin(a)*spd
		b.sound=true
		b.col=8
		b.bounces=2
		b.hit=function(b)
			if(b.bounces>0)then
				b.bounces-=1
				return
			end
			destroy(b)
			explode(b.x,b.y,8)
			for i=0,2 do
				local b2=_ball:new(
					b.x,b.y,1)
				b2.dx=i-1/2
				b2.dy=-1
				b2.col=b.col
				b2.hit=function(b)
					destroy(b)
					explode(b.x,b.y,6)
				end
				b2.draw=b.draw
				--b2.holes=b.holes
				add(objs.shot,b2)
			end
		end
		add(objs.shot,b)
		return b
	end,
})

add(weapons,{
	name="holy grnd.",
	ammo=1,
	shoot=function(t,x,y,a,f)
		local b=_ball:new(x,y,1)
		local spd=1+f*3
		b.dx=cos(a)*spd
		b.dy=sin(a)*spd
		b.sound=true
		b.col=10
		b.tick=function(b)
			if(not b.time) return
			b.dx,b.dy=0,0
			b.time-=1
			if(b.time<0)then
				destroy(b)
				explode(b.x,b.y,32)
			end
		end
		b.hit=function(b)
			if(b.time) return
			local spd=sqrt(
				b.dx*b.dx+b.dy*b.dy)
			if(abs(spd)<.1)then
				b.time=100
				sfx(3)
			end
		end
		b.draw=function(b)
			_ball.draw(b)
			circfill(
				b.x-viewx,
				b.y-viewy-3,
				1,b.col)
		end
		add(objs.shot,b)
		return b
	end,
})

add(weapons,{
	name="teleport",
	ammo=1,
	shoot=function(t,x,y,a,f)
		local b=_ball:new(x,y,1)
		local spd=1+f*3
		b.dx=cos(a)*spd
		b.dy=sin(a)*spd
		b.sound=true
		b.col=12
		b.bounces=2
		b.hit=function(b)
			if(b.bounces>0)then
				b.bounces-=1
				return
			end
			destroy(b)
			t.x=b.x
			t.y=b.y
			t.flash=10
			t.active=true
			t:update()
			t.tele=30
			view=t
		end
		add(objs.shot,b)
		return b
	end,
})

--[[
add(weapons,{
	name="drone",
	ammo=1,
	shoot=function(t)
		local a=t.aim+t.tilt
		local b=_ball:new(
			t.x,t.y-3,2)
		local spd=max(
			1,t.charge)
		b.dx=sin(a)*spd
		b.dy=-cos(a)*spd
		b.grav=0
		b.bounces=0
		b.time=500
		b.shoot=0
		b.sfxt=0
		b.tick=function(b)
			if(b.sfxt>0)then
				b.sfxt-=1
			else
				sfx(4)
				b.sfxt=5
			end
			if(b.shoot>0)then
				b.shoot-=1
			else
				if(btn(🅾️))then
					b.shoot=5
					b.sx,b.sy=b.x,b.y
					while(true)do
						local h=height[flr(b.sx)]
						if(b.sy>h) break
						--b.sx+=1
						b.sy+=1
					end
					explode(b.sx,b.sy,2)
					flash=0
					sfx(5)
				end
			end
			b.time-=1
			if(b.time<0)then
				destroy(b)
				explode(b.x,b.y,10)
			end
			if(b.bounces>0)then
				b.bounces-=1
				return
			end
			local mx,my=0,0
			if(btn(⬅️)) mx-=.1
			if(btn(➡️)) mx+=.1
			if(btn(⬆️)) my-=.1
			if(btn(⬇️)) my+=.1
			if(mx!=0 or my!=0)then
				local a=atan2(mx,my)
				b.dx=lerp(
					b.dx,cos(a)*2,.025)
				b.dy=lerp(
					b.dy,sin(a)*2,.025)
			else
				b.dx*=.99
				b.dy*=.99
			end
		end
		b.hit=function(b)
			b.bounces=10
		end
		b.draw=function(b)
			local x=b.x-viewx
			local y=b.y-viewy
			if(b.shoot>4)then
				line(x,y,
					b.sx-viewx,
					b.sy-viewy,
					10)
			end
			circfill(x,y,b.r,13)
			local str=
				tostr(flr(b.time))
			print(
				str,x-3*#str/2,y-10,7)
		end
		add(objs.shot,b)
		view=b
		views=1
	end,
})
--]]

-->8
---todo
--crates
--optimization
--match settings
--new game modes
--terrain
--time end bug
--2d levels
__gfx__
00000000000000000000000000000000000000000000000000000000000000000000000000000000bbbbbbbb77777777aaaaaaaa000000000000000000000000
00000000088888880ddddddd003b3300444444404444444000000000000000000000000000000000b3b33b3b67767677aaaaaaaa000000000000000000000000
007007000087828000d7d1d000033000422222404222224000000000000000000000000000000000323322236111d666aaaa9999000000000000000000000000
000770000087828000d7d1d0003b3300422429404224294000000000000000000000000000000000244224421dd11dd199999a99000000000000000000000000
00077000088888880ddddddd003b330042424940424249400000000000000000000000000000000044442442dddd1dd144999944000000000000000000000000
007007000087828000d7d1d0003b330042242940422429400000000000000000000000000000000044422222dddd11119444444400dddd0000000000b000b000
000000000087828000d7d1d0003b3300429999404299994000000000000000000000000000000000242244241dd11d1d444494440dddddd0b0b00000b0b0b00b
00000000088888880ddddddd00033000444444404444444000000000000000000000000000000000222244221111dd1144444444ddddddddb0bb0b0bb0b0bb0b
00000000000000000000000000000000000000000000000000000000000000000000000000000000222222221111111144444444000300000000000000000000
00777777777777777700000000000000000000000000000000000000000000000000000000000000222222221111111144444444030300007000000000000000
07d7d7ddd7d77ddd7d70000000999900000999000000000000000000000000000000000000000000222222221111111144444444030300007000000000000000
07ddd7dd77d77d7d7d7000000999999009990d000000000000000000000000000000000000000000222222221111111144444444033303007700000000000000
07d7d7d777d77ddd777000009000009909900d000000000000000000000000000000000000000000222222221111111144444444000303000777700000000000
07d7d7ddd7dd7d777d700000d000000d99000d000000000000000000000000000000000000000000222222221111111144444444000333007700777000000000
0077777777777777770000000d0000d090000d000000000000000000000000000000000000000000222222221111111144444444000300007700070700000000
00000000000000007000000000d00d009ddddd000000000000000000000000000000000000000000222222221111111144444444000300000777777700000000
0c0ff0c0080ff0800000000047077000477007000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0c0ff0c0080ff0800000000040777700407777700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00cccc00008888000000000004077770040777700000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000cc000000880000000000004770070047077000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000cc000000880000000000000400000004000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000110000001100000000000004dd000004dd0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0001100000011000000000000dddddd00dddddd00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000110000001100000000000dddddddddddddddd0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
77707000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
70707770000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
77707070000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
70707770000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__map__
0a0b0c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1a1b1c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1a1b1c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1a1b1c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1a1b1c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1a1b1c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1a1b1c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1a1b1c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1a1b1c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1a1b1c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1a1b1c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1a1b1c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1a1b1c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1a1b1c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1a1b1c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1a1b1c0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__sfx__
030a000038652326522d642226321b6220d612286022c602266022660225602256022f6022460222602216021d6021f6021e6021c60217602196022060214602126020f6020d602106020c602066020460200002
920100003e6203c6503a6503865035650306502c65028640226301361000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
010400002a5552e55532555375553a555305050050500505005050050500505005050050500505005050050500505005050050500505005050050500505005050050500505005050050500505005050050500505
cb0a00003375433752337523375233752337523375233752337423372500702007020070200702007020070200702007020070200702007020070200702007020070200702007020070200702007020070200702
900500000633500005000050000500005000050000500005000050000500005000050000500005000050000500005000050000500005000050000500005000050000500005000050000500005000050000500005
000500000060500605006050060500605006050060500605006050060500605006050060500605006050060500605006050060500605006050060500605006050060500605006050060500605006050060500000
