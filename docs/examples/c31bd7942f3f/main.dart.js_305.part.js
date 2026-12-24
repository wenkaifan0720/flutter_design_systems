((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
yH(d,e,f,g,h,i){return new A.bky(i,h,d,f,g,e,null)},
bky:function bky(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
ZF:function ZF(d,e,f){this.dD$=d
this.ad$=e
this.a=f},
bys:function bys(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.L=d
_.Y=e
_.V=f
_.ai=g
_.au=h
_.aJ=i
_.aQ=null
_.ct$=j
_.a3$=k
_.bh$=l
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
lb7:function lb7(){},
lbw:function lbw(){},
lb8:function lb8(){},
lb9:function lb9(d){this.a=d},
lbn:function lbn(d){this.a=d},
lbe:function lbe(){},
lbf:function lbf(){},
lbg:function lbg(d,e){this.a=d
this.b=e},
ePV:function ePV(){},
ePY:function ePY(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[391]
A=a.updateHolder(c[287],A)
A.bky.prototype={
aI(d){var x=this,w=null,v=d.q(y.n).w,u=new B.ax(w,y.F)
u.aq(w,y.d)
u=new A.bys(x.e,x.f,x.r,x.w,v,x.x,0,w,w,new B.b4(),u)
u.aH()
return u},
aZ(d,e){var x=this
y.r.a(e)
e.spI(x.e)
e.saNT(x.f)
e.sj8(x.r)
e.sIi(x.w)
e.aJ=x.x
e.sc1(d.q(y.n).w)}}
A.ZF.prototype={}
A.bys.prototype={
spI(d){if(d===this.L)return
this.L=d
this.ae()},
saNT(d){if(d===this.Y)return
this.Y=d
this.ae()},
sj8(d){if(d===this.V)return
this.V=d
this.ae()},
sIi(d){if(d===this.ai)return
this.ai=d
this.ae()},
sc1(d){if(d===this.au)return
this.au=d
this.ae()},
eB(d){if(!(d.b instanceof A.ZF))d.b=new A.ZF(null,null,C.H)},
gaBW(){var x,w,v,u,t,s,r=this.fJ(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.A)(r),++v){t=r[v]
s=C.at.e1(t.dy,1/0,t.gaF())
x+=s
w=Math.max(w,s)}q=this.ai?w*u:x
return q+this.L*Math.max(0,u-1)},
gaYw(){return C.d.aT(this.fJ(),0,new A.lb7())},
b4(d){return C.d.aT(this.fJ(),0,new A.lbw())},
b0(d){return this.gaBW()},
aU(d){return this.aU0(d)},
b_(d){return this.aU0(d)},
aU0(d){var x,w,v=this,u=v.fJ()
if(u.length===0)return 0
if(v.gaBW()<=d)return C.d.aT(u,0,new A.lb8())
x=C.d.aT(u,0,new A.lb9(isFinite(d)?d:v.gaYw()))
w=u.length
return x+v.Y*Math.max(0,w-1)},
hM(d){return this.wg(d)},
c5(d){return this.aU1(d,!0)},
bw(){this.fy=this.aU1(y.a.a(B.P.prototype.ga6.call(this)),!1)},
aU1(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.fJ()
if(b1.length===0)return new B.E(B.ac(0,b2.a,b2.b),B.ac(0,b2.c,b2.d))
x=b2.b
w=a9.gaBW()
v=w>x+1e-10
u=new A.lbn(b3)
t=a9.au===C.B
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ai){q=b1.length
p=(r-a9.L*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.A)(b1),++m){l=b1[m]
if(n)k=B.dr(b0,p)
else{j=C.at.e1(l.dy,1/0,l.gaF())
k=new B.B(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aK(new B.E(r,C.d.aT(q,0,new A.lbe())))
if(!b3){o=C.d.aT(q,0,new A.lbf())
k=b1.length
h=a9.L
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
for(o=D.a1(b1,0,y.g),n=J.T(o.a),o=o.b,k=new D.a2(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.v(o+a3,n.gF()):B.N(B.Z())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.p(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaYw()
a6=B.dr(b0,r)
for(q=B.aO(b1).m("dx<1>"),o=new B.dx(b1,q),o=new B.d0(o,o.gaf(0),q.m("d0<cc.E>")),n=!b3,q=q.m("cc.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.p(0,a7)}a7+=a4.b+a9.Y}i=b2.aK(new B.E(r,a7-a9.Y))}if(!b3&&a9.aQ!==v){q=a9.aQ
a9.aQ=v
a8=a9.aJ
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.du.V$.push(new A.lbg(a8,v))}return i},
K(d,e){return this.hx(d,e)},
cH(d,e){return this.i5(d,e)}}
A.ePV.prototype={
aY(d){var x,w,v
this.dN(d)
x=this.a3$
for(w=y.o;x!=null;){x.aY(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aC(){var x,w,v
this.dO()
x=this.a3$
for(w=y.o;x!=null;){x.aC()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.ePY.prototype={}
var z=a.updateTypes(["q(q)"])
A.lb7.prototype={
$2(d,e){return Math.max(d,e.Z(C.at,1/0,e.gaF()))},
$S:30}
A.lbw.prototype={
$2(d,e){return Math.max(d,e.Z(C.aU,1/0,e.gb6()))},
$S:30}
A.lb8.prototype={
$2(d,e){return Math.max(d,e.Z(C.b8,1/0,e.gbc()))},
$S:30}
A.lb9.prototype={
$2(d,e){return d+e.Z(C.b8,this.a,e.gbc())},
$S:30}
A.lbn.prototype={
$2(d,e){var x
if(this.a)x=d.Z(C.aE,e,d.gc2())
else{d.bn(e,!0)
x=d.gI()}return x},
$S:51}
A.lbe.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:188}
A.lbf.prototype={
$2(d,e){return d+e.a},
$S:188}
A.lbg.prototype={
$1(d){return this.a.$1(this.b)},
$S:4};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.bys.prototype,"gb6","b4",0)
x(w,"gaF","b0",0)
x(w,"gbf","aU",0)
x(w,"gbc","b_",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bky,B.dt)
v(A.ZF,B.dT)
v(A.ePV,B.H)
v(A.ePY,A.ePV)
v(A.bys,A.ePY)
u(B.dU,[A.lb7,A.lbw,A.lb8,A.lb9,A.lbn,A.lbe,A.lbf])
v(A.lbg,B.d6)
x(A.ePV,B.aA)
w(A.ePY,B.bj)})()
B.cv(b.typeUniverse,JSON.parse('{"bky":{"dt":[],"aR":[],"b":[]},"ZF":{"dT":["H"],"ec":[],"ff":["H"],"eQ":[]},"bys":{"bj":["H","ZF"],"H":[],"aA":["H","ZF"],"P":[],"aU":[],"aA.1":"ZF","bj.1":"ZF","bj.0":"H","aA.0":"H"}}'))
var y={a:B.M("B"),d:B.M("cG"),n:B.M("e7"),A:B.M("o<E>"),F:B.M("ax<cG>"),g:B.M("H"),o:B.M("ZF"),r:B.M("bys")}};
(a=>{a["ZPs/JhXPDRauQvcxr0TESYdB8XE="]=a.current})($__dart_deferred_initializers__);