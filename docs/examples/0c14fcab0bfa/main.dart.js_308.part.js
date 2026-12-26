((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
yV(d,e,f,g,h,i){return new A.blt(i,h,d,f,g,e,null)},
blt:function blt(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
a_j:function a_j(d,e,f){this.dC$=d
this.ac$=e
this.a=f},
bzI:function bzI(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.I=d
_.X=e
_.V=f
_.af=g
_.ap=h
_.aK=i
_.aN=null
_.cu$=j
_.a1$=k
_.bg$=l
_.dy=m
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=n
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
llw:function llw(){},
llV:function llV(){},
llx:function llx(){},
lly:function lly(d){this.a=d},
llM:function llM(d){this.a=d},
llD:function llD(){},
llE:function llE(){},
llF:function llF(d,e){this.a=d
this.b=e},
eUi:function eUi(){},
eUl:function eUl(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[399]
A=a.updateHolder(c[294],A)
A.blt.prototype={
aI(d){var x=this,w=null,v=d.q(y.n).w,u=new B.aw(w,y.F)
u.an(w,y.d)
u=new A.bzI(x.e,x.f,x.r,x.w,v,x.x,0,w,w,new B.b0(),u)
u.aH()
return u},
aW(d,e){var x=this
y.r.a(e)
e.soQ(x.e)
e.saQK(x.f)
e.sja(x.r)
e.sIZ(x.w)
e.aK=x.x
e.sc3(d.q(y.n).w)}}
A.a_j.prototype={}
A.bzI.prototype={
soQ(d){if(d===this.I)return
this.I=d
this.ae()},
saQK(d){if(d===this.X)return
this.X=d
this.ae()},
sja(d){if(d===this.V)return
this.V=d
this.ae()},
sIZ(d){if(d===this.af)return
this.af=d
this.ae()},
sc3(d){if(d===this.ap)return
this.ap=d
this.ae()},
ex(d){if(!(d.b instanceof A.a_j))d.b=new A.a_j(null,null,C.E)},
gaEz(){var x,w,v,u,t,s,r=this.fC(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.A)(r),++v){t=r[v]
s=C.as.dW(t.dy,1/0,t.gaD())
x+=s
w=Math.max(w,s)}q=this.af?w*u:x
return q+this.I*Math.max(0,u-1)},
gb0X(){return C.d.aV(this.fC(),0,new A.llw())},
b5(d){return C.d.aV(this.fC(),0,new A.llV())},
b_(d){return this.gaEz()},
aX(d){return this.aX5(d)},
aZ(d){return this.aX5(d)},
aX5(d){var x,w,v=this,u=v.fC()
if(u.length===0)return 0
if(v.gaEz()<=d)return C.d.aV(u,0,new A.llx())
x=C.d.aV(u,0,new A.lly(isFinite(d)?d:v.gb0X()))
w=u.length
return x+v.X*Math.max(0,w-1)},
ht(d){return this.wH(d)},
c4(d){return this.aX6(d,!0)},
bt(){this.fy=this.aX6(y.a.a(B.P.prototype.ga6.call(this)),!1)},
aX6(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.fC()
if(b1.length===0)return new B.D(B.ad(0,b2.a,b2.b),B.ad(0,b2.c,b2.d))
x=b2.b
w=a9.gaEz()
v=w>x+1e-10
u=new A.llM(b3)
t=a9.ap===C.C
s=!v
if(s){r=isFinite(x)?x:w
if(a9.af){q=b1.length
p=(r-a9.I*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.A)(b1),++m){l=b1[m]
if(n)k=B.du(b0,p)
else{j=C.as.dW(l.dy,1/0,l.gaD())
k=new B.C(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aJ(new B.D(r,C.d.aV(q,0,new A.llD())))
if(!b3){o=C.d.aV(q,0,new A.llE())
k=b1.length
h=a9.I
g=k-1
f=i.a
e=Math.max(0,f-(o+h*Math.max(0,g)))
if(n)d=new B.v(0,h)
else{switch(a9.V.a){case 0:o=new B.v(0,h)
break
case 1:o=new B.v(e,h)
break
case 2:o=new B.v(e/2,h)
break
case 3:o=k>1?new B.v(0,h+e/g):new B.v(0,h)
break
case 4:o=e/k
o=new B.v(o/2,h+o)
break
case 5:o=e/(k+1)
o=new B.v(o,h+o)
break
default:o=b0}d=o}a0=d.a
a1=d.b
for(o=D.a0(b1,0,y.g),n=J.R(o.a),o=o.b,k=new D.a1(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.v(o+a3,n.gF()):B.N(B.Y())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.q(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gb0X()
a6=B.du(b0,r)
for(q=B.aP(b1).m("dC<1>"),o=new B.dC(b1,q),o=new B.d0(o,o.gag(0),q.m("d0<cd.E>")),n=!b3,q=q.m("cd.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.q(0,a7)}a7+=a4.b+a9.X}i=b2.aJ(new B.D(r,a7-a9.X))}if(!b3&&a9.aN!==v){q=a9.aN
a9.aN=v
a8=a9.aK
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.de.V$.push(new A.llF(a8,v))}return i},
K(d,e){return this.hv(d,e)},
cG(d,e){return this.hR(d,e)}}
A.eUi.prototype={
aU(d){var x,w,v
this.dI(d)
x=this.a1$
for(w=y.o;x!=null;){x.aU(d)
v=x.b
v.toString
x=w.a(v).ac$}},
aB(){var x,w,v
this.dJ()
x=this.a1$
for(w=y.o;x!=null;){x.aB()
v=x.b
v.toString
x=w.a(v).ac$}}}
A.eUl.prototype={}
var z=a.updateTypes(["p(p)"])
A.llw.prototype={
$2(d,e){return Math.max(d,e.Z(C.as,1/0,e.gaD()))},
$S:30}
A.llV.prototype={
$2(d,e){return Math.max(d,e.Z(C.aR,1/0,e.gb3()))},
$S:30}
A.llx.prototype={
$2(d,e){return Math.max(d,e.Z(C.b3,1/0,e.gbc()))},
$S:30}
A.lly.prototype={
$2(d,e){return d+e.Z(C.b3,this.a,e.gbc())},
$S:30}
A.llM.prototype={
$2(d,e){var x
if(this.a)x=d.Z(C.aA,e,d.gc_())
else{d.bm(e,!0)
x=d.gH()}return x},
$S:50}
A.llD.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:169}
A.llE.prototype={
$2(d,e){return d+e.a},
$S:169}
A.llF.prototype={
$1(d){return this.a.$1(this.b)},
$S:4};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.bzI.prototype,"gb3","b5",0)
x(w,"gaD","b_",0)
x(w,"gbf","aX",0)
x(w,"gbc","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.blt,B.dr)
v(A.a_j,B.dQ)
v(A.eUi,B.H)
v(A.eUl,A.eUi)
v(A.bzI,A.eUl)
u(B.dR,[A.llw,A.llV,A.llx,A.lly,A.llM,A.llD,A.llE])
v(A.llF,B.d5)
x(A.eUi,B.az)
w(A.eUl,B.bg)})()
B.cv(b.typeUniverse,JSON.parse('{"blt":{"dr":[],"aQ":[],"b":[]},"a_j":{"dQ":["H"],"e4":[],"f9":["H"],"eM":[]},"bzI":{"bg":["H","a_j"],"H":[],"az":["H","a_j"],"P":[],"aR":[],"az.1":"a_j","bg.1":"a_j","bg.0":"H","az.0":"H"}}'))
var y={a:B.M("C"),d:B.M("cC"),n:B.M("ea"),A:B.M("o<D>"),F:B.M("aw<cC>"),g:B.M("H"),o:B.M("a_j"),r:B.M("bzI")}};
(a=>{a["n7HFbV5FeylUmBPgR0Tr9XxCJNM="]=a.current})($__dart_deferred_initializers__);