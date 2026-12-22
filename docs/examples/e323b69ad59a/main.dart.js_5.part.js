((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
p3R(d){var x,w
A:{x=null
if(d instanceof A.u6){w=d.M.e
x=w.a
x=x==null?null:x.d
break A}if(d instanceof E.pK){w=d.bw.e
if(!(w==null)){x=w.a
x=x==null?null:x.d}break A}break A}return x},
pU1(d){var x
A:{if(C.b3===d||C.bX===d){x=0.705
break A}if(C.bC===d||C.cP===d){x=0.7109375
break A}if(C.cH===d){x=0.7
break A}if(C.cQ===d){x=0.714
break A}x=null}return x},
pU_(d){var x,w,v
A:{if(d instanceof A.u6){x=d.M
w=x.r
v=x.w
v.toString
x=new A.edS([w,v,x.x,x.Q,d.ba,d.aQ,x.z,x.as,x.at,x.ax,d.cr$,y.a.a(A.Q.prototype.ga6.call(d)),d.gK()])
break A}if(d instanceof E.pK){x=d.bw
w=x.r
v=x.w
v.toString
x=new A.bwO([w,v,x.x,d.cI,x.z,x.as,x.at,x.ax,d.ak,y.a.a(A.Q.prototype.ga6.call(d)),d.gK()])
break A}x=new A.v(y.a.a(A.Q.prototype.ga6.call(d)),d.gK())
break A}return x},
pU0(d){var x,w,v,u
A:{x=!1
if(d instanceof A.u6){x=d.cr$
x=x<=0
w=d}else w=null
v=!1
if(x){x=B.pvZ(w)||y.a.a(A.Q.prototype.ga6.call(w)).d<w.aoq(C.zu)*1.5
break A}if(d instanceof E.pK){x=d.cI===1
u=d}else{u=null
x=!1}if(x){x=u.bw
if(x.l3().gb7()>0){v=y.a.a(A.Q.prototype.ga6.call(u))
x=A.ad(x.l3().gb7(),v.c,v.d)<x.l3().gb7()*1.5}else x=v
break A}x=v
break A}return x},
bJ:function bJ(d,e,f){this.e=d
this.c=e
this.a=f},
dcm:function dcm(d,e,f,g,h,i){var _=this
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
hD4:function hD4(d){this.a=d},
efu:function efu(){},
pvO(d){var x,w={}
w.a=w.b=null
new B.nzm(w).$1(d)
x=w.b
return x==null?w.a:x},
qwW(d){var x=d instanceof A.u6
if(x&&d.cr$>0)return!1
A:{if(x){x=d.aoq(C.zu)
break A}if(d instanceof E.pK){x=d.cI===1?d.bw.l3().gb7():0
break A}x=0
break A}return x>0&&d.gK().b<x*1.5},
qxp(d){var x,w
A:{if(d instanceof A.u6){x=d.M
w=x.x
x=x.e
x.toString
x=B.pm1(x)
x=w.W(x==null?14:x)
break A}if(d instanceof E.pK){x=d.bw
w=x.x
x=x.e
x=x==null?null:B.pm1(x)
x=w.W(x==null?14:x)
break A}x=14
break A}return x},
pu2(d,e){var x,w,v=B.qxB(d)
if(v==null)return null
x=B.qxp(d)
w=Math.floor(v+0.5)
return new A.edX(w,w-e*x)},
qxB(d){var x,w
if(d instanceof A.u6&&d.cr$>0||d.fy==null)return null
x=B.pma(d)
if(x==null)return d.ia(y.a.a(A.Q.prototype.ga6.call(d)),C.aQ)
try{w=x.b.a.pc(C.aQ)
return w}finally{x.l()}},
pvZ(d){var x,w
if(d instanceof A.u6){w=d.cr$
w=w>0||d.fy==null}else w=!0
if(w)return!1
w=B.pma(d)
w.toString
x=w
try{w=x.r6().length
return w===1}finally{x.l()}},
pma(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null
A:{if(d instanceof A.u6){x=d.M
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
break A}n=d instanceof E.pK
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
q.kz(d.cI===1?1/0:Math.max(0,y.a.a(A.Q.prototype.ga6.call(d)).b-d.ak-1))
x=q
break A}x=k
break A}return x},
pm1(d){var x={}
x.a=null
new B.nlE(x).$2(d,null)
x=x.a
if(x==null){x=d.a
x=x==null?null:x.r}return x},
qwV(d){var x,w=A.aL(new A.mP(d),y.i.m("b2.E"))
if(w.length!==1)return!1
x=C.d.gcT(w)
return x>=57344&&x<=63743||x>=983040},
nzm:function nzm(d){this.a=d},
nlE:function nlE(d){this.a=d},
p3M(d,e){var x,w,v
for(x=d.length,w=0;w<d.length;d.length===x||(0,A.A)(d),++w){v=d[w]
if(v.bvo(e)&&v.d!=null)return v.d}return null}},D,E
A=c[0]
C=c[2]
B=a.updateHolder(c[310],B)
D=c[1484]
E=c[381]
B.bJ.prototype={
aL(d){var x,w=null,v=d.q(y.p)
v=v==null?w:v.f
if(v==null)v=D.afV
x=new A.ay(w,y.F)
x.au(w,y.d)
x=new B.dcm(this.e,v,!1,w,new A.bc(),x)
x.aK()
x.sbm(w)
return x},
aX(d,e){var x
e.scPV(this.e)
x=d.q(y.p)
x=x==null?null:x.f
e.sao2(x==null?D.afV:x)}}
B.dcm.prototype={
scPV(d){if(d==this.A)return
this.A=d
this.aVv()},
sao2(d){if(A.bx(d,this.a5))return
this.a5=d
this.aVv()},
aVv(){this.aVw()
this.bz()
this.dC()},
b0n(d){var x,w,v=B.p3M(this.a5,d)
if(v!=null)return v
if(d!=null){x=D.emj.u(0,C.A.hI(d,"packages/")?A.eX(A.a(d.split("/"),y.x),2,null,y.w).an(0,"/"):d)
if(x!=null)return x}w=this.A
return w==null?B.pU1(A.b7()):w},
bTR(d){var x,w,v,u=this
A:{if(d instanceof A.u6){x=d.M.e
x.toString
break A}if(d instanceof E.pK){w=d.bw.e
x=w
break A}x=null
break A}v=B.pU_(d)
if(d===u.ak&&x==u.b4&&v.j(0,u.bt))return u.bK
u.ak=d
u.b4=x
u.bt=v
return u.bK=B.qwW(d)||B.pvZ(d)?B.pu2(d,u.b0n(B.p3R(d))):null},
aVw(){var x=this
x.bK=x.bt=x.b4=x.ak=null},
bA(){this.aVw()
this.od()},
gaC6(){var x,w,v,u,t,s,r=this,q=r.A$
if(q==null||q.fy==null||r.fy==null)return 0
x=B.pvO(q)
if(x==null)return 0
w=r.bTR(x)
if(w==null)return 0
v=x.cu(q)
u=A.dK(v,new A.p(0,w.b))
t=A.dK(v,new A.p(0,w.a))
s=r.gK().b/2-(u.b+t.b)/2
return isFinite(s)?s:0},
b5p(d){var x,w,v,u,t=this.A$
if(t==null||t.fy==null)return 0
x=B.pvO(t)
if(x==null||!B.pU0(x))return 0
w=B.pu2(x,this.b0n(B.p3R(x)))
if(w==null)return 0
v=x.cu(t)
u=d/2-(A.dK(v,new A.p(0,w.b)).b+A.dK(v,new A.p(0,w.a)).b)/2
return isFinite(u)?u:0},
i3(d){var x=this.Zd(d)
return x==null?null:x+this.b5p(this.gK().b)},
h2(d,e){var x,w=this.A$
if(w==null)return null
x=w.ia(d,e)
if(x==null)return null
return x+this.b5p(w.a_(C.aE,d,w.gc3()).b)},
J(d,e){var x=this.A$
if(x!=null)d.ex(x,new A.p(e.a+0,e.b+this.gaC6()))},
cP(d,e){var x=this.A$
if(x==null)return!1
return d.jb(new B.hD4(x),new A.p(0,this.gaC6()),e)},
iV(d,e){e.jg(0,this.gaC6(),0,1)}}
B.efu.prototype={
aZ(d){this.oe(d)
$.hA.hp$.a.G(0,this.gtW())},
aC(){$.hA.hp$.a.aw(0,this.gtW())
this.n6()}}
var z=a.updateTypes([])
B.hD4.prototype={
$2(d,e){return this.a.dh(d,e)},
$S:22}
B.nzm.prototype={
$1(d){var x=this.a
if(x.b!=null)return
if(d instanceof E.pK&&d.fy!=null){x.b=d
return}if(x.a==null&&d instanceof A.u6&&d.fy!=null&&!B.qwV(d.M.e.vE(!1)))x.a=d
d.ef(this)},
$S:35}
B.nlE.prototype={
$2(d,e){var x,w,v=d.a,u=v==null?null:v.r
if(u==null)u=e
if(d instanceof A.bP){v=d.b
v=v==null?null:v.length!==0
if(v===!0){this.a.a=u
return!1}v=d.c
if(v==null)v=D.ecV
x=v.length
w=0
for(;w<v.length;v.length===x||(0,A.A)(v),++w)if(!this.$2(v[w],u))return!1}return!0},
$S:1782};(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(B.bJ,A.b1)
w(B.efu,A.kb)
w(B.dcm,B.efu)
v(A.dY,[B.hD4,B.nlE])
w(B.nzm,A.d6)
x(B.efu,A.Jo)})()
A.cA(b.typeUniverse,JSON.parse('{"bJ":{"b1":[],"aS":[],"b":[]},"dcm":{"I":[],"bD":["I"],"Q":[],"aX":[]},"Y5":{"aJ":[],"aO":[],"b":[]}}'))
var y={a:A.M("B"),d:A.M("cL"),k:A.M("fK"),x:A.M("o<m>"),F:A.M("ay<cL>"),p:A.M("Y5"),i:A.M("mP"),w:A.M("m")};(function constants(){var x=a.makeConstList
D.ecV=x([],A.M("o<fK>"))
D.afV=x([],A.M("o<iH>"))
D.eAy={"SF Pro":0,"SF Compact":1,Roboto:2,"Segoe UI":3,"Ubuntu Sans":4,Ubuntu:5,"Adwaita Sans":6,Cantarell:7,"Noto Sans":8,"DejaVu Sans":9,Inter:10,Lato:11,Merriweather:12,Montserrat:13,"Playfair Display":14,"Open Sans":15,Poppins:16,Lora:17,Raleway:18,"Noto Serif":19,"Source Sans 3":20,Nunito:21,"Source Serif 4":22,"IBM Plex Sans":23,"Work Sans":24,"Instrument Serif":25,"DM Sans":26,Manrope:27,"Roboto Mono":28,"Plus Jakarta Sans":29,Geist:30,"JetBrains Mono":31,"Space Grotesk":32,"Public Sans":33,"IBM Plex Mono":34,Figtree:35,Outfit:36,Rubik:37,Sora:38,Jost:39,Barlow:40,"Atkinson Hyperlegible Next":41,"Bricolage Grotesque":42,"Jersey 15":43,Caveat:44,Bangers:45}
D.emj=new A.az(D.eAy,[0.705,0.667,0.7109375,0.7,0.693,0.693,0.728,0.694,0.714,0.729,0.728,0.717,0.743,0.7,0.708,0.714,0.698,0.7,0.71,0.714,0.66,0.711,0.67,0.698,0.66,0.72,0.7,0.72,0.711,0.745,0.71,0.73,0.7,0.723,0.698,0.7,0.676,0.7,0.73,0.7,0.7,0.668,0.66,0.556,0.72,0.74],A.M("az<m,q>"))})()};
(a=>{a["1RLYgvmFvo0PnlxQvbmwAwbkAy0="]=a.current})($__dart_deferred_initializers__);