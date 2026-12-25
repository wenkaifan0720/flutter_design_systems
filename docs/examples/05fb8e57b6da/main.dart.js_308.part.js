((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
yU(d,e,f,g,h,i){return new A.blg(i,h,d,f,g,e,null)},
blg:function blg(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
a_g:function a_g(d,e,f){this.dC$=d
this.ac$=e
this.a=f},
bzt:function bzt(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.J=d
_.X=e
_.V=f
_.ag=g
_.aq=h
_.aK=i
_.aO=null
_.cv$=j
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
lkD:function lkD(){},
ll1:function ll1(){},
lkE:function lkE(){},
lkF:function lkF(d){this.a=d},
lkT:function lkT(d){this.a=d},
lkK:function lkK(){},
lkL:function lkL(){},
lkM:function lkM(d,e){this.a=d
this.b=e},
eTK:function eTK(){},
eTN:function eTN(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[396]
A=a.updateHolder(c[291],A)
A.blg.prototype={
aI(d){var x=this,w=null,v=d.q(y.n).w,u=new B.aw(w,y.F)
u.an(w,y.d)
u=new A.bzt(x.e,x.f,x.r,x.w,v,x.x,0,w,w,new B.b0(),u)
u.aH()
return u},
aW(d,e){var x=this
y.r.a(e)
e.spW(x.e)
e.saQF(x.f)
e.sja(x.r)
e.sIY(x.w)
e.aK=x.x
e.sc3(d.q(y.n).w)}}
A.a_g.prototype={}
A.bzt.prototype={
spW(d){if(d===this.J)return
this.J=d
this.ae()},
saQF(d){if(d===this.X)return
this.X=d
this.ae()},
sja(d){if(d===this.V)return
this.V=d
this.ae()},
sIY(d){if(d===this.ag)return
this.ag=d
this.ae()},
sc3(d){if(d===this.aq)return
this.aq=d
this.ae()},
ew(d){if(!(d.b instanceof A.a_g))d.b=new A.a_g(null,null,C.E)},
gaEx(){var x,w,v,u,t,s,r=this.fF(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.A)(r),++v){t=r[v]
s=C.as.dV(t.dy,1/0,t.gaE())
x+=s
w=Math.max(w,s)}q=this.ag?w*u:x
return q+this.J*Math.max(0,u-1)},
gb0P(){return C.d.aV(this.fF(),0,new A.lkD())},
b4(d){return C.d.aV(this.fF(),0,new A.ll1())},
b0(d){return this.gaEx()},
aX(d){return this.aX0(d)},
b_(d){return this.aX0(d)},
aX0(d){var x,w,v=this,u=v.fF()
if(u.length===0)return 0
if(v.gaEx()<=d)return C.d.aV(u,0,new A.lkE())
x=C.d.aV(u,0,new A.lkF(isFinite(d)?d:v.gb0P()))
w=u.length
return x+v.X*Math.max(0,w-1)},
hC(d){return this.wH(d)},
c4(d){return this.aX1(d,!0)},
bv(){this.fy=this.aX1(y.a.a(B.P.prototype.ga6.call(this)),!1)},
aX1(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.fF()
if(b1.length===0)return new B.D(B.ad(0,b2.a,b2.b),B.ad(0,b2.c,b2.d))
x=b2.b
w=a9.gaEx()
v=w>x+1e-10
u=new A.lkT(b3)
t=a9.aq===C.C
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ag){q=b1.length
p=(r-a9.J*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.A)(b1),++m){l=b1[m]
if(n)k=B.dt(b0,p)
else{j=C.as.dV(l.dy,1/0,l.gaE())
k=new B.C(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aJ(new B.D(r,C.d.aV(q,0,new A.lkK())))
if(!b3){o=C.d.aV(q,0,new A.lkL())
k=b1.length
h=a9.J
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
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gb0P()
a6=B.dt(b0,r)
for(q=B.aP(b1).m("dB<1>"),o=new B.dB(b1,q),o=new B.d_(o,o.gaf(0),q.m("d_<cb.E>")),n=!b3,q=q.m("cb.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.q(0,a7)}a7+=a4.b+a9.X}i=b2.aJ(new B.D(r,a7-a9.X))}if(!b3&&a9.aO!==v){q=a9.aO
a9.aO=v
a8=a9.aK
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.dd.V$.push(new A.lkM(a8,v))}return i},
K(d,e){return this.hu(d,e)},
cH(d,e){return this.hR(d,e)}}
A.eTK.prototype={
aU(d){var x,w,v
this.dJ(d)
x=this.a1$
for(w=y.o;x!=null;){x.aU(d)
v=x.b
v.toString
x=w.a(v).ac$}},
aB(){var x,w,v
this.dK()
x=this.a1$
for(w=y.o;x!=null;){x.aB()
v=x.b
v.toString
x=w.a(v).ac$}}}
A.eTN.prototype={}
var z=a.updateTypes(["p(p)"])
A.lkD.prototype={
$2(d,e){return Math.max(d,e.Z(C.as,1/0,e.gaE()))},
$S:30}
A.ll1.prototype={
$2(d,e){return Math.max(d,e.Z(C.aS,1/0,e.gb6()))},
$S:30}
A.lkE.prototype={
$2(d,e){return Math.max(d,e.Z(C.b5,1/0,e.gbd()))},
$S:30}
A.lkF.prototype={
$2(d,e){return d+e.Z(C.b5,this.a,e.gbd())},
$S:30}
A.lkT.prototype={
$2(d,e){var x
if(this.a)x=d.Z(C.aB,e,d.gc_())
else{d.bm(e,!0)
x=d.gH()}return x},
$S:51}
A.lkK.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:170}
A.lkL.prototype={
$2(d,e){return d+e.a},
$S:170}
A.lkM.prototype={
$1(d){return this.a.$1(this.b)},
$S:4};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.bzt.prototype,"gb6","b4",0)
x(w,"gaE","b0",0)
x(w,"gbf","aX",0)
x(w,"gbd","b_",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.blg,B.dr)
v(A.a_g,B.dO)
v(A.eTK,B.H)
v(A.eTN,A.eTK)
v(A.bzt,A.eTN)
u(B.dR,[A.lkD,A.ll1,A.lkE,A.lkF,A.lkT,A.lkK,A.lkL])
v(A.lkM,B.d7)
x(A.eTK,B.az)
w(A.eTN,B.bh)})()
B.cv(b.typeUniverse,JSON.parse('{"blg":{"dr":[],"aQ":[],"b":[]},"a_g":{"dO":["H"],"e5":[],"f7":["H"],"eL":[]},"bzt":{"bh":["H","a_g"],"H":[],"az":["H","a_g"],"P":[],"aR":[],"az.1":"a_g","bh.1":"a_g","bh.0":"H","az.0":"H"}}'))
var y={a:B.M("C"),d:B.M("cG"),n:B.M("eb"),A:B.M("o<D>"),F:B.M("aw<cG>"),g:B.M("H"),o:B.M("a_g"),r:B.M("bzt")}};
(a=>{a["8XiEYZcysOtyMt/P4NluxP8xGXg="]=a.current})($__dart_deferred_initializers__);