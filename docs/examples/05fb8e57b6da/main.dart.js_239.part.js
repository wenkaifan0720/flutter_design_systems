((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,D,G,A={
hM3(d,e){if(e==null)return d
return D.h.c9(d/e)*e},
c1N:function c1N(d,e,f,g,h){var _=this
_.v=d
_.a4=e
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
cO3:function cO3(d,e){this.a=d
this.b=e},
f02:function f02(d,e,f,g,h){var _=this
_.b=d
_.c=e
_.d=f
_.e=g
_.a=h},
o2(d,e){return new B.wC(A.qi9(d),null,D.I,!0,null,e,null)},
qi9(d){var x,w
if(d===0)return B.jl()
x=Math.sin(d)
if(x===1)return A.idM(1,0)
if(x===-1)return A.idM(-1,0)
w=Math.cos(d)
if(w===-1)return A.idM(0,-1)
return A.idM(x,w)},
idM(d,e){var x=new Float64Array(16)
x[0]=e
x[1]=d
x[4]=-d
x[5]=e
x[10]=1
x[15]=1
return new B.e2(x)},
eK(d,e){return new A.r5(e,d,null)},
r5:function r5(d,e,f){this.e=d
this.c=e
this.a=f},
oLr(d,e,f,g,h,i,j,k){return new A.bNo(e,f,j,g,k,i,d,h)},
Lo:function Lo(d,e){this.a=d
this.b=e},
bNo:function bNo(d,e,f,g,h,i,j,k){var _=this
_.c=d
_.f=e
_.w=f
_.x=g
_.y=h
_.Q=i
_.ax=j
_.a=k},
chD:function chD(d,e){this.a=d
this.b=e},
ceH:function ceH(d,e,f,g){var _=this
_.e=_.d=$
_.r=_.f=null
_.w=0
_.y=_.x=!1
_.z=null
_.Q=!1
_.as=d
_.oW$=e
_.dA$=f
_.b9$=g
_.c=_.a=null},
jiY:function jiY(d){this.a=d},
jiZ:function jiZ(d){this.a=d},
jj_:function jj_(d){this.a=d},
jj0:function jj0(d){this.a=d},
cGT:function cGT(){},
cGU:function cGU(){},
hVp(d,e,f,g){return new A.aeT(e,d,f,g,null)},
aeT:function aeT(d,e,f,g,h){var _=this
_.e=d
_.r=e
_.x=f
_.c=g
_.a=h},
HY(d,e,f,g){var x=0,w=B.ak(y.H)
var $async$HY=B.al(function(h,i){if(h===1)return B.ah(i,w)
for(;;)switch(x){case 0:x=2
return B.aa(D.H9.Df(new A.f02(d.a,e,f,g,"announce").bEh()),$async$HY)
case 2:return B.ai(null,w)}})
return B.aj($async$HY,w)},
bWT(d,e,f,g,h,i,j,k,l){var x,w=null
if(i==null){if(j!==!0)if(j==null)x=d==null
else x=!1
else x=!0
x=x?E.hS:w}else x=i
return new F.M2(g,new H.ZF(e,f,!0,!0,!0,0,F.bFr(),w),h,D.y,!1,d,j,x,w,l,w,0,w,k,f,E.GA,D.t,w,w,D.l,D.aH,w)},
qip(d){if(d.k(0,D.N))return D.cd
return D.ck}},C,H,F,E
J=c[1]
B=c[0]
D=c[2]
G=c[396]
A=a.updateHolder(c[384],A)
C=c[481]
H=c[389]
F=c[393]
E=c[410]
A.c1N.prototype={
sbIR(d){if(d==this.v)return
this.v=d
this.ae()},
sbIP(d){return},
b4(d){return this.Z(D.as,d,this.gaE())},
b0(d){var x=this.v$
if(x==null)return 0
return A.hM3(x.Z(D.as,d,x.gaE()),this.v)},
aX(d){var x,w=this
if(w.v$==null)return 0
if(!isFinite(d))d=w.Z(D.as,1/0,w.gaE())
x=w.v$
return A.hM3(x.Z(D.bf,d,x.gbf()),w.a4)},
b_(d){var x,w=this
if(w.v$==null)return 0
if(!isFinite(d))d=w.Z(D.as,1/0,w.gaE())
x=w.v$
return A.hM3(x.Z(D.b5,d,x.gbd()),w.a4)},
a0A(d,e){var x=e.a>=e.b?null:A.hM3(d.Z(D.as,e.d,d.gaE()),this.v)
return e.JM(null,x)},
Lc(d,e){var x=this.v$
return x==null?new B.D(B.ad(0,d.a,d.b),B.ad(0,d.c,d.d)):e.$2(x,this.a0A(x,d))},
c4(d){return this.Lc(d,B.o6())},
fX(d,e){var x=this.v$
return x==null?null:x.i1(this.a0A(x,d),e)},
bv(){this.fy=this.Lc(y.k.a(B.P.prototype.ga6.call(this)),B.uE())}}
A.cO3.prototype={
a9(){return"Assertiveness."+this.b}}
A.f02.prototype={
SV(){var x,w=this,v=B.at(y.N,y.A)
v.a_(0,"viewId",w.b)
v.a_(0,"message",w.c)
v.a_(0,"textDirection",w.d.a)
x=w.e
if(x!==C.t9)v.a_(0,"assertiveness",x.a)
return v}}
A.r5.prototype={
aI(d){var x,w=null,v=this.e
if(v===0)v=w
x=new B.aw(w,y.V)
x.an(w,y.v)
x=new A.c1N(v,w,w,new B.b0(),x)
x.aH()
x.sbi(w)
return x},
aW(d,e){var x=this.e
e.sbIR(x===0?null:x)
e.sbIP(null)}}
A.Lo.prototype={
a9(){return"DismissDirection."+this.b}}
A.bNo.prototype={
p(){var x=null
return new A.ceH(new B.am(x,y.z),x,x,x)}}
A.chD.prototype={
a9(){return"_FlingGestureKind."+this.b}}
A.ceH.prototype={
aM(){var x,w,v=this
v.bP9()
x=v.gDA()
x.e_()
w=x.f3$
w.b=!0
w.a.push(v.gcgu())
x.e_()
x.dG$.G(0,v.gcgw())
v.aJ_()},
gDA(){var x,w=this,v=w.d
if(v===$){x=B.cC(D.aI,null,w.a.Q,0,null,1,null,w)
w.d!==$&&B.aF()
w.d=x
v=x}return v},
gEW(){var x=this.gDA().r
if(!(x!=null&&x.a!=null)){x=this.f
if(x==null)x=null
else{x=x.r
x=x!=null&&x.a!=null}x=x===!0}else x=!0
return x},
l(){this.gDA().l()
var x=this.f
if(x!=null)x.l()
this.bP8()},
gBR(){var x=this.a.x
return x===C.kh||x===C.aDy||x===C.abL},
OZ(d){var x,w,v,u
if(d===0)return C.VG
if(this.gBR()){x=this.c.q(y.I).w
A:{w=D.C===x
if(w&&d<0){v=C.abL
break A}u=D.U===x
if(u&&d>0){v=C.abL
break A}if(!w)v=u
else v=!0
if(v){v=C.aDy
break A}v=null}return v}return d>0?C.VF:C.czP},
gawB(){this.a.toString
C.evM.u(0,this.OZ(this.w))
return 0.4},
gbeh(){var x=this.c.gH()
x.toString
return this.gBR()?x.a:x.b},
c8b(d){var x,w,v=this
if(v.x)return
v.y=!0
x=v.gDA()
w=x.r
if(w!=null&&w.a!=null){w=x.x
w===$&&B.r()
v.w=w*v.gbeh()*J.jN(v.w)
x.e8()}else{v.w=0
x.st(0)}v.n(new A.jiY(v))},
c8c(d){var x,w,v,u=this
if(u.y){x=u.gDA().r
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
case 2:switch(u.c.q(y.I).w.a){case 0:x=u.w+x
if(x>0)u.w=x
break
case 1:x=u.w+x
if(x<0)u.w=x
break}break
case 3:switch(u.c.q(y.I).w.a){case 0:x=u.w+x
if(x<0)u.w=x
break
case 1:x=u.w+x
if(x>0)u.w=x
break}break
case 6:u.w=0
break}if(J.jN(w)!==J.jN(u.w))u.n(new A.jiZ(u))
x=u.gDA()
v=x.r
if(!(v!=null&&v.a!=null))x.st(Math.abs(u.w)/u.gbeh())},
cgx(){this.a.toString},
aJ_(){var x=this,w=J.jN(x.w),v=x.gDA(),u=x.gBR(),t=x.a
if(u){t.toString
u=new B.q(w,0)}else{t.toString
u=new B.q(0,w)}t=y.L
x.e=new B.bo(y.m.a(v),new B.bw(D.E,u,t),t.m("bo<bS.T>"))},
c7s(d){var x,w,v,u,t=this
if(t.w===0)return C.anC
x=d.a
w=x.a
v=x.b
if(t.gBR()){x=Math.abs(w)
if(x-Math.abs(v)<400||x<700)return C.anC
u=t.OZ(w)}else{x=Math.abs(v)
if(x-Math.abs(w)<400||x<700)return C.anC
u=t.OZ(v)}if(u===t.OZ(t.w))return C.fU2
return C.fU3},
c8a(d){var x,w,v,u,t=this
if(t.y){x=t.gDA().r
x=x!=null&&x.a!=null}else x=!0
if(x)return
t.y=!1
x=t.gDA()
if(x.gcS()===D.dB){t.a1Z()
return}w=d.c
v=w.a
u=t.gBR()?v.a:v.b
switch(t.c7s(w).a){case 1:if(t.gawB()>=1){x.hN()
break}t.w=J.jN(u)
x.a7S(Math.abs(u)*0.0033333333333333335)
break
case 2:t.w=J.jN(u)
x.a7S(-Math.abs(u)*0.0033333333333333335)
break
case 0:if(x.gcS()!==D.cq){w=x.x
w===$&&B.r()
if(w>t.gawB())x.f1()
else x.hN()}break}},
af7(d){return this.cgv(d)},
cgv(d){var x=0,w=B.ak(y.H),v=this
var $async$af7=B.al(function(e,f){if(e===1)return B.ah(f,w)
for(;;)switch(x){case 0:x=d===D.dB&&!v.y?2:3
break
case 2:x=4
return B.aa(v.a1Z(),$async$af7)
case 4:case 3:if(v.c!=null)v.Ac()
return B.ai(null,w)}})
return B.aj($async$af7,w)},
a1Z(){var x=0,w=B.ak(y.H),v,u=this,t
var $async$a1Z=B.al(function(d,e){if(d===1)return B.ah(e,w)
for(;;)switch(x){case 0:if(u.gawB()>=1){u.gDA().hN()
x=1
break}x=3
return B.aa(u.adx(),$async$a1Z)
case 3:t=e
if(u.c!=null)if(t)u.cKU()
else u.gDA().hN()
case 1:return B.ai(v,w)}})
return B.aj($async$a1Z,w)},
adx(){var x=0,w=B.ak(y.y),v,u=2,t=[],s=[],r=this,q,p
var $async$adx=B.al(function(d,e){if(d===1){t.push(e)
x=u}for(;;)switch(x){case 0:x=r.a.f!=null?3:4
break
case 3:r.x=!0
q=r.OZ(r.w)
u=5
x=8
return B.aa(r.a.f.$1(q),$async$adx)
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
return B.aj($async$adx,w)},
cKU(){var x,w,v=this,u=v.a.y
if(u==null){x=v.OZ(v.w)
v.a.w.$1(x)}else{u=B.cC(D.aI,null,u,0,null,1,null,v)
u.e_()
u.dG$.G(0,v.gcjc())
u.e_()
w=u.f3$
w.b=!0
w.a.push(new A.jj_(v))
v.f=u
u.f1()
v.n(new A.jj0(v))}},
cjd(){var x=this,w=x.f.gcS(),v=x.a
if(w===D.dB)v.w.$1(x.OZ(x.w))
else v.toString},
h(d){var x,w,v,u,t,s,r,q,p=this,o=null
p.Tu(d)
x=p.a
x.toString
w=p.r
if(w!=null){x=p.gBR()?D.y:D.x
v=p.z
return A.hVp(o,x,new B.u(v.a,v.b,o,o),w)}w=p.e
w===$&&B.r()
u=B.mZ(new G.bY(x.c,p.as),w,o,!0)
if(x.x===C.VG)return u
w=p.gBR()?p.gb3j():o
v=p.gBR()?p.gb3k():o
t=p.gBR()?p.gb3i():o
s=p.gBR()?o:p.gb3j()
r=p.gBR()?o:p.gb3k()
q=p.gBR()?o:p.gb3i()
return B.d9(x.ax,u,D.t,!1,o,o,o,o,t,w,v,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,o,q,s,r,o)}}
A.cGT.prototype={
bq(){this.bA()
this.bB()
this.eY()},
l(){var x=this,w=x.b9$
if(w!=null)w.a0(x.geT())
x.b9$=null
x.R()}}
A.cGU.prototype={
aM(){this.aY()
if(this.gEW())this.KE()},
nx(){var x=this.oW$
if(x!=null){x.P()
x.ci()
this.oW$=null}this.wm()}}
A.aeT.prototype={
h(d){var x,w,v=this,u=null,t=v.r
if(t==null)switch(v.e.a){case 0:t=new B.nU(0,-1)
break
case 1:t=new B.nU(-1,0)
break
default:t=u}x=v.e
w=x===D.y?Math.max(y.m.a(v.c).gt(),0):u
x=x===D.x?Math.max(y.m.a(v.c).gt(),0):u
return B.eo(new B.a6(t,x,w,v.x,u),D.l,u)}}
var z=a.updateTypes(["p(p)","~()","~(oR)","~(pO)","~(mp)","bd<~>(jd)","fu(Z<a2>)"])
A.jiY.prototype={
$0(){this.a.aJ_()},
$S:0}
A.jiZ.prototype={
$0(){this.a.aJ_()},
$S:0}
A.jj_.prototype={
$1(d){return this.a.Ac()},
$S:86}
A.jj0.prototype={
$0(){var x,w,v,u=this.a
u.z=u.c.gH()
x=u.f
x.toString
w=y.m
v=y.X
u.r=new B.bo(w.a(new B.bo(w.a(x),new B.id(C.aKs),y.t.m("bo<bS.T>"))),new B.bw(1,0,v),v.m("bo<bS.T>"))},
$S:0};(function aliases(){var x=A.cGT.prototype
x.bP8=x.l
x=A.cGU.prototype
x.bP9=x.aM})();(function installTearOffs(){var x=a._instance_1u,w=a._instance_0u,v=a._static_1
var u
x(u=A.c1N.prototype,"gb6","b4",0)
x(u,"gaE","b0",0)
x(u,"gbf","aX",0)
x(u,"gbd","b_",0)
x(u=A.ceH.prototype,"gb3j","c8b",2)
x(u,"gb3k","c8c",3)
w(u,"gcgw","cgx",1)
x(u,"gb3i","c8a",4)
x(u,"gcgu","af7",5)
w(u,"gcjc","cjd",1)
v(A,"r14","qip",6)})();(function inheritance(){var x=a.mixinHard,w=a.inherit,v=a.inheritMany
w(A.c1N,B.k4)
v(B.fY,[A.cO3,A.Lo,A.chD])
w(A.f02,B.djs)
w(A.r5,B.b_)
w(A.bNo,B.k)
w(A.cGT,B.l)
w(A.cGU,A.cGT)
w(A.ceH,A.cGU)
v(B.e_,[A.jiY,A.jiZ,A.jj0])
w(A.jj_,B.d7)
w(A.aeT,B.ys)
x(A.cGT,B.fc)
x(A.cGU,B.QY)})()
B.cv(b.typeUniverse,JSON.parse('{"c1N":{"H":[],"by":["H"],"P":[],"aR":[]},"r5":{"b_":[],"aQ":[],"b":[]},"bNo":{"k":[],"b":[]},"ceH":{"l":["bNo"]},"aeT":{"ys":[],"k":[],"b":[]}}'))
var y=(function rtii(){var x=B.M
return{m:x("cB<p>"),k:x("C"),v:x("cG"),t:x("id"),I:x("eb"),z:x("am<l<k>>"),V:x("aw<cG>"),N:x("m"),L:x("bw<q>"),X:x("bw<p>"),y:x("y"),A:x("@"),H:x("~")}})();(function constants(){var x=a.makeConstList
C.t9=new A.cO3(0,"polite")
C.jy=new B.du(7e4)
C.aaC=new B.f(0.03137254901960784,0.6196078431372549,0.6196078431372549,0.6196078431372549,D.e)
C.kh=new A.Lo(1,"horizontal")
C.aDy=new A.Lo(2,"endToStart")
C.abL=new A.Lo(3,"startToEnd")
C.czP=new A.Lo(4,"up")
C.VF=new A.Lo(5,"down")
C.VG=new A.Lo(6,"none")
C.lv=new B.du(4e6)
C.aKs=new B.ju(0.4,1,D.ch)
C.jf=new B.q(0,2)
C.bnc=new B.cm(0.75,D.aP,E.E4,C.jf,1.5)
C.ahr=x([C.bnc],B.M("o<cm>"))
C.evM=new B.aB(D.ew,[],B.M("aB<Lo,p>"))
C.aiM=new B.q(11,-4)
C.a2K=new B.q(22,0)
C.mF=new B.D(22,22)
C.ak=new B.a2(7,"error")
C.alG=new B.D(77.37,37.9)
C.anC=new A.chD(0,"none")
C.fU2=new A.chD(1,"forward")
C.fU3=new A.chD(2,"reverse")
C.a6Y=new B.xj(A.r14(),"WidgetStateMouseCursor(textable)")})()};
(a=>{a["IOQuJcTffU3Y86piZTqxYjxhhjQ="]=a.current})($__dart_deferred_initializers__);