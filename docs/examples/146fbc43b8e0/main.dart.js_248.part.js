((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,D,E,A={
jfv(d,e){if(e==null)return d
return D.i.cq(d/e)*e},
cDy:function cDy(d,e,f,g,h){var _=this
_.v=d
_.a3=e
_.v$=f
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
ccv:function ccv(d,e){this.a=d
this.b=e},
h6g:function h6g(d,e,f,g,h){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.a=h},
nS(d,e){return new B.A3(A.uBU(d),null,D.H,!0,null,e,null)},
uBU(d){var x,w
if(d===0)return B.jp()
x=Math.sin(d)
if(x===1)return A.jLU(1,0)
if(x===-1)return A.jLU(-1,0)
w=Math.cos(d)
if(w===-1)return A.jLU(0,-1)
return A.jLU(x,w)},
jLU(d,e){var x=new Float64Array(16)
x[0]=e
x[1]=d
x[4]=-d
x[5]=e
x[10]=1
x[15]=1
return new B.eC(x)},
f4(d,e){return new A.w9(e,d,null)},
w9:function w9(d,e,f){this.e=d
this.c=e
this.a=f},
rNJ(d,e,f,g,h,i,j,k){return new A.cki(e,f,j,g,k,i,d,h)},
LI:function LI(d,e){this.a=d
this.b=e},
cki:function cki(d,e,f,g,h,i,j,k){var _=this
_.c=d
_.f=e
_.w=f
_.x=g
_.y=h
_.Q=i
_.ax=j
_.a=k},
bZb:function bZb(d,e){this.a=d
this.b=e},
cRC:function cRC(d,e,f,g){var _=this
_.e=_.d=$
_.r=_.f=null
_.w=0
_.y=_.x=!1
_.z=null
_.Q=!1
_.as=d
_.ra$=e
_.dT$=f
_.bj$=g
_.c=_.a=null},
l6C:function l6C(d){this.a=d},
l6D:function l6D(d){this.a=d},
l6E:function l6E(d){this.a=d},
l6F:function l6F(d){this.a=d},
dou:function dou(){},
dov:function dov(){},
jpC(d,e,f,g){return new A.ap0(e,d,f,g,null)},
ap0:function ap0(d,e,f,g,h){var _=this
_.e=d
_.r=e
_.x=f
_.c=g
_.a=h},
IZ(d,e,f,g){var x=0,w=B.ak(y.H)
var $async$IZ=B.al(function(h,i){if(h===1)return B.ah(i,w)
for(;;)switch(x){case 0:x=2
return B.ad(D.LQ.CU(new A.h6g(d.a,e,f,g,"announce").bWd()),$async$IZ)
case 2:return B.ai(null,w)}})
return B.aj($async$IZ,w)},
uC9(d){if(d.k(0,D.A))return D.cA
return D.cD}},C,F
J=c[1]
B=c[0]
D=c[2]
E=c[457]
A=a.updateHolder(c[447],A)
C=c[545]
F=c[471]
A.cDy.prototype={
sc0l(d){if(d==this.v)return
this.v=d
this.ae()},
sc0j(d){return},
b9(d){return this.a0(D.av,d,this.gaJ())},
b4(d){var x=this.v$
if(x==null)return 0
return A.jfv(x.a0(D.av,d,x.gaJ()),this.v)},
b1(d){var x,w=this
if(w.v$==null)return 0
if(!isFinite(d))d=w.a0(D.av,1/0,w.gaJ())
x=w.v$
return A.jfv(x.a0(D.bo,d,x.gbo()),w.a3)},
b2(d){var x,w=this
if(w.v$==null)return 0
if(!isFinite(d))d=w.a0(D.av,1/0,w.gaJ())
x=w.v$
return A.jfv(x.a0(D.b6,d,x.gbf()),w.a3)},
a5X(d,e){var x=e.a>=e.b?null:A.jfv(d.a0(D.av,e.d,d.gaJ()),this.v)
return e.Np(null,x)},
OZ(d,e){var x=this.v$
return x==null?new B.F(B.am(0,d.a,d.b),B.am(0,d.c,d.d)):e.$2(x,this.a5X(x,d))},
c6(d){return this.OZ(d,B.om())},
hp(d,e){var x=this.v$
return x==null?null:x.iz(this.a5X(x,d),e)},
bs(){this.fy=this.OZ(y.k.a(B.T.prototype.ga6.call(this)),B.tp())}}
A.ccv.prototype={
aa(){return"Assertiveness."+this.b}}
A.h6g.prototype={
Xc(){var x,w=this,v=B.ax(y.N,y.A)
v.a1(0,"viewId",w.b)
v.a1(0,"message",w.c)
v.a1(0,"textDirection",w.d.a)
x=w.e
if(x!==C.tW)v.a1(0,"assertiveness",x.a)
return v}}
A.w9.prototype={
aH(d){var x,w=null,v=this.e
if(v===0)v=w
x=new B.as(w,y.V)
x.am(w,y.v)
x=new A.cDy(v,w,w,new B.b0(),x)
x.aG()
x.sbi(w)
return x},
aV(d,e){var x=this.e
e.sc0l(x===0?null:x)
e.sc0j(null)}}
A.LI.prototype={
aa(){return"DismissDirection."+this.b}}
A.cki.prototype={
p(){var x=null
return new A.cRC(new B.an(x,y.z),x,x,x)}}
A.bZb.prototype={
aa(){return"_FlingGestureKind."+this.b}}
A.cRC.prototype={
aQ(){var x,w,v=this
v.c71()
x=v.gGB()
x.dP()
w=x.f9$
w.b=!0
w.a.push(v.gcFo())
x.dP()
x.dq$.G(0,v.gcFq())
v.aTO()},
gGB(){var x,w=this,v=w.d
if(v===$){x=B.cR(D.aI,null,w.a.Q,0,null,1,null,w)
w.d!==$&&B.aF()
w.d=x
v=x}return v},
gI3(){var x=this.gGB().r
if(!(x!=null&&x.a!=null)){x=this.f
if(x==null)x=null
else{x=x.r
x=x!=null&&x.a!=null}x=x===!0}else x=!0
return x},
l(){this.gGB().l()
var x=this.f
if(x!=null)x.l()
this.c70()},
gEC(){var x=this.a.x
return x===C.jS||x===C.aPA||x===C.akz},
T3(d){var x,w,v,u
if(d===0)return C.a1f
if(this.gEC()){x=this.c.t(y.I).w
A:{w=D.G===x
if(w&&d<0){v=C.akz
break A}u=D.S===x
if(u&&d>0){v=C.akz
break A}if(!w)v=u
else v=!0
if(v){v=C.aPA
break A}v=null}return v}return d>0?C.a1e:C.d3_},
gaFZ(){this.a.toString
C.f88.u(0,this.T3(this.w))
return 0.4},
gbss(){var x=this.c.gH()
x.toString
return this.gEC()?x.a:x.b},
cwb(d){var x,w,v=this
if(v.x)return
v.y=!0
x=v.gGB()
w=x.r
if(w!=null&&w.a!=null){w=x.x
w===$&&B.t()
v.w=w*v.gbss()*J.kZ(v.w)
x.c4()}else{v.w=0
x.sq(0)}v.m(new A.l6C(v))},
cwc(d){var x,w,v,u=this
if(u.y){x=u.gGB().r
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
break}if(J.kZ(w)!==J.kZ(u.w))u.m(new A.l6D(u))
x=u.gGB()
v=x.r
if(!(v!=null&&v.a!=null))x.sq(Math.abs(u.w)/u.gbss())},
cFr(){this.a.toString},
aTO(){var x=this,w=J.kZ(x.w),v=x.gGB(),u=x.gEC(),t=x.a
if(u){t.toString
u=new B.p(w,0)}else{t.toString
u=new B.p(0,w)}t=y.L
x.e=new B.br(y.m.a(v),new B.bz(D.J,u,t),t.n("br<bV.T>"))},
cv8(d){var x,w,v,u,t=this
if(t.w===0)return C.axZ
x=d.a
w=x.a
v=x.b
if(t.gEC()){x=Math.abs(w)
if(x-Math.abs(v)<400||x<700)return C.axZ
u=t.T3(w)}else{x=Math.abs(v)
if(x-Math.abs(w)<400||x<700)return C.axZ
u=t.T3(v)}if(u===t.T3(t.w))return C.hOS
return C.hOT},
cwa(d){var x,w,v,u,t=this
if(t.y){x=t.gGB().r
x=x!=null&&x.a!=null}else x=!0
if(x)return
t.y=!1
x=t.gGB()
if(x.gd8()===D.ee){t.a7t()
return}w=d.c
v=w.a
u=t.gEC()?v.a:v.b
switch(t.cv8(w).a){case 1:if(t.gaFZ()>=1){x.iL()
break}t.w=J.kZ(u)
x.aeb(Math.abs(u)*0.0033333333333333335)
break
case 2:t.w=J.kZ(u)
x.aeb(-Math.abs(u)*0.0033333333333333335)
break
case 0:if(x.gd8()!==D.cT){w=x.x
w===$&&B.t()
if(w>t.gaFZ())x.fq()
else x.iL()}break}},
amk(d){return this.cFp(d)},
cFp(d){var x=0,w=B.ak(y.H),v=this
var $async$amk=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:x=d===D.ee&&!v.y?2:3
break
case 2:x=4
return B.ad(v.a7t(),$async$amk)
case 4:case 3:if(v.c!=null)v.CN()
return B.ai(null,w)}})
return B.aj($async$amk,w)},
a7t(){var x=0,w=B.ak(y.H),v,u=this,t
var $async$a7t=B.al(function(d,e){if(d===1)return B.ah(e,w)
for(;;)switch(x){case 0:if(u.gaFZ()>=1){u.gGB().iL()
x=1
break}x=3
return B.ad(u.akp(),$async$a7t)
case 3:t=e
if(u.c!=null)if(t)u.ddV()
else u.gGB().iL()
case 1:return B.ai(v,w)}})
return B.aj($async$a7t,w)},
akp(){var x=0,w=B.ak(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$akp=B.al(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:x=r.a.f!=null?3:4
break
case 3:r.x=!0
q=r.T3(r.w)
u=5
x=8
return B.ad(r.a.f.$1(q),$async$akp)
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
case 1:return B.ai(v,w)
case 2:return B.ah(t.at(-1),w)}})
return B.aj($async$akp,w)},
ddV(){var x,w,v=this,u=v.a.y
if(u==null){x=v.T3(v.w)
v.a.w.$1(x)}else{u=B.cR(D.aI,null,u,0,null,1,null,v)
u.dP()
u.dq$.G(0,v.gcIe())
u.dP()
w=u.f9$
w.b=!0
w.a.push(new A.l6E(v))
v.f=u
u.fq()
v.m(new A.l6F(v))}},
cIf(){var x=this,w=x.f.gd8(),v=x.a
if(w===D.ee)v.w.$1(x.T3(x.w))
else v.toString},
h(d){var x,w,v,u,t,s,r,q,p=this,o=null
p.XO(d)
x=p.a
x.toString
w=p.r
if(w!=null){x=p.gEC()?D.v:D.y
v=p.z
return A.jpC(o,x,new B.u(v.a,v.b,o,o),w)}w=p.e
w===$&&B.t()
u=B.nl(new E.c4(x.c,p.as),w,o,!0)
if(x.x===C.a1f)return u
w=p.gEC()?p.gbgb():o
v=p.gEC()?p.gbgc():o
t=p.gEC()?p.gbga():o
s=p.gEC()?o:p.gbgb()
r=p.gEC()?o:p.gbgc()
q=p.gEC()?o:p.gbga()
return B.df(x.ax,u,D.q,!1,o,o,o,o,t,w,v,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,q,s,r,o)}}
A.dou.prototype={
bu(){this.bC()
this.bD()
this.f7()},
l(){var x=this,w=x.bj$
if(w!=null)w.Z(x.gf5())
x.bj$=null
x.P()}}
A.dov.prototype={
aQ(){this.b_()
if(this.gI3())this.On()},
oY(){var x=this.ra$
if(x!=null){x.R()
x.cj()
this.ra$=null}this.yw()}}
A.ap0.prototype={
h(d){var x,w,v=this,u=null,t=v.r
if(t==null)switch(v.e.a){case 0:t=new B.p1(0,-1)
break
case 1:t=new B.p1(-1,0)
break
default:t=u}x=v.e
w=x===D.v?Math.max(y.m.a(v.c).gq(),0):u
x=x===D.y?Math.max(y.m.a(v.c).gq(),0):u
return B.e0(new B.a7(t,x,w,v.x,u),D.l,u)}}
var z=a.updateTypes(["o(o)","~()","~(ps)","~(p6)","~(mq)","b8<~>(kq)","hk(a1<a5>)"])
A.l6C.prototype={
$0(){this.a.aTO()},
$S:0}
A.l6D.prototype={
$0(){this.a.aTO()},
$S:0}
A.l6E.prototype={
$1(d){return this.a.CN()},
$S:97}
A.l6F.prototype={
$0(){var x,w,v,u=this.a
u.z=u.c.gH()
x=u.f
x.toString
w=y.m
v=y.X
u.r=new B.br(w.a(new B.br(w.a(x),new B.ie(C.aXR),y.t.n("br<bV.T>"))),new B.bz(1,0,v),v.n("br<bV.T>"))},
$S:0};(function aliases(){var x=A.dou.prototype
x.c70=x.l
x=A.dov.prototype
x.c71=x.aQ})();(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u,v=a._static_1
var u
x(u=A.cDy.prototype,"gb7","b9",0)
x(u,"gaJ","b4",0)
x(u,"gbo","b1",0)
x(u,"gbf","b2",0)
x(u=A.cRC.prototype,"gbgb","cwb",2)
x(u,"gbgc","cwc",3)
w(u,"gcFq","cFr",1)
x(u,"gbga","cwa",4)
x(u,"gcFo","amk",5)
w(u,"gcIe","cIf",1)
v(A,"vrK","uC9",6)})();(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(A.cDy,B.bU)
v(B.hb,[A.ccv,A.LI,A.bZb])
w(A.h6g,B.e8A)
w(A.w9,B.b_)
w(A.cki,B.j)
w(A.dou,B.k)
w(A.dov,A.dou)
w(A.cRC,A.dov)
v(B.e8,[A.l6C,A.l6D,A.l6F])
w(A.l6E,B.db)
w(A.ap0,B.BF)
x(A.dou,B.fG)
x(A.dov,B.X1)})()
B.ci(b.typeUniverse,JSON.parse('{"cDy":{"bU":[],"G":[],"bB":["G"],"T":[],"aV":[]},"ccv":{"at":[]},"w9":{"b_":[],"aS":[],"b":[]},"cki":{"j":[],"b":[]},"LI":{"at":[]},"bZb":{"at":[]},"cRC":{"k":["cki"]},"ap0":{"BF":[],"j":[],"b":[]}}'))
var y=(function rtii(){var x=B.N
return{m:x("cM<o>"),k:x("C"),v:x("cE"),t:x("ie"),I:x("eo"),z:x("an<k<j>>"),V:x("as<cE>"),N:x("m"),L:x("bz<p>"),X:x("bz<o>"),y:x("w"),A:x("@"),H:x("~")}})();(function constants(){var x=a.makeConstList
C.tW=new A.ccv(0,"polite")
C.kQ=new B.d_(7e4)
C.ajq=new B.h(0.03137254901960784,0.6196078431372549,0.6196078431372549,0.6196078431372549,D.f)
C.jS=new A.LI(1,"horizontal")
C.aPA=new A.LI(2,"endToStart")
C.akz=new A.LI(3,"startToEnd")
C.d3_=new A.LI(4,"up")
C.a1e=new A.LI(5,"down")
C.a1f=new A.LI(6,"none")
C.nf=new B.d_(4e6)
C.aXR=new B.j5(0.4,1,D.ci)
C.n1=new B.p(0,2)
C.bIa=new B.cS(0.75,D.aY,F.Is,C.n1,1.5)
C.aqS=x([C.bIa],B.N("n<cS>"))
C.f88=new B.aI(D.fk,[],B.N("aI<LI,o>"))
C.asx=new B.p(11,-4)
C.aae=new B.p(22,0)
C.oj=new B.F(22,22)
C.an=new B.a5(7,"error")
C.avJ=new B.F(77.37,37.9)
C.axZ=new A.bZb(0,"none")
C.hOS=new A.bZb(1,"forward")
C.hOT=new A.bZb(2,"reverse")
C.afb=new B.rX(A.vrK(),"WidgetStateMouseCursor(textable)")})()};
(a=>{a["mpf3FoPMSyan1lwuX2h9ilRqHpw="]=a.current})($__dart_deferred_initializers__);