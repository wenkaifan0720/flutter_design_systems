((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
p3q(d){var x,w
A:{x=null
if(d instanceof A.u5){w=d.M.e
x=w.a
x=x==null?null:x.d
break A}if(d instanceof E.pJ){w=d.bw.e
if(!(w==null)){x=w.a
x=x==null?null:x.d}break A}break A}return x},
pTz(d){var x
A:{if(C.b2===d||C.bX===d){x=0.705
break A}if(C.bC===d||C.cP===d){x=0.7109375
break A}if(C.cH===d){x=0.7
break A}if(C.cQ===d){x=0.714
break A}x=null}return x},
pTx(d){var x,w,v
A:{if(d instanceof A.u5){x=d.M
w=x.r
v=x.w
v.toString
x=new A.edM([w,v,x.x,x.Q,d.ba,d.aQ,x.z,x.as,x.at,x.ax,d.cr$,y.a.a(A.Q.prototype.ga6.call(d)),d.gK()])
break A}if(d instanceof E.pJ){x=d.bw
w=x.r
v=x.w
v.toString
x=new A.bwI([w,v,x.x,d.cI,x.z,x.as,x.at,x.ax,d.ak,y.a.a(A.Q.prototype.ga6.call(d)),d.gK()])
break A}x=new A.v(y.a.a(A.Q.prototype.ga6.call(d)),d.gK())
break A}return x},
pTy(d){var x,w,v,u
A:{x=!1
if(d instanceof A.u5){x=d.cr$
x=x<=0
w=d}else w=null
v=!1
if(x){x=B.pvy(w)||y.a.a(A.Q.prototype.ga6.call(w)).d<w.aoq(C.zu)*1.5
break A}if(d instanceof E.pJ){x=d.cI===1
u=d}else{u=null
x=!1}if(x){x=u.bw
if(x.l2().gb7()>0){v=y.a.a(A.Q.prototype.ga6.call(u))
x=A.ad(x.l2().gb7(),v.c,v.d)<x.l2().gb7()*1.5}else x=v
break A}x=v
break A}return x},
bJ:function bJ(d,e,f){this.e=d
this.c=e
this.a=f},
dch:function dch(d,e,f,g,h,i){var _=this
_.A=d
_.a5=e
_.bK=_.bt=_.b4=_.ak=null
_.ud$=f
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
hCS:function hCS(d){this.a=d},
efo:function efo(){},
pvn(d){var x,w={}
w.a=w.b=null
new B.nyY(w).$1(d)
x=w.b
return x==null?w.a:x},
qwr(d){var x=d instanceof A.u5
if(x&&d.cr$>0)return!1
A:{if(x){x=d.aoq(C.zu)
break A}if(d instanceof E.pJ){x=d.cI===1?d.bw.l2().gb7():0
break A}x=0
break A}return x>0&&d.gK().b<x*1.5},
qwV(d){var x,w
A:{if(d instanceof A.u5){x=d.M
w=x.x
x=x.e
x.toString
x=B.plB(x)
x=w.W(x==null?14:x)
break A}if(d instanceof E.pJ){x=d.bw
w=x.x
x=x.e
x=x==null?null:B.plB(x)
x=w.W(x==null?14:x)
break A}x=14
break A}return x},
ptC(d,e){var x,w,v=B.qx6(d)
if(v==null)return null
x=B.qwV(d)
w=Math.floor(v+0.5)
return new A.edR(w,w-e*x)},
qx6(d){var x,w
if(d instanceof A.u5&&d.cr$>0||d.fy==null)return null
x=B.plK(d)
if(x==null)return d.ia(y.a.a(A.Q.prototype.ga6.call(d)),C.aQ)
try{w=x.b.a.pb(C.aQ)
return w}finally{x.l()}},
pvy(d){var x,w
if(d instanceof A.u5){w=d.cr$
w=w>0||d.fy==null}else w=!0
if(w)return!1
w=B.plK(d)
w.toString
x=w
try{w=x.r5().length
return w===1}finally{x.l()}},
plK(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null
A:{if(d instanceof A.u5){x=d.M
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
o=A.cC(r,q,s,p,w,v,u,x.ax,t,o)
t=y.a
x=t.a(A.Q.prototype.ga6.call(d))
w=d.aQ||d.ba===C.V?t.a(A.Q.prototype.ga6.call(d)).b:1/0
o.qR(w,x.a)
x=o
break A}n=d instanceof E.pJ
m=k
if(n){m=d.bw.e
x=m
x=x!=null}else x=!1
if(x){l=n?m:d.bw.e
if(l==null)l=y.k.a(l)
x=d.bw
w=x.r
v=x.w
v.toString
u=x.x
t=d.cI===1?1:k
s=x.z
r=x.as
q=x.at
q=A.cC(k,s,t,r,l,w,v,x.ax,u,q)
q.ky(d.cI===1?1/0:Math.max(0,y.a.a(A.Q.prototype.ga6.call(d)).b-d.ak-1))
x=q
break A}x=k
break A}return x},
plB(d){var x={}
x.a=null
new B.nle(x).$2(d,null)
x=x.a
if(x==null){x=d.a
x=x==null?null:x.r}return x},
qwq(d){var x,w=A.aL(new A.mP(d),y.i.m("b1.E"))
if(w.length!==1)return!1
x=C.d.gcT(w)
return x>=57344&&x<=63743||x>=983040},
nyY:function nyY(d){this.a=d},
nle:function nle(d){this.a=d},
p3l(d,e){var x,w,v
for(x=d.length,w=0;w<d.length;d.length===x||(0,A.A)(d),++w){v=d[w]
if(v.bvf(e)&&v.d!=null)return v.d}return null}},D,E
A=c[0]
C=c[2]
B=a.updateHolder(c[310],B)
D=c[1484]
E=c[381]
B.bJ.prototype={
aL(d){var x,w=null,v=d.q(y.p)
v=v==null?w:v.f
if(v==null)v=D.afS
x=new A.az(w,y.F)
x.au(w,y.d)
x=new B.dch(this.e,v,!1,w,new A.bc(),x)
x.aK()
x.sbm(w)
return x},
aY(d,e){var x
e.scPJ(this.e)
x=d.q(y.p)
x=x==null?null:x.f
e.sao2(x==null?D.afS:x)}}
B.dch.prototype={
scPJ(d){if(d==this.A)return
this.A=d
this.aVr()},
sao2(d){if(A.bx(d,this.a5))return
this.a5=d
this.aVr()},
aVr(){this.aVs()
this.bz()
this.dC()},
b0j(d){var x,w,v=B.p3l(this.a5,d)
if(v!=null)return v
if(d!=null){x=D.emi.u(0,C.A.hI(d,"packages/")?A.eX(A.a(d.split("/"),y.x),2,null,y.w).an(0,"/"):d)
if(x!=null)return x}w=this.A
return w==null?B.pTz(A.b7()):w},
bTG(d){var x,w,v,u=this
A:{if(d instanceof A.u5){x=d.M.e
x.toString
break A}if(d instanceof E.pJ){w=d.bw.e
x=w
break A}x=null
break A}v=B.pTx(d)
if(d===u.ak&&x==u.b4&&v.j(0,u.bt))return u.bK
u.ak=d
u.b4=x
u.bt=v
return u.bK=B.qwr(d)||B.pvy(d)?B.ptC(d,u.b0j(B.p3q(d))):null},
aVs(){var x=this
x.bK=x.bt=x.b4=x.ak=null},
bA(){this.aVs()
this.od()},
gaC4(){var x,w,v,u,t,s,r=this,q=r.A$
if(q==null||q.fy==null||r.fy==null)return 0
x=B.pvn(q)
if(x==null)return 0
w=r.bTG(x)
if(w==null)return 0
v=x.cu(q)
u=A.dK(v,new A.p(0,w.b))
t=A.dK(v,new A.p(0,w.a))
s=r.gK().b/2-(u.b+t.b)/2
return isFinite(s)?s:0},
b5m(d){var x,w,v,u,t=this.A$
if(t==null||t.fy==null)return 0
x=B.pvn(t)
if(x==null||!B.pTy(x))return 0
w=B.ptC(x,this.b0j(B.p3q(x)))
if(w==null)return 0
v=x.cu(t)
u=d/2-(A.dK(v,new A.p(0,w.b)).b+A.dK(v,new A.p(0,w.a)).b)/2
return isFinite(u)?u:0},
i3(d){var x=this.Ze(d)
return x==null?null:x+this.b5m(this.gK().b)},
h2(d,e){var x,w=this.A$
if(w==null)return null
x=w.ia(d,e)
if(x==null)return null
return x+this.b5m(w.a_(C.aE,d,w.gc3()).b)},
J(d,e){var x=this.A$
if(x!=null)d.ew(x,new A.p(e.a+0,e.b+this.gaC4()))},
cP(d,e){var x=this.A$
if(x==null)return!1
return d.jb(new B.hCS(x),new A.p(0,this.gaC4()),e)},
iV(d,e){e.jg(0,this.gaC4(),0,1)}}
B.efo.prototype={
aZ(d){this.oe(d)
$.hE.hv$.a.G(0,this.gtW())},
aC(){$.hE.hv$.a.aw(0,this.gtW())
this.n5()}}
var z=a.updateTypes([])
B.hCS.prototype={
$2(d,e){return this.a.dk(d,e)},
$S:22}
B.nyY.prototype={
$1(d){var x=this.a
if(x.b!=null)return
if(d instanceof E.pJ&&d.fy!=null){x.b=d
return}if(x.a==null&&d instanceof A.u5&&d.fy!=null&&!B.qwq(d.M.e.vE(!1)))x.a=d
d.ef(this)},
$S:35}
B.nle.prototype={
$2(d,e){var x,w,v=d.a,u=v==null?null:v.r
if(u==null)u=e
if(d instanceof A.bS){v=d.b
v=v==null?null:v.length!==0
if(v===!0){this.a.a=u
return!1}v=d.c
if(v==null)v=D.ecU
x=v.length
w=0
for(;w<v.length;v.length===x||(0,A.A)(v),++w)if(!this.$2(v[w],u))return!1}return!0},
$S:1781};(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(B.bJ,A.b2)
w(B.efo,A.kb)
w(B.dch,B.efo)
v(A.dY,[B.hCS,B.nle])
w(B.nyY,A.d6)
x(B.efo,A.Jo)})()
A.cA(b.typeUniverse,JSON.parse('{"bJ":{"b2":[],"aS":[],"b":[]},"dch":{"I":[],"bD":["I"],"Q":[],"aX":[]},"Y4":{"aJ":[],"aP":[],"b":[]}}'))
var y={a:A.M("B"),d:A.M("cL"),k:A.M("fK"),x:A.M("o<m>"),F:A.M("az<cL>"),p:A.M("Y4"),i:A.M("mP"),w:A.M("m")};(function constants(){var x=a.makeConstList
D.ecU=x([],A.M("o<fK>"))
D.afS=x([],A.M("o<iH>"))
D.eAx={"SF Pro":0,"SF Compact":1,Roboto:2,"Segoe UI":3,"Ubuntu Sans":4,Ubuntu:5,"Adwaita Sans":6,Cantarell:7,"Noto Sans":8,"DejaVu Sans":9,Inter:10,Lato:11,Merriweather:12,Montserrat:13,"Playfair Display":14,"Open Sans":15,Poppins:16,Lora:17,Raleway:18,"Noto Serif":19,"Source Sans 3":20,Nunito:21,"Source Serif 4":22,"IBM Plex Sans":23,"Work Sans":24,"Instrument Serif":25,"DM Sans":26,Manrope:27,"Roboto Mono":28,"Plus Jakarta Sans":29,Geist:30,"JetBrains Mono":31,"Space Grotesk":32,"Public Sans":33,"IBM Plex Mono":34,Figtree:35,Outfit:36,Rubik:37,Sora:38,Jost:39,Barlow:40,"Atkinson Hyperlegible Next":41,"Bricolage Grotesque":42,"Jersey 15":43,Caveat:44,Bangers:45}
D.emi=new A.ay(D.eAx,[0.705,0.667,0.7109375,0.7,0.693,0.693,0.728,0.694,0.714,0.729,0.728,0.717,0.743,0.7,0.708,0.714,0.698,0.7,0.71,0.714,0.66,0.711,0.67,0.698,0.66,0.72,0.7,0.72,0.711,0.745,0.71,0.73,0.7,0.723,0.698,0.7,0.676,0.7,0.73,0.7,0.7,0.668,0.66,0.556,0.72,0.74],A.M("ay<m,q>"))})()};
(a=>{a["AlolVKwRO6fTKSvTj0qk+g0/RRo="]=a.current})($__dart_deferred_initializers__);