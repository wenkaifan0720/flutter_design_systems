((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
pdw(d){var x,w
A:{x=null
if(d instanceof A.ta){w=d.L.e
x=w.a
x=x==null?null:x.d
break A}if(d instanceof E.pR){w=d.bz.e
if(!(w==null)){x=w.a
x=x==null?null:x.d}break A}break A}return x},
q3g(d){var x
A:{if(C.b3===d||C.bW===d){x=0.705
break A}if(C.bD===d||C.cR===d){x=0.7109375
break A}if(C.cH===d){x=0.7
break A}if(C.cS===d){x=0.714
break A}x=null}return x},
q3e(d){var x,w,v
A:{if(d instanceof A.ta){x=d.L
w=x.r
v=x.w
v.toString
x=new A.ega([w,v,x.x,x.Q,d.ba,d.aQ,x.z,x.as,x.at,x.ax,d.ct$,y.a.a(A.P.prototype.ga6.call(d)),d.gI()])
break A}if(d instanceof E.pR){x=d.bz
w=x.r
v=x.w
v.toString
x=new A.by6([w,v,x.x,d.cK,x.z,x.as,x.at,x.ax,d.ak,y.a.a(A.P.prototype.ga6.call(d)),d.gI()])
break A}x=new A.v(y.a.a(A.P.prototype.ga6.call(d)),d.gI())
break A}return x},
q3f(d){var x,w,v,u
A:{x=!1
if(d instanceof A.ta){x=d.ct$
x=x<=0
w=d}else w=null
v=!1
if(x){x=B.pG2(w)||y.a.a(A.P.prototype.ga6.call(w)).d<w.apf(C.zN)*1.5
break A}if(d instanceof E.pR){x=d.cK===1
u=d}else{u=null
x=!1}if(x){x=u.bz
if(x.l7().gb7()>0){v=y.a.a(A.P.prototype.ga6.call(u))
x=A.ac(x.l7().gb7(),v.c,v.d)<x.l7().gb7()*1.5}else x=v
break A}x=v
break A}return x},
bJ:function bJ(d,e,f){this.e=d
this.c=e
this.a=f},
dev:function dev(d,e,f,g,h,i){var _=this
_.A=d
_.a5=e
_.bI=_.bt=_.b5=_.ak=null
_.um$=f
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
hGg:function hGg(d){this.a=d},
ehQ:function ehQ(){},
pFS(d){var x,w={}
w.a=w.b=null
new B.nIt(w).$1(d)
x=w.b
return x==null?w.a:x},
qHL(d){var x=d instanceof A.ta
if(x&&d.ct$>0)return!1
A:{if(x){x=d.apf(C.zN)
break A}if(d instanceof E.pR){x=d.cK===1?d.bz.l7().gb7():0
break A}x=0
break A}return x>0&&d.gI().b<x*1.5},
qIe(d){var x,w
A:{if(d instanceof A.ta){x=d.L
w=x.x
x=x.e
x.toString
x=B.pvX(x)
x=w.W(x==null?14:x)
break A}if(d instanceof E.pR){x=d.bz
w=x.x
x=x.e
x=x==null?null:B.pvX(x)
x=w.W(x==null?14:x)
break A}x=14
break A}return x},
pE3(d,e){var x,w,v=B.qIq(d)
if(v==null)return null
x=B.qIe(d)
w=Math.floor(v+0.5)
return new A.egg(w,w-e*x)},
qIq(d){var x,w
if(d instanceof A.ta&&d.ct$>0||d.fy==null)return null
x=B.pw5(d)
if(x==null)return d.hZ(y.a.a(A.P.prototype.ga6.call(d)),C.aQ)
try{w=x.b.a.pC(C.aQ)
return w}finally{x.l()}},
pG2(d){var x,w
if(d instanceof A.ta){w=d.ct$
w=w>0||d.fy==null}else w=!0
if(w)return!1
w=B.pw5(d)
w.toString
x=w
try{w=x.r7().length
return w===1}finally{x.l()}},
pw5(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null
A:{if(d instanceof A.ta){x=d.L
w=x.e
w.toString
v=x.r
u=x.w
u.toString
t=x.x
s=x.Q
r=d.ba===C.V?"\u2026":k
q=x.z
p=x.as
o=x.at
o=A.cD(r,q,s,p,w,v,u,x.ax,t,o)
t=y.a
x=t.a(A.P.prototype.ga6.call(d))
w=d.aQ||d.ba===C.V?t.a(A.P.prototype.ga6.call(d)).b:1/0
o.qX(w,x.a)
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
t=d.cK===1?1:k
s=x.z
r=x.as
q=x.at
q=A.cD(k,s,t,r,l,w,v,x.ax,u,q)
q.kF(d.cK===1?1/0:Math.max(0,y.a.a(A.P.prototype.ga6.call(d)).b-d.ak-1))
x=q
break A}x=k
break A}return x},
pvX(d){var x={}
x.a=null
new B.nuC(x).$2(d,null)
x=x.a
if(x==null){x=d.a
x=x==null?null:x.r}return x},
qHK(d){var x,w=A.aL(new A.mT(d),y.i.m("b2.E"))
if(w.length!==1)return!1
x=C.d.gcQ(w)
return x>=57344&&x<=63743||x>=983040},
nIt:function nIt(d){this.a=d},
nuC:function nuC(d){this.a=d},
pdr(d,e){var x,w,v
for(x=d.length,w=0;w<d.length;d.length===x||(0,A.A)(d),++w){v=d[w]
if(v.bwT(e)&&v.d!=null)return v.d}return null}},D,E
A=c[0]
C=c[2]
B=a.updateHolder(c[316],B)
D=c[1499]
E=c[388]
B.bJ.prototype={
aI(d){var x,w=null,v=d.q(y.p)
v=v==null?w:v.f
if(v==null)v=D.agB
x=new A.ax(w,y.F)
x.aq(w,y.d)
x=new B.dev(this.e,v,!1,w,new A.b4(),x)
x.aH()
x.sbi(w)
return x},
aZ(d,e){var x
e.scSi(this.e)
x=d.q(y.p)
x=x==null?null:x.f
e.saoS(x==null?D.agB:x)}}
B.dev.prototype={
scSi(d){if(d==this.A)return
this.A=d
this.aWv()},
saoS(d){if(A.bA(d,this.a5))return
this.a5=d
this.aWv()},
aWv(){this.aWw()
this.bx()
this.dz()},
b1p(d){var x,w,v=B.pdr(this.a5,d)
if(v!=null)return v
if(d!=null){x=D.enO.u(0,C.A.hE(d,"packages/")?A.eK(A.a(d.split("/"),y.x),2,null,y.w).an(0,"/"):d)
if(x!=null)return x}w=this.A
return w==null?B.q3g(A.bc()):w},
bVz(d){var x,w,v,u=this
A:{if(d instanceof A.ta){x=d.L.e
x.toString
break A}if(d instanceof E.pR){w=d.bz.e
x=w
break A}x=null
break A}v=B.q3e(d)
if(d===u.ak&&x==u.b5&&v.j(0,u.bt))return u.bI
u.ak=d
u.b5=x
u.bt=v
return u.bI=B.qHL(d)||B.pG2(d)?B.pE3(d,u.b1p(B.pdw(d))):null},
aWw(){var x=this
x.bI=x.bt=x.b5=x.ak=null},
bw(){this.aWw()
this.o2()},
gaCY(){var x,w,v,u,t,s,r=this,q=r.A$
if(q==null||q.fy==null||r.fy==null)return 0
x=B.pFS(q)
if(x==null)return 0
w=r.bVz(x)
if(w==null)return 0
v=x.cq(q)
u=A.dJ(v,new A.p(0,w.b))
t=A.dJ(v,new A.p(0,w.a))
s=r.gI().b/2-(u.b+t.b)/2
return isFinite(s)?s:0},
b6w(d){var x,w,v,u,t=this.A$
if(t==null||t.fy==null)return 0
x=B.pFS(t)
if(x==null||!B.q3f(x))return 0
w=B.pE3(x,this.b1p(B.pdw(x)))
if(w==null)return 0
v=x.cq(t)
u=d/2-(A.dJ(v,new A.p(0,w.b)).b+A.dJ(v,new A.p(0,w.a)).b)/2
return isFinite(u)?u:0},
hM(d){var x=this.Zw(d)
return x==null?null:x+this.b6w(this.gI().b)},
fU(d,e){var x,w=this.A$
if(w==null)return null
x=w.hZ(d,e)
if(x==null)return null
return x+this.b6w(w.Z(C.aE,d,w.gc2()).b)},
K(d,e){var x=this.A$
if(x!=null)d.es(x,new A.p(e.a+0,e.b+this.gaCY()))},
cH(d,e){var x=this.A$
if(x==null)return!1
return d.j0(new B.hGg(x),new A.p(0,this.gaCY()),e)},
iH(d,e){e.j4(0,this.gaCY(),0,1)}}
B.ehQ.prototype={
aY(d){this.o3(d)
$.hy.hi$.a.G(0,this.gu5())},
aC(){$.hy.hi$.a.aw(0,this.gu5())
this.mW()}}
var z=a.updateTypes([])
B.hGg.prototype={
$2(d,e){return this.a.dc(d,e)},
$S:21}
B.nIt.prototype={
$1(d){var x=this.a
if(x.b!=null)return
if(d instanceof E.pR&&d.fy!=null){x.b=d
return}if(x.a==null&&d instanceof A.ta&&d.fy!=null&&!B.qHK(d.L.e.vS(!1)))x.a=d
d.e7(this)},
$S:34}
B.nuC.prototype={
$2(d,e){var x,w,v=d.a,u=v==null?null:v.r
if(u==null)u=e
if(d instanceof A.bP){v=d.b
v=v==null?null:v.length!==0
if(v===!0){this.a.a=u
return!1}v=d.c
if(v==null)v=D.eei
x=v.length
w=0
for(;w<v.length;v.length===x||(0,A.A)(v),++w)if(!this.$2(v[w],u))return!1}return!0},
$S:1815};(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(B.bJ,A.b1)
w(B.ehQ,A.jW)
w(B.dev,B.ehQ)
v(A.dU,[B.hGg,B.nuC])
w(B.nIt,A.d6)
x(B.ehQ,A.JG)})()
A.cv(b.typeUniverse,JSON.parse('{"bJ":{"b1":[],"aR":[],"b":[]},"dev":{"H":[],"bB":["H"],"P":[],"aU":[]},"YG":{"aK":[],"aP":[],"b":[]}}'))
var y={a:A.M("B"),d:A.M("cG"),k:A.M("fM"),x:A.M("o<m>"),F:A.M("ax<cG>"),p:A.M("YG"),i:A.M("mT"),w:A.M("m")};(function constants(){var x=a.makeConstList
D.eei=x([],A.M("o<fM>"))
D.agB=x([],A.M("o<iK>"))
D.eC7={"SF Pro":0,"SF Compact":1,Roboto:2,"Segoe UI":3,"Ubuntu Sans":4,Ubuntu:5,"Adwaita Sans":6,Cantarell:7,"Noto Sans":8,"DejaVu Sans":9,Inter:10,Lato:11,Merriweather:12,Montserrat:13,"Playfair Display":14,"Open Sans":15,Poppins:16,Lora:17,Raleway:18,"Noto Serif":19,"Source Sans 3":20,Nunito:21,"Source Serif 4":22,"IBM Plex Sans":23,"Work Sans":24,"Instrument Serif":25,"DM Sans":26,Manrope:27,"Roboto Mono":28,"Plus Jakarta Sans":29,Geist:30,"JetBrains Mono":31,"Space Grotesk":32,"Public Sans":33,"IBM Plex Mono":34,Figtree:35,Outfit:36,Rubik:37,Sora:38,Jost:39,Barlow:40,"Atkinson Hyperlegible Next":41,"Bricolage Grotesque":42,"Jersey 15":43,Caveat:44,Bangers:45}
D.enO=new A.az(D.eC7,[0.705,0.667,0.7109375,0.7,0.693,0.693,0.728,0.694,0.714,0.729,0.728,0.717,0.743,0.7,0.708,0.714,0.698,0.7,0.71,0.714,0.66,0.711,0.67,0.698,0.66,0.72,0.7,0.72,0.711,0.745,0.71,0.73,0.7,0.723,0.698,0.7,0.676,0.7,0.73,0.7,0.7,0.668,0.66,0.556,0.72,0.74],A.M("az<m,q>"))})()};
(a=>{a["oeXD6tLphFqTjVjy0qSAsVJ97tI="]=a.current})($__dart_deferred_initializers__);