((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,D,E,A={
jQZ(d,e){if(e==null)return d
return D.i.cq(d/e)*e},
cOk:function cOk(d,e,f,g,h){var _=this
_.u=d
_.a3=e
_.u$=f
_.dy=g
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=h
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
cmu:function cmu(d,e){this.a=d
this.b=e},
hxe:function hxe(d,e,f,g,h){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.a=h},
mQ(d,e){return new B.wO(A.vW7(d),null,D.F,!0,null,e,null)},
vW7(d){var x,w
if(d===0)return B.jV()
x=Math.sin(d)
if(x===1)return A.koz(1,0)
if(x===-1)return A.koz(-1,0)
w=Math.cos(d)
if(w===-1)return A.koz(0,-1)
return A.koz(x,w)},
koz(d,e){var x=new Float64Array(16)
x[0]=e
x[1]=d
x[4]=-d
x[5]=e
x[10]=1
x[15]=1
return new B.eS(x)},
fm(d,e){return new A.xd(e,d,null)},
xd:function xd(d,e,f){this.e=d
this.c=e
this.a=f},
u3X(d,e,f,g,h,i,j,k){return new A.cuy(e,f,j,g,k,i,d,h)},
Nq:function Nq(d,e){this.a=d
this.b=e},
cuy:function cuy(d,e,f,g,h,i,j,k){var _=this
_.c=d
_.f=e
_.w=f
_.x=g
_.y=h
_.Q=i
_.ax=j
_.a=k},
c7k:function c7k(d,e){this.a=d
this.b=e},
d1X:function d1X(d,e,f,g){var _=this
_.e=_.d=$
_.r=_.f=null
_.w=0
_.y=_.x=!1
_.z=null
_.Q=!1
_.as=d
_.rK$=e
_.dT$=f
_.bl$=g
_.c=_.a=null},
lQg:function lQg(d){this.a=d},
lQh:function lQh(d){this.a=d},
lQi:function lQi(d){this.a=d},
lQj:function lQj(d){this.a=d},
dDt:function dDt(){},
dDu:function dDu(){},
wJ(d,e,f,g){return new A.yV(e,d,f,g,null)},
yV:function yV(d,e,f,g,h){var _=this
_.e=d
_.r=e
_.x=f
_.c=g
_.a=h},
Kj(d,e,f,g){var x=0,w=B.ao(y.H)
var $async$Kj=B.ap(function(h,i){if(h===1)return B.al(i,w)
for(;;)switch(x){case 0:x=2
return B.ad(D.MV.DI(new A.hxe(d.a,e,f,g,"announce").c0L()),$async$Kj)
case 2:return B.am(null,w)}})
return B.an($async$Kj,w)},
vWn(d){if(d.k(0,D.C))return D.cL
return D.cO}},C,F
J=c[1]
B=c[0]
D=c[2]
E=c[455]
A=a.updateHolder(c[446],A)
C=c[558]
F=c[481]
A.cOk.prototype={
sc5P(d){if(d==this.u)return
this.u=d
this.ah()},
sc5N(d){return},
bb(d){return this.a1(D.ay,d,this.gaI())},
b4(d){var x=this.u$
if(x==null)return 0
return A.jQZ(x.a1(D.ay,d,x.gaI()),this.u)},
aU(d){var x,w=this
if(w.u$==null)return 0
if(!isFinite(d))d=w.a1(D.ay,1/0,w.gaI())
x=w.u$
return A.jQZ(x.a1(D.bB,d,x.gbj()),w.a3)},
aV(d){var x,w=this
if(w.u$==null)return 0
if(!isFinite(d))d=w.a1(D.ay,1/0,w.gaI())
x=w.u$
return A.jQZ(x.a1(D.bc,d,x.gb9()),w.a3)},
a7m(d,e){var x=e.a>=e.b?null:A.jQZ(d.a1(D.ay,e.d,d.gaI()),this.u)
return e.Os(null,x)},
Q0(d,e){var x=this.u$
return x==null?new B.F(B.aj(0,d.a,d.b),B.aj(0,d.c,d.d)):e.$2(x,this.a7m(x,d))},
bZ(d){return this.Q0(d,B.p4())},
hI(d,e){var x=this.u$
return x==null?null:x.iK(this.a7m(x,d),e)},
bs(){this.fy=this.Q0(y.k.a(B.U.prototype.ga4.call(this)),B.uG())}}
A.cmu.prototype={
ab(){return"Assertiveness."+this.b}}
A.hxe.prototype={
YE(){var x,w=this,v=B.ay(y.N,y.A)
v.a2(0,"viewId",w.b)
v.a2(0,"message",w.c)
v.a2(0,"textDirection",w.d.a)
x=w.e
if(x!==C.uA)v.a2(0,"assertiveness",x.a)
return v}}
A.xd.prototype={
aF(d){var x,w=null,v=this.e
if(v===0)v=w
x=new B.as(w,y.V)
x.am(w,y.v)
x=new A.cOk(v,w,w,new B.b4(),x)
x.aE()
x.sbg(w)
return x},
aW(d,e){var x=this.e
e.sc5P(x===0?null:x)
e.sc5N(null)}}
A.Nq.prototype={
ab(){return"DismissDirection."+this.b}}
A.cuy.prototype={
p(){var x=null
return new A.d1X(new B.ar(x,y.z),x,x,x)}}
A.c7k.prototype={
ab(){return"_FlingGestureKind."+this.b}}
A.d1X.prototype={
aO(){var x,w,v=this
v.ccK()
x=v.gHk()
x.dI()
w=x.fd$
w.b=!0
w.a.push(v.gcO6())
x.dI()
x.dn$.G(0,v.gcO8())
v.aWD()},
gHk(){var x,w=this,v=w.d
if(v===$){x=B.cY(D.aM,null,w.a.Q,0,null,1,null,w)
w.d!==$&&B.aJ()
w.d=x
v=x}return v},
gIR(){var x=this.gHk().r
if(!(x!=null&&x.a!=null)){x=this.f
if(x==null)x=null
else{x=x.r
x=x!=null&&x.a!=null}x=x===!0}else x=!0
return x},
m(){this.gHk().m()
var x=this.f
if(x!=null)x.m()
this.ccJ()},
gFm(){var x=this.a.x
return x===C.km||x===C.aSQ||x===C.an2},
Ul(d){var x,w,v,u
if(d===0)return C.a2Z
if(this.gFm()){x=this.c.t(y.I).w
A:{w=D.E===x
if(w&&d<0){v=C.an2
break A}u=D.V===x
if(u&&d>0){v=C.an2
break A}if(!w)v=u
else v=!0
if(v){v=C.aSQ
break A}v=null}return v}return d>0?C.a2Y:C.ddY},
gaIq(){this.a.toString
C.flu.v(0,this.Ul(this.w))
return 0.4},
gbxf(){var x=this.c.gH()
x.toString
return this.gFm()?x.a:x.b},
cEe(d){var x,w,v=this
if(v.x)return
v.y=!0
x=v.gHk()
w=x.r
if(w!=null&&w.a!=null){w=x.x
w===$&&B.r()
v.w=w*v.gbxf()*J.l7(v.w)
x.c7()}else{v.w=0
x.sq(0)}v.l(new A.lQg(v))},
cEf(d){var x,w,v,u=this
if(u.y){x=u.gHk().r
x=x!=null&&x.a!=null}else x=!0
if(x)return
x=d.e
x.toString
w=u.w
switch(u.a.x.a){case 1:case 0:u.w=w+x
break
case 4:x=w+x
if(x<0)u.w=x
break
case 5:x=w+x
if(x>0)u.w=x
break
case 2:switch(u.c.t(y.I).w.a){case 0:x=u.w+x
if(x>0)u.w=x
break
case 1:x=u.w+x
if(x<0)u.w=x
break}break
case 3:switch(u.c.t(y.I).w.a){case 0:x=u.w+x
if(x<0)u.w=x
break
case 1:x=u.w+x
if(x>0)u.w=x
break}break
case 6:u.w=0
break}if(J.l7(w)!==J.l7(u.w))u.l(new A.lQh(u))
x=u.gHk()
v=x.r
if(!(v!=null&&v.a!=null))x.sq(Math.abs(u.w)/u.gbxf())},
cO9(){this.a.toString},
aWD(){var x=this,w=J.l7(x.w),v=x.gHk(),u=x.gFm(),t=x.a
if(u){t.toString
u=new B.q(w,0)}else{t.toString
u=new B.q(0,w)}t=y.L
x.e=new B.bE(y.m.a(v),new B.bt(D.L,u,t),t.n("bE<c8.T>"))},
cD7(d){var x,w,v,u,t=this
if(t.w===0)return C.aAT
x=d.a
w=x.a
v=x.b
if(t.gFm()){x=Math.abs(w)
if(x-Math.abs(v)<400||x<700)return C.aAT
u=t.Ul(w)}else{x=Math.abs(v)
if(x-Math.abs(w)<400||x<700)return C.aAT
u=t.Ul(v)}if(u===t.Ul(t.w))return C.i7m
return C.i7n},
cEd(d){var x,w,v,u,t=this
if(t.y){x=t.gHk().r
x=x!=null&&x.a!=null}else x=!0
if(x)return
t.y=!1
x=t.gHk()
if(x.gdf()===D.em){t.a8W()
return}w=d.c
v=w.a
u=t.gFm()?v.a:v.b
switch(t.cD7(w).a){case 1:if(t.gaIq()>=1){x.iZ()
break}t.w=J.l7(u)
x.afJ(Math.abs(u)*0.0033333333333333335)
break
case 2:t.w=J.l7(u)
x.afJ(-Math.abs(u)*0.0033333333333333335)
break
case 0:if(x.gdf()!==D.d0){w=x.x
w===$&&B.r()
if(w>t.gaIq())x.fO()
else x.iZ()}break}},
aoh(d){return this.cO7(d)},
cO7(d){var x=0,w=B.ao(y.H),v=this
var $async$aoh=B.ap(function(e,f){if(e===1)return B.al(f,w)
for(;;)switch(x){case 0:x=d===D.em&&!v.y?2:3
break
case 2:x=4
return B.ad(v.a8W(),$async$aoh)
case 4:case 3:if(v.c!=null)v.DB()
return B.am(null,w)}})
return B.an($async$aoh,w)},
a8W(){var x=0,w=B.ao(y.H),v,u=this,t
var $async$a8W=B.ap(function(d,e){if(d===1)return B.al(e,w)
for(;;)switch(x){case 0:if(u.gaIq()>=1){u.gHk().iZ()
x=1
break}x=3
return B.ad(u.amm(),$async$a8W)
case 3:t=e
if(u.c!=null)if(t)u.doo()
else u.gHk().iZ()
case 1:return B.am(v,w)}})
return B.an($async$a8W,w)},
amm(){var x=0,w=B.ao(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$amm=B.ap(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:x=r.a.f!=null?3:4
break
case 3:r.x=!0
q=r.Ul(r.w)
u=5
x=8
return B.ad(r.a.f.$1(q),$async$amm)
case 8:p=e
if(p==null)p=!1
v=p
s=[1]
x=6
break
s.push(7)
x=6
break
case 5:s=[2]
case 6:u=2
r.x=!1
x=s.pop()
break
case 7:case 4:v=!0
x=1
break
case 1:return B.am(v,w)
case 2:return B.al(t.at(-1),w)}})
return B.an($async$amm,w)},
doo(){var x,w,v=this,u=v.a.y
if(u==null){x=v.Ul(v.w)
v.a.w.$1(x)}else{u=B.cY(D.aM,null,u,0,null,1,null,v)
u.dI()
u.dn$.G(0,v.gcQX())
u.dI()
w=u.fd$
w.b=!0
w.a.push(new A.lQi(v))
v.f=u
u.fO()
v.l(new A.lQj(v))}},
cQY(){var x=this,w=x.f.gdf(),v=x.a
if(w===D.em)v.w.$1(x.Ul(x.w))
else v.toString},
h(d){var x,w,v,u,t,s,r,q,p=this,o=null
p.Zb(d)
x=p.a
x.toString
w=p.r
if(w!=null){x=p.gFm()?D.x:D.y
v=p.z
return A.wJ(o,x,new B.u(v.a,v.b,o,o),w)}w=p.e
w===$&&B.r()
u=B.o4(new E.cb(x.c,p.as),w,o,!0)
if(x.x===C.a2Z)return u
w=p.gFm()?p.gbk4():o
v=p.gFm()?p.gbk5():o
t=p.gFm()?p.gbk3():o
s=p.gFm()?o:p.gbk4()
r=p.gFm()?o:p.gbk5()
q=p.gFm()?o:p.gbk3()
return B.ck(x.ax,u,D.r,!1,o,o,o,o,t,w,v,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,q,s,r,o)}}
A.dDt.prototype={
bx(){this.bD()
this.bE()
this.fe()},
m(){var x=this,w=x.bl$
if(w!=null)w.a_(x.gfb())
x.bl$=null
x.P()}}
A.dDu.prototype={
aO(){this.aZ()
if(this.gIR())this.Pp()},
pp(){var x=this.rK$
if(x!=null){x.R()
x.cp()
this.rK$=null}this.ze()}}
A.yV.prototype={
h(d){var x,w,v=this,u=null,t=v.r
if(t==null)switch(v.e.a){case 0:t=new B.p7(0,-1)
break
case 1:t=new B.p7(-1,0)
break
default:t=u}x=v.e
w=x===D.x?Math.max(y.m.a(v.c).gq(),0):u
x=x===D.y?Math.max(y.m.a(v.c).gq(),0):u
return B.di(new B.a8(t,x,w,v.x,u),D.l,u)}}
var z=a.updateTypes(["n(n)","~()","~(qe)","~(pw)","~(nf)","bf<~>(ka)","hG(a2<a5>)"])
A.lQg.prototype={
$0(){this.a.aWD()},
$S:0}
A.lQh.prototype={
$0(){this.a.aWD()},
$S:0}
A.lQi.prototype={
$1(d){return this.a.DB()},
$S:96}
A.lQj.prototype={
$0(){var x,w,v,u=this.a
u.z=u.c.gH()
x=u.f
x.toString
w=y.m
v=y.X
u.r=new B.bE(w.a(new B.bE(w.a(x),new B.iD(C.b0f),y.t.n("bE<c8.T>"))),new B.bt(1,0,v),v.n("bE<c8.T>"))},
$S:0};(function aliases(){var x=A.dDt.prototype
x.ccJ=x.m
x=A.dDu.prototype
x.ccK=x.aO})();(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u,v=a._static_1
var u
x(u=A.cOk.prototype,"gb3","bb",0)
x(u,"gaI","b4",0)
x(u,"gbj","aU",0)
x(u,"gb9","aV",0)
x(u=A.d1X.prototype,"gbk4","cEe",2)
x(u,"gbk5","cEf",3)
w(u,"gcO8","cO9",1)
x(u,"gbk3","cEd",4)
x(u,"gcO6","aoh",5)
w(u,"gcQX","cQY",1)
v(A,"wON","vWn",6)})();(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(A.cOk,B.bR)
v(B.hu,[A.cmu,A.Nq,A.c7k])
w(A.hxe,B.epg)
w(A.xd,B.b2)
w(A.cuy,B.k)
w(A.dDt,B.m)
w(A.dDu,A.dDt)
w(A.d1X,A.dDu)
v(B.ej,[A.lQg,A.lQh,A.lQj])
w(A.lQi,B.dp)
w(A.yV,B.Bg)
x(A.dDt,B.fR)
x(A.dDu,B.YQ)})()
B.cB(b.typeUniverse,JSON.parse('{"cOk":{"bR":[],"H":[],"bD":["H"],"U":[],"aX":[]},"cmu":{"aw":[]},"xd":{"b2":[],"aU":[],"b":[]},"cuy":{"k":[],"b":[]},"Nq":{"aw":[]},"c7k":{"aw":[]},"d1X":{"m":["cuy"]},"yV":{"Bg":[],"k":[],"b":[]}}'))
var y=(function rtii(){var x=B.Q
return{m:x("cw<n>"),k:x("A"),v:x("cv"),t:x("iD"),I:x("ez"),z:x("ar<m<k>>"),V:x("as<cv>"),N:x("j"),L:x("bt<q>"),X:x("bt<n>"),y:x("y"),A:x("@"),H:x("~")}})();(function constants(){var x=a.makeConstList
C.uA=new A.cmu(0,"polite")
C.jC=new B.d2(7e4)
C.alO=new B.h(0.03137254901960784,0.6196078431372549,0.6196078431372549,0.6196078431372549,D.f)
C.km=new A.Nq(1,"horizontal")
C.aSQ=new A.Nq(2,"endToStart")
C.an2=new A.Nq(3,"startToEnd")
C.ddY=new A.Nq(4,"up")
C.a2Y=new A.Nq(5,"down")
C.a2Z=new A.Nq(6,"none")
C.nN=new B.d2(4e6)
C.b0f=new B.js(0.4,1,D.ch)
C.mW=new B.q(0,2)
C.bML=new B.cO(0.75,D.aY,F.Jp,C.mW,1.5)
C.atC=x([C.bML],B.Q("o<cO>"))
C.flu=new B.aL(D.fv,[],B.Q("aL<Nq,n>"))
C.avl=new B.q(11,-4)
C.ac4=new B.q(22,0)
C.oz=new B.F(22,22)
C.aq=new B.a5(7,"error")
C.ayB=new B.F(77.37,37.9)
C.aAT=new A.c7k(0,"none")
C.i7m=new A.c7k(1,"forward")
C.i7n=new A.c7k(2,"reverse")
C.ah3=new B.u3(A.wON(),"WidgetStateMouseCursor(textable)")})()};
(a=>{a["L/RgG5I1DrTDLf6mqvGQ945DMBQ="]=a.current})($__dart_deferred_initializers__);