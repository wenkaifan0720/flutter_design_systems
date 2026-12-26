((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var A,C,F,B={
pqB(d){var x,w
A:{x=null
if(d instanceof A.qf){w=d.I.e
x=w.a
x=x==null?null:x.d
break A}if(d instanceof E.pB){w=d.bz.e
if(!(w==null)){x=w.a
x=x==null?null:x.d}break A}break A}return x},
qhz(d){var x
A:{if(C.b4===d||C.bY===d){x=0.705
break A}if(C.bD===d||C.cU===d){x=0.7109375
break A}if(C.cJ===d){x=0.7
break A}if(C.cV===d){x=0.714
break A}x=null}return x},
qhx(d){var x,w,v
A:{if(d instanceof A.qf){x=d.I
w=x.r
v=x.w
v.toString
x=new A.ekg([w,v,x.x,x.Q,d.ba,d.aN,x.z,x.as,x.at,x.ax,d.ct$,y.a.a(A.P.prototype.ga5.call(d)),d.gH()])
break A}if(d instanceof E.pB){x=d.bz
w=x.r
v=x.w
v.toString
x=new A.bzt([w,v,x.x,d.cJ,x.z,x.as,x.at,x.ax,d.aj,y.a.a(A.P.prototype.ga5.call(d)),d.gH()])
break A}x=new A.v(y.a.a(A.P.prototype.ga5.call(d)),d.gH())
break A}return x},
qhy(d){var x,w,v,u
A:{x=!1
if(d instanceof A.qf){x=d.ct$
x=x<=0
w=d}else w=null
v=!1
if(x){x=B.pTO(w)||y.a.a(A.P.prototype.ga5.call(w)).d<w.arD(C.Ab)*1.5
break A}if(d instanceof E.pB){x=d.cJ===1
u=d}else{u=null
x=!1}if(x){x=u.bz
if(x.l8().gb8()>0){v=y.a.a(A.P.prototype.ga5.call(u))
x=A.ad(x.l8().gb8(),v.c,v.d)<x.l8().gb8()*1.5}else x=v
break A}x=v
break A}return x},
bJ:function bJ(d,e,f){this.e=d
this.c=e
this.a=f},
dhH:function dhH(d,e,f,g,h,i){var _=this
_.v=d
_.a4=e
_.bD=_.br=_.b4=_.aj=null
_.uD$=f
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
hMB:function hMB(d){this.a=d},
emc:function emc(){},
pTD(d){var x,w={}
w.a=w.b=null
new B.nV4(w).$1(d)
x=w.b
return x==null?w.a:x},
qWI(d){var x=d instanceof A.qf
if(x&&d.ct$>0)return!1
A:{if(x){x=d.arD(C.Ab)
break A}if(d instanceof E.pB){x=d.cJ===1?d.bz.l8().gb8():0
break A}x=0
break A}return x>0&&d.gH().b<x*1.5},
pRK(d,e){var x,w,v=B.qXm(d)
if(v==null)return null
x=F.pTC(d)
w=Math.floor(v+0.5)
return new A.ekp(w,w-e*x)},
qXm(d){var x,w
if(d instanceof A.qf&&d.ct$>0||d.fy==null)return null
x=F.p1l(d)
if(x==null)return d.hP(y.a.a(A.P.prototype.ga5.call(d)),C.aQ)
try{w=x.b.a.pS(C.aQ)
return w}finally{x.l()}},
pTO(d){var x,w
if(d instanceof A.qf){w=d.ct$
w=w>0||d.fy==null}else w=!0
if(w)return!1
w=F.p1l(d)
w.toString
x=w
try{w=x.ro().length
return w===1}finally{x.l()}},
qWH(d){var x,w=A.aL(new A.mf(d),y.i.m("b2.E"))
if(w.length!==1)return!1
x=C.d.gcO(w)
return x>=57344&&x<=63743||x>=983040},
nV4:function nV4(d){this.a=d},
pqw(d,e){var x,w,v
for(x=d.length,w=0;w<d.length;d.length===x||(0,A.A)(d),++w){v=d[w]
if(v.bBT(e)&&v.d!=null)return v.d}return null}},D,E
A=c[0]
C=c[2]
F=c[330]
B=a.updateHolder(c[323],B)
D=c[1513]
E=c[397]
B.bJ.prototype={
aH(d){var x,w=null,v=d.q(y.p)
v=v==null?w:v.f
if(v==null)v=D.aho
x=new A.aw(w,y.F)
x.an(w,y.d)
x=new B.dhH(this.e,v,!1,w,new A.b0(),x)
x.aG()
x.sbg(w)
return x},
aW(d,e){var x
e.scZL(this.e)
x=d.q(y.p)
x=x==null?null:x.f
e.sarb(x==null?D.aho:x)}}
B.dhH.prototype={
scZL(d){if(d==this.v)return
this.v=d
this.b_5()},
sarb(d){if(A.bu(d,this.a4))return
this.a4=d
this.b_5()},
b_5(){this.b_6()
this.bq()
this.dB()},
b5a(d){var x,w,v=B.pqw(this.a4,d)
if(v!=null)return v
if(d!=null){x=D.eqt.u(0,C.A.hI(d,"packages/")?A.eE(A.a(d.split("/"),y.x),2,null,y.w).ap(0,"/"):d)
if(x!=null)return x}w=this.v
return w==null?B.qhz(A.ba()):w},
c0l(d){var x,w,v,u=this
A:{if(d instanceof A.qf){x=d.I.e
x.toString
break A}if(d instanceof E.pB){w=d.bz.e
x=w
break A}x=null
break A}v=B.qhx(d)
if(d===u.aj&&x==u.b4&&v.j(0,u.br))return u.bD
u.aj=d
u.b4=x
u.br=v
return u.bD=B.qWI(d)||B.pTO(d)?B.pRK(d,u.b5a(B.pqB(d))):null},
b_6(){var x=this
x.bD=x.br=x.b4=x.aj=null},
bs(){this.b_6()
this.mH()},
gaFO(){var x,w,v,u,t,s,r=this,q=r.v$
if(q==null||q.fy==null||r.fy==null)return 0
x=B.pTD(q)
if(x==null)return 0
w=r.c0l(x)
if(w==null)return 0
v=x.ck(q)
u=A.dE(v,new A.q(0,w.b))
t=A.dE(v,new A.q(0,w.a))
s=r.gH().b/2-(u.b+t.b)/2
return isFinite(s)?s:0},
bax(d){var x,w,v,u,t=this.v$
if(t==null||t.fy==null)return 0
x=B.pTD(t)
if(x==null||!B.qhy(x))return 0
w=B.pRK(x,this.b5a(B.pqB(x)))
if(w==null)return 0
v=x.ck(t)
u=d/2-(A.dE(v,new A.q(0,w.b)).b+A.dE(v,new A.q(0,w.a)).b)/2
return isFinite(u)?u:0},
hu(d){var x=this.a03(d)
return x==null?null:x+this.bax(this.gH().b)},
fO(d,e){var x,w=this.v$
if(w==null)return null
x=w.hP(d,e)
if(x==null)return null
return x+this.bax(w.Z(C.aA,d,w.gbY()).b)},
K(d,e){var x=this.v$
if(x==null)return
F.pV7(d,x,new A.q(e.a+0,e.b+this.gaFO()))},
cG(d,e){var x=this.v$
if(x==null)return!1
return d.j1(new B.hMB(x),new A.q(0,this.gaFO()),e)},
i4(d,e){e.iK(0,this.gaFO(),0,1)}}
B.emc.prototype={
aU(d){this.mg(d)
$.hB.hm$.a.G(0,this.guk())},
aB(){$.hB.hm$.a.au(0,this.guk())
this.lJ()}}
var z=a.updateTypes([])
B.hMB.prototype={
$2(d,e){return this.a.d3(d,e)},
$S:20}
B.nV4.prototype={
$1(d){var x=this.a
if(x.b!=null)return
if(d instanceof E.pB&&d.fy!=null){x.b=d
return}if(x.a==null&&d instanceof A.qf&&d.fy!=null&&!B.qWH(d.I.e.wb(!1)))x.a=d
d.dS(this)},
$S:31};(function inheritance(){var x=a.mixinHard,w=a.inherit
w(B.bJ,A.b_)
w(B.emc,A.bX)
w(B.dhH,B.emc)
w(B.hMB,A.dR)
w(B.nV4,A.d5)
x(B.emc,A.K6)})()
A.cv(b.typeUniverse,JSON.parse('{"bJ":{"b_":[],"aQ":[],"b":[]},"dhH":{"bX":[],"H":[],"bw":["H"],"P":[],"aR":[]},"Zm":{"aH":[],"aM":[],"b":[]}}'))
var y={a:A.M("C"),d:A.M("cD"),x:A.M("o<m>"),F:A.M("aw<cD>"),p:A.M("Zm"),i:A.M("mf"),w:A.M("m")};(function constants(){var x=a.makeConstList
D.aho=x([],A.M("o<iT>"))
D.eEO={"SF Pro":0,"SF Compact":1,Roboto:2,"Segoe UI":3,"Ubuntu Sans":4,Ubuntu:5,"Adwaita Sans":6,Cantarell:7,"Noto Sans":8,"DejaVu Sans":9,Inter:10,Lato:11,Merriweather:12,Montserrat:13,"Playfair Display":14,"Open Sans":15,Poppins:16,Lora:17,Raleway:18,"Noto Serif":19,"Source Sans 3":20,Nunito:21,"Source Serif 4":22,"IBM Plex Sans":23,"Work Sans":24,"Instrument Serif":25,"DM Sans":26,Manrope:27,"Roboto Mono":28,"Plus Jakarta Sans":29,Geist:30,"JetBrains Mono":31,"Space Grotesk":32,"Public Sans":33,"IBM Plex Mono":34,Figtree:35,Outfit:36,Rubik:37,Sora:38,Jost:39,Barlow:40,"Atkinson Hyperlegible Next":41,"Bricolage Grotesque":42,"Jersey 15":43,Caveat:44,Bangers:45}
D.eqt=new A.aB(D.eEO,[0.705,0.667,0.7109375,0.7,0.693,0.693,0.728,0.694,0.714,0.729,0.728,0.717,0.743,0.7,0.708,0.714,0.698,0.7,0.71,0.714,0.66,0.711,0.67,0.698,0.66,0.72,0.7,0.72,0.711,0.745,0.71,0.73,0.7,0.723,0.698,0.7,0.676,0.7,0.73,0.7,0.7,0.668,0.66,0.556,0.72,0.74],A.M("aB<m,p>"))})()};
(a=>{a["yx+nJzE5PnfYLuw2MFy1fos0zqY="]=a.current})($__dart_deferred_initializers__);