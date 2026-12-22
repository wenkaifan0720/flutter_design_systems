((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
yx(d,e,f,g,h,i){return new A.bja(i,h,d,f,g,e,null)},
bja:function bja(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
Z4:function Z4(d,e,f){this.dB$=d
this.ad$=e
this.a=f},
bx1:function bx1(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.M=d
_.Y=e
_.V=f
_.ai=g
_.ap=h
_.aI=i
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
l31:function l31(){},
l3q:function l3q(){},
l32:function l32(){},
l33:function l33(d){this.a=d},
l3h:function l3h(d){this.a=d},
l38:function l38(){},
l39:function l39(){},
l3a:function l3a(d,e){this.a=d
this.b=e},
eNj:function eNj(){},
eNm:function eNm(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[384]
A=a.updateHolder(c[281],A)
A.bja.prototype={
aL(d){var x=this,w=null,v=d.q(y.n).w,u=new B.az(w,y.F)
u.au(w,y.d)
u=new A.bx1(x.e,x.f,x.r,x.w,v,x.x,0,w,w,new B.bc(),u)
u.aK()
return u},
aY(d,e){var x=this
y.r.a(e)
e.spl(x.e)
e.saN_(x.f)
e.sj8(x.r)
e.sI4(x.w)
e.aI=x.x
e.sc1(d.q(y.n).w)}}
A.Z4.prototype={}
A.bx1.prototype={
spl(d){if(d===this.M)return
this.M=d
this.ae()},
saN_(d){if(d===this.Y)return
this.Y=d
this.ae()},
sj8(d){if(d===this.V)return
this.V=d
this.ae()},
sI4(d){if(d===this.ai)return
this.ai=d
this.ae()},
sc1(d){if(d===this.ap)return
this.ap=d
this.ae()},
eB(d){if(!(d.b instanceof A.Z4))d.b=new A.Z4(null,null,C.G)},
gaB4(){var x,w,v,u,t,s,r=this.h1(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.A)(r),++v){t=r[v]
s=C.at.e1(t.dy,1/0,t.gaF())
x+=s
w=Math.max(w,s)}q=this.ai?w*u:x
return q+this.M*Math.max(0,u-1)},
gaXr(){return C.d.aT(this.h1(),0,new A.l31())},
b6(d){return C.d.aT(this.h1(),0,new A.l3q())},
b0(d){return this.gaB4()},
aV(d){return this.aSY(d)},
b_(d){return this.aSY(d)},
aSY(d){var x,w,v=this,u=v.h1()
if(u.length===0)return 0
if(v.gaB4()<=d)return C.d.aT(u,0,new A.l32())
x=C.d.aT(u,0,new A.l33(isFinite(d)?d:v.gaXr()))
w=u.length
return x+v.Y*Math.max(0,w-1)},
i3(d){return this.w_(d)},
ca(d){return this.aSZ(d,!0)},
bA(){this.fy=this.aSZ(y.a.a(B.Q.prototype.ga6.call(this)),!1)},
aSZ(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.h1()
if(b1.length===0)return new B.E(B.ad(0,b2.a,b2.b),B.ad(0,b2.c,b2.d))
x=b2.b
w=a9.gaB4()
v=w>x+1e-10
u=new A.l3h(b3)
t=a9.ap===C.C
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ai){q=b1.length
p=(r-a9.M*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.A)(b1),++m){l=b1[m]
if(n)k=B.dr(b0,p)
else{j=C.at.e1(l.dy,1/0,l.gaF())
k=new B.B(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aJ(new B.E(r,C.d.aT(q,0,new A.l38())))
if(!b3){o=C.d.aT(q,0,new A.l39())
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
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaXr()
a6=B.dr(b0,r)
for(q=B.aO(b1).m("dy<1>"),o=new B.dy(b1,q),o=new B.d7(o,o.gah(0),q.m("d7<cl.E>")),n=!b3,q=q.m("cl.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.p(0,a7)}a7+=a4.b+a9.Y}i=b2.aJ(new B.E(r,a7-a9.Y))}if(!b3&&a9.aQ!==v){q=a9.aQ
a9.aQ=v
a8=a9.aI
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.dA.V$.push(new A.l3a(a8,v))}return i},
J(d,e){return this.ht(d,e)},
cP(d,e){return this.hX(d,e)}}
A.eNj.prototype={
aZ(d){var x,w,v
this.dP(d)
x=this.a2$
for(w=y.o;x!=null;){x.aZ(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aC(){var x,w,v
this.dQ()
x=this.a2$
for(w=y.o;x!=null;){x.aC()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.eNm.prototype={}
var z=a.updateTypes(["q(q)"])
A.l31.prototype={
$2(d,e){return Math.max(d,e.a_(C.at,1/0,e.gaF()))},
$S:29}
A.l3q.prototype={
$2(d,e){return Math.max(d,e.a_(C.aV,1/0,e.gb5()))},
$S:29}
A.l32.prototype={
$2(d,e){return Math.max(d,e.a_(C.ba,1/0,e.gbe()))},
$S:29}
A.l33.prototype={
$2(d,e){return d+e.a_(C.ba,this.a,e.gbe())},
$S:29}
A.l3h.prototype={
$2(d,e){var x
if(this.a)x=d.a_(C.aE,e,d.gc3())
else{d.bl(e,!0)
x=d.gK()}return x},
$S:50}
A.l38.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:183}
A.l39.prototype={
$2(d,e){return d+e.a},
$S:183}
A.l3a.prototype={
$1(d){return this.a.$1(this.b)},
$S:4};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.bx1.prototype,"gb5","b6",0)
x(w,"gaF","b0",0)
x(w,"gbg","aV",0)
x(w,"gbe","b_",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bja,B.ds)
v(A.Z4,B.dR)
v(A.eNj,B.I)
v(A.eNm,A.eNj)
v(A.bx1,A.eNm)
u(B.dY,[A.l31,A.l3q,A.l32,A.l33,A.l3h,A.l38,A.l39])
v(A.l3a,B.d6)
x(A.eNj,B.aA)
w(A.eNm,B.bk)})()
B.cA(b.typeUniverse,JSON.parse('{"bja":{"ds":[],"aS":[],"b":[]},"Z4":{"dR":["I"],"ed":[],"fc":["I"],"eO":[]},"bx1":{"bk":["I","Z4"],"I":[],"aA":["I","Z4"],"Q":[],"aX":[],"aA.1":"Z4","bk.1":"Z4","bk.0":"I","aA.0":"I"}}'))
var y={a:B.M("B"),d:B.M("cL"),n:B.M("e8"),A:B.M("o<E>"),F:B.M("az<cL>"),g:B.M("I"),o:B.M("Z4"),r:B.M("bx1")}};
(a=>{a["XgmZx+Wi73cfNGaCcD5ZnbPZQWo="]=a.current})($__dart_deferred_initializers__);