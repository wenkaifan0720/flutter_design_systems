((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
yY(d,e,f,g,h,i){return new A.blE(i,h,d,f,g,e,null)},
blE:function blE(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
a_o:function a_o(d,e,f){this.dC$=d
this.ad$=e
this.a=f},
bzU:function bzU(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.I=d
_.X=e
_.U=f
_.af=g
_.ao=h
_.aK=i
_.aN=null
_.ct$=j
_.a1$=k
_.bf$=l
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
lms:function lms(){},
lmR:function lmR(){},
lmt:function lmt(){},
lmu:function lmu(d){this.a=d},
lmI:function lmI(d){this.a=d},
lmz:function lmz(){},
lmA:function lmA(){},
lmB:function lmB(d,e){this.a=d
this.b=e},
eUI:function eUI(){},
eUL:function eUL(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[399]
A=a.updateHolder(c[294],A)
A.blE.prototype={
aH(d){var x=this,w=null,v=d.q(y.n).w,u=new B.aw(w,y.F)
u.an(w,y.d)
u=new A.bzU(x.e,x.f,x.r,x.w,v,x.x,0,w,w,new B.b0(),u)
u.aG()
return u},
aW(d,e){var x=this
y.r.a(e)
e.soR(x.e)
e.saQW(x.f)
e.sjb(x.r)
e.sJ0(x.w)
e.aK=x.x
e.sc4(d.q(y.n).w)}}
A.a_o.prototype={}
A.bzU.prototype={
soR(d){if(d===this.I)return
this.I=d
this.ac()},
saQW(d){if(d===this.X)return
this.X=d
this.ac()},
sjb(d){if(d===this.U)return
this.U=d
this.ac()},
sJ0(d){if(d===this.af)return
this.af=d
this.ac()},
sc4(d){if(d===this.ao)return
this.ao=d
this.ac()},
ey(d){if(!(d.b instanceof A.a_o))d.b=new A.a_o(null,null,C.E)},
gaEL(){var x,w,v,u,t,s,r=this.fF(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.A)(r),++v){t=r[v]
s=C.as.dW(t.dy,1/0,t.gaD())
x+=s
w=Math.max(w,s)}q=this.af?w*u:x
return q+this.I*Math.max(0,u-1)},
gb18(){return C.d.aV(this.fF(),0,new A.lms())},
b5(d){return C.d.aV(this.fF(),0,new A.lmR())},
b_(d){return this.gaEL()},
aX(d){return this.aXi(d)},
aZ(d){return this.aXi(d)},
aXi(d){var x,w,v=this,u=v.fF()
if(u.length===0)return 0
if(v.gaEL()<=d)return C.d.aV(u,0,new A.lmt())
x=C.d.aV(u,0,new A.lmu(isFinite(d)?d:v.gb18()))
w=u.length
return x+v.X*Math.max(0,w-1)},
hu(d){return this.wI(d)},
c2(d){return this.aXj(d,!0)},
bs(){this.fy=this.aXj(y.a.a(B.P.prototype.ga5.call(this)),!1)},
aXj(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.fF()
if(b1.length===0)return new B.D(B.ad(0,b2.a,b2.b),B.ad(0,b2.c,b2.d))
x=b2.b
w=a9.gaEL()
v=w>x+1e-10
u=new A.lmI(b3)
t=a9.ao===C.C
s=!v
if(s){r=isFinite(x)?x:w
if(a9.af){q=b1.length
p=(r-a9.I*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.A)(b1),++m){l=b1[m]
if(n)k=B.dv(b0,p)
else{j=C.as.dW(l.dy,1/0,l.gaD())
k=new B.C(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aJ(new B.D(r,C.d.aV(q,0,new A.lmz())))
if(!b3){o=C.d.aV(q,0,new A.lmA())
k=b1.length
h=a9.I
g=k-1
f=i.a
e=Math.max(0,f-(o+h*Math.max(0,g)))
if(n)d=new B.v(0,h)
else{switch(a9.U.a){case 0:o=new B.v(0,h)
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
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gb18()
a6=B.dv(b0,r)
for(q=B.aP(b1).m("dD<1>"),o=new B.dD(b1,q),o=new B.d1(o,o.gag(0),q.m("d1<cb.E>")),n=!b3,q=q.m("cb.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.q(0,a7)}a7+=a4.b+a9.X}i=b2.aJ(new B.D(r,a7-a9.X))}if(!b3&&a9.aN!==v){q=a9.aN
a9.aN=v
a8=a9.aK
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.df.U$.push(new A.lmB(a8,v))}return i},
K(d,e){return this.hw(d,e)},
cG(d,e){return this.hT(d,e)}}
A.eUI.prototype={
aU(d){var x,w,v
this.dI(d)
x=this.a1$
for(w=y.o;x!=null;){x.aU(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aB(){var x,w,v
this.dJ()
x=this.a1$
for(w=y.o;x!=null;){x.aB()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.eUL.prototype={}
var z=a.updateTypes(["p(p)"])
A.lms.prototype={
$2(d,e){return Math.max(d,e.Z(C.as,1/0,e.gaD()))},
$S:30}
A.lmR.prototype={
$2(d,e){return Math.max(d,e.Z(C.aR,1/0,e.gb3()))},
$S:30}
A.lmt.prototype={
$2(d,e){return Math.max(d,e.Z(C.b3,1/0,e.gbc()))},
$S:30}
A.lmu.prototype={
$2(d,e){return d+e.Z(C.b3,this.a,e.gbc())},
$S:30}
A.lmI.prototype={
$2(d,e){var x
if(this.a)x=d.Z(C.aA,e,d.gbY())
else{d.bl(e,!0)
x=d.gH()}return x},
$S:50}
A.lmz.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:183}
A.lmA.prototype={
$2(d,e){return d+e.a},
$S:183}
A.lmB.prototype={
$1(d){return this.a.$1(this.b)},
$S:4};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.bzU.prototype,"gb3","b5",0)
x(w,"gaD","b_",0)
x(w,"gbe","aX",0)
x(w,"gbc","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.blE,B.ds)
v(A.a_o,B.dQ)
v(A.eUI,B.H)
v(A.eUL,A.eUI)
v(A.bzU,A.eUL)
u(B.dR,[A.lms,A.lmR,A.lmt,A.lmu,A.lmI,A.lmz,A.lmA])
v(A.lmB,B.d5)
x(A.eUI,B.az)
w(A.eUL,B.bg)})()
B.cv(b.typeUniverse,JSON.parse('{"blE":{"ds":[],"aQ":[],"b":[]},"a_o":{"dQ":["H"],"e4":[],"f7":["H"],"eM":[]},"bzU":{"bg":["H","a_o"],"H":[],"az":["H","a_o"],"P":[],"aR":[],"az.1":"a_o","bg.1":"a_o","bg.0":"H","az.0":"H"}}'))
var y={a:B.M("C"),d:B.M("cD"),n:B.M("ea"),A:B.M("o<D>"),F:B.M("aw<cD>"),g:B.M("H"),o:B.M("a_o"),r:B.M("bzU")}};
(a=>{a["eWsX9MeUbioEk79jkloIaFn/QJ0="]=a.current})($__dart_deferred_initializers__);