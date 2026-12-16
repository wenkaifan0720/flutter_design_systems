((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
yI(d,e,f,g,h,i){return new A.b9x(i,h,d,f,g,e,null)},
b9x:function b9x(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
Ux:function Ux(d,e,f){this.dH$=d
this.ae$=e
this.a=f},
bmY:function bmY(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.M=d
_.Y=e
_.U=f
_.ah=g
_.am=h
_.aB=i
_.aI=null
_.cB$=j
_.a3$=k
_.bA$=l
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
k5p:function k5p(){},
k5O:function k5O(){},
k5q:function k5q(){},
k5r:function k5r(d){this.a=d},
k5F:function k5F(d){this.a=d},
k5w:function k5w(){},
k5x:function k5x(){},
k5y:function k5y(d,e){this.a=d
this.b=e},
erv:function erv(){},
ery:function ery(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[361]
A=a.updateHolder(c[266],A)
A.b9x.prototype={
aK(d){var x=this,w=new A.bmY(x.e,x.f,x.r,x.w,d.q(y.n).w,x.x,0,null,null,new B.bf(),B.aT())
w.aJ()
return w},
b_(d,e){var x=this
y.r.a(e)
e.so3(x.e)
e.saE3(x.f)
e.siL(x.r)
e.sFO(x.w)
e.aB=x.x
e.sbU(d.q(y.n).w)}}
A.Ux.prototype={}
A.bmY.prototype={
so3(d){if(d===this.M)return
this.M=d
this.ag()},
saE3(d){if(d===this.Y)return
this.Y=d
this.ag()},
siL(d){if(d===this.U)return
this.U=d
this.ag()},
sFO(d){if(d===this.ah)return
this.ah=d
this.ag()},
sbU(d){if(d===this.am)return
this.am=d
this.ag()},
eR(d){if(!(d.b instanceof A.Ux))d.b=new A.Ux(null,null,C.L)},
gat4(){var x,w,v,u,t,s,r=this.h2(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.H)(r),++v){t=r[v]
s=C.aw.dQ(t.dy,1/0,t.gaE())
x+=s
w=Math.max(w,s)}q=this.ah?w*u:x
return q+this.M*Math.max(0,u-1)},
gaNP(){return C.d.aM(this.h2(),0,new A.k5p())},
b1(d){return C.d.aM(this.h2(),0,new A.k5O())},
aU(d){return this.gat4()},
aT(d){return this.aJC(d)},
aZ(d){return this.aJC(d)},
aJC(d){var x,w,v=this,u=v.h2()
if(u.length===0)return 0
if(v.gat4()<=d)return C.d.aM(u,0,new A.k5q())
x=C.d.aM(u,0,new A.k5r(isFinite(d)?d:v.gaNP()))
w=u.length
return x+v.Y*Math.max(0,w-1)},
ia(d){return this.vb(d)},
ce(d){return this.aJD(d,!0)},
bB(){this.fy=this.aJD(y.a.a(B.P.prototype.ga6.call(this)),!1)},
aJD(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.h2()
if(b1.length===0)return new B.E(B.aa(0,b2.a,b2.b),B.aa(0,b2.c,b2.d))
x=b2.b
w=a9.gat4()
v=w>x+1e-10
u=new A.k5F(b3)
t=a9.am===C.D
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ah){q=b1.length
p=(r-a9.M*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.H)(b1),++m){l=b1[m]
if(n)k=B.dm(b0,p)
else{j=C.aw.dQ(l.dy,1/0,l.gaE())
k=new B.D(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aG(new B.E(r,C.d.aM(q,0,new A.k5w())))
if(!b3){o=C.d.aM(q,0,new A.k5x())
k=b1.length
h=a9.M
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
for(o=D.a_(b1,0,y.g),n=J.O(o.a),o=o.b,k=new D.a0(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.v(o+a3,n.gF()):B.M(B.Z())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.p(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaNP()
a6=B.dm(b0,r)
for(q=B.aM(b1).l("dt<1>"),o=new B.dt(b1,q),o=new B.df(o,o.gaf(0),q.l("df<cp.E>")),n=!b3,q=q.l("cp.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.p(0,a7)}a7+=a4.b+a9.Y}i=b2.aG(new B.E(r,a7-a9.Y))}if(!b3&&a9.aI!==v){q=a9.aI
a9.aI=v
a8=a9.aB
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.eG.U$.push(new A.k5y(a8,v))}return i},
J(d,e){return this.hN(d,e)},
cM(d,e){return this.i_(d,e)}}
A.erv.prototype={
aX(d){var x,w,v
this.dM(d)
x=this.a3$
for(w=y.o;x!=null;){x.aX(d)
v=x.b
v.toString
x=w.a(v).ae$}},
az(){var x,w,v
this.dN()
x=this.a3$
for(w=y.o;x!=null;){x.az()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.ery.prototype={}
var z=a.updateTypes(["r(r)"])
A.k5p.prototype={
$2(d,e){return Math.max(d,e.a1(C.aw,1/0,e.gaE()))},
$S:28}
A.k5O.prototype={
$2(d,e){return Math.max(d,e.a1(C.aZ,1/0,e.gb8()))},
$S:28}
A.k5q.prototype={
$2(d,e){return Math.max(d,e.a1(C.ba,1/0,e.gbb()))},
$S:28}
A.k5r.prototype={
$2(d,e){return d+e.a1(C.ba,this.a,e.gbb())},
$S:28}
A.k5F.prototype={
$2(d,e){var x
if(this.a)x=d.a1(C.aE,e,d.gc5())
else{d.bn(e,!0)
x=d.gL()}return x},
$S:54}
A.k5w.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:188}
A.k5x.prototype={
$2(d,e){return d+e.a},
$S:188}
A.k5y.prototype={
$1(d){return this.a.$1(this.b)},
$S:6};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.bmY.prototype,"gb8","b1",0)
x(w,"gaE","aU",0)
x(w,"gbe","aT",0)
x(w,"gbb","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.b9x,B.di)
v(A.Ux,B.dN)
v(A.erv,B.I)
v(A.ery,A.erv)
v(A.bmY,A.ery)
u(B.dV,[A.k5p,A.k5O,A.k5q,A.k5r,A.k5F,A.k5w,A.k5x])
v(A.k5y,B.d6)
x(A.erv,B.ay)
w(A.ery,B.bj)})()
B.cy(b.typeUniverse,JSON.parse('{"b9x":{"di":[],"aV":[],"b":[]},"Ux":{"dN":["I"],"e9":[],"fc":["I"],"eU":[]},"bmY":{"bj":["I","Ux"],"I":[],"ay":["I","Ux"],"P":[],"aY":[],"ay.1":"Ux","bj.1":"Ux","bj.0":"I","ay.0":"I"}}'))
var y={a:B.L("D"),n:B.L("e2"),A:B.L("o<E>"),g:B.L("I"),o:B.L("Ux"),r:B.L("bmY")}};
(a=>{a["xFDX6B76ftetrdd/6PVvV1hzFh0="]=a.current})($__dart_deferred_initializers__);