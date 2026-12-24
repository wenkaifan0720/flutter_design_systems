((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
peF(d){var x,w
A:{x=null
if(d instanceof A.ta){w=d.L.e
x=w.a
x=x==null?null:x.d
break A}if(d instanceof E.pR){w=d.bz.e
if(!(w==null)){x=w.a
x=x==null?null:x.d}break A}break A}return x},
q4v(d){var x
A:{if(C.b3===d||C.bW===d){x=0.705
break A}if(C.bD===d||C.cR===d){x=0.7109375
break A}if(C.cG===d){x=0.7
break A}if(C.cS===d){x=0.714
break A}x=null}return x},
q4t(d){var x,w,v
A:{if(d instanceof A.ta){x=d.L
w=x.r
v=x.w
v.toString
x=new A.egB([w,v,x.x,x.Q,d.b8,d.aQ,x.z,x.as,x.at,x.ax,d.ct$,y.a.a(A.P.prototype.ga6.call(d)),d.gI()])
break A}if(d instanceof E.pR){x=d.bz
w=x.r
v=x.w
v.toString
x=new A.byb([w,v,x.x,d.cO,x.z,x.as,x.at,x.ax,d.aj,y.a.a(A.P.prototype.ga6.call(d)),d.gI()])
break A}x=new A.v(y.a.a(A.P.prototype.ga6.call(d)),d.gI())
break A}return x},
q4u(d){var x,w,v,u
A:{x=!1
if(d instanceof A.ta){x=d.ct$
x=x<=0
w=d}else w=null
v=!1
if(x){x=B.pHe(w)||y.a.a(A.P.prototype.ga6.call(w)).d<w.apF(C.zR)*1.5
break A}if(d instanceof E.pR){x=d.cO===1
u=d}else{u=null
x=!1}if(x){x=u.bz
if(x.l7().gb7()>0){v=y.a.a(A.P.prototype.ga6.call(u))
x=A.ac(x.l7().gb7(),v.c,v.d)<x.l7().gb7()*1.5}else x=v
break A}x=v
break A}return x},
bJ:function bJ(d,e,f){this.e=d
this.c=e
this.a=f},
deK:function deK(d,e,f,g,h,i){var _=this
_.v=d
_.a4=e
_.bI=_.bt=_.b5=_.aj=null
_.un$=f
_.v$=g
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
hGR:function hGR(d){this.a=d},
eij:function eij(){},
pH3(d){var x,w={}
w.a=w.b=null
new B.nJG(w).$1(d)
x=w.b
return x==null?w.a:x},
qJ4(d){var x=d instanceof A.ta
if(x&&d.ct$>0)return!1
A:{if(x){x=d.apF(C.zR)
break A}if(d instanceof E.pR){x=d.cO===1?d.bz.l7().gb7():0
break A}x=0
break A}return x>0&&d.gI().b<x*1.5},
qJy(d){var x,w
A:{if(d instanceof A.ta){x=d.L
w=x.x
x=x.e
x.toString
x=B.px9(x)
x=w.W(x==null?14:x)
break A}if(d instanceof E.pR){x=d.bz
w=x.x
x=x.e
x=x==null?null:B.px9(x)
x=w.W(x==null?14:x)
break A}x=14
break A}return x},
pFf(d,e){var x,w,v=B.qJK(d)
if(v==null)return null
x=B.qJy(d)
w=Math.floor(v+0.5)
return new A.egH(w,w-e*x)},
qJK(d){var x,w
if(d instanceof A.ta&&d.ct$>0||d.fy==null)return null
x=B.pxi(d)
if(x==null)return d.hZ(y.a.a(A.P.prototype.ga6.call(d)),C.aQ)
try{w=x.b.a.pD(C.aQ)
return w}finally{x.l()}},
pHe(d){var x,w
if(d instanceof A.ta){w=d.ct$
w=w>0||d.fy==null}else w=!0
if(w)return!1
w=B.pxi(d)
w.toString
x=w
try{w=x.r8().length
return w===1}finally{x.l()}},
pxi(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null
A:{if(d instanceof A.ta){x=d.L
w=x.e
w.toString
v=x.r
u=x.w
u.toString
t=x.x
s=x.Q
r=d.b8===C.V?"\u2026":k
q=x.z
p=x.as
o=x.at
o=A.cD(r,q,s,p,w,v,u,x.ax,t,o)
t=y.a
x=t.a(A.P.prototype.ga6.call(d))
w=d.aQ||d.b8===C.V?t.a(A.P.prototype.ga6.call(d)).b:1/0
o.r_(w,x.a)
x=o
break A}n=d instanceof E.pR
m=k
if(n){m=d.bz.e
x=m
x=x!=null}else x=!1
if(x){l=n?m:d.bz.e
if(l==null)l=y.k.a(l)
x=d.bz
w=x.r
v=x.w
v.toString
u=x.x
t=d.cO===1?1:k
s=x.z
r=x.as
q=x.at
q=A.cD(k,s,t,r,l,w,v,x.ax,u,q)
q.kF(d.cO===1?1/0:Math.max(0,y.a.a(A.P.prototype.ga6.call(d)).b-d.aj-1))
x=q
break A}x=k
break A}return x},
px9(d){var x={}
x.a=null
new B.nvP(x).$2(d,null)
x=x.a
if(x==null){x=d.a
x=x==null?null:x.r}return x},
qJ3(d){var x,w=A.aL(new A.mT(d),y.i.m("b2.E"))
if(w.length!==1)return!1
x=C.d.gcQ(w)
return x>=57344&&x<=63743||x>=983040},
nJG:function nJG(d){this.a=d},
nvP:function nvP(d){this.a=d},
peA(d,e){var x,w,v
for(x=d.length,w=0;w<d.length;d.length===x||(0,A.A)(d),++w){v=d[w]
if(v.bxC(e)&&v.d!=null)return v.d}return null}},D,E
A=c[0]
C=c[2]
B=a.updateHolder(c[316],B)
D=c[1499]
E=c[388]
B.bJ.prototype={
aI(d){var x,w=null,v=d.q(y.p)
v=v==null?w:v.f
if(v==null)v=D.agH
x=new A.aw(w,y.F)
x.ao(w,y.d)
x=new B.deK(this.e,v,!1,w,new A.b3(),x)
x.aH()
x.sbi(w)
return x},
aZ(d,e){var x
e.scTk(this.e)
x=d.q(y.p)
x=x==null?null:x.f
e.sapg(x==null?D.agH:x)}}
B.deK.prototype={
scTk(d){if(d==this.v)return
this.v=d
this.aX4()},
sapg(d){if(A.bx(d,this.a4))return
this.a4=d
this.aX4()},
aX4(){this.aX5()
this.bw()
this.dA()},
b1Z(d){var x,w,v=B.peA(this.a4,d)
if(v!=null)return v
if(d!=null){x=D.eo1.u(0,C.A.hE(d,"packages/")?A.eF(A.a(d.split("/"),y.x),2,null,y.w).an(0,"/"):d)
if(x!=null)return x}w=this.v
return w==null?B.q4v(A.bb()):w},
bWq(d){var x,w,v,u=this
A:{if(d instanceof A.ta){x=d.L.e
x.toString
break A}if(d instanceof E.pR){w=d.bz.e
x=w
break A}x=null
break A}v=B.q4t(d)
if(d===u.aj&&x==u.b5&&v.j(0,u.bt))return u.bI
u.aj=d
u.b5=x
u.bt=v
return u.bI=B.qJ4(d)||B.pHe(d)?B.pFf(d,u.b1Z(B.peF(d))):null},
aX5(){var x=this
x.bI=x.bt=x.b5=x.aj=null},
bx(){this.aX5()
this.o5()},
gaDo(){var x,w,v,u,t,s,r=this,q=r.v$
if(q==null||q.fy==null||r.fy==null)return 0
x=B.pH3(q)
if(x==null)return 0
w=r.bWq(x)
if(w==null)return 0
v=x.cq(q)
u=A.dI(v,new A.q(0,w.b))
t=A.dI(v,new A.q(0,w.a))
s=r.gI().b/2-(u.b+t.b)/2
return isFinite(s)?s:0},
b75(d){var x,w,v,u,t=this.v$
if(t==null||t.fy==null)return 0
x=B.pH3(t)
if(x==null||!B.q4u(x))return 0
w=B.pFf(x,this.b1Z(B.peF(x)))
if(w==null)return 0
v=x.cq(t)
u=d/2-(A.dI(v,new A.q(0,w.b)).b+A.dI(v,new A.q(0,w.a)).b)/2
return isFinite(u)?u:0},
hM(d){var x=this.ZK(d)
return x==null?null:x+this.b75(this.gI().b)},
fU(d,e){var x,w=this.v$
if(w==null)return null
x=w.hZ(d,e)
if(x==null)return null
return x+this.b75(w.Z(C.aE,d,w.gc3()).b)},
K(d,e){var x=this.v$
if(x!=null)d.eu(x,new A.q(e.a+0,e.b+this.gaDo()))},
cK(d,e){var x=this.v$
if(x==null)return!1
return d.j2(new B.hGR(x),new A.q(0,this.gaDo()),e)},
iJ(d,e){e.j1(0,this.gaDo(),0,1)}}
B.eij.prototype={
aY(d){this.nI(d)
$.hz.hi$.a.G(0,this.gu5())},
aC(){$.hz.hi$.a.aw(0,this.gu5())
this.mM()}}
var z=a.updateTypes([])
B.hGR.prototype={
$2(d,e){return this.a.dd(d,e)},
$S:21}
B.nJG.prototype={
$1(d){var x=this.a
if(x.b!=null)return
if(d instanceof E.pR&&d.fy!=null){x.b=d
return}if(x.a==null&&d instanceof A.ta&&d.fy!=null&&!B.qJ3(d.L.e.vR(!1)))x.a=d
d.e8(this)},
$S:34}
B.nvP.prototype={
$2(d,e){var x,w,v=d.a,u=v==null?null:v.r
if(u==null)u=e
if(d instanceof A.bP){v=d.b
v=v==null?null:v.length!==0
if(v===!0){this.a.a=u
return!1}v=d.c
if(v==null)v=D.eeu
x=v.length
w=0
for(;w<v.length;v.length===x||(0,A.A)(v),++w)if(!this.$2(v[w],u))return!1}return!0},
$S:1821};(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(B.bJ,A.b1)
w(B.eij,A.jW)
w(B.deK,B.eij)
v(A.dU,[B.hGR,B.nvP])
w(B.nJG,A.d6)
x(B.eij,A.JI)})()
A.cv(b.typeUniverse,JSON.parse('{"bJ":{"b1":[],"aR":[],"b":[]},"deK":{"H":[],"bB":["H"],"P":[],"aU":[]},"YM":{"aK":[],"aP":[],"b":[]}}'))
var y={a:A.M("B"),d:A.M("cG"),k:A.M("fM"),x:A.M("o<m>"),F:A.M("aw<cG>"),p:A.M("YM"),i:A.M("mT"),w:A.M("m")};(function constants(){var x=a.makeConstList
D.eeu=x([],A.M("o<fM>"))
D.agH=x([],A.M("o<iN>"))
D.eCl={"SF Pro":0,"SF Compact":1,Roboto:2,"Segoe UI":3,"Ubuntu Sans":4,Ubuntu:5,"Adwaita Sans":6,Cantarell:7,"Noto Sans":8,"DejaVu Sans":9,Inter:10,Lato:11,Merriweather:12,Montserrat:13,"Playfair Display":14,"Open Sans":15,Poppins:16,Lora:17,Raleway:18,"Noto Serif":19,"Source Sans 3":20,Nunito:21,"Source Serif 4":22,"IBM Plex Sans":23,"Work Sans":24,"Instrument Serif":25,"DM Sans":26,Manrope:27,"Roboto Mono":28,"Plus Jakarta Sans":29,Geist:30,"JetBrains Mono":31,"Space Grotesk":32,"Public Sans":33,"IBM Plex Mono":34,Figtree:35,Outfit:36,Rubik:37,Sora:38,Jost:39,Barlow:40,"Atkinson Hyperlegible Next":41,"Bricolage Grotesque":42,"Jersey 15":43,Caveat:44,Bangers:45}
D.eo1=new A.az(D.eCl,[0.705,0.667,0.7109375,0.7,0.693,0.693,0.728,0.694,0.714,0.729,0.728,0.717,0.743,0.7,0.708,0.714,0.698,0.7,0.71,0.714,0.66,0.711,0.67,0.698,0.66,0.72,0.7,0.72,0.711,0.745,0.71,0.73,0.7,0.723,0.698,0.7,0.676,0.7,0.73,0.7,0.7,0.668,0.66,0.556,0.72,0.74],A.M("az<m,p>"))})()};
(a=>{a["J8mQVsQh3Qqg0SYszPvjOqwOiFA="]=a.current})($__dart_deferred_initializers__);