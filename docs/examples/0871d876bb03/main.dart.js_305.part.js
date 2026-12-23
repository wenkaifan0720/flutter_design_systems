((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
yG(d,e,f,g,h,i){return new A.bkn(i,h,d,f,g,e,null)},
bkn:function bkn(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
Zz:function Zz(d,e,f){this.dD$=d
this.ad$=e
this.a=f},
byk:function byk(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.M=d
_.Y=e
_.V=f
_.ai=g
_.au=h
_.aI=i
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
lat:function lat(){},
laS:function laS(){},
lau:function lau(){},
lav:function lav(d){this.a=d},
laJ:function laJ(d){this.a=d},
laA:function laA(){},
laB:function laB(){},
laC:function laC(d,e){this.a=d
this.b=e},
ePD:function ePD(){},
ePG:function ePG(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[389]
A=a.updateHolder(c[285],A)
A.bkn.prototype={
aJ(d){var x=this,w=null,v=d.q(y.n).w,u=new B.ax(w,y.F)
u.aq(w,y.d)
u=new A.byk(x.e,x.f,x.r,x.w,v,x.x,0,w,w,new B.b4(),u)
u.aH()
return u},
aY(d,e){var x=this
y.r.a(e)
e.spI(x.e)
e.saNO(x.f)
e.sj8(x.r)
e.sIh(x.w)
e.aI=x.x
e.sc1(d.q(y.n).w)}}
A.Zz.prototype={}
A.byk.prototype={
spI(d){if(d===this.M)return
this.M=d
this.ae()},
saNO(d){if(d===this.Y)return
this.Y=d
this.ae()},
sj8(d){if(d===this.V)return
this.V=d
this.ae()},
sIh(d){if(d===this.ai)return
this.ai=d
this.ae()},
sc1(d){if(d===this.au)return
this.au=d
this.ae()},
eB(d){if(!(d.b instanceof A.Zz))d.b=new A.Zz(null,null,C.H)},
gaBN(){var x,w,v,u,t,s,r=this.fJ(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.A)(r),++v){t=r[v]
s=C.at.e1(t.dy,1/0,t.gaF())
x+=s
w=Math.max(w,s)}q=this.ai?w*u:x
return q+this.M*Math.max(0,u-1)},
gaYs(){return C.d.aT(this.fJ(),0,new A.lat())},
b5(d){return C.d.aT(this.fJ(),0,new A.laS())},
b0(d){return this.gaBN()},
aW(d){return this.aTX(d)},
b_(d){return this.aTX(d)},
aTX(d){var x,w,v=this,u=v.fJ()
if(u.length===0)return 0
if(v.gaBN()<=d)return C.d.aT(u,0,new A.lau())
x=C.d.aT(u,0,new A.lav(isFinite(d)?d:v.gaYs()))
w=u.length
return x+v.Y*Math.max(0,w-1)},
hR(d){return this.wd(d)},
c8(d){return this.aTY(d,!0)},
bw(){this.fy=this.aTY(y.a.a(B.Q.prototype.ga6.call(this)),!1)},
aTY(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.fJ()
if(b1.length===0)return new B.E(B.ad(0,b2.a,b2.b),B.ad(0,b2.c,b2.d))
x=b2.b
w=a9.gaBN()
v=w>x+1e-10
u=new A.laJ(b3)
t=a9.au===C.B
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ai){q=b1.length
p=(r-a9.M*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.A)(b1),++m){l=b1[m]
if(n)k=B.dr(b0,p)
else{j=C.at.e1(l.dy,1/0,l.gaF())
k=new B.B(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aK(new B.E(r,C.d.aT(q,0,new A.laA())))
if(!b3){o=C.d.aT(q,0,new A.laB())
k=b1.length
h=a9.M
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
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaYs()
a6=B.dr(b0,r)
for(q=B.aO(b1).m("dx<1>"),o=new B.dx(b1,q),o=new B.d0(o,o.gaf(0),q.m("d0<cc.E>")),n=!b3,q=q.m("cc.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.p(0,a7)}a7+=a4.b+a9.Y}i=b2.aK(new B.E(r,a7-a9.Y))}if(!b3&&a9.aQ!==v){q=a9.aQ
a9.aQ=v
a8=a9.aI
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.du.V$.push(new A.laC(a8,v))}return i},
K(d,e){return this.hx(d,e)},
cI(d,e){return this.i3(d,e)}}
A.ePD.prototype={
aZ(d){var x,w,v
this.dO(d)
x=this.a3$
for(w=y.o;x!=null;){x.aZ(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aC(){var x,w,v
this.dP()
x=this.a3$
for(w=y.o;x!=null;){x.aC()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.ePG.prototype={}
var z=a.updateTypes(["q(q)"])
A.lat.prototype={
$2(d,e){return Math.max(d,e.Z(C.at,1/0,e.gaF()))},
$S:30}
A.laS.prototype={
$2(d,e){return Math.max(d,e.Z(C.aU,1/0,e.gb6()))},
$S:30}
A.lau.prototype={
$2(d,e){return Math.max(d,e.Z(C.ba,1/0,e.gbd()))},
$S:30}
A.lav.prototype={
$2(d,e){return d+e.Z(C.ba,this.a,e.gbd())},
$S:30}
A.laJ.prototype={
$2(d,e){var x
if(this.a)x=d.Z(C.aE,e,d.gc3())
else{d.bn(e,!0)
x=d.gJ()}return x},
$S:50}
A.laA.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:188}
A.laB.prototype={
$2(d,e){return d+e.a},
$S:188}
A.laC.prototype={
$1(d){return this.a.$1(this.b)},
$S:4};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.byk.prototype,"gb6","b5",0)
x(w,"gaF","b0",0)
x(w,"gbf","aW",0)
x(w,"gbd","b_",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bkn,B.ds)
v(A.Zz,B.dT)
v(A.ePD,B.I)
v(A.ePG,A.ePD)
v(A.byk,A.ePG)
u(B.dX,[A.lat,A.laS,A.lau,A.lav,A.laJ,A.laA,A.laB])
v(A.laC,B.d7)
x(A.ePD,B.aA)
w(A.ePG,B.bj)})()
B.cw(b.typeUniverse,JSON.parse('{"bkn":{"ds":[],"aR":[],"b":[]},"Zz":{"dT":["I"],"ed":[],"fe":["I"],"eR":[]},"byk":{"bj":["I","Zz"],"I":[],"aA":["I","Zz"],"Q":[],"aU":[],"aA.1":"Zz","bj.1":"Zz","bj.0":"I","aA.0":"I"}}'))
var y={a:B.M("B"),d:B.M("cI"),n:B.M("e7"),A:B.M("o<E>"),F:B.M("ax<cI>"),g:B.M("I"),o:B.M("Zz"),r:B.M("byk")}};
(a=>{a["J/zkmpA8nbvgGqoulac9KF+mook="]=a.current})($__dart_deferred_initializers__);