((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
o6z(d){var x,w
A:{x=null
if(d instanceof A.tQ){w=d.L.e
x=w.a
x=x==null?null:x.d
break A}if(d instanceof E.oY){w=d.bm.e
if(!(w==null)){x=w.a
x=x==null?null:x.d}break A}break A}return x},
oRF(d){var x
A:{if(C.b3===d||C.bZ===d){x=0.705
break A}if(C.bB===d||C.cR===d){x=0.7109375
break A}if(C.cG===d){x=0.7
break A}if(C.cL===d){x=0.714
break A}x=null}return x},
oRD(d){var x,w,v
A:{if(d instanceof A.tQ){x=d.L
w=x.r
v=x.w
v.toString
x=new A.dZE([w,v,x.x,x.Q,d.b3,d.aJ,x.z,x.as,x.at,x.ax,d.cs$,y.a.a(A.P.prototype.ga6.call(d)),d.gM()])
break A}if(d instanceof E.oY){x=d.bm
w=x.r
v=x.w
v.toString
x=new A.bpR([w,v,x.x,d.cB,x.z,x.as,x.at,x.ax,d.al,y.a.a(A.P.prototype.ga6.call(d)),d.gM()])
break A}x=new A.v(y.a.a(A.P.prototype.ga6.call(d)),d.gM())
break A}return x},
oRE(d){var x,w,v,u
A:{x=!1
if(d instanceof A.tQ){x=d.cs$
x=x<=0
w=d}else w=null
v=!1
if(x){x=B.ouK(w)||y.a.a(A.P.prototype.ga6.call(w)).d<w.ajt(C.yl)*1.5
break A}if(d instanceof E.oY){x=d.cB===1
u=d}else{u=null
x=!1}if(x){x=u.bm
if(x.kE().gaY()>0){v=y.a.a(A.P.prototype.ga6.call(u))
x=A.ab(x.kE().gaY(),v.c,v.d)<x.kE().gaY()*1.5}else x=v
break A}x=v
break A}return x},
bE:function bE(d,e,f){this.e=d
this.c=e
this.a=f},
d06:function d06(d,e,f,g,h,i){var _=this
_.A=d
_.a8=e
_.bQ=_.bt=_.b2=_.al=null
_.tf$=f
_.A$=g
_.dy=h
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=i
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
hhe:function hhe(d){this.a=d},
e09:function e09(){},
ouz(d){var x,w={}
w.a=w.b=null
new B.mHA(w).$1(d)
x=w.b
return x==null?w.a:x},
prY(d){var x=d instanceof A.tQ
if(x&&d.cs$>0)return!1
A:{if(x){x=d.ajt(C.yl)
break A}if(d instanceof E.oY){x=d.cB===1?d.bm.kE().gaY():0
break A}x=0
break A}return x>0&&d.gM().b<x*1.5},
psq(d){var x,w
A:{if(d instanceof A.tQ){x=d.L
w=x.x
x=x.e
x.toString
x=B.ol8(x)
x=w.Z(x==null?14:x)
break A}if(d instanceof E.oY){x=d.bm
w=x.x
x=x.e
x=x==null?null:B.ol8(x)
x=w.Z(x==null?14:x)
break A}x=14
break A}return x},
osQ(d,e){var x,w,v=B.psC(d)
if(v==null)return null
x=B.psq(d)
w=Math.floor(v+0.5)
return new A.dZJ(w,w-e*x)},
psC(d){var x,w
if(d instanceof A.tQ&&d.cs$>0||d.fy==null)return null
x=B.olh(d)
if(x==null)return d.hS(y.a.a(A.P.prototype.ga6.call(d)),C.aO)
try{w=x.b.a.pE(C.aO)
return w}finally{x.m()}},
ouK(d){var x,w
if(d instanceof A.tQ){w=d.cs$
w=w>0||d.fy==null}else w=!0
if(w)return!1
w=B.olh(d)
w.toString
x=w
try{w=x.rz().length
return w===1}finally{x.m()}},
olh(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null
A:{if(d instanceof A.tQ){x=d.L
w=x.e
w.toString
v=x.r
u=x.w
u.toString
t=x.x
s=x.Q
r=d.b3===C.W?"\u2026":k
q=x.z
p=x.as
o=x.at
o=A.cD(r,q,s,p,w,v,u,x.ax,t,o)
t=y.a
x=t.a(A.P.prototype.ga6.call(d))
w=d.aJ||d.b3===C.W?t.a(A.P.prototype.ga6.call(d)).b:1/0
o.qv(w,x.a)
x=o
break A}n=d instanceof E.oY
m=k
if(n){m=d.bm.e
x=m
x=x!=null}else x=!1
if(x){l=n?m:d.bm.e
if(l==null)l=y.k.a(l)
x=d.bm
w=x.r
v=x.w
v.toString
u=x.x
t=d.cB===1?1:k
s=x.z
r=x.as
q=x.at
q=A.cD(k,s,t,r,l,w,v,x.ax,u,q)
q.kh(d.cB===1?1/0:Math.max(0,y.a.a(A.P.prototype.ga6.call(d)).b-d.al-1))
x=q
break A}x=k
break A}return x},
ol8(d){var x={}
x.a=null
new B.muF(x).$2(d,null)
x=x.a
if(x==null){x=d.a
x=x==null?null:x.r}return x},
prX(d){var x,w=A.aM(new A.o9(d),y.i.l("ba.E"))
if(w.length!==1)return!1
x=C.d.gcQ(w)
return x>=57344&&x<=63743||x>=983040},
mHA:function mHA(d){this.a=d},
muF:function muF(d){this.a=d},
o6u(d,e){var x,w,v
for(x=d.length,w=0;w<d.length;d.length===x||(0,A.F)(d),++w){v=d[w]
if(v.bkU(e)&&v.d!=null)return v.d}return null}},D,E
A=c[0]
C=c[2]
B=a.updateHolder(c[296],B)
D=c[1369]
E=c[351]
B.bE.prototype={
aL(d){var x=d.q(y.p)
x=x==null?null:x.f
if(x==null)x=D.acs
x=new B.d06(this.e,x,!1,null,new A.bg(),A.aU())
x.aK()
x.sbr(null)
return x},
aZ(d,e){var x
e.scy6(this.e)
x=d.q(y.p)
x=x==null?null:x.f
e.saj6(x==null?D.acs:x)}}
B.d06.prototype={
scy6(d){if(d==this.A)return
this.A=d
this.aO6()},
saj6(d){if(A.bA(d,this.a8))return
this.a8=d
this.aO6()},
aO6(){this.aO7()
this.bD()
this.dz()},
aTG(d){var x,w,v=B.o6u(this.a8,d)
if(v!=null)return v
if(d!=null){x=D.e5R.v(0,C.A.i9(d,"packages/")?A.ft(A.a(d.split("/"),y.x),2,null,y.w).aD(0,"/"):d)
if(x!=null)return x}w=this.A
return w==null?B.oRF(A.b1()):w},
bHk(d){var x,w,v,u=this
A:{if(d instanceof A.tQ){x=d.L.e
x.toString
break A}if(d instanceof E.oY){w=d.bm.e
x=w
break A}x=null
break A}v=B.oRD(d)
if(d===u.al&&x==u.b2&&v.j(0,u.bt))return u.bQ
u.al=d
u.b2=x
u.bt=v
return u.bQ=B.prY(d)||B.ouK(d)?B.osQ(d,u.aTG(B.o6z(d))):null},
aO7(){var x=this
x.bQ=x.bt=x.b2=x.al=null},
by(){this.aO7()
this.pH()},
gavX(){var x,w,v,u,t,s,r=this,q=r.A$
if(q==null||q.fy==null||r.fy==null)return 0
x=B.ouz(q)
if(x==null)return 0
w=r.bHk(x)
if(w==null)return 0
v=x.cI(q)
u=A.ea(v,new A.p(0,w.b))
t=A.ea(v,new A.p(0,w.a))
s=r.gM().b/2-(u.b+t.b)/2
return isFinite(s)?s:0},
aYj(d){var x,w,v,u,t=this.A$
if(t==null||t.fy==null)return 0
x=B.ouz(t)
if(x==null||!B.oRE(x))return 0
w=B.osQ(x,this.aTG(B.o6z(x)))
if(w==null)return 0
v=x.cI(t)
u=d/2-(A.ea(v,new A.p(0,w.b)).b+A.ea(v,new A.p(0,w.a)).b)/2
return isFinite(u)?u:0},
hV(d){var x=this.WA(d)
return x==null?null:x+this.aYj(this.gM().b)},
fR(d,e){var x,w=this.A$
if(w==null)return null
x=w.hS(d,e)
if(x==null)return null
return x+this.aYj(w.a0(C.aE,d,w.gc4()).b)},
J(d,e){var x=this.A$
if(x!=null)d.f5(x,new A.p(e.a+0,e.b+this.gavX()))},
cP(d,e){var x=this.A$
if(x==null)return!1
return d.jf(new B.hhe(x),new A.p(0,this.gavX()),e)},
iZ(d,e){e.je(0,this.gavX(),0,1)}}
B.e09.prototype={
aV(d){this.qD(d)
$.ho.h8$.a.E(0,this.grX())},
az(){$.ho.h8$.a.ar(0,this.grX())
this.ov()}}
var z=a.updateTypes([])
B.hhe.prototype={
$2(d,e){return this.a.dr(d,e)},
$S:23}
B.mHA.prototype={
$1(d){var x=this.a
if(x.b!=null)return
if(d instanceof E.oY&&d.fy!=null){x.b=d
return}if(x.a==null&&d instanceof A.tQ&&d.fy!=null&&!B.prX(d.L.e.vk(!1)))x.a=d
d.eb(this)},
$S:35}
B.muF.prototype={
$2(d,e){var x,w,v=d.a,u=v==null?null:v.r
if(u==null)u=e
if(d instanceof A.bS){v=d.b
v=v==null?null:v.length!==0
if(v===!0){this.a.a=u
return!1}v=d.c
if(v==null)v=D.dYg
x=v.length
w=0
for(;w<v.length;v.length===x||(0,A.F)(v),++w)if(!this.$2(v[w],u))return!1}return!0},
$S:1662};(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(B.bE,A.be)
w(B.e09,A.kF)
w(B.d06,B.e09)
v(A.dX,[B.hhe,B.muF])
w(B.mHA,A.dc)
x(B.e09,A.HE)})()
A.cF(b.typeUniverse,JSON.parse('{"bE":{"be":[],"aV":[],"b":[]},"d06":{"I":[],"bK":["I"],"P":[],"aY":[]},"Vl":{"aI":[],"aO":[],"b":[]}}'))
var y={a:A.L("B"),k:A.L("fy"),x:A.L("o<l>"),p:A.L("Vl"),i:A.L("o9"),w:A.L("l")};(function constants(){var x=a.makeConstList
D.dYg=x([],A.L("o<fy>"))
D.acs=x([],A.L("o<iq>"))
D.ejV={"SF Pro":0,"SF Compact":1,Roboto:2,"Segoe UI":3,"Ubuntu Sans":4,Ubuntu:5,"Adwaita Sans":6,Cantarell:7,"Noto Sans":8,"DejaVu Sans":9,Inter:10,Lato:11,Merriweather:12,Montserrat:13,"Playfair Display":14,"Open Sans":15,Poppins:16,Lora:17,Raleway:18,"Noto Serif":19,"Source Sans 3":20,Nunito:21,"Source Serif 4":22,"IBM Plex Sans":23,"Work Sans":24,"Instrument Serif":25,"DM Sans":26,Manrope:27,"Roboto Mono":28,"Plus Jakarta Sans":29,Geist:30,"JetBrains Mono":31,"Space Grotesk":32,"Public Sans":33,"IBM Plex Mono":34,Figtree:35,Outfit:36,Rubik:37,Sora:38,Jost:39,Barlow:40,"Atkinson Hyperlegible Next":41,"Bricolage Grotesque":42,"Jersey 15":43,Caveat:44,Bangers:45}
D.e5R=new A.av(D.ejV,[0.705,0.667,0.7109375,0.7,0.693,0.693,0.728,0.694,0.714,0.729,0.728,0.717,0.743,0.7,0.708,0.714,0.698,0.7,0.71,0.714,0.66,0.711,0.67,0.698,0.66,0.72,0.7,0.72,0.711,0.745,0.71,0.73,0.7,0.723,0.698,0.7,0.676,0.7,0.73,0.7,0.7,0.668,0.66,0.556,0.72,0.74],A.L("av<l,t>"))})()};
(a=>{a["gFEzEBI/4HtBaySW5qsW5WxGQd8="]=a.current})($__dart_deferred_initializers__);