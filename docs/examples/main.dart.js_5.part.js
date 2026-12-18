((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
nHs(d){var x,w
A:{x=null
if(d instanceof A.to){w=d.L.e
x=w.a
x=x==null?null:x.d
break A}if(d instanceof E.oI){w=d.bo.e
if(!(w==null)){x=w.a
x=x==null?null:x.d}break A}break A}return x},
oqm(d){var x
A:{if(C.b2===d||C.bW===d){x=0.705
break A}if(C.bA===d||C.cN===d){x=0.7109375
break A}if(C.cE===d){x=0.7
break A}if(C.cI===d){x=0.714
break A}x=null}return x},
oqk(d){var x,w,v
A:{if(d instanceof A.to){x=d.L
w=x.r
v=x.w
v.toString
x=new A.dWK([w,v,x.x,x.Q,d.b4,d.aK,x.z,x.as,x.at,x.ax,d.cq$,y.a.a(A.O.prototype.ga6.call(d)),d.gM()])
break A}if(d instanceof E.oI){x=d.bo
w=x.r
v=x.w
v.toString
x=new A.bn5([w,v,x.x,d.cA,x.z,x.as,x.at,x.ax,d.al,y.a.a(A.O.prototype.ga6.call(d)),d.gM()])
break A}x=new A.v(y.a.a(A.O.prototype.ga6.call(d)),d.gM())
break A}return x},
oql(d){var x,w,v,u
A:{x=!1
if(d instanceof A.to){x=d.cq$
x=x<=0
w=d}else w=null
v=!1
if(x){x=B.o3h(w)||y.a.a(A.O.prototype.ga6.call(w)).d<w.ahT(C.y1)*1.5
break A}if(d instanceof E.oI){x=d.cA===1
u=d}else{u=null
x=!1}if(x){x=u.bo
if(x.kp().gaX()>0){v=y.a.a(A.O.prototype.ga6.call(u))
x=A.aa(x.kp().gaX(),v.c,v.d)<x.kp().gaX()*1.5}else x=v
break A}x=v
break A}return x},
bD:function bD(d,e,f){this.e=d
this.c=e
this.a=f},
cY7:function cY7(d,e,f,g,h,i){var _=this
_.A=d
_.a8=e
_.bN=_.bs=_.b1=_.al=null
_.rA$=f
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
hbB:function hbB(d){this.a=d},
dY7:function dY7(){},
o36(d){var x,w={}
w.a=w.b=null
new B.mjQ(w).$1(d)
x=w.b
return x==null?w.a:x},
p_u(d){var x=d instanceof A.to
if(x&&d.cq$>0)return!1
A:{if(x){x=d.ahT(C.y1)
break A}if(d instanceof E.oI){x=d.cA===1?d.bo.kp().gaX():0
break A}x=0
break A}return x>0&&d.gM().b<x*1.5},
p_X(d){var x,w
A:{if(d instanceof A.to){x=d.L
w=x.x
x=x.e
x.toString
x=B.nUM(x)
x=w.a_(x==null?14:x)
break A}if(d instanceof E.oI){x=d.bo
w=x.x
x=x.e
x=x==null?null:B.nUM(x)
x=w.a_(x==null?14:x)
break A}x=14
break A}return x},
o1p(d,e){var x,w,v=B.p08(d)
if(v==null)return null
x=B.p_X(d)
w=Math.floor(v+0.5)
return new A.dWP(w,w-e*x)},
p08(d){var x,w
if(d instanceof A.to&&d.cq$>0||d.fy==null)return null
x=B.nUV(d)
if(x==null)return d.hO(y.a.a(A.O.prototype.ga6.call(d)),C.aN)
try{w=x.b.a.p7(C.aN)
return w}finally{x.m()}},
o3h(d){var x,w
if(d instanceof A.to){w=d.cq$
w=w>0||d.fy==null}else w=!0
if(w)return!1
w=B.nUV(d)
w.toString
x=w
try{w=x.qW().length
return w===1}finally{x.m()}},
nUV(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null
A:{if(d instanceof A.to){x=d.L
w=x.e
w.toString
v=x.r
u=x.w
u.toString
t=x.x
s=x.Q
r=d.b4===C.X?"\u2026":k
q=x.z
p=x.as
o=x.at
o=A.cy(r,q,s,p,w,v,u,x.ax,t,o)
t=y.a
x=t.a(A.O.prototype.ga6.call(d))
w=d.aK||d.b4===C.X?t.a(A.O.prototype.ga6.call(d)).b:1/0
o.pX(w,x.a)
x=o
break A}n=d instanceof E.oI
m=k
if(n){m=d.bo.e
x=m
x=x!=null}else x=!1
if(x){l=n?m:d.bo.e
if(l==null)l=y.k.a(l)
x=d.bo
w=x.r
v=x.w
v.toString
u=x.x
t=d.cA===1?1:k
s=x.z
r=x.as
q=x.at
q=A.cy(k,s,t,r,l,w,v,x.ax,u,q)
q.jZ(d.cA===1?1/0:Math.max(0,y.a.a(A.O.prototype.ga6.call(d)).b-d.al-1))
x=q
break A}x=k
break A}return x},
nUM(d){var x={}
x.a=null
new B.m75(x).$2(d,null)
x=x.a
if(x==null){x=d.a
x=x==null?null:x.r}return x},
p_t(d){var x,w=A.aL(new A.nV(d),y.i.l("b7.E"))
if(w.length!==1)return!1
x=C.d.gcN(w)
return x>=57344&&x<=63743||x>=983040},
mjQ:function mjQ(d){this.a=d},
m75:function m75(d){this.a=d},
nHn(d,e){var x,w,v
for(x=d.length,w=0;w<d.length;d.length===x||(0,A.H)(d),++w){v=d[w]
if(v.bik(e)&&v.d!=null)return v.d}return null}},E,D
A=c[0]
C=c[2]
B=a.updateHolder(c[303],B)
E=c[360]
D=c[1395]
B.bD.prototype={
aJ(d){var x=d.q(y.p)
x=x==null?null:x.f
if(x==null)x=D.abW
x=new B.cY7(this.e,x,!1,null,new A.bc(),A.aR())
x.aI()
x.sbq(null)
return x},
b_(d,e){var x
e.scs8(this.e)
x=d.q(y.p)
x=x==null?null:x.f
e.sahx(x==null?D.abW:x)}}
B.cY7.prototype={
scs8(d){if(d==this.A)return
this.A=d
this.aMh()},
sahx(d){if(A.bv(d,this.a8))return
this.a8=d
this.aMh()},
aMh(){this.aMi()
this.bJ()
this.dr()},
aRS(d){var x,w,v=B.nHn(this.a8,d)
if(v!=null)return v
if(d!=null){x=D.e3F.v(0,C.A.i1(d,"packages/")?A.fm(A.a(d.split("/"),y.x),2,null,y.w).aD(0,"/"):d)
if(x!=null)return x}w=this.A
return w==null?B.oqm(A.aZ()):w},
bEm(d){var x,w,v,u=this
A:{if(d instanceof A.to){x=d.L.e
x.toString
break A}if(d instanceof E.oI){w=d.bo.e
x=w
break A}x=null
break A}v=B.oqk(d)
if(d===u.al&&x==u.b1&&v.i(0,u.bs))return u.bN
u.al=d
u.b1=x
u.bs=v
return u.bN=B.p_u(d)||B.o3h(d)?B.o1p(d,u.aRS(B.nHs(d))):null},
aMi(){var x=this
x.bN=x.bs=x.b1=x.al=null},
bA(){this.aMi()
this.pa()},
gaud(){var x,w,v,u,t,s,r=this,q=r.A$
if(q==null||q.fy==null||r.fy==null)return 0
x=B.o36(q)
if(x==null)return 0
w=r.bEm(x)
if(w==null)return 0
v=x.cJ(q)
u=A.e8(v,new A.p(0,w.b))
t=A.e8(v,new A.p(0,w.a))
s=r.gM().b/2-(u.b+t.b)/2
return isFinite(s)?s:0},
aWr(d){var x,w,v,u,t=this.A$
if(t==null||t.fy==null)return 0
x=B.o36(t)
if(x==null||!B.oql(x))return 0
w=B.o1p(x,this.aRS(B.nHs(x)))
if(w==null)return 0
v=x.cJ(t)
u=d/2-(A.e8(v,new A.p(0,w.b)).b+A.e8(v,new A.p(0,w.a)).b)/2
return isFinite(u)?u:0},
hR(d){var x=this.Vo(d)
return x==null?null:x+this.aWr(this.gM().b)},
fO(d,e){var x,w=this.A$
if(w==null)return null
x=w.hO(d,e)
if(x==null)return null
return x+this.aWr(w.a0(C.aC,d,w.gc1()).b)},
J(d,e){var x=this.A$
if(x!=null)d.f_(x,new A.p(e.a+0,e.b+this.gaud()))},
cM(d,e){var x=this.A$
if(x==null)return!1
return d.j5(new B.hbB(x),new A.p(0,this.gaud()),e)},
iM(d,e){e.j4(0,this.gaud(),0,1)}}
B.dY7.prototype={
aS(d){this.q4(d)
$.hz.h1$.a.E(0,this.gre())},
aw(){$.hz.h1$.a.az(0,this.gre())
this.o8()}}
var z=a.updateTypes([])
B.hbB.prototype={
$2(d,e){return this.a.df(d,e)},
$S:24}
B.mjQ.prototype={
$1(d){var x=this.a
if(x.b!=null)return
if(d instanceof E.oI&&d.fy!=null){x.b=d
return}if(x.a==null&&d instanceof A.to&&d.fy!=null&&!B.p_t(d.L.e.uH(!1)))x.a=d
d.e4(this)},
$S:34}
B.m75.prototype={
$2(d,e){var x,w,v=d.a,u=v==null?null:v.r
if(u==null)u=e
if(d instanceof A.bQ){v=d.b
v=v==null?null:v.length!==0
if(v===!0){this.a.a=u
return!1}v=d.c
if(v==null)v=D.dWe
x=v.length
w=0
for(;w<v.length;v.length===x||(0,A.H)(v),++w)if(!this.$2(v[w],u))return!1}return!0},
$S:1615};(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(B.bD,A.ba)
w(B.dY7,A.jU)
w(B.cY7,B.dY7)
v(A.dV,[B.hbB,B.m75])
w(B.mjQ,A.d8)
x(B.dY7,A.H3)})()
A.cz(b.typeUniverse,JSON.parse('{"bD":{"ba":[],"aT":[],"b":[]},"cY7":{"I":[],"bI":["I"],"O":[],"aY":[]},"TA":{"aF":[],"aM":[],"b":[]}}'))
var y={a:A.L("C"),k:A.L("fM"),x:A.L("o<l>"),p:A.L("TA"),i:A.L("nV"),w:A.L("l")};(function constants(){var x=a.makeConstList
D.dWe=x([],A.L("o<fM>"))
D.abW=x([],A.L("o<ic>"))
D.ehA={"SF Pro":0,"SF Compact":1,Roboto:2,"Segoe UI":3,"Ubuntu Sans":4,Ubuntu:5,"Adwaita Sans":6,Cantarell:7,"Noto Sans":8,"DejaVu Sans":9,Inter:10,Lato:11,Merriweather:12,Montserrat:13,"Playfair Display":14,"Open Sans":15,Poppins:16,Lora:17,Raleway:18,"Noto Serif":19,"Source Sans 3":20,Nunito:21,"Source Serif 4":22,"IBM Plex Sans":23,"Work Sans":24,"Instrument Serif":25,"DM Sans":26,Manrope:27,"Roboto Mono":28,"Plus Jakarta Sans":29,Geist:30,"JetBrains Mono":31,"Space Grotesk":32,"Public Sans":33,"IBM Plex Mono":34,Figtree:35,Outfit:36,Rubik:37,Sora:38,Jost:39,Barlow:40,"Atkinson Hyperlegible Next":41,"Bricolage Grotesque":42,"Jersey 15":43,Caveat:44,Bangers:45}
D.e3F=new A.av(D.ehA,[0.705,0.667,0.7109375,0.7,0.693,0.693,0.728,0.694,0.714,0.729,0.728,0.717,0.743,0.7,0.708,0.714,0.698,0.7,0.71,0.714,0.66,0.711,0.67,0.698,0.66,0.72,0.7,0.72,0.711,0.745,0.71,0.73,0.7,0.723,0.698,0.7,0.676,0.7,0.73,0.7,0.7,0.668,0.66,0.556,0.72,0.74],A.L("av<l,r>"))})()};
(a=>{a["Lb0OM15mYHI6f+VBSkgisAUOdPw="]=a.current})($__dart_deferred_initializers__);