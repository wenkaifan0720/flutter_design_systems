((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,B={
p4Z(d){var x,w
A:{x=null
if(d instanceof A.u6){w=d.M.e
x=w.a
x=x==null?null:x.d
break A}if(d instanceof E.pK){w=d.bw.e
if(!(w==null)){x=w.a
x=x==null?null:x.d}break A}break A}return x},
pVb(d){var x
A:{if(C.b4===d||C.bX===d){x=0.705
break A}if(C.bC===d||C.cP===d){x=0.7109375
break A}if(C.cH===d){x=0.7
break A}if(C.cQ===d){x=0.714
break A}x=null}return x},
pV9(d){var x,w,v
A:{if(d instanceof A.u6){x=d.M
w=x.r
v=x.w
v.toString
x=new A.eec([w,v,x.x,x.Q,d.ba,d.aQ,x.z,x.as,x.at,x.ax,d.cr$,y.a.a(A.P.prototype.ga6.call(d)),d.gK()])
break A}if(d instanceof E.pK){x=d.bw
w=x.r
v=x.w
v.toString
x=new A.bxg([w,v,x.x,d.cI,x.z,x.as,x.at,x.ax,d.ak,y.a.a(A.P.prototype.ga6.call(d)),d.gK()])
break A}x=new A.v(y.a.a(A.P.prototype.ga6.call(d)),d.gK())
break A}return x},
pVa(d){var x,w,v,u
A:{x=!1
if(d instanceof A.u6){x=d.cr$
x=x<=0
w=d}else w=null
v=!1
if(x){x=B.px7(w)||y.a.a(A.P.prototype.ga6.call(w)).d<w.aot(C.zw)*1.5
break A}if(d instanceof E.pK){x=d.cI===1
u=d}else{u=null
x=!1}if(x){x=u.bw
if(x.l4().gb7()>0){v=y.a.a(A.P.prototype.ga6.call(u))
x=A.ad(x.l4().gb7(),v.c,v.d)<x.l4().gb7()*1.5}else x=v
break A}x=v
break A}return x},
bJ:function bJ(d,e,f){this.e=d
this.c=e
this.a=f},
dcD:function dcD(d,e,f,g,h,i){var _=this
_.A=d
_.a5=e
_.bK=_.bt=_.b4=_.ak=null
_.uf$=f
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
hDs:function hDs(d){this.a=d},
efP:function efP(){},
pwX(d){var x,w={}
w.a=w.b=null
new B.nAq(w).$1(d)
x=w.b
return x==null?w.a:x},
qy4(d){var x=d instanceof A.u6
if(x&&d.cr$>0)return!1
A:{if(x){x=d.aot(C.zw)
break A}if(d instanceof E.pK){x=d.cI===1?d.bw.l4().gb7():0
break A}x=0
break A}return x>0&&d.gK().b<x*1.5},
qyy(d){var x,w
A:{if(d instanceof A.u6){x=d.M
w=x.x
x=x.e
x.toString
x=B.pn9(x)
x=w.W(x==null?14:x)
break A}if(d instanceof E.pK){x=d.bw
w=x.x
x=x.e
x=x==null?null:B.pn9(x)
x=w.W(x==null?14:x)
break A}x=14
break A}return x},
pvb(d,e){var x,w,v=B.qyK(d)
if(v==null)return null
x=B.qyy(d)
w=Math.floor(v+0.5)
return new A.eeh(w,w-e*x)},
qyK(d){var x,w
if(d instanceof A.u6&&d.cr$>0||d.fy==null)return null
x=B.pni(d)
if(x==null)return d.ia(y.a.a(A.P.prototype.ga6.call(d)),C.aQ)
try{w=x.b.a.pc(C.aQ)
return w}finally{x.l()}},
px7(d){var x,w
if(d instanceof A.u6){w=d.cr$
w=w>0||d.fy==null}else w=!0
if(w)return!1
w=B.pni(d)
w.toString
x=w
try{w=x.r6().length
return w===1}finally{x.l()}},
pni(d){var x,w,v,u,t,s,r,q,p,o,n,m,l,k=null
A:{if(d instanceof A.u6){x=d.M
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
o=A.cC(r,q,s,p,w,v,u,x.ax,t,o)
t=y.a
x=t.a(A.P.prototype.ga6.call(d))
w=d.aQ||d.ba===C.W?t.a(A.P.prototype.ga6.call(d)).b:1/0
o.qS(w,x.a)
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
q.kA(d.cI===1?1/0:Math.max(0,y.a.a(A.P.prototype.ga6.call(d)).b-d.ak-1))
x=q
break A}x=k
break A}return x},
pn9(d){var x={}
x.a=null
new B.nmH(x).$2(d,null)
x=x.a
if(x==null){x=d.a
x=x==null?null:x.r}return x},
qy3(d){var x,w=A.aL(new A.mP(d),y.i.m("b2.E"))
if(w.length!==1)return!1
x=C.d.gcT(w)
return x>=57344&&x<=63743||x>=983040},
nAq:function nAq(d){this.a=d},
nmH:function nmH(d){this.a=d},
p4U(d,e){var x,w,v
for(x=d.length,w=0;w<d.length;d.length===x||(0,A.A)(d),++w){v=d[w]
if(v.bvp(e)&&v.d!=null)return v.d}return null}},D,E
A=c[0]
C=c[2]
B=a.updateHolder(c[314],B)
D=c[1491]
E=c[386]
B.bJ.prototype={
aL(d){var x,w=null,v=d.q(y.p)
v=v==null?w:v.f
if(v==null)v=D.afY
x=new A.ay(w,y.F)
x.ar(w,y.d)
x=new B.dcD(this.e,v,!1,w,new A.b6(),x)
x.aK()
x.sbk(w)
return x},
aY(d,e){var x
e.scQ2(this.e)
x=d.q(y.p)
x=x==null?null:x.f
e.sao5(x==null?D.afY:x)}}
B.dcD.prototype={
scQ2(d){if(d==this.A)return
this.A=d
this.aVA()},
sao5(d){if(A.by(d,this.a5))return
this.a5=d
this.aVA()},
aVA(){this.aVB()
this.bA()
this.dC()},
b0s(d){var x,w,v=B.p4U(this.a5,d)
if(v!=null)return v
if(d!=null){x=D.emz.u(0,C.A.hI(d,"packages/")?A.eY(A.a(d.split("/"),y.x),2,null,y.w).an(0,"/"):d)
if(x!=null)return x}w=this.A
return w==null?B.pVb(A.b9()):w},
bTU(d){var x,w,v,u=this
A:{if(d instanceof A.u6){x=d.M.e
x.toString
break A}if(d instanceof E.pK){w=d.bw.e
x=w
break A}x=null
break A}v=B.pV9(d)
if(d===u.ak&&x==u.b4&&v.j(0,u.bt))return u.bK
u.ak=d
u.b4=x
u.bt=v
return u.bK=B.qy4(d)||B.px7(d)?B.pvb(d,u.b0s(B.p4Z(d))):null},
aVB(){var x=this
x.bK=x.bt=x.b4=x.ak=null},
bx(){this.aVB()
this.od()},
gaC9(){var x,w,v,u,t,s,r=this,q=r.A$
if(q==null||q.fy==null||r.fy==null)return 0
x=B.pwX(q)
if(x==null)return 0
w=r.bTU(x)
if(w==null)return 0
v=x.cu(q)
u=A.dK(v,new A.p(0,w.b))
t=A.dK(v,new A.p(0,w.a))
s=r.gK().b/2-(u.b+t.b)/2
return isFinite(s)?s:0},
b5t(d){var x,w,v,u,t=this.A$
if(t==null||t.fy==null)return 0
x=B.pwX(t)
if(x==null||!B.pVa(x))return 0
w=B.pvb(x,this.b0s(B.p4Z(x)))
if(w==null)return 0
v=x.cu(t)
u=d/2-(A.dK(v,new A.p(0,w.b)).b+A.dK(v,new A.p(0,w.a)).b)/2
return isFinite(u)?u:0},
hR(d){var x=this.Zf(d)
return x==null?null:x+this.b5t(this.gK().b)},
h2(d,e){var x,w=this.A$
if(w==null)return null
x=w.ia(d,e)
if(x==null)return null
return x+this.b5t(w.Z(C.aE,d,w.gc3()).b)},
J(d,e){var x=this.A$
if(x!=null)d.ev(x,new A.p(e.a+0,e.b+this.gaC9()))},
cJ(d,e){var x=this.A$
if(x==null)return!1
return d.j8(new B.hDs(x),new A.p(0,this.gaC9()),e)},
iV(d,e){e.jg(0,this.gaC9(),0,1)}}
B.efP.prototype={
aX(d){this.oe(d)
$.hA.hp$.a.G(0,this.gtX())},
aC(){$.hA.hp$.a.aw(0,this.gtX())
this.n6()}}
var z=a.updateTypes([])
B.hDs.prototype={
$2(d,e){return this.a.dg(d,e)},
$S:22}
B.nAq.prototype={
$1(d){var x=this.a
if(x.b!=null)return
if(d instanceof E.pK&&d.fy!=null){x.b=d
return}if(x.a==null&&d instanceof A.u6&&d.fy!=null&&!B.qy3(d.M.e.vF(!1)))x.a=d
d.ef(this)},
$S:35}
B.nmH.prototype={
$2(d,e){var x,w,v=d.a,u=v==null?null:v.r
if(u==null)u=e
if(d instanceof A.bQ){v=d.b
v=v==null?null:v.length!==0
if(v===!0){this.a.a=u
return!1}v=d.c
if(v==null)v=D.ed8
x=v.length
w=0
for(;w<v.length;v.length===x||(0,A.A)(v),++w)if(!this.$2(v[w],u))return!1}return!0},
$S:1783};(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(B.bJ,A.b1)
w(B.efP,A.jT)
w(B.dcD,B.efP)
v(A.dX,[B.hDs,B.nmH])
w(B.nAq,A.d6)
x(B.efP,A.Ju)})()
A.cw(b.typeUniverse,JSON.parse('{"bJ":{"b1":[],"aR":[],"b":[]},"dcD":{"I":[],"bC":["I"],"P":[],"aU":[]},"Y9":{"aK":[],"aO":[],"b":[]}}'))
var y={a:A.M("B"),d:A.M("cH"),k:A.M("fL"),x:A.M("o<m>"),F:A.M("ay<cH>"),p:A.M("Y9"),i:A.M("mP"),w:A.M("m")};(function constants(){var x=a.makeConstList
D.ed8=x([],A.M("o<fL>"))
D.afY=x([],A.M("o<iH>"))
D.eAP={"SF Pro":0,"SF Compact":1,Roboto:2,"Segoe UI":3,"Ubuntu Sans":4,Ubuntu:5,"Adwaita Sans":6,Cantarell:7,"Noto Sans":8,"DejaVu Sans":9,Inter:10,Lato:11,Merriweather:12,Montserrat:13,"Playfair Display":14,"Open Sans":15,Poppins:16,Lora:17,Raleway:18,"Noto Serif":19,"Source Sans 3":20,Nunito:21,"Source Serif 4":22,"IBM Plex Sans":23,"Work Sans":24,"Instrument Serif":25,"DM Sans":26,Manrope:27,"Roboto Mono":28,"Plus Jakarta Sans":29,Geist:30,"JetBrains Mono":31,"Space Grotesk":32,"Public Sans":33,"IBM Plex Mono":34,Figtree:35,Outfit:36,Rubik:37,Sora:38,Jost:39,Barlow:40,"Atkinson Hyperlegible Next":41,"Bricolage Grotesque":42,"Jersey 15":43,Caveat:44,Bangers:45}
D.emz=new A.az(D.eAP,[0.705,0.667,0.7109375,0.7,0.693,0.693,0.728,0.694,0.714,0.729,0.728,0.717,0.743,0.7,0.708,0.714,0.698,0.7,0.71,0.714,0.66,0.711,0.67,0.698,0.66,0.72,0.7,0.72,0.711,0.745,0.71,0.73,0.7,0.723,0.698,0.7,0.676,0.7,0.73,0.7,0.7,0.668,0.66,0.556,0.72,0.74],A.M("az<m,q>"))})()};
(a=>{a["5JixnghZB6SHhxU9479jDUFjD/M="]=a.current})($__dart_deferred_initializers__);