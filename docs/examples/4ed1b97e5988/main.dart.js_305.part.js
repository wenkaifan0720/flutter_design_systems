((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
yH(d,e,f,g,h,i){return new A.bkC(i,h,d,f,g,e,null)},
bkC:function bkC(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
ZM:function ZM(d,e,f){this.dE$=d
this.ad$=e
this.a=f},
byx:function byx(d,e,f,g,h,i,j,k,l,m,n){var _=this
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
lcg:function lcg(){},
lcF:function lcF(){},
lch:function lch(){},
lci:function lci(d){this.a=d},
lcw:function lcw(d){this.a=d},
lcn:function lcn(){},
lco:function lco(){},
lcp:function lcp(d,e){this.a=d
this.b=e},
eQo:function eQo(){},
eQr:function eQr(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[391]
A=a.updateHolder(c[287],A)
A.bkC.prototype={
aI(d){var x=this,w=null,v=d.q(y.n).w,u=new B.aw(w,y.F)
u.ao(w,y.d)
u=new A.byx(x.e,x.f,x.r,x.w,v,x.x,0,w,w,new B.b3(),u)
u.aH()
return u},
aZ(d,e){var x=this
y.r.a(e)
e.spJ(x.e)
e.saOo(x.f)
e.sj8(x.r)
e.sIi(x.w)
e.aJ=x.x
e.sc2(d.q(y.n).w)}}
A.ZM.prototype={}
A.byx.prototype={
spJ(d){if(d===this.L)return
this.L=d
this.ae()},
saOo(d){if(d===this.Y)return
this.Y=d
this.ae()},
sj8(d){if(d===this.V)return
this.V=d
this.ae()},
sIi(d){if(d===this.ai)return
this.ai=d
this.ae()},
sc2(d){if(d===this.au)return
this.au=d
this.ae()},
eB(d){if(!(d.b instanceof A.ZM))d.b=new A.ZM(null,null,C.G)},
gaCm(){var x,w,v,u,t,s,r=this.fJ(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.A)(r),++v){t=r[v]
s=C.at.e1(t.dy,1/0,t.gaF())
x+=s
w=Math.max(w,s)}q=this.ai?w*u:x
return q+this.L*Math.max(0,u-1)},
gaZ5(){return C.d.aU(this.fJ(),0,new A.lcg())},
b4(d){return C.d.aU(this.fJ(),0,new A.lcF())},
b1(d){return this.gaCm()},
aV(d){return this.aUw(d)},
b0(d){return this.aUw(d)},
aUw(d){var x,w,v=this,u=v.fJ()
if(u.length===0)return 0
if(v.gaCm()<=d)return C.d.aU(u,0,new A.lch())
x=C.d.aU(u,0,new A.lci(isFinite(d)?d:v.gaZ5()))
w=u.length
return x+v.Y*Math.max(0,w-1)},
hM(d){return this.wf(d)},
c6(d){return this.aUx(d,!0)},
bx(){this.fy=this.aUx(y.a.a(B.P.prototype.ga6.call(this)),!1)},
aUx(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.fJ()
if(b1.length===0)return new B.D(B.ac(0,b2.a,b2.b),B.ac(0,b2.c,b2.d))
x=b2.b
w=a9.gaCm()
v=w>x+1e-10
u=new A.lcw(b3)
t=a9.au===C.B
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ai){q=b1.length
p=(r-a9.L*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.A)(b1),++m){l=b1[m]
if(n)k=B.dr(b0,p)
else{j=C.at.e1(l.dy,1/0,l.gaF())
k=new B.B(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aK(new B.D(r,C.d.aU(q,0,new A.lcn())))
if(!b3){o=C.d.aU(q,0,new A.lco())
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
for(o=D.a1(b1,0,y.g),n=J.S(o.a),o=o.b,k=new D.a2(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.v(o+a3,n.gF()):B.N(B.Z())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.q(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaZ5()
a6=B.dr(b0,r)
for(q=B.aO(b1).m("dx<1>"),o=new B.dx(b1,q),o=new B.d_(o,o.gaf(0),q.m("d_<cb.E>")),n=!b3,q=q.m("cb.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.q(0,a7)}a7+=a4.b+a9.Y}i=b2.aK(new B.D(r,a7-a9.Y))}if(!b3&&a9.aQ!==v){q=a9.aQ
a9.aQ=v
a8=a9.aJ
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.ds.V$.push(new A.lcp(a8,v))}return i},
K(d,e){return this.hy(d,e)},
cK(d,e){return this.i5(d,e)}}
A.eQo.prototype={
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
A.eQr.prototype={}
var z=a.updateTypes(["p(p)"])
A.lcg.prototype={
$2(d,e){return Math.max(d,e.Z(C.at,1/0,e.gaF()))},
$S:30}
A.lcF.prototype={
$2(d,e){return Math.max(d,e.Z(C.aU,1/0,e.gb6()))},
$S:30}
A.lch.prototype={
$2(d,e){return Math.max(d,e.Z(C.b8,1/0,e.gbd()))},
$S:30}
A.lci.prototype={
$2(d,e){return d+e.Z(C.b8,this.a,e.gbd())},
$S:30}
A.lcw.prototype={
$2(d,e){var x
if(this.a)x=d.Z(C.aE,e,d.gc3())
else{d.bm(e,!0)
x=d.gI()}return x},
$S:51}
A.lcn.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:188}
A.lco.prototype={
$2(d,e){return d+e.a},
$S:188}
A.lcp.prototype={
$1(d){return this.a.$1(this.b)},
$S:4};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.byx.prototype,"gb6","b4",0)
x(w,"gaF","b1",0)
x(w,"gbf","aV",0)
x(w,"gbd","b0",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bkC,B.dt)
v(A.ZM,B.dT)
v(A.eQo,B.H)
v(A.eQr,A.eQo)
v(A.byx,A.eQr)
u(B.dU,[A.lcg,A.lcF,A.lch,A.lci,A.lcw,A.lcn,A.lco])
v(A.lcp,B.d6)
x(A.eQo,B.aB)
w(A.eQr,B.bj)})()
B.cv(b.typeUniverse,JSON.parse('{"bkC":{"dt":[],"aR":[],"b":[]},"ZM":{"dT":["H"],"eb":[],"ff":["H"],"eQ":[]},"byx":{"bj":["H","ZM"],"H":[],"aB":["H","ZM"],"P":[],"aU":[],"aB.1":"ZM","bj.1":"ZM","bj.0":"H","aB.0":"H"}}'))
var y={a:B.M("B"),d:B.M("cG"),n:B.M("e8"),A:B.M("o<D>"),F:B.M("aw<cG>"),g:B.M("H"),o:B.M("ZM"),r:B.M("byx")}};
(a=>{a["d/+vCiUNx2NGZ971R/RJ81r7r4A="]=a.current})($__dart_deferred_initializers__);