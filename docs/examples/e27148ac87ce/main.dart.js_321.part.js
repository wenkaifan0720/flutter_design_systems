((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
xh(d,e,f,g,h,i){return new A.bVK(i,h,d,f,g,e,null)},
bVK:function bVK(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
a8t:function a8t(d,e,f){this.dZ$=d
this.ak$=e
this.a=f},
cd7:function cd7(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.O=d
_.a0=e
_.V=f
_.ai=g
_.az=h
_.aH=i
_.aM=null
_.cK$=j
_.a6$=k
_.bw$=l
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
oDb:function oDb(){},
oDA:function oDA(){},
oDc:function oDc(){},
oDd:function oDd(d){this.a=d},
oDr:function oDr(d){this.a=d},
oDi:function oDi(){},
oDj:function oDj(){},
oDk:function oDk(d,e){this.a=d
this.b=e},
hoV:function hoV(){},
hoY:function hoY(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[455]
A=a.updateHolder(c[359],A)
A.bVK.prototype={
aF(d){var x=this,w=null,v=d.t(y.n).w,u=new B.as(w,y.F)
u.am(w,y.d)
u=new A.cd7(x.e,x.f,x.r,x.w,v,x.x,0,w,w,new B.b4(),u)
u.aE()
return u},
aW(d,e){var x=this
y.r.a(e)
e.sqA(x.e)
e.sb46(x.f)
e.sjU(x.r)
e.sNv(x.w)
e.aH=x.x
e.scC(d.t(y.n).w)}}
A.a8t.prototype={}
A.cd7.prototype={
sqA(d){if(d===this.O)return
this.O=d
this.ah()},
sb46(d){if(d===this.a0)return
this.a0=d
this.ah()},
sjU(d){if(d===this.V)return
this.V=d
this.ah()},
sNv(d){if(d===this.ai)return
this.ai=d
this.ah()},
scC(d){if(d===this.az)return
this.az=d
this.ah()},
eL(d){if(!(d.b instanceof A.a8t))d.b=new A.a8t(null,null,C.L)},
gaR8(){var x,w,v,u,t,s,r=this.fL(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.D)(r),++v){t=r[v]
s=C.ay.e8(t.dy,1/0,t.gaI())
x+=s
w=Math.max(w,s)}q=this.ai?w*u:x
return q+this.O*Math.max(0,u-1)},
gbh5(){return C.d.b_(this.fL(),0,new A.oDb())},
bb(d){return C.d.b_(this.fL(),0,new A.oDA())},
b4(d){return this.gaR8()},
aU(d){return this.baU(d)},
aV(d){return this.baU(d)},
baU(d){var x,w,v=this,u=v.fL()
if(u.length===0)return 0
if(v.gaR8()<=d)return C.d.b_(u,0,new A.oDc())
x=C.d.b_(u,0,new A.oDd(isFinite(d)?d:v.gbh5()))
w=u.length
return x+v.a0*Math.max(0,w-1)},
fm(d){return this.vw(d)},
bZ(d){return this.baV(d,!0)},
bs(){this.fy=this.baV(y.a.a(B.U.prototype.ga4.call(this)),!1)},
baV(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.fL()
if(b1.length===0)return new B.F(B.aj(0,b2.a,b2.b),B.aj(0,b2.c,b2.d))
x=b2.b
w=a9.gaR8()
v=w>x+1e-10
u=new A.oDr(b3)
t=a9.az===C.E
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ai){q=b1.length
p=(r-a9.O*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.D)(b1),++m){l=b1[m]
if(n)k=B.dA(b0,p)
else{j=C.ay.e8(l.dy,1/0,l.gaI())
k=new B.A(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aL(new B.F(r,C.d.b_(q,0,new A.oDi())))
if(!b3){o=C.d.b_(q,0,new A.oDj())
k=b1.length
h=a9.O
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
for(o=D.Z(b1,0,y.g),n=J.T(o.a),o=o.b,k=new D.a_(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.v(o+a3,n.gF()):B.P(B.W())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.q(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gbh5()
a6=B.dA(b0,r)
for(q=B.aN(b1).n("dw<1>"),o=new B.dw(b1,q),o=new B.c5(o,o.gad(0),q.n("c5<c1.E>")),n=!b3,q=q.n("c1.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.q(0,a7)}a7+=a4.b+a9.a0}i=b2.aL(new B.F(r,a7-a9.a0))}if(!b3&&a9.aM!==v){q=a9.aM
a9.aM=v
a8=a9.aH
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.dy.V$.push(new A.oDk(a8,v))}return i},
I(d,e){return this.hF(d,e)},
ct(d,e){return this.hZ(d,e)}}
A.hoV.prototype={
aN(d){var x,w,v
this.dL(d)
x=this.a6$
for(w=y.o;x!=null;){x.aN(d)
v=x.b
v.toString
x=w.a(v).ak$}},
aB(){var x,w,v
this.dJ()
x=this.a6$
for(w=y.o;x!=null;){x.aB()
v=x.b
v.toString
x=w.a(v).ak$}}}
A.hoY.prototype={}
var z=a.updateTypes(["n(n)"])
A.oDb.prototype={
$2(d,e){return Math.max(d,e.a1(C.ay,1/0,e.gaI()))},
$S:33}
A.oDA.prototype={
$2(d,e){return Math.max(d,e.a1(C.aV,1/0,e.gb3()))},
$S:33}
A.oDc.prototype={
$2(d,e){return Math.max(d,e.a1(C.bc,1/0,e.gb9()))},
$S:33}
A.oDd.prototype={
$2(d,e){return d+e.a1(C.bc,this.a,e.gb9())},
$S:33}
A.oDr.prototype={
$2(d,e){var x
if(this.a)x=d.a1(C.aE,e,d.gbU())
else{d.bn(e,!0)
x=d.gH()}return x},
$S:45}
A.oDi.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:205}
A.oDj.prototype={
$2(d,e){return d+e.a},
$S:205}
A.oDk.prototype={
$1(d){return this.a.$1(this.b)},
$S:4};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.cd7.prototype,"gb3","bb",0)
x(w,"gaI","b4",0)
x(w,"gbj","aU",0)
x(w,"gb9","aV",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bVK,B.dG)
v(A.a8t,B.ef)
v(A.hoV,B.H)
v(A.hoY,A.hoV)
v(A.cd7,A.hoY)
u(B.e9,[A.oDb,A.oDA,A.oDc,A.oDd,A.oDr,A.oDi,A.oDj])
v(A.oDk,B.dp)
x(A.hoV,B.aF)
w(A.hoY,B.bu)})()
B.cB(b.typeUniverse,JSON.parse('{"bVK":{"dG":[],"aU":[],"b":[]},"a8t":{"ef":["H"],"eh":[],"fS":["H"],"fo":[]},"cd7":{"bu":["H","a8t"],"H":[],"aF":["H","a8t"],"U":[],"aX":[],"aF.1":"a8t","bu.1":"a8t","bu.0":"H","aF.0":"H"}}'))
var y={a:B.Q("A"),d:B.Q("cv"),n:B.Q("ez"),A:B.Q("o<F>"),F:B.Q("as<cv>"),g:B.Q("H"),o:B.Q("a8t"),r:B.Q("cd7")}};
(a=>{a["gs0BakVaeRfzXvrGxjzctYAo1zE="]=a.current})($__dart_deferred_initializers__);