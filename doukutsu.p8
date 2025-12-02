pico-8 cartridge // http://www.pico-8.com
version 42
__lua__
--main

---todo
--better object spawn
--name particles
--object prototypes
--more accurate movement
--better sfx
--text boxes
--music
--util functions

--disable key repeat
poke(0x5f5c,-1)

--map definitions
maps={
	[-1]={ --credits
		name="",
		x=0,y=0,
		w=0,h=0,
		door={
			{x=0,y=0},
		}
	},
	{
		name="sTART pOINT",
		x=0,y=0,
		w=16, h=16,
		door={
			{
				x=8,y=4,
				dest={2,1},
				type=1,
			},
		}
	},
	{
		name="fIRST cAVE",
		x=16,y=0,
		w=60,h=43,
		door={
			{
				x=54,y=11,
				dest={1,1},
				type=1,
			},
			{
				x=70,y=36,
				dest={3,1},
				type=0,
			},
			{
				x=72,y=9,
				dest={-1,1},
				type=0,
			}
		}
	},
	{
		name="hERMIT gUNSMITH",
		x=0,y=16,
		w=16,h=16,
		door={
			{
				x=4,y=25,
				dest={2,2},
				type=0,
			}
		}
	}
}

function
load_objs()
	--reset map
	for v in all(here.change) do
		mset(v.x,v.y,v.t)
	end
	here.change={}

	--init objects
	for x=0,here.w-2 do
	for y=0,here.h-1 do
		local x=x+here.x
		local y=y+here.y
		local t=mget(x,y)
		local px=x*8+4
		local py=y*8+4

		--player
		if(t==64)then
			if(not char)then
				char=_char:new(px,py)
			end
			set_tile(x,y,0)
		--enemies
		elseif(t==101)then
			_ene:new(
				px,py,0)
			set_tile(x,y,0)
		elseif(t==105)then
			local e=_ene:new(
				px,py,1)
			e.off=0
			set_tile(x,y,0)
		elseif(t==106)then
			local e=_ene:new(
				px,py,1)
			e.off=.5
			set_tile(x,y,0)
		elseif(t==107)then
			_ene:new(
				px,py,2)
			set_tile(x,y-1,39)
			set_tile(x,y,55)
		--water droplets
		elseif(t==10)then
			local d=_part:new(
				x*8,y*8,8)
			d.top=false
			d.t=0
			d.off=0
			set_tile(x,y,0)
		--terminal
		elseif(t==100)then
			local o={
				x=x*8,
				y=y*8,
				t=0,
			}
			function
			o:draw()
				if(o.t>0)then
					o.t-=1
				else
					o.t=rnd(100)
					o.s=flr(rnd(3))
				end
				local f=flick(30)>0
				if(
					o.s==0 or
					(o.s==1 and f)
				)then
					pal(8,0)
				end
				spr(100,o.x,o.y)
				pal()
			end
			add(objs,o,1)
		--floppy
		elseif(t==84)then
			local o={
				x=x*8,
				y=y*8,
			}
			o.y0=o.y
			function
			o:draw()
				local sp={
					84,85,86,87,88,89,90,91}
				local f=1+flick(10,#sp)
				spr(sp[f],o.x,o.y)
			end
			add(objs,o,1)
			set_tile(x,y,86)
		--zzz
		elseif(t==11)then
			local o={
				x=px+4,
				y=py
			}
			function
			o:draw()
				local t=time()*60%200-100
				if(t>0)then
					spr(
						69+t/10%2,
						self.x-4+t/15,
						self.y-4-t/15)
				end
			end
			add(objs,o,1)
		end
	end
	end
end

function
set_map(id)
	here=maps[id]
	objs={char}
	load_objs()
	show_name=150
end

function
_init()
	max_hp=3

	cam={
		x=0,
		y=0}

	fade={
		t=60,
		max=40,
		out=false}

	set_map(1)
end

function
_update60()
	if(here==maps[-1])then
		return
	end

	--update camera
	if(char)then
		local dx=char.x-64+char.lx
		local dy=char.y-64+char.ly
		cam.x=mid(
			lerp(cam.x,dx,.05),
			here.x*8,
			here.x*8+here.w*8-128)
		cam.y=mid(
			lerp(cam.y,dy,.05),
			here.y*8,
			here.y*8+here.h*8-128)
	end

	--update objects
	for i,o in pairs(objs) do
		if(o.update) o:update()
	end

	--transitions
	if(fade.t==0 and fade.out)then
		if(not char)then
			set_map(1)
		elseif(enter_door)then
			local d1=enter_door
			local d2=
				maps[d1.dest[1]].
				door[d1.dest[2]]
			char.x=d2.x*8+4
			char.y=d2.y*8+4
			cam.x=char.x-64
			cam.y=char.y-64
			set_map(d1.dest[1])
			enter_door=nil
		end
		fade.out=false
		fade.t=fade.max
	end
end

function
draw_fade()
	if(fade.t>0)then
		local n=8
		local r=fade.t/fade.max
		if(fade.out) r=1-r
		for x=0,128\n do
		for y=0,128\n do
			local r=r*n/2
			if(fade.out)then
				r*=1+y/10
			else
				r*=1+(128\n-y)/10
			end
			circfill(x*n,y*n,r,1)
		end
		end
		fade.t-=1
	end
end

function
_draw()
	cls(0)

	--credits
	if(here==maps[-1])then
		spr(
			124+flick(2,2),
			64-4,
			48+sin(t()/2)*2)

		local x=t()*15%128-128
		while x<128 do
			spr(
				108+(t()*5)%3,x,120)
			x+=32
		end

		local str="end of demo"
		printsh(
			str,64-4*#str/2,64,7)
		local str=
			"tHANKS FOR PLAYING!"
		printsh(
			str,64-4*#str/2,72,6)

		draw_fade()
		return
	end

	camera(cam.x,cam.y)

	--draw map back
	map(0,0,0,0,128,64)

	--draw bottom objects
	for i,o in pairs(objs) do
		if(
			o.draw and
			not o.top
		)then
			o:draw()
		end
	end

	--draw map front
	map(0,0,0,0,128,64,1<<7)

	--draw top objects
	for i,o in pairs(objs) do
		if(o.draw and o.top)then
			o:draw()
		end
	end

	camera()

	draw_fade()

	--hud
	local f=flick(30,2)>0
	if(
		char and
		(not char.hit or f)
	)then
		local hps=tostr(char.hp)
		printsh("lV "..char.lv+1,8,8,7)
		printsh("♥",8,14,8)
		printsh(hps,24-4*#hps,14,7)

		local max=char.lv==2
		local l=max and 0 or
			lerp(0,20,char.xp/10)
		rectfill(25,9,44,13,1)
		if(lv_flick and f)then
			sspr(76,34,1,5,24,8,20,5)
			lv_flick-=2
			if(lv_flick<=0) lv_flick=nil
		else
			sspr(72,34,1,5,24,8,20,5)
			sspr(73,34,1,5,24,8,l,5)
			if(max)then
				local str="max"
				rect(
					33-2*#str,8,
					33+2*#str,12,
					4)
				print(str,34-2*#str,8,9)
			end
		end

		local l=char.hp/max_hp*20
		local l2=
			char.prev_hp/max_hp*20
		rectfill(25,15,44,19,1)
		if(hp_flick and f)then
			sspr(76,34,1,5,24,14,20,5)
			hp_flick-=2
			if(hp_flick<=0) hp_flick=nil
		else
			sspr(74,34,1,5,24,14,20,5)
			sspr(73,34,1,5,24,14,l2,5)
			sspr(75,34,1,5,24,14,l,5)
		end
	end

	--level title
	if(show_name>0)then
		local name=here.name
		printsh(
		 name,
			64-4*#name/2,
			64-16,
			7)
		show_name-=1
	end

	--oxygen
	if(
		char and
		char.air<100 and
		(char.water or flick(30)>0)
	)then
		local str=
			"air "..ceil(char.air)
		printsh(
			str,
			64-4*#str/2,
			64,
			7)
	end
	
	--[[
	rectfill(
		0,0,
		here.w,here.h,
		0)
	for i=0,here.h do
		tline(
			0,
			i,
			here.w,
			i,
			here.x+4/8,
			here.y+4/8+i,
			1)
	end
	--]]
end
-->8
--player

_char={}
_char.__index=_char

function
_char:new(x,y)
	local o=o or {}
	o.x=x or 0
	o.y=y or 0
	o.dx=0
	o.dy=0
	o.w=6/2
	o.h=8/2
	o.dir=1
	o.lx=0
	o.ly=0
	o.air=100
	o.step=0
	o.xp=0
	o.lv=0
	o.hp=max_hp
	o.prev_hp=max_hp
	setmetatable(o,self)
	return add(objs,o)
end

function
_char:update()
	if(enter_door)then
		return
	end

	local w=self.water
		and 1/2 or 1

	local acc1=w*.08
	local acc2=w*.03
	local move=w*.7
	local grv1=w*.07
	local grv2=w*.03
	local jump=w*1.2
	local fric=w*.04

	local tx=self.x\8
	local ty=self.y\8
	local tile=mget(tx,ty)

	local stop=abs(self.dx)<.2

	--interact
	if(
		btnp(⬇️) and
		self.ground and
		stop
	)then
		--enter door
		for d in all(here.door) do
			if(tx==d.x and ty==d.y)then
				enter_door=d
				break
			end
		end
		if(enter_door)then
			local d=enter_door
			if(d.type==1)then
				set_tile(tx,ty,55)
				set_tile(tx,ty-1,39)
			end
			self.dx=0
			self.dy=0
			fade.out=true
			fade.t=fade.max+10
			sfx(13)
		--health capsule
		elseif(tile==68)then
			self.hp=max_hp
			max_hp+=3
			hp_flick=10
			mset(tx,ty,0)
			sfx(12)
			local p=_part:new(
				self.x,self.y,3)
			p.str="max hp +3"
		--floppy
		elseif(tile==86)then
				sfx(2)
			local p=_part:new(
				self.x,self.y,3)
			p.str="save fail"
		--terminal
		elseif(tile==100)then
			self.hp=max_hp
			sfx(12)
			local p=_part:new(
				self.x,self.y,3)
			p.str="hp refilled"
		--chest
		elseif(tile==59)then
			gun=true
			mset(tx,ty,60)
			sfx(12)
			local p=_part:new(
				self.x,self.y,3)
			p.str="got polar star"
		--look back
		elseif(not self.back)then
			self.back=true
			local p=_part:new(
				self.x,self.y-4,3)
			p.str="?"
		end
	end

	if(self.back)then
		if(
			btn(⬆️) or
			not self.ground or
			not stop
		)then
			self.back=false
		end
	end

	--look
	self.lx+=self.dir*1
	self.lx=mid(
		self.lx,-16,16)
	if(btn(⬆️))then
		self.ly-=1
	elseif(btn(⬇️))then
		self.ly+=1
	else
		self.ly*=.9
	end
	self.ly=mid(
		self.ly,-32,32)

	--stun timer
	if(
		self.stun and
		self.stun>0 and
		not self.ground
	)then
		self.stun-=1
	else
		self.stun=nil
		--movement
		local acc=self.ground and
			acc1 or acc2
		if(btn(➡️))then
			self.dx+=acc
			self.dir=1
		elseif(btn(⬅️))then
			self.dx-=acc
			self.dir=-1
		end
		if(self.ground)then
			if(self.dx<0)then
				self.dx=min(0,self.dx+fric)
			end
			if(self.dx>0)then
				self.dx=max(0,self.dx-fric)
			end
		end
		self.dx=mid(
			-move,self.dx,move)

		--shooting
		if(gun and	btnp(❎))then
			sfx(0)
			local bul=_bul:new(
				self.x,self.y,
				self.lv)
			local part=_part:new()
			part.x=self.x
			part.y=self.y
			part.id=0
			if(btn(⬆️))then
				bul.dy=-5
				bul.v=true
				bul.y-=self.h
				part.y-=8
			elseif(
				btn(⬇️) and
				not self.ground
			)then
				bul.dy=5
				bul.v=true
				bul.y+=self.h
				part.y+=8
			else
				bul.dx=self.dir*5
				bul.x+=self.dir*self.w
				bul.y+=1
				part.x+=self.dir*8
				part.y+=1
			end
		end
	end

	--jumping
	if(self.ground)then
		if(btnp(🅾️))then
			self.dy=-jump
			self.ground=false
			sfx(1)
		end
	else
		--gravity
		if(btn(🅾️) and self.dy<0)then
			self.dy+=grv2
		else
			self.dy+=grv1
		end
	end

	--spikes
	if(
		not self.hit and
		(tile==9 or tile==25)
	)then
		self.dx=-sgn(self.dx)*.5
		self.dy=-sgn(self.dy)*.5
		self.ground=false
		self.hit=100
		self.stun=30
		self.hp-=5
		sfx(11)
	end

	--water
	if(
		tile==24 or
		mget(tx,ty-1)==24 or
		mget(tx,ty-1)==8
	)then
		if(not self.water)then
			self.water=true
			sfx(4)
			for i=0,5 do
				local d=add(objs,{
					x=self.x,
					y=self.y,
					t=0,
					dx=rnd(1)-.5,
					dy=rnd()-1.5})
				function
				d:draw()
					d.t+=1
					if(d.t>40)	del(objs,self)
					d.dy+=.05
					d.x+=self.dx
					d.y+=self.dy
					local c={1,13,12,7}
					pset(d.x,d.y,c[1+d.y\2%#c])
				end
			end
		end
		self.air=max(self.air-.1,0)
		if(self.air==0)then
			self.hp=0
		end
	else
		self.water=false
		self.air=mid(
			self.air,99,100)
		self.air+=.01
	end 

	--collision
	local col=move_collide(self)
	if(col and col.v<0)then
		sfx(2)
		for i=0,2 do
			local p=_part:new()
			p.x=self.x
			p.y=self.y-self.h
			p.id=1
			local a=rnd()
			p.dx=cos(a)*.5
			p.dy=sin(a)*.25
		end
	end

	--steps
	if(
		self.ground and
		not stop
	)then
		if(self.step>0)then
			self.step-=1
		else
			self.step=16
			sfx(9)
		end
	end

	--hp animation
	if(self.prev_hp>self.hp)then
		if(not self.hit)then
			self.prev_hp-=.05
		end
	else
		self.prev_hp=self.hp
	end

	--die
	if(self.hp<=0)then
		sfx(3)
		sfx(10)
		for i=0,20 do
			local p=_part:new(
				self.x,self.y,2)
			p.dx=rnd(4)-2
			p.dy=rnd(4)-2
			p.col=true
		end
		char=nil
		fade.t=200
		fade.out=true
		del(objs,self)
	end
end

function
_char:draw()
	if(self.hit)then
		self.hit-=1
		if(self.hit<=0) self.hit=nil
		if(flick(30,2)>0) return
	end

	local x=self.x-4
	local y=self.y-4
	local gx=x
	local gy=y
	local sp=64
	local gsp=67
	local dir=self.dir
	if(self.ground)then
		if(abs(self.dx)>.1)then
			local t=flr(time()*8)
			local s={64,65,64,66}
			sp=s[1+t%#s]
			if(t%2>0) y-=1
		end
	else
		sp=65
	end
	if(btn(⬆️))then
		sp+=16
		gsp=83
		gy-=3
	elseif(
		btn(⬇️) and
		not self.ground
	)then
		sp+=32
		gsp+=16
		gy+=3
	else
		gx+=dir*4
	end
	if(enter_door or self.back)then
		sp=99
	end
	if(gun)then
		if(gy>y+1)then
			spr(gsp,gx,gy,1,1,dir>0,1)
		else
			spr(gsp,gx,gy,1,1,dir<0)
		end
	end
	spr(sp,x,y,1,1,dir<0)

	--[[
	local x=self.x
	local y=self.y
	local s=slope_up(self,x,y)
	if(s)then
		line(
			x,y,x,y-s.dist,
			s.dist<8 and 8 or 12)
	end
	local s=slope_down(self,x,y)
	if(s)then
		line(
			x,y,x,y+s.dist,
			s.dist<8 and 8 or 12)
	end
	--]]
end
-->8
--bullets

_bul={}
_bul.__index=_bul

function
_bul:new(x,y,lv)
	local dmg={1,2,4}
	local o={
		x=x,
		y=y,
		lv=lv,
		dx=0,
		dy=0,
		age=0,
		m_age=6*(1+lv),
		w=1,
		h=1,
		dmg=dmg[1+lv],
	}
	setmetatable(
		o,{__index=self})
	return add(objs,o)
end

function
_bul:update()
	local col=move_collide(self)
	if(col)then
		_part:new(self.x,self.y,6)
		if(col.t==21)then
			set_tile(col.tx,col.ty,0)
			add(change,{
				x=col.tx,
				y=col.ty,
				t=col.t})
			for i=0,5 do
				local p=_part:new(
					col.tx*8+4,
					col.ty*8+4,
					2)
				p.dx=rnd(2)-1
				p.dy=rnd(2)-1
				p.col=true
			end
			sfx(3)
		end
		del(objs,self)
	else
		if(self.age>self.m_age)then
			_part:new(self.x,self.y,0)
			del(objs,self)
		end
	end

	self.age+=1
end

function
_bul:draw()
	if(self.lv==0)then
		spr(
			76+btoi(self.v),
			self.x-4,
			self.y-4)
	elseif(self.lv==1)then
		for i=-1,1,2 do
			local x,y=0,0
			if(self.v)then
				x+=i
			else
				y+=i
			end
			spr(
				76+btoi(self.v),
				self.x-4+x,
				self.y-4+y)
		end
	elseif(self.lv==2)then
		spr(
			92+btoi(self.v),
			self.x-4,
			self.y-4)
	end
end
-->8
--particles

_part={}
_part.__index=_part

function
_part:new(x,y,id)
	local o={}
	o.x=x or 0
	o.y=y or 0
	o.id=id or 0
	o.dx=0
	o.dy=0
	o.age=0
	o.x0=o.x
	o.y0=o.y
	o.top=true
	if(o.id==3)then
		o.dy=-1
	end
	setmetatable(o,self)
	return add(objs,o)
end

--TODO
function
_part:update()
	if(not self.col)then
		self.x+=self.dx
		self.y+=self.dy
	end
	if(self.id==0)then
		if(self.age>4) del(objs,self)
	elseif(self.id==1)then
		self.dx*=.9
		self.dy*=.9
		if(self.age>20) del(objs,self)
	elseif(self.id==2)then
		self.dx*=.9
		self.dy*=.9
		self.w=2
		self.h=2
		move_collide(self)
		if(self.age>3*10)then
			del(objs,self)
		end
	elseif(self.id==3)then
		local a = self.m_age or 80
		if(self.age>a)then
			del(objs,self)
		end
		local b = self.s_age or 10
		if(self.age>b)then
			self.dy=0
		end
	elseif(self.id==4)then
		self.dy+=.02
		self.w,self.h=1,1
		local dx=self.dx
		local dy=self.dy
		local col=move_collide(self)
		if(col)then
			sfx(6)
			if(col.h~=0)then
				self.dx=dx*-.8
			end
			if(col.v>0)then
				self.dy=-max(.5,dy*.8)
				self.dx*=.7
			end
		end
		local a={
			x=self.x,
			y=self.y,
			w=4,
			h=4}
		local b=char
		if(touch(a,b))then
			sfx(5)
			if(b.lv<2)then
				b.xp+=1
				if(b.xp>=10)then
					b.xp=0
					b.lv+=1
					local p=_part:new()
					p.x=self.x
					p.y=self.y-4
					p.id=3
					p.dy=-.75
					p.str="lv up"
				end
				lv_flick=10
			end
			del(objs,self)
		end
		if(self.age>500)then
			_part:new(self.x,self.y,6)
			del(objs,self)
		end
	elseif(self.id==5)then
		local a={
			x=self.x,
			y=self.y,
			w=4,
			h=4}
		local b=char
		if(touch(a,b))then
			b.hp=min(max_hp,b.hp+2)
			hp_flick=10
			sfx(12)
			del(objs,self)
		end
		if(self.age>500)then
			_part:new(self.x,self.y,6)
			del(objs,self)
		end
	elseif(self.id==6)then
		if(self.age>3)then
			del(objs,self)
		end
	elseif(self.id==7)then
	elseif(self.id==8)then
		if(self.t>0)then
			self.t-=1
		else
			self.y0=self.y0 or self.y
			self.dy+=.02
			self.y+=self.dy
			if(self.y>cam.y+128)then
				self.y=self.y0
				self.dy=0
				self.t=rnd(200)
				self.off=rnd(8)
			end
		end
	end
	self.age+=1
end

function
_part:draw()
	local x=self.x
	local y=self.y

	if(self.follow)then
		x-=self.x0
		y-=self.y0
		x+=self.follow.x
		y+=self.follow.y
	end

	if(self.id==0)then
		local sp={114,115,116}
		local f=1+self.age\2
		spr(sp[f],x-4,y-4)
	elseif(self.id==1)then
		if(t()*20%2>.5)then
			circfill(x,y,1,7)
		end
	elseif(self.id==2)then
		local sp={117,118,119}
		local f=1+self.age\10
		spr(sp[f],x-4,y-4)
	elseif(self.id==3)then
		local str=self.str
		printsh(
			str,
			x-2*#str,
			y,
			self.c or 7,
			self.sc or 1)
	elseif(self.id==4)then
		if(
			self.age>400 and
			flick(30,2)>0
		)then
			return
		end
		local f=flr(t()*10)%5
		local fh=f>0 and f<3
		local fv=f>1
		if(f>3)then
			circfill(
				x,
				y,
				3,7)
		else
			spr(104,
				x-4,
				y-4,
				1,1,fh,fv)
		end
	elseif(self.id==5)then
		if(
			self.age>400 and
			flick(30,2)>0
		)then
			return
		end
		local sp=120+t()*10%2
		spr(
			sp,
			x-4,
			y-4)
	elseif(self.id==6)then
		spr(
			122+self.age/3,
			x-4,
			y-4)
	elseif(self.id==7)then
	elseif(self.id==8)then
		if(self.t<=0)then
			local c={1,13,12,7}
			local f=1+y\2%#c
			pset(
				x+self.off,
				y,c[f])
		end
	end
end
-->8
--enemies

_ene={}

function
_ene:new(x,y,id)
	local o={
		x=x or 0,
		y=y or 0,
		id=id or 0,
		dx=0,
		dy=0,
		w=8\2,
		h=8\2,
		hp=1,
		shake=2,
	}
	if(o.id==0)then
		o.t=0
		o.state=0
		o.hp=2
	elseif(o.id==1)then
		o.y0=o.y
	elseif(o.id==2)then
		o.hp=6
		o.open=0
	end
	setmetatable(
		o,{__index=self})
	return add(objs,o)
end

function
_ene:update()
	--damage player
	if(
		char and
		not char.hit and
		touch(self,char)
	)then
		char.dx=sgn(char.x-self.x)*.5
		char.dy=-1
		char.ground=false
		char.hit=100
		char.stun=30
		char.hp-=1
		char.xp-=1
		local p=_part:new()
		p.x=char.x
		p.y=char.y-4
		p.sx=char.x
		p.sy=char.y
		p.id=3
		p.dy=-.75
		p.str="-1"
		p.c=8
		p.follow=char
		if(char.xp<0)then
			if(char.lv>0)then
				char.xp+=10
				char.lv-=1
				local p=_part:new()
				p.x=self.x
				p.y=self.y-4
				p.id=3
				p.dy=-.75
				p.str="lv down"
				p.c=8
			else
				char.xp=0
			end
		end
		sfx(11)
	end

	--damage
	for o in all(objs) do
		local o2={
			x=o.x,y=o.y,w=2,h=2}
		if(
			o.__index==_bul and
			touch(self,o2)
		)then
			local part=_part:new(
				o.x,o.y,6)
			self.hp-=o.dmg
			self.shake=15
			if(self.hp>0)then
				sfx(7)
			end
			local p=_part:new(
				self.x,self.y-4,3)
			p.dy=-.75
			p.str="-"..o.dmg
			p.c=8
			p.follow=self
			del(objs,o)
		end
	end

	--die
	if(self.hp<=0)then
		sfx(3)
		if(rnd()>.4)then
			for i=0,rnd(3) do
				local p=_part:new(
					self.x,self.y,4)
				p.dx=(rnd(1)-.5)*1
				p.dy=(rnd(1)-.5)*1.5
				p.f=0
				p.col=true
				p.top=false
			end
		else
			local p=_part:new(
				self.x,self.y,5)
		end
		for i=0,5 do
			local p=_part:new(
				self.x,self.y,2)
			p.dx=rnd(2)-1
			p.dy=rnd(2)-1
			p.col=true
		end
		del(objs,self)
	end

	local dx,dy,d
	if(char)then
		dx=char.x-self.x
		dy=char.y-self.y
		d=sqrt(dx*dx+dy*dy)
		if(
			abs(dx)>100 or
			abs(dy)>100 
		)then
			d=100
		end
	end

	--ai
	if(self.id==0)then
		local col=move_collide(self)

		self.dy+=.05

		if(self.state==0)then
			if(d and d<40)then
				self.state=1
			end
		elseif(self.state==1)then
			if(self.t<30)then
				self.t+=1
			elseif(d)then
				self.t=0
				self.dy=-1.2
				self.state=2
				self.dx=sgn(dx)*.25
				self.flip=dx>0
				sfx(8)
			end
		else
			if(col and col.v>0)then
				self.state=
					(d and d<50) and 1 or 0
				self.dx=0
			end
		end
	elseif(self.id==1)then
		local t=t()/3+self.off
		self.y=self.y0+cos(t)*4*8/2
		self.flip=
			char and char.x<self.x
	elseif(self.id==2)then
		if(d and d<40)then
			self.open=min(
				self.open+.2,2)
		else
			self.open=max(
				self.open-.2,0)
		end
	end

	if(self.shake>0)then
		self.shake-=1
	else
		self.shake=0
	end

	local md=0x5ff/1000
	self.dx=mid(self.dx,md,-md)
	self.dy=mid(self.dy,md,-md)
end

function
_ene:draw()
	local x=self.x
	local y=self.y

	if(self.shake>0)then
		x+=self.shake\2%3-1
	end

	if(self.id==0)then
		local sp=101+self.state
		palt(0,false)
		palt(14,true)
		spr(sp,x-4,y-4,1,1,self.flip)
		palt()
	elseif(self.id==1)then
		local sp=105+t()*10%2
		spr(sp,x-4,y-4,1,1,
			self.flip)
	elseif(self.id==2)then
		spr(38,x-4,y-4-8)
		spr(54,x-4,y-4)
		y-=4
		if(self.open>0)then
			if(self.open<1)then
				line(
					x-3,y,
					x+2,y,
					7)
			else
				ovalfill(
					x-3,y-1,
					x+2,y+1,
					7)
			end
			if(self.shake>0)then
				x-=1
				y-=1
			elseif(char)then
				if(char.x<x)then
					x-=2
				end
				if(char.y<y)then
					y-=1
				end
			end
			rect(x,y,x+1,y+1,8)
		end
	end
end
-->8
--physics

function
slope_down(self,xx,yy)
	local x=xx\8
	local y=yy\8
	for i=0,3 do
		local off=0
		local hit=true
		local t=mget(x,y)
		local rev=not fget(t,6)
		if(t\16%2==0)then
			hit=false
		elseif(fget(t,1))then
			off=(xx%8)
			if(rev) off=8-off
		elseif(fget(t,2))then
			off=(xx%8)/2
			if(rev) off=4-off
		elseif(fget(t,3))then
			off=(xx%8)/2+4
			if(rev) off=12-off
		else
			hit=false
		end
		if(hit)then
			return {
				dist=((y+1)*8-off)-yy,
				tx=x,
				ty=y,
				t=t}
		else
			y+=fget(t,0) and -1 or 1
		end
	end
end

function
slope_up(self,xx,yy)
	local x=xx\8
	local y=yy\8
	for i=0,10 do
		local off=0
		local hit=true
		local t=mget(x,y)
		local rev=not fget(t,6)
		if(t\16%2==1)then
			hit=false
		elseif(fget(t,1))then
			off=(xx%8)
			if(rev) off=8-off
		elseif(fget(t,2))then
			off=(xx%8)/2
			if(rev) off=4-off
		elseif(fget(t,3))then
			off=(xx%8)/2+4
			if(rev) off=12-off
		else
			hit=false
		end
		if(hit)then
			if(t\16%2==1) off=8-off
			return {
				dist=yy-(y*8+off),
				tx=x,
				ty=y,
				t=t}
		else
			y+=fget(t,0) and 1 or -1
		end
	end
end

function
move_collide(self)
	local col

	local w=self.w or 4
	local h=self.h or 4

	if(self.dy<0)then
		self.ground=false
	end

	--vertical collision
	self.y+=self.dy
	local s1=slope_down(
		self,self.x,self.y+self.h)
	local s2=slope_up(
		self,self.x,self.y-self.h)
	local cut=
		self.ground and 2 or 0
	if(s1 and s1.dist<cut)then
		self.y+=s1.dist
		self.dy=0
		self.ground=true
		col={
			t=s1.t,
			tx=s1.tx,
			ty=s1.ty,
			h=0,
			v=1,
		}
	elseif(s2 and s2.dist<0)then
		self.y-=s2.dist
		col={
			t=s2.t,
			tx=s2.tx,
			ty=s2.ty,
			h=0,
			v=self.dy<0 and -1 or 0,
		}
		if(self.dy<0)then
			self.dy=0
		end
	else
		local dir=sgn(self.dy)
		local y=(self.y+h*dir)\8
		for x=
			(self.x-w+1)\8,
			(self.x+w-1)\8
		do
			local t=mget(x,y)
			if(fget(t,0))then
				self.y=y*8
				if(dir<0)then
					self.y+=h+8
				else
					self.y-=h
					self.ground=true
				end
				col={
					t=t,
					tx=x,
					ty=y,
					h=0,
					v=dir,
				}
				self.dy=0
				break
			end
		end
	end

	if(not col)then
		self.ground=false
	end

	--horizontal collision
	self.x+=self.dx
	local dir=sgn(self.dx)
	local x=(self.x+w*dir)\8
	for y=
		(self.y-h+1)\8,
		(self.y+h-1)\8
	do
		local t=mget(x,y)
		local t2=mget(x-dir,y)
		if(
			fget(t,0) and
			fget(t2)&10==0
		)then
			self.x=x*8
			if(dir<0)then
				self.x+=w+8
			else
				self.x-=w
			end
			col={
				t=t,
				tx=x,
				ty=y,
				h=dir,
				v=0,
			}
			self.dx=0
			break
		end
	end

	return col
end
-->8
--util

function
lerp(a,b,t)
	return a+t*(b-a)
end

function
btoi(b)
	return b and 1 or 0
end

function
touch(a,b)
	if(not a or not b)then
		return false
	end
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
printsh(str,x,y,c,sh)
	print(str,x+1,y+1,sh or 1)
	print(str,x,y,c)
end

function
set_tile(x,y,t)
	add(here.change,{
		x=x,
		y=y,
		t=mget(x,y)})
	mset(x,y,t)
end

function
flick(t,n)
	n=n or 2
	return flr(time()*t%n)
end
__gfx__
00000000ddddddd00ddddddd00000000000000006666666d0000000001d111000000000000000000000000000666660000000000000000000000000000000000
00000000dddd0000000ddddd00000000d00000006dddddd100000000000000000000000008000000000c00006444446600000000000000000000000000000000
00000000ddd0000000000ddd00000000d00000006dddddd100000000001110000000000008000000000c00006044006000000000000000000000000000000000
00000000ddd00000000000dd00000000dd0000006dddddd10000000000101000000000000280080000ccc0000444446600000000000000000000000000000000
00000000dd0000000000000d00000000dd0000006dddddd10000000000101000000000000d80080000ccc0000011110000000000000000000000000000000000
00000000d00000000000000d00000000d00000006dddddd100b00030001010000000000025d088000c7ccc000411141000000000000000000000000000000000
000000000000000000000000000dd000d00000006dddddd1b0b30b30001d1000007c100082d582080ccccc000011111000000000000000000000000000000000
0000000000000000000000000dddddd000000000d1111111b3333b33000d00001c0001c108dd2d8200ccc0004414410000000000000000000000000000000000
dddddddd0000000000000000000000000dddddd0d7ddddd501000010000d00000d0000000ddd2d82000000000000000000000000000000000000000000000000
dddddddd00000000000000000000000d000dd000766555610d000010001d10000000000082d58208000000000000000000000000000000000000000000000000
ddddddddd00000000000000d0000000d00000000d655566d010000d0001010000000010025d08800000000000000944400000000000000000000000000000000
ddddddddd00000000000000d000000dd00000000d5565561010000d000101000000000000d800800000000000000940400000000000000000000000000000000
ddddddddd0000000000000dd000000dd00000000d566555101000010001010000000000002800800499999444444944400000000000000000000000000000000
dddddddddd000000000000dd0000000d000000007666665101000010001010000000000d08000000000004400000940400000000000000000000000000000000
dddddddddddd000000000ddd0000000d00000000566665510d000010001d10000100000008000000000044440099944400000000000000000000000000000000
ddddddddddddddd000dddddd00000000000000006dddd111010000d0000d00000000000000000000000440044090940400000000000000000000000000000000
dddddddddddddddddddddddddddddddddddddddddddddddd00000000000000000000000dddddddddd00000000000000000000000000000000000000000000000
ddddddd00ddddddddddddddddddddd0000dddddddddddddd00000000000000000000dddddddddddddddd00000000000000000000000000000000000000000000
dddddd0000ddddddddddddddddddd000000ddddddddddddd000000000000000000ddd000dd1dd1dd000ddd000000000000000000000000000000000000000000
dddddd0000dddddddddddddddd000000000000dddddddddd00000000000000000ddd001111dddd111100ddd00000000000000000000000000000000000000000
ddddd000000ddddddddddddd0000000000000000dddddddd00444400007777000dddddddddddddddddddddd00000000000000000000000000000000000000000
dddd00000000ddddddddd0000000000000000000000ddddd0422224007000070ddddddddd11dd11ddddddddd0000000000000000000000000000000000000000
dd000000000000ddddd00000000000000000000000000ddd4244449470000007d1dddddddd1111dddddddd1d0000000000000000000000000000000000000000
d00000000000000ddd0000000000000000000000000000dd4244449470000007d1ddddddddd11ddddddddd1d0000000000000000000000000000000000000000
d00000000000000ddd0000000000000000000000000000dd424444947000000700ddddddd111111ddddddd000000000000000000000000000000000000000000
dd000000000000ddddd00000000000000000000000000ddd449999947000000700ddddd11dddddd11ddddd000000000000000000000000000000000000000000
dddd00000000ddddddddd0000000000000000000000ddddd422222747000000700dddd1dd0d00d0dd1dddd000d9999d000000000000000000000000000000000
ddddd000000ddddddddddddd0000000000000000dddddddd424444047000000700dddd00d000000d00dddd00d9999d9d00000000000000000000000000000000
dddddd0000dddddddddddddddd000000000000dddddddddd4244449470000007001ddd000000000000ddd100dd00dddd00000000000000000000000000000000
dddddd0000ddddddddddddddddddd000000ddddddddddddd4244449470000007000ddd000000000000ddd000dd00dddddddddddd000000000000000000000000
ddddddd00ddddddddddddddddddddd0000dddddddddddddd4499999470000007000ddd0d00000000d0ddd000d9dd9d9dd9999d9d000000000000000000000000
dddddddddddddddddddddddddddddddddddddddddddddddd4444444470000007000ddd1dd000000dd1ddd000d9999d9dd9999d9d000000000000000000000000
08777770087777700877777000000000000000000000000000000000000000000000000000000000000000000000000000000000000c00000000000000000000
b8888888b8888888b888888800000000377777730077770000000000000000000000000000000000000000000000000000000000000700000000000000000000
bb716610bb716610bb71661000000000b080080b0000771000077000000000000000000077777000000000000000000000000000000700000000000000000000
0b7777600b7777600b7777600000000078f88f8700077110000771000000000000000000492870000000000000000000c777777c000700000000000000000000
00011000000110000001100000ccccccb8ffff8b0077110000077100000000000000000049287000000000000000000000000000000700000000000000000000
0007100000017010007110100d0cc000308ff8030077770000001100000000000000000049287000000000000000000000000000000700000000000000000000
000880000188881001888810d00cc000300880030001111000000000000000000000000077777000000000000000000000000000000700000000000000000000
00011100010000000100000000000000155555510000000000000000000000000000000000000000000000000000000000000000000c00000000000000000000
088888880888888808888888000c0000000850000008100000088000000d8000000580000005800000088000000e50000000000000ccc0000000000000000000
b8717710b8717710b8717710000c000000858500008121000008800000ddd80000555800005112000005500000ede5000c7777c00c777c000000000000000000
bb777770bb777770bb777770000c000008885550008211000008800000dde80005558880005122000005500000eed500c777777c077777000000000000000000
0b7777700b7777700b777770000ccc008788855508d21110000880000dddee805558888805112220000550000e7edd50c777777c077777000000000000000000
000110000001100000011000000ccc00777888580dd22120000220000edeeee0858888880812222000088000077eede0c777777c077777000000000000000000
000710000001701000711010000c00000777888000dd22000002200000eeee000888888000222200000220000077ee000c7777c0077777000000000000000000
0008800001888810018888100000d0000077780000dd22000002200000eeee000088880000222200000220000077ee00000000000c777c000000000000000000
00011100010000000100000000000d0000078000000d200000022000000ee0000008800000022000000220000007e0000000000000ccc0000000000000000000
0888888008888880088888800888888007777770eeeeeeeeedeeeeded11111dd000000000d001d10000010100044440000000000000777700007777000000000
b8777770b8777770b87777700888888b6666666dedeeeedeed1111dee011011e000000000dd01110000011100422224000077770005777770057777700000000
bb888888bb888888bb888888011111bb6808086ded1111dee011011e1011011100099900ddd11717000117174244444400577777005707707057077000000000
0b6166100b6166100b616610011111b06000006de1111111101101111101111109999900ddd1111100d111114278874400570770005777177757771700000000
000110000001100000011000000110006000006d00110011110111111111111100999900dd11111000d111104778877470577717777777700777777000000000
000710000001701000711010000170006800086d110111111111111111111111000990000d1111000ddd11d04278874477777770077770007000700000000000
000880000188881001888810000880006880886d1111111111111111e111111e00009000011110000ddd1d004244440407777000070700000000070000000000
000111000100000001000000000111006666666de111111ee111111eee11e11e000000000110000001dd0d004444444407007000070000000000000000000000
00000000000000000007000000070000000c00000077760000000000000000000000000000000000007777000000770001111110011111100000000000000000
000000000000000000c7c00000c7c000000000000777776000666d00000000000220022008800880077777700000077011771111117711110000000000000000
00000000000000007777777070000070c00000c077777776066666d0000dd0002782288287788778777777770000077708878871088788710000000000000000
0000000000000000c77777c0c70007c00000000077777776066666d000ddd1002888888287777778777777770000077707877871078778710000000000000000
00000000000000000c777c00000000000000000077777776066666d000dd110028888882877777787777777770007777101b7111011b71010000000000000000
0000000000000000077c77000770770000000000677777660d666dd000011000028888200877778077777777777777770077b0000077b0000000000000000000
0000000000000000c70007c0c70007c0c00000c00677766000dddd00000000000028820000877800077777700777777010333b0010333b000000000000000000
000000000000000000000000000000000000000000666600000000000000000000022000000880000077770000777700013310b0013310b00000000000000000
00000000000000000000000000000000010101010101010101010101010111306100310101223241004142520122324120509112011020010101010101010101
01010150104142525050010101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000001010101010101010101010101010101500000414100000000000000a0000000005000a0410031010101010101010101
01010150a00000002050010101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000001010101010101010101010101010101504000000000000000a600000000000000610000000000010101010101010101
01010150000000000050010101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000010101010101010101010101010101010123330000000000000096000000000000610000000031010101010101010101
01223200008292a20020010101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000010101010101010101010101010101015001012333300000000000000000000000610096000000200101010101010110
a0000000008393a30021010101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000010101010101010101010101010101010101010101010123333000308080808080500000000000004141a02001223200
00304350005050500050010101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000010101010101010101010101010101010101010101010101010101502333818181505600000000808080808080808043
53010150808080808050010101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000010101010101010101010101010101010101010101010101010101010101010101508080808050233381818181435301
01010150233381812101010101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000010101010101010101010101010101010101010101010101010101010101010101501181435350010101010101010101
01010101010101015050010101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000010101010101010101010101010101010101010101010101010101010101010101500101010150010101010101010101
01010101010101010101010101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000010101010101010101010101010101010101010101010101010101010101010101010101010150010101010101010101
01010101010101010101010101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
00000000000000000000000000000000010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101
01010101010101010101010101000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__gff__
008080808081808080800000000000008180808080818080808000000000000082c28884c4c80000000000000000000082c28884c4c80000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
0000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__map__
1010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010101022051010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010051010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010100100000210101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101022230000261310101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010051010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101004000000361210101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010051010101005050510100510100505101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101000003435051010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010051010101005102223242510101005101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010050504130505050505232405051010101010101010101010101010101010101010101010101010101010101010101010101010101010101010051001242505140000000014021010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101004000a1414140a000002101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010222300000005000000000000001405101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101032330000000000006454101010101010101010101010101010101010101010101010101010101010101010101010101010222314001414000000000005000000000000000005101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010100403400000340505101010101010101010101010101010101010101010101010101010101010101010101010102223000000000000000000000015000000000000006b05101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010100510050405050504051010101010101010101010101010101010101010101010101010101010101010101010102223190000002600000000050000000015000000000065650505101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010100808080808121010101010101010101010101010101010101010101010101010101010101022251022230000000000003600343303150000036515000000650003121010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010103018183435101010101010101010101010101010101010101010101010101010101010101004001400000000000012050505101010053235101005323303033110101005101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010101010101010101010101010101010101010101010101010101010101010101010101010222300000000000000031210101010101010051010101005050510051005050505101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010101010101010101010101010101010101010101010101010101010101010101010102019000000000000030931101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010101010101010101010101010101010101010101010101010101010101010101010010000000000033435101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010101010101010101010101010101010101010101010101010101010051010101001000000003435101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010101010101010101010101010101010101010101010101010101023052425222300000000121010101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010101010101010101010101010101010101010101010222314141400160000000000000012101010101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010101010101010101010101010101010101010101010040000000000160000000000093110101010101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010101010101010101010101010101010101010101010040000000000050000003435101010101010101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010101005251010101010101010101010101010101010040000000000050000131010101010101010101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101005222307001414240510101010101010101005102223000000006900000003121010101010101010101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010050501000017000000000705101010101010101005050000000005000000003110101010101010101010101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010050027000000000000001705101010101010100544000000000016000334351010101010101010101010101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
101005113703030b1a1b00003b051010101010101010050000006a0016311010101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1005050505100505050505050505051010101010101005000000001310101010051010101010101010101010101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010051010101010101010101005101010101010101005330303000016242510101010101010101010101010101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010051010101010101010101010101010100510050505050505040005000005050505051005101010101010101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010101010101010101010101010101010101005101010040000000000051010101010101010101010101010101010101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010101010101010101010101010101010101005101010323300006900051402101010101010101010101010101005101010101010101010101010101010101010101010101010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
1010101010101010101010101010101010101010101010101010101030030000160013101010101010101010101010101005101010101010101010101010101010101010050505051010101010000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
__sfx__
010100001d120306203762037620366201662026620236200e62009620116202c620286201b620136201262007550046200762008620000000000000000000000000000000000000000000000000000000000000
000100000b1400e1401014013140141002d600216001a6001260007600026000a600096000f6001f6002460000600246000060026600286001760015600146000060014600006000060000600006000060000600
90010000262552525523255202551d25517255102550d25508255002550c205002050020500205002050020500205002050020500205002050020500205002050020500205002050020500205002050020500205
000200003763130631256312363121631206311f6311e6311d6311b6311a6311e63116631166310c6311b631116310f631096310e631136310a631086310c601026310b6010a6010000100001000010000100001
00050000246202662028620296202a6202a6202a6202a6202b61024610296101661020610076100961003610110001d0000000000000000000000000000000000000000000000000000000000000000000000000
000300001e75025700347503b7003d700347503f7003970034750007000070034740307002f700347302a70029700257002370023700007000070000700007000070000700007000070000700007000070000700
000300003d7303d7203d7100000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000200002e15031150341503515034150321502d15028150211501d1501815014140111300f1200d1100a11009100081000010000100001000010000100001000010000100001000010000100001000010000100
000200001143110441104511245112451154511645117451184511a4511c4411d4411f431204312342125421274112a4112340122401224010940102401004010040100401004010040100401004010040100401
48020000107500d720087300261002600016000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000500002625025250242502725024250222502225024250222501f2501b2501f2501b2501a250172501a250172501425011250102501625014250122500f24014240112300e2300b23008220062200421000200
0002000037650301502e1502a150221501e6501c6501b6401b6301a6201a610186101861000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000000
000500001b350253501f3502b35026350323502a350343502e350393502f350393302a3002c3002e30030300313002c3000030000300003000030000300003000030000300003000030000300003000030000300
00020000036310b33114331073311a3310b3311d331113311d33115321113111c3011b3010030113301003010a301073010930119301003011e301003010c3010c3010b3010a3010a3010a301003010030100301
__music__
00 01424344

