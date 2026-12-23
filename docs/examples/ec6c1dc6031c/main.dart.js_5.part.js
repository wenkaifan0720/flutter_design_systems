((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
paK(d){var x,w
A:{x=null
if(d instanceof A.t6){w=d.M.e
x=w.a
x=x==null?null:x.d
break A}if(d instanceof E.pP){w=d.bz.e
if(!(w==null)){x=w.a
x=x==null?null:x.d}break A}break A}return x},
q0r(d){var x
A:{if(C.b3===d||C.bW===d){x=0.705
break A}if(C.bD===d||C.cR===d){x=0.7109375
break A}if(C.cI===d){x=0.7
break A}if(C.cS===d){x=0.714
break A}x=null}return x},
q0p(d){var x,w,v
A:{if(d instanceof A.t6){x=d.M
w=x.r
v=x.w
v.toString
x=new A.efE([w,v,x.x,x.Q,d.ba,d.aQ,x.z,x.as,x.at,x.ax,d.ct$,y.a.a(A.Q.prototype.ga6.call(d)),d.gJ()])
break A}if(d instanceof E.pP){x=d.bz
w=x.r
v=x.w
v.toString
x=new A.bxU([w,v,x.x,d.cJ,x.z,x.as,x.at,x.ax,d.ak,y.a.a(A.Q.prototype.ga6.call(d)),d.gJ()])
break A}x=new A.v(y.a.a(A.Q.prototype.ga6.call(d)),d.gJ())
break A}return x},
q0q(d){var x,w,v,u
A:{x=!1
if(d instanceof A.t6){x=d.ct$
x=x<=0
w=d}else w=null
v=!1
if(x){x=B.pDi(w)||y.a.a(A.Q.prototype.ga6.call(w)).d<w.aoS(C.zF)*1.5
break A}if(d instanceof E.pP){x=d.cJ===1
u=d}else{u=null
x=!1}if(x){x=u.bz
if(x.l7().gb7()>0){v=y.a.a(A.Q.prototype.ga6.call(u))
x=A.ad(x.l7().gb7(),v.c,v.d)<x.l7().gb7()*1.5}else x=v
break A}x=v
break A}return x},
bJ:function bJ(d,e,f){this.e=d
this.c=e
this.a=f},
de1:function de1(d,e,f,g,h,i){var _=this
_.A=d
_.a5=e
_.bH=_.bt=_.b4=_.ak=null
_.uj$=f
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
hFe:function hFe(d){this.a=d},
ehh:function ehh(){},
pD7(d){var x,w={}
w.a=w.b=null
new B.nFU(w).$1(d)
x=w.b
return x==null?w.a:x},
qEN(d){var x=d instanceof A.t6
if(x&&d.ct$>0)return!1
A:{if(x){x=d.aoS(C.zF)
break A}if(d instanceof E.pP){x=d.cJ===1?d.bz.l7().gb7():0
break A}x=0
break A}return x>0&&d.gJ().b<x*1.5},
qFg(d){var x,w
A:{if(d instanceof A.t6){x=d.M
w=x.x
x=x.e
x.toString
x=B.pte(x)
x=w.W(x==null?14:x)
break A}if(d instanceof E.pP){x=d.bz
w=x.x
x=x.e
x=x==null?null:B.pte(x)
x=w.W(x==null?14:x)
break A}x=14
break A}return x},
pBj(d,e){var x,w,v=B.qFs(d)
if(v==null)return null
x=B.qFg(d)
w=Math.floor(v+0.5)
return new A.efK(w,w-e*x)},
qFs(d){var x,w
if(d instanceof A.t6&&d.ct$>0||d.fy==null)return null
x=B.ptn(d)
if(x==null)return d.i7(y.a.a(A.Q.prototype.ga6.call(d)),C.aQ)
try{w=x.b.a.pz(C.aQ)
return w}finally{x.l()}},
pDi(d){var x,w
if(d instanceof A.t6){w=d.ct$
w=w>0||d.fy==null}else w=!0
if(w)return!1
w=B.ptn(d)
w.toString
x=w
try{w=x.r8().length
return w===1}finally{x.l()}},
ptn(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null
A:{if(d instanceof A.t6){x=d.M
w=x.e
w.toString
v=x.r
u=x.w
u.toString
t=x.x
s=x.Q
r=d.ba===C.W?"\u2026":k
q=x.z
p=x.as
o=x.at
o=A.cD(r,q,s,p,w,v,u,x.ax,t,o)
t=y.a
x=t.a(A.Q.prototype.ga6.call(d))
w=d.aQ||d.ba===C.W?t.a(A.Q.prototype.ga6.call(d)).b:1/0
o.qV(w,x.a)
x=o
break A}n=d instanceof E.pP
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
t=d.cJ===1?1:k
s=x.z
r=x.as
q=x.at
q=A.cD(k,s,t,r,l,w,v,x.ax,u,q)
q.kC(d.cJ===1?1/0:Math.max(0,y.a.a(A.Q.prototype.ga6.call(d)).b-d.ak-1))
x=q
break A}x=k
break A}return x},
pte(d){var x={}
x.a=null
new B.ns6(x).$2(d,null)
x=x.a
if(x==null){x=d.a
x=x==null?null:x.r}return x},
qEM(d){var x,w=A.aL(new A.mT(d),y.i.m("b2.E"))
if(w.length!==1)return!1
x=C.d.gcS(w)
return x>=57344&&x<=63743||x>=983040},
nFU:function nFU(d){this.a=d},
ns6:function ns6(d){this.a=d},
paF(d,e){var x,w,v
for(x=d.length,w=0;w<d.length;d.length===x||(0,A.B)(d),++w){v=d[w]
if(v.bw9(e)&&v.d!=null)return v.d}return null}},D,E
A=c[0]
C=c[2]
B=a.updateHolder(c[314],B)
D=c[1496]
E=c[386]
B.bJ.prototype={
aJ(d){var x,w=null,v=d.q(y.p)
v=v==null?w:v.f
if(v==null)v=D.agn
x=new A.ay(w,y.F)
x.aq(w,y.d)
x=new B.de1(this.e,v,!1,w,new A.b5(),x)
x.aI()
x.sbj(w)
return x},
aY(d,e){var x
e.scRj(this.e)
x=d.q(y.p)
x=x==null?null:x.f
e.saou(x==null?D.agn:x)}}
B.de1.prototype={
scRj(d){if(d==this.A)return
this.A=d
this.aVY()},
saou(d){if(A.bA(d,this.a5))return
this.a5=d
this.aVY()},
aVY(){this.aVZ()
this.by()
this.dz()},
b0T(d){var x,w,v=B.paF(this.a5,d)
if(v!=null)return v
if(d!=null){x=D.enm.u(0,C.A.hE(d,"packages/")?A.eN(A.a(d.split("/"),y.x),2,null,y.w).an(0,"/"):d)
if(x!=null)return x}w=this.A
return w==null?B.q0r(A.bc()):w},
bUG(d){var x,w,v,u=this
A:{if(d instanceof A.t6){x=d.M.e
x.toString
break A}if(d instanceof E.pP){w=d.bz.e
x=w
break A}x=null
break A}v=B.q0p(d)
if(d===u.ak&&x==u.b4&&v.j(0,u.bt))return u.bH
u.ak=d
u.b4=x
u.bt=v
return u.bH=B.qEN(d)||B.pDi(d)?B.pBj(d,u.b0T(B.paK(d))):null},
aVZ(){var x=this
x.bH=x.bt=x.b4=x.ak=null},
bw(){this.aVZ()
this.o0()},
gaCu(){var x,w,v,u,t,s,r=this,q=r.A$
if(q==null||q.fy==null||r.fy==null)return 0
x=B.pD7(q)
if(x==null)return 0
w=r.bUG(x)
if(w==null)return 0
v=x.cq(q)
u=A.dJ(v,new A.p(0,w.b))
t=A.dJ(v,new A.p(0,w.a))
s=r.gJ().b/2-(u.b+t.b)/2
return isFinite(s)?s:0},
b5X(d){var x,w,v,u,t=this.A$
if(t==null||t.fy==null)return 0
x=B.pD7(t)
if(x==null||!B.q0q(x))return 0
w=B.pBj(x,this.b0T(B.paK(x)))
if(w==null)return 0
v=x.cq(t)
u=d/2-(A.dJ(v,new A.p(0,w.b)).b+A.dJ(v,new A.p(0,w.a)).b)/2
return isFinite(u)?u:0},
hR(d){var x=this.Zj(d)
return x==null?null:x+this.b5X(this.gJ().b)},
fZ(d,e){var x,w=this.A$
if(w==null)return null
x=w.i7(d,e)
if(x==null)return null
return x+this.b5X(w.Z(C.aE,d,w.gc3()).b)},
K(d,e){var x=this.A$
if(x!=null)d.ew(x,new A.p(e.a+0,e.b+this.gaCu()))},
cI(d,e){var x=this.A$
if(x==null)return!1
return d.j8(new B.hFe(x),new A.p(0,this.gaCu()),e)},
iR(d,e){e.jd(0,this.gaCu(),0,1)}}
B.ehh.prototype={
aZ(d){this.o1(d)
$.hx.hj$.a.G(0,this.gu1())},
aC(){$.hx.hj$.a.aw(0,this.gu1())
this.mW()}}
var z=a.updateTypes([])
B.hFe.prototype={
$2(d,e){return this.a.df(d,e)},
$S:21}
B.nFU.prototype={
$1(d){var x=this.a
if(x.b!=null)return
if(d instanceof E.pP&&d.fy!=null){x.b=d
return}if(x.a==null&&d instanceof A.t6&&d.fy!=null&&!B.qEM(d.M.e.vM(!1)))x.a=d
d.e9(this)},
$S:33}
B.ns6.prototype={
$2(d,e){var x,w,v=d.a,u=v==null?null:v.r
if(u==null)u=e
if(d instanceof A.bQ){v=d.b
v=v==null?null:v.length!==0
if(v===!0){this.a.a=u
return!1}v=d.c
if(v==null)v=D.edV
x=v.length
w=0
for(;w<v.length;v.length===x||(0,A.B)(v),++w)if(!this.$2(v[w],u))return!1}return!0},
$S:1801};(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(B.bJ,A.b1)
w(B.ehh,A.jU)
w(B.de1,B.ehh)
v(A.dX,[B.hFe,B.ns6])
w(B.nFU,A.d7)
x(B.ehh,A.JD)})()
A.cw(b.typeUniverse,JSON.parse('{"bJ":{"b1":[],"aR":[],"b":[]},"de1":{"H":[],"bB":["H"],"Q":[],"aU":[]},"Yv":{"aK":[],"aP":[],"b":[]}}'))
var y={a:A.M("A"),d:A.M("cH"),k:A.M("fL"),x:A.M("o<m>"),F:A.M("ay<cH>"),p:A.M("Yv"),i:A.M("mT"),w:A.M("m")};(function constants(){var x=a.makeConstList
D.edV=x([],A.M("o<fL>"))
D.agn=x([],A.M("o<iK>"))
D.eBF={"SF Pro":0,"SF Compact":1,Roboto:2,"Segoe UI":3,"Ubuntu Sans":4,Ubuntu:5,"Adwaita Sans":6,Cantarell:7,"Noto Sans":8,"DejaVu Sans":9,Inter:10,Lato:11,Merriweather:12,Montserrat:13,"Playfair Display":14,"Open Sans":15,Poppins:16,Lora:17,Raleway:18,"Noto Serif":19,"Source Sans 3":20,Nunito:21,"Source Serif 4":22,"IBM Plex Sans":23,"Work Sans":24,"Instrument Serif":25,"DM Sans":26,Manrope:27,"Roboto Mono":28,"Plus Jakarta Sans":29,Geist:30,"JetBrains Mono":31,"Space Grotesk":32,"Public Sans":33,"IBM Plex Mono":34,Figtree:35,Outfit:36,Rubik:37,Sora:38,Jost:39,Barlow:40,"Atkinson Hyperlegible Next":41,"Bricolage Grotesque":42,"Jersey 15":43,Caveat:44,Bangers:45}
D.enm=new A.az(D.eBF,[0.705,0.667,0.7109375,0.7,0.693,0.693,0.728,0.694,0.714,0.729,0.728,0.717,0.743,0.7,0.708,0.714,0.698,0.7,0.71,0.714,0.66,0.711,0.67,0.698,0.66,0.72,0.7,0.72,0.711,0.745,0.71,0.73,0.7,0.723,0.698,0.7,0.676,0.7,0.73,0.7,0.7,0.668,0.66,0.556,0.72,0.74],A.M("az<m,q>"))})()};
(a=>{a["9cG1FPPGZxp5uv86HNvmnejz8xc="]=a.current})($__dart_deferred_initializers__);