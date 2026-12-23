((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
yz(d,e,f,g,h,i){return new A.bjH(i,h,d,f,g,e,null)},
bjH:function bjH(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
Z8:function Z8(d,e,f){this.dB$=d
this.ad$=e
this.a=f},
bxA:function bxA(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.M=d
_.Y=e
_.V=f
_.ai=g
_.ap=h
_.aH=i
_.aQ=null
_.cr$=j
_.a2$=k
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
l3O:function l3O(){},
l4c:function l4c(){},
l3P:function l3P(){},
l3Q:function l3Q(d){this.a=d},
l43:function l43(d){this.a=d},
l3V:function l3V(){},
l3W:function l3W(){},
l3X:function l3X(d,e){this.a=d
this.b=e},
eNN:function eNN(){},
eNQ:function eNQ(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[389]
A=a.updateHolder(c[285],A)
A.bjH.prototype={
aL(d){var x=this,w=null,v=d.q(y.n).w,u=new B.ay(w,y.F)
u.ar(w,y.d)
u=new A.bxA(x.e,x.f,x.r,x.w,v,x.x,0,w,w,new B.b6(),u)
u.aK()
return u},
aY(d,e){var x=this
y.r.a(e)
e.spm(x.e)
e.saN6(x.f)
e.sj9(x.r)
e.sI5(x.w)
e.aH=x.x
e.sc0(d.q(y.n).w)}}
A.Z8.prototype={}
A.bxA.prototype={
spm(d){if(d===this.M)return
this.M=d
this.ae()},
saN6(d){if(d===this.Y)return
this.Y=d
this.ae()},
sj9(d){if(d===this.V)return
this.V=d
this.ae()},
sI5(d){if(d===this.ai)return
this.ai=d
this.ae()},
sc0(d){if(d===this.ap)return
this.ap=d
this.ae()},
eB(d){if(!(d.b instanceof A.Z8))d.b=new A.Z8(null,null,C.G)},
gaB9(){var x,w,v,u,t,s,r=this.fV(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.A)(r),++v){t=r[v]
s=C.at.e1(t.dy,1/0,t.gaD())
x+=s
w=Math.max(w,s)}q=this.ai?w*u:x
return q+this.M*Math.max(0,u-1)},
gaXA(){return C.d.aS(this.fV(),0,new A.l3O())},
b6(d){return C.d.aS(this.fV(),0,new A.l4c())},
b0(d){return this.gaB9()},
aU(d){return this.aT5(d)},
aZ(d){return this.aT5(d)},
aT5(d){var x,w,v=this,u=v.fV()
if(u.length===0)return 0
if(v.gaB9()<=d)return C.d.aS(u,0,new A.l3P())
x=C.d.aS(u,0,new A.l3Q(isFinite(d)?d:v.gaXA()))
w=u.length
return x+v.Y*Math.max(0,w-1)},
hR(d){return this.w2(d)},
c8(d){return this.aT6(d,!0)},
bx(){this.fy=this.aT6(y.a.a(B.P.prototype.ga6.call(this)),!1)},
aT6(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.fV()
if(b1.length===0)return new B.D(B.ad(0,b2.a,b2.b),B.ad(0,b2.c,b2.d))
x=b2.b
w=a9.gaB9()
v=w>x+1e-10
u=new A.l43(b3)
t=a9.ap===C.C
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ai){q=b1.length
p=(r-a9.M*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.A)(b1),++m){l=b1[m]
if(n)k=B.dr(b0,p)
else{j=C.at.e1(l.dy,1/0,l.gaD())
k=new B.B(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aI(new B.D(r,C.d.aS(q,0,new A.l3V())))
if(!b3){o=C.d.aS(q,0,new A.l3W())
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
for(o=D.a1(b1,0,y.g),n=J.S(o.a),o=o.b,k=new D.a2(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.v(o+a3,n.gF()):B.N(B.Z())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.p(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaXA()
a6=B.dr(b0,r)
for(q=B.aP(b1).m("dy<1>"),o=new B.dy(b1,q),o=new B.d7(o,o.gah(0),q.m("d7<cl.E>")),n=!b3,q=q.m("cl.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.p(0,a7)}a7+=a4.b+a9.Y}i=b2.aI(new B.D(r,a7-a9.Y))}if(!b3&&a9.aQ!==v){q=a9.aQ
a9.aQ=v
a8=a9.aH
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.dA.V$.push(new A.l3X(a8,v))}return i},
J(d,e){return this.hv(d,e)},
cJ(d,e){return this.hY(d,e)}}
A.eNN.prototype={
aX(d){var x,w,v
this.dO(d)
x=this.a2$
for(w=y.o;x!=null;){x.aX(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aC(){var x,w,v
this.dP()
x=this.a2$
for(w=y.o;x!=null;){x.aC()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.eNQ.prototype={}
var z=a.updateTypes(["q(q)"])
A.l3O.prototype={
$2(d,e){return Math.max(d,e.Z(C.at,1/0,e.gaD()))},
$S:29}
A.l4c.prototype={
$2(d,e){return Math.max(d,e.Z(C.aU,1/0,e.gb5()))},
$S:29}
A.l3P.prototype={
$2(d,e){return Math.max(d,e.Z(C.b9,1/0,e.gbc()))},
$S:29}
A.l3Q.prototype={
$2(d,e){return d+e.Z(C.b9,this.a,e.gbc())},
$S:29}
A.l43.prototype={
$2(d,e){var x
if(this.a)x=d.Z(C.aE,e,d.gc3())
else{d.bm(e,!0)
x=d.gK()}return x},
$S:50}
A.l3V.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:187}
A.l3W.prototype={
$2(d,e){return d+e.a},
$S:187}
A.l3X.prototype={
$1(d){return this.a.$1(this.b)},
$S:4};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.bxA.prototype,"gb5","b6",0)
x(w,"gaD","b0",0)
x(w,"gbf","aU",0)
x(w,"gbc","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bjH,B.ds)
v(A.Z8,B.dS)
v(A.eNN,B.I)
v(A.eNQ,A.eNN)
v(A.bxA,A.eNQ)
u(B.dX,[A.l3O,A.l4c,A.l3P,A.l3Q,A.l43,A.l3V,A.l3W])
v(A.l3X,B.d6)
x(A.eNN,B.aA)
w(A.eNQ,B.bk)})()
B.cw(b.typeUniverse,JSON.parse('{"bjH":{"ds":[],"aR":[],"b":[]},"Z8":{"dS":["I"],"ec":[],"fc":["I"],"eO":[]},"bxA":{"bk":["I","Z8"],"I":[],"aA":["I","Z8"],"P":[],"aU":[],"aA.1":"Z8","bk.1":"Z8","bk.0":"I","aA.0":"I"}}'))
var y={a:B.M("B"),d:B.M("cH"),n:B.M("e7"),A:B.M("o<D>"),F:B.M("ay<cH>"),g:B.M("I"),o:B.M("Z8"),r:B.M("bxA")}};
(a=>{a["o5uYg3apt+rQpPE+Q622W84ICtw="]=a.current})($__dart_deferred_initializers__);