((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,D,E,A={
jOe(d,e){if(e==null)return d
return D.i.cp(d/e)*e},
cNs:function cNs(d,e,f,g,h){var _=this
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
clD:function clD(d,e){this.a=d
this.b=e},
hv4:function hv4(d,e,f,g,h){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.a=h},
n0(d,e){return new B.wM(A.vQo(d),null,D.F,!0,null,e,null)},
vQo(d){var x,w
if(d===0)return B.jT()
x=Math.sin(d)
if(x===1)return A.klM(1,0)
if(x===-1)return A.klM(-1,0)
w=Math.cos(d)
if(w===-1)return A.klM(0,-1)
return A.klM(x,w)},
klM(d,e){var x=new Float64Array(16)
x[0]=e
x[1]=d
x[4]=-d
x[5]=e
x[10]=1
x[15]=1
return new B.eS(x)},
fk(d,e){return new A.xa(e,d,null)},
xa:function xa(d,e,f){this.e=d
this.c=e
this.a=f},
tZz(d,e,f,g,h,i,j,k){return new A.ctI(e,f,j,g,k,i,d,h)},
Nm:function Nm(d,e){this.a=d
this.b=e},
ctI:function ctI(d,e,f,g,h,i,j,k){var _=this
_.c=d
_.f=e
_.w=f
_.x=g
_.y=h
_.Q=i
_.ax=j
_.a=k},
c6y:function c6y(d,e){this.a=d
this.b=e},
d10:function d10(d,e,f,g){var _=this
_.e=_.d=$
_.r=_.f=null
_.w=0
_.y=_.x=!1
_.z=null
_.Q=!1
_.as=d
_.rI$=e
_.dW$=f
_.bm$=g
_.c=_.a=null},
lNf:function lNf(d){this.a=d},
lNg:function lNg(d){this.a=d},
lNh:function lNh(d){this.a=d},
lNi:function lNi(d){this.a=d},
dCc:function dCc(){},
dCd:function dCd(){},
wH(d,e,f,g){return new A.yT(e,d,f,g,null)},
yT:function yT(d,e,f,g,h){var _=this
_.e=d
_.r=e
_.x=f
_.c=g
_.a=h},
Kh(d,e,f,g){var x=0,w=B.ao(y.H)
var $async$Kh=B.ap(function(h,i){if(h===1)return B.al(i,w)
for(;;)switch(x){case 0:x=2
return B.ad(D.MP.DF(new A.hv4(d.a,e,f,g,"announce").c08()),$async$Kh)
case 2:return B.am(null,w)}})
return B.an($async$Kh,w)},
vQE(d){if(d.k(0,D.C))return D.cL
return D.cO}},C,F
J=c[1]
B=c[0]
D=c[2]
E=c[457]
A=a.updateHolder(c[447],A)
C=c[560]
F=c[482]
A.cNs.prototype={
sc5d(d){if(d==this.u)return
this.u=d
this.ah()},
sc5b(d){return},
bb(d){return this.a0(D.ay,d,this.gaI())},
b4(d){var x=this.u$
if(x==null)return 0
return A.jOe(x.a0(D.ay,d,x.gaI()),this.u)},
aT(d){var x,w=this
if(w.u$==null)return 0
if(!isFinite(d))d=w.a0(D.ay,1/0,w.gaI())
x=w.u$
return A.jOe(x.a0(D.bA,d,x.gbi()),w.a3)},
aV(d){var x,w=this
if(w.u$==null)return 0
if(!isFinite(d))d=w.a0(D.ay,1/0,w.gaI())
x=w.u$
return A.jOe(x.a0(D.ba,d,x.gb8()),w.a3)},
a7f(d,e){var x=e.a>=e.b?null:A.jOe(d.a0(D.ay,e.d,d.gaI()),this.u)
return e.Ol(null,x)},
PU(d,e){var x=this.u$
return x==null?new B.F(B.aj(0,d.a,d.b),B.aj(0,d.c,d.d)):e.$2(x,this.a7f(x,d))},
c_(d){return this.PU(d,B.p1())},
hH(d,e){var x=this.u$
return x==null?null:x.iK(this.a7f(x,d),e)},
bs(){this.fy=this.PU(y.k.a(B.U.prototype.ga4.call(this)),B.uC())}}
A.clD.prototype={
ab(){return"Assertiveness."+this.b}}
A.hv4.prototype={
Yt(){var x,w=this,v=B.ax(y.N,y.A)
v.a2(0,"viewId",w.b)
v.a2(0,"message",w.c)
v.a2(0,"textDirection",w.d.a)
x=w.e
if(x!==C.uy)v.a2(0,"assertiveness",x.a)
return v}}
A.xa.prototype={
aF(d){var x,w=null,v=this.e
if(v===0)v=w
x=new B.au(w,y.V)
x.am(w,y.v)
x=new A.cNs(v,w,w,new B.b4(),x)
x.aD()
x.sbh(w)
return x},
aX(d,e){var x=this.e
e.sc5d(x===0?null:x)
e.sc5b(null)}}
A.Nm.prototype={
ab(){return"DismissDirection."+this.b}}
A.ctI.prototype={
p(){var x=null
return new A.d10(new B.ar(x,y.z),x,x,x)}}
A.c6y.prototype={
ab(){return"_FlingGestureKind."+this.b}}
A.d10.prototype={
aO(){var x,w,v=this
v.cc7()
x=v.gHh()
x.dP()
w=x.ff$
w.b=!0
w.a.push(v.gcNc())
x.dP()
x.ds$.G(0,v.gcNe())
v.aWr()},
gHh(){var x,w=this,v=w.d
if(v===$){x=B.cX(D.aL,null,w.a.Q,0,null,1,null,w)
w.d!==$&&B.aJ()
w.d=x
v=x}return v},
gIO(){var x=this.gHh().r
if(!(x!=null&&x.a!=null)){x=this.f
if(x==null)x=null
else{x=x.r
x=x!=null&&x.a!=null}x=x===!0}else x=!0
return x},
m(){this.gHh().m()
var x=this.f
if(x!=null)x.m()
this.cc6()},
gFk(){var x=this.a.x
return x===C.kj||x===C.aSx||x===C.amO},
Uc(d){var x,w,v,u
if(d===0)return C.a2M
if(this.gFk()){x=this.c.t(y.I).w
A:{w=D.E===x
if(w&&d<0){v=C.amO
break A}u=D.V===x
if(u&&d>0){v=C.amO
break A}if(!w)v=u
else v=!0
if(v){v=C.aSx
break A}v=null}return v}return d>0?C.a2L:C.dds},
gaIi(){this.a.toString
C.fkC.v(0,this.Uc(this.w))
return 0.4},
gbwD(){var x=this.c.gH()
x.toString
return this.gFk()?x.a:x.b},
cDo(d){var x,w,v=this
if(v.x)return
v.y=!0
x=v.gHh()
w=x.r
if(w!=null&&w.a!=null){w=x.x
w===$&&B.r()
v.w=w*v.gbwD()*J.l4(v.w)
x.ca()}else{v.w=0
x.sq(0)}v.l(new A.lNf(v))},
cDp(d){var x,w,v,u=this
if(u.y){x=u.gHh().r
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
break}if(J.l4(w)!==J.l4(u.w))u.l(new A.lNg(u))
x=u.gHh()
v=x.r
if(!(v!=null&&v.a!=null))x.sq(Math.abs(u.w)/u.gbwD())},
cNf(){this.a.toString},
aWr(){var x=this,w=J.l4(x.w),v=x.gHh(),u=x.gFk(),t=x.a
if(u){t.toString
u=new B.q(w,0)}else{t.toString
u=new B.q(0,w)}t=y.L
x.e=new B.bE(y.m.a(v),new B.bs(D.L,u,t),t.n("bE<c7.T>"))},
cCj(d){var x,w,v,u,t=this
if(t.w===0)return C.aAE
x=d.a
w=x.a
v=x.b
if(t.gFk()){x=Math.abs(w)
if(x-Math.abs(v)<400||x<700)return C.aAE
u=t.Uc(w)}else{x=Math.abs(v)
if(x-Math.abs(w)<400||x<700)return C.aAE
u=t.Uc(v)}if(u===t.Uc(t.w))return C.i5O
return C.i5P},
cDn(d){var x,w,v,u,t=this
if(t.y){x=t.gHh().r
x=x!=null&&x.a!=null}else x=!0
if(x)return
t.y=!1
x=t.gHh()
if(x.gdf()===D.eq){t.a8P()
return}w=d.c
v=w.a
u=t.gFk()?v.a:v.b
switch(t.cCj(w).a){case 1:if(t.gaIi()>=1){x.iZ()
break}t.w=J.l4(u)
x.afA(Math.abs(u)*0.0033333333333333335)
break
case 2:t.w=J.l4(u)
x.afA(-Math.abs(u)*0.0033333333333333335)
break
case 0:if(x.gdf()!==D.d3){w=x.x
w===$&&B.r()
if(w>t.gaIi())x.fM()
else x.iZ()}break}},
ao4(d){return this.cNd(d)},
cNd(d){var x=0,w=B.ao(y.H),v=this
var $async$ao4=B.ap(function(e,f){if(e===1)return B.al(f,w)
for(;;)switch(x){case 0:x=d===D.eq&&!v.y?2:3
break
case 2:x=4
return B.ad(v.a8P(),$async$ao4)
case 4:case 3:if(v.c!=null)v.Dy()
return B.am(null,w)}})
return B.an($async$ao4,w)},
a8P(){var x=0,w=B.ao(y.H),v,u=this,t
var $async$a8P=B.ap(function(d,e){if(d===1)return B.al(e,w)
for(;;)switch(x){case 0:if(u.gaIi()>=1){u.gHh().iZ()
x=1
break}x=3
return B.ad(u.am9(),$async$a8P)
case 3:t=e
if(u.c!=null)if(t)u.dni()
else u.gHh().iZ()
case 1:return B.am(v,w)}})
return B.an($async$a8P,w)},
am9(){var x=0,w=B.ao(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$am9=B.ap(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:x=r.a.f!=null?3:4
break
case 3:r.x=!0
q=r.Uc(r.w)
u=5
x=8
return B.ad(r.a.f.$1(q),$async$am9)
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
return B.an($async$am9,w)},
dni(){var x,w,v=this,u=v.a.y
if(u==null){x=v.Uc(v.w)
v.a.w.$1(x)}else{u=B.cX(D.aL,null,u,0,null,1,null,v)
u.dP()
u.ds$.G(0,v.gcQ2())
u.dP()
w=u.ff$
w.b=!0
w.a.push(new A.lNh(v))
v.f=u
u.fM()
v.l(new A.lNi(v))}},
cQ3(){var x=this,w=x.f.gdf(),v=x.a
if(w===D.eq)v.w.$1(x.Uc(x.w))
else v.toString},
h(d){var x,w,v,u,t,s,r,q,p=this,o=null
p.Z_(d)
x=p.a
x.toString
w=p.r
if(w!=null){x=p.gFk()?D.x:D.y
v=p.z
return A.wH(o,x,new B.u(v.a,v.b,o,o),w)}w=p.e
w===$&&B.r()
u=B.o1(new E.cb(x.c,p.as),w,o,!0)
if(x.x===C.a2M)return u
w=p.gFk()?p.gbjF():o
v=p.gFk()?p.gbjG():o
t=p.gFk()?p.gbjE():o
s=p.gFk()?o:p.gbjF()
r=p.gFk()?o:p.gbjG()
q=p.gFk()?o:p.gbjE()
return B.cm(x.ax,u,D.r,!1,o,o,o,o,t,w,v,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,q,s,r,o)}}
A.dCc.prototype={
by(){this.bF()
this.bG()
this.fk()},
m(){var x=this,w=x.bm$
if(w!=null)w.a_(x.gfi())
x.bm$=null
x.P()}}
A.dCd.prototype={
aO(){this.aZ()
if(this.gIO())this.Pi()},
po(){var x=this.rI$
if(x!=null){x.R()
x.co()
this.rI$=null}this.z9()}}
A.yT.prototype={
h(d){var x,w,v=this,u=null,t=v.r
if(t==null)switch(v.e.a){case 0:t=new B.pD(0,-1)
break
case 1:t=new B.pD(-1,0)
break
default:t=u}x=v.e
w=x===D.x?Math.max(y.m.a(v.c).gq(),0):u
x=x===D.y?Math.max(y.m.a(v.c).gq(),0):u
return B.di(new B.a8(t,x,w,v.x,u),D.l,u)}}
var z=a.updateTypes(["n(n)","~()","~(qd)","~(ps)","~(n5)","be<~>(kq)","hG(a2<a5>)"])
A.lNf.prototype={
$0(){this.a.aWr()},
$S:0}
A.lNg.prototype={
$0(){this.a.aWr()},
$S:0}
A.lNh.prototype={
$1(d){return this.a.Dy()},
$S:103}
A.lNi.prototype={
$0(){var x,w,v,u=this.a
u.z=u.c.gH()
x=u.f
x.toString
w=y.m
v=y.X
u.r=new B.bE(w.a(new B.bE(w.a(x),new B.iC(C.b_Y),y.t.n("bE<c7.T>"))),new B.bs(1,0,v),v.n("bE<c7.T>"))},
$S:0};(function aliases(){var x=A.dCc.prototype
x.cc6=x.m
x=A.dCd.prototype
x.cc7=x.aO})();(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u,v=a._static_1
var u
x(u=A.cNs.prototype,"gb3","bb",0)
x(u,"gaI","b4",0)
x(u,"gbi","aT",0)
x(u,"gb8","aV",0)
x(u=A.d10.prototype,"gbjF","cDo",2)
x(u,"gbjG","cDp",3)
w(u,"gcNe","cNf",1)
x(u,"gbjE","cDn",4)
x(u,"gcNc","ao4",5)
w(u,"gcQ2","cQ3",1)
v(A,"wJ1","vQE",6)})();(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(A.cNs,B.bT)
v(B.hy,[A.clD,A.Nm,A.c6y])
w(A.hv4,B.enJ)
w(A.xa,B.b2)
w(A.ctI,B.k)
w(A.dCc,B.m)
w(A.dCd,A.dCc)
w(A.d10,A.dCd)
v(B.ej,[A.lNf,A.lNg,A.lNi])
w(A.lNh,B.dn)
w(A.yT,B.CS)
x(A.dCc,B.fV)
x(A.dCd,B.YI)})()
B.cB(b.typeUniverse,JSON.parse('{"cNs":{"bT":[],"H":[],"bC":["H"],"U":[],"aX":[]},"clD":{"aw":[]},"xa":{"b2":[],"aU":[],"b":[]},"ctI":{"k":[],"b":[]},"Nm":{"aw":[]},"c6y":{"aw":[]},"d10":{"m":["ctI"]},"yT":{"CS":[],"k":[],"b":[]}}'))
var y=(function rtii(){var x=B.Q
return{m:x("cy<n>"),k:x("A"),v:x("cv"),t:x("iC"),I:x("eB"),z:x("ar<m<k>>"),V:x("au<cv>"),N:x("j"),L:x("bs<q>"),X:x("bs<n>"),y:x("y"),A:x("@"),H:x("~")}})();(function constants(){var x=a.makeConstList
C.uy=new A.clD(0,"polite")
C.jB=new B.d5(7e4)
C.alz=new B.h(0.03137254901960784,0.6196078431372549,0.6196078431372549,0.6196078431372549,D.f)
C.kj=new A.Nm(1,"horizontal")
C.aSx=new A.Nm(2,"endToStart")
C.amO=new A.Nm(3,"startToEnd")
C.dds=new A.Nm(4,"up")
C.a2L=new A.Nm(5,"down")
C.a2M=new A.Nm(6,"none")
C.nM=new B.d5(4e6)
C.b_Y=new B.jp(0.4,1,D.cg)
C.mV=new B.q(0,2)
C.bMp=new B.cO(0.75,D.aY,F.Jj,C.mV,1.5)
C.atk=x([C.bMp],B.Q("o<cO>"))
C.fkC=new B.aL(D.fs,[],B.Q("aL<Nm,n>"))
C.av3=new B.q(11,-4)
C.abT=new B.q(22,0)
C.ox=new B.F(22,22)
C.aq=new B.a5(7,"error")
C.ayl=new B.F(77.37,37.9)
C.aAE=new A.c6y(0,"none")
C.i5O=new A.c6y(1,"forward")
C.i5P=new A.c6y(2,"reverse")
C.agP=new B.tZ(A.wJ1(),"WidgetStateMouseCursor(textable)")})()};
(a=>{a["cRs/7rrPtSIAU47fFcMoZ+740Ig="]=a.current})($__dart_deferred_initializers__);