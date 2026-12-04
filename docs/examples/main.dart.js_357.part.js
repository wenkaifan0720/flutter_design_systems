((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,A,C,B={
vr(d,e,f,g,h,i){var x,w,v=null,u=A.a([d,h],y.u)
if(e!=null&&f!=null)for(x=[e,f],w=0;w<2;++w)u.push(new A.fK(!0,new A.a2(!0,new A.pI(!0,new A.CE(!1,x[w],v),v),v),v))
return new B.GP(i,g,u,v)},
llS(d){var x={}
x.a=!1
new B.eNS(x).$1(d)
return x.a},
llT(d){var x,w,v,u,t,s={},r=y.a.a(A.M.prototype.ga6.call(d)).b
if(!isFinite(r))return!1
s.a=!1
w=d.F
w.e.dN(new B.eNV(s))
if(s.a)return w.b.a.c.gWR()
s=w.e
s.toString
v=w.w
v.toString
u=w.x
t=A.db(null,w.z,1,w.as,s,C.a5,v,w.ax,u,C.nr)
t.cd()
x=t
try{s=x.b.c
return s>r+0.5}finally{x.l()}},
GP:function GP(d,e,f,g){var _=this
_.e=d
_.f=e
_.c=f
_.a=g},
d_b:function d_b(d,e,f){var _=this
_.p1=$
_.p2=d
_.c=_.b=_.a=_.CW=_.ay=null
_.d=$
_.e=e
_.r=_.f=null
_.w=f
_.z=_.y=null
_.Q=!1
_.as=!0
_.at=!1},
OI:function OI(d,e,f){this.dv$=d
this.ae$=e
this.a=f},
bjS:function bjS(d,e,f,g,h,i,j,k,l){var _=this
_.F=d
_.X=e
_.a5=f
_.ad=!0
_.qe$=g
_.co$=h
_.a3$=i
_.bA$=j
_.dy=k
_.b=_.fy=null
_.c=0
_.y=_.d=null
_.z=!0
_.Q=null
_.as=!1
_.at=null
_.ay=$
_.ch=l
_.CW=!1
_.cx=$
_.cy=!0
_.db=!1
_.dx=$},
eO2:function eO2(){},
eO0:function eO0(d){this.a=d},
eNZ:function eNZ(d){this.a=d},
eO_:function eO_(d){this.a=d},
eNY:function eNY(d){this.a=d},
eNT:function eNT(d,e){this.a=d
this.b=e},
eNU:function eNU(d){this.a=d},
eNW:function eNW(d){this.a=d},
eNX:function eNX(d){this.a=d},
eNS:function eNS(d){this.a=d},
eNV:function eNV(d){this.a=d},
eO1:function eO1(d){this.a=d},
bFp:function bFp(){},
d7o:function d7o(){},
d7p:function d7p(){}},D
J=c[1]
A=c[0]
C=c[2]
B=a.updateHolder(c[162],B)
D=c[321]
B.GP.prototype={
jc(){return new B.d_b(A.no(y.b),this,C.f6)},
aI(d){var x=this.e,w=this.f
if(w==null)w=x
w=new B.bjS(x,w,d.q(y.o).w,!1,0,null,null,new A.bc(),A.aW())
w.aH()
return w},
aX(d,e){var x,w=this.e
e.snV(w)
x=this.f
e.sDB(x==null?w:x)
e.sbS(d.q(y.o).w)}}
B.d_b.prototype={}
B.OI.prototype={}
B.bjS.prototype={
snV(d){if(d===this.F)return
this.F=d
this.af()},
sDB(d){if(d===this.X)return
this.X=d
this.af()},
sbS(d){if(d===this.a5)return
this.a5=d
this.af()},
Hp(){this.R2()
this.dN(new B.eO2())},
f0(d){if(!(d.b instanceof B.OI))d.b=new B.OI(null,null,C.N)},
b5(d){var x=this.io()
return C.e.b2(A.fk(x,0,A.it(2,"count",y.e),A.aG(x).c).hQ(0),0,new B.eO0(d))},
b_(d){var x=this.io()
return C.e.b2(A.fk(x,0,A.it(2,"count",y.e),A.aG(x).c).hQ(0),0,new B.eNZ(d))+this.F},
aU(d){var x=this.io()
return C.e.b2(A.fk(x,0,A.it(2,"count",y.e),A.aG(x).c).hQ(0),0,new B.eO_(d))+this.X},
aZ(d){var x=this.io()
return C.e.b2(A.fk(x,0,A.it(2,"count",y.e),A.aG(x).c).hQ(0),0,new B.eNY(d))+this.X},
aHK(d){var x,w,v
if(!isFinite(d))return!1
x=(d-this.F)/2
w=this.io()
v=A.fk(w,2,null,A.aG(w).c).hQ(0)
if(v.length!==0)return C.e.cQ(v,new B.eNT(d,x))
w=this.io()
return C.e.cQ(A.fk(w,0,A.it(2,"count",y.e),A.aG(w).c).hQ(0),new B.eNU(x))},
ci(d){var x,w,v,u,t=this,s=t.io()
if(A.fk(s,2,null,A.aG(s).c).hQ(0).length!==0)return C.t
x=d.b
if(t.aHK(x)){w=A.dh(null,(x-t.F)/2)
s=t.io()
return d.aJ(new A.A(x,C.e.b2(A.fk(s,0,A.it(2,"count",y.e),A.aG(s).c).hQ(0),0,new B.eNW(w))))}v=isFinite(x)?x:t.b_(0)
u=A.dh(null,v)
s=t.io()
return d.aJ(new A.A(v,C.e.b2(A.fk(s,0,A.it(2,"count",y.e),A.aG(s).c).hQ(0),t.X,new B.eNX(u))))},
bG(){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j=this,i="RenderBox was not laid out: ",h=j.io(),g=A.fk(h,0,A.it(2,"count",y.e),A.aG(h).c).hQ(0)
h=y.a
x=h.a(A.M.prototype.ga6.call(j)).b
w=(x-j.F)/2
v=j.aHK(x)
j.ad=v
if(v){for(v=g.length,u=0,t=0;t<g.length;g.length===v||(0,A.K)(g),++t){s=g[t]
s.bB(A.dh(null,w),!0)
r=s.fy
if((r==null?A.O(A.bW(i+A.aS(s).H(0)+"#"+A.cN(s))):r).b>u)u=r.b}v=!C.e.ct(g,B.lN2())
j.ad=v
if(v){for(v=D.ad(g,0,y.g),r=J.a0(v.a),v=v.b,q=new D.ac(r,v),p=y.y;q.B();){o=q.c
o=o>=0?new A.B(v+o,r.gL()):A.O(A.a7())
s=o.b
n=s.fy
if((n==null?A.O(A.bW(i+A.aS(s).H(0)+"#"+A.cN(s))):n).b<u)s.bB(A.dh(u,w),!0)
m=o.a*(w+j.F)
o=s.b
o.toString
p.a(o)
o.a=new A.t(j.a5===C.I?x-m-w:m,0)}j.fy=h.a(A.M.prototype.ga6.call(j)).aJ(new A.A(x,u))
return}}l=isFinite(x)?x:j.b_(0)
for(v=D.ad(g,0,y.g),r=J.a0(v.a),v=v.b,q=new D.ac(r,v),p=y.y,k=0;q.B();){o=q.c
o=o>=0?new A.B(v+o,r.gL()):A.O(A.a7())
s=o.b
if(o.a>0)k+=j.X
s.bB(A.dh(null,l),!0)
o=s.b
o.toString
p.a(o).a=new A.t(0,k)
o=s.fy
k+=(o==null?A.O(A.bW(i+A.aS(s).H(0)+"#"+A.cN(s))):o).b}j.fy=h.a(A.M.prototype.ga6.call(j)).aJ(new A.A(l,k))},
da(d,e){var x,w,v,u,t
for(x=this.io(),x=A.fk(x,0,A.it(2,"count",y.e),A.aG(x).c).hQ(0),w=A.aG(x).k("d5<1>"),x=new A.d5(x,w),x=new A.cW(x,x.gag(0),w.k("cW<cg.E>")),v=y.y,w=w.k("cg.E");x.B();){u=x.d
if(u==null)u=w.a(u)
t=u.b
t.toString
if(d.jo(new B.eO1(u),v.a(t).a,e))return!0}return!1},
kg(d){var x=this.io()
return C.e.e0(A.fk(x,0,A.it(2,"count",y.e),A.aG(x).c).hQ(0),d)},
U(d,e){var x,w,v,u,t,s,r,q
for(x=this.io(),x=A.fk(x,0,A.it(2,"count",y.e),A.aG(x).c).hQ(0),w=x.length,v=y.y,u=e.a,t=e.b,s=0;s<x.length;x.length===w||(0,A.K)(x),++s){r=x[s]
q=r.b
q.toString
q=v.a(q).a
d.fJ(r,new A.t(q.a+u,q.b+t))}}}
B.bFp.prototype={
aR(d){var x,w,v
this.dR(d)
x=this.a3$
for(w=y.y;x!=null;){x.aR(d)
v=x.b
v.toString
x=w.a(v).ae$}},
az(){var x,w,v
this.dP()
x=this.a3$
for(w=y.y;x!=null;){x.az()
v=x.b
v.toString
x=w.a(v).ae$}}}
B.d7o.prototype={}
B.d7p.prototype={
aR(d){this.beR(d)
$.ii.ij$.a.D(0,this.gqx())},
az(){$.ii.ij$.a.av(0,this.gqx())
this.beS()}}
var z=a.updateTypes(["q(q)","z(M)"])
B.eO2.prototype={
$1(d){d.af()
d.dN(this)},
$S:30}
B.eO0.prototype={
$2(d,e){var x=this.a
return d>e.a8(C.b_,x,e.gbe())?d:e.a8(C.b_,x,e.gbe())},
$S:29}
B.eNZ.prototype={
$2(d,e){return d+e.a8(C.ap,this.a,e.gaG())},
$S:29}
B.eO_.prototype={
$2(d,e){return d+e.a8(C.bd,this.a,e.gbs())},
$S:29}
B.eNY.prototype={
$2(d,e){return d+e.a8(C.b9,this.a,e.gbj())},
$S:29}
B.eNT.prototype={
$1(d){d.bB(new A.E(0,this.a,0,1/0),!0)
return d.gJ().a<=this.b+0.5},
$S:201}
B.eNU.prototype={
$1(d){return d.a8(C.ap,1/0,d.gaG())<=this.a+0.5},
$S:201}
B.eNW.prototype={
$2(d,e){var x=e.a8(C.aJ,this.a,e.gcv()).b
return x>d?x:d},
$S:29}
B.eNX.prototype={
$2(d,e){return d+e.a8(C.aJ,this.a,e.gcv()).b},
$S:29}
B.eNS.prototype={
$1(d){var x=this.a
if(x.a)return
if(d instanceof A.rp&&B.llT(d)){x.a=!0
return}d.dN(this)},
$S:30}
B.eNV.prototype={
$1(d){var x=d instanceof D.r1
this.a.a=x
return!x},
$S:257}
B.eO1.prototype={
$2(d,e){return this.a.dr(d,e)},
$S:23};(function aliases(){var x=B.bFp.prototype
x.beR=x.aR
x.beS=x.az})();(function installTearOffs(){var x=a._static_1,w=a._instance_1u
x(B,"lN2","llS",1)
var v
w(v=B.bjS.prototype,"gbe","b5",0)
w(v,"gaG","b_",0)
w(v,"gbs","aU",0)
w(v,"gbj","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(B.GP,A.dr)
v(B.d_b,A.w1)
v(B.OI,A.dI)
v(B.bFp,A.D)
v(B.d7o,B.bFp)
v(B.d7p,B.d7o)
v(B.bjS,B.d7p)
u(A.cU,[B.eO2,B.eNT,B.eNU,B.eNS,B.eNV])
u(A.dq,[B.eO0,B.eNZ,B.eO_,B.eNY,B.eNW,B.eNX,B.eO1])
x(B.bFp,A.as)
w(B.d7o,A.bl)
x(B.d7p,A.Ep)})()
A.cl(b.typeUniverse,JSON.parse('{"GP":{"dr":[],"aZ":[],"b":[]},"OI":{"dI":["D"],"dR":[],"eX":["D"],"ev":[]},"d_b":{"eF":[],"eE":[],"c":[]},"bjS":{"bl":["D","OI"],"D":[],"as":["D","OI"],"M":[],"b1":[],"as.1":"OI","bl.1":"OI","bl.0":"D","as.0":"D"}}'))
var y={a:A.I("E"),o:A.I("dJ"),b:A.I("eE"),u:A.I("p<b>"),g:A.I("D"),y:A.I("OI"),e:A.I("x")}};
(a=>{a["kaW/gg3e3yG2aeGhFirkeq85+4U="]=a.current})($__dart_deferred_initializers__);