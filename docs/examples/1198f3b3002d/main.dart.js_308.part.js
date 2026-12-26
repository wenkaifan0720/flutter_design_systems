((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
ze(d,e,f,g,h,i){return new A.bnf(i,h,d,f,g,e,null)},
bnf:function bnf(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
a_U:function a_U(d,e,f){this.dE$=d
this.ad$=e
this.a=f},
bBZ:function bBZ(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.I=d
_.X=e
_.V=f
_.ae=g
_.ao=h
_.aJ=i
_.aM=null
_.ct$=j
_.a2$=k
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
lrm:function lrm(){},
lrL:function lrL(){},
lrn:function lrn(){},
lro:function lro(d){this.a=d},
lrC:function lrC(d){this.a=d},
lrt:function lrt(){},
lru:function lru(){},
lrv:function lrv(d,e){this.a=d
this.b=e},
eWR:function eWR(){},
eWU:function eWU(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[405]
A=a.updateHolder(c[297],A)
A.bnf.prototype={
aI(d){var x=this,w=null,v=d.q(y.n).w,u=new B.au(w,y.F)
u.an(w,y.d)
u=new A.bBZ(x.e,x.f,x.r,x.w,v,x.x,0,w,w,new B.b0(),u)
u.aH()
return u},
aW(d,e){var x=this
y.r.a(e)
e.soV(x.e)
e.saSx(x.f)
e.sjb(x.r)
e.sJI(x.w)
e.aJ=x.x
e.sc3(d.q(y.n).w)}}
A.a_U.prototype={}
A.bBZ.prototype={
soV(d){if(d===this.I)return
this.I=d
this.ac()},
saSx(d){if(d===this.X)return
this.X=d
this.ac()},
sjb(d){if(d===this.V)return
this.V=d
this.ac()},
sJI(d){if(d===this.ae)return
this.ae=d
this.ac()},
sc3(d){if(d===this.ao)return
this.ao=d
this.ac()},
ez(d){if(!(d.b instanceof A.a_U))d.b=new A.a_U(null,null,C.F)},
gaGf(){var x,w,v,u,t,s,r=this.fI(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.A)(r),++v){t=r[v]
s=C.ar.dV(t.dy,1/0,t.gaD())
x+=s
w=Math.max(w,s)}q=this.ae?w*u:x
return q+this.I*Math.max(0,u-1)},
gb2M(){return C.d.aU(this.fI(),0,new A.lrm())},
b5(d){return C.d.aU(this.fI(),0,new A.lrL())},
b_(d){return this.gaGf()},
aX(d){return this.aYU(d)},
aZ(d){return this.aYU(d)},
aYU(d){var x,w,v=this,u=v.fI()
if(u.length===0)return 0
if(v.gaGf()<=d)return C.d.aU(u,0,new A.lrn())
x=C.d.aU(u,0,new A.lro(isFinite(d)?d:v.gb2M()))
w=u.length
return x+v.X*Math.max(0,w-1)},
hs(d){return this.wR(d)},
c2(d){return this.aYV(d,!0)},
br(){this.fy=this.aYV(y.a.a(B.P.prototype.ga5.call(this)),!1)},
aYV(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.fI()
if(b1.length===0)return new B.D(B.ae(0,b2.a,b2.b),B.ae(0,b2.c,b2.d))
x=b2.b
w=a9.gaGf()
v=w>x+1e-10
u=new A.lrC(b3)
t=a9.ao===C.B
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ae){q=b1.length
p=(r-a9.I*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.A)(b1),++m){l=b1[m]
if(n)k=B.du(b0,p)
else{j=C.ar.dV(l.dy,1/0,l.gaD())
k=new B.B(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aK(new B.D(r,C.d.aU(q,0,new A.lrt())))
if(!b3){o=C.d.aU(q,0,new A.lru())
k=b1.length
h=a9.I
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
for(o=D.a1(b1,0,y.g),n=J.Q(o.a),o=o.b,k=new D.a3(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.v(o+a3,n.gF()):B.O(B.Y())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.q(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gb2M()
a6=B.du(b0,r)
for(q=B.aP(b1).m("dF<1>"),o=new B.dF(b1,q),o=new B.d3(o,o.gaf(0),q.m("d3<ca.E>")),n=!b3,q=q.m("ca.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.q(0,a7)}a7+=a4.b+a9.X}i=b2.aK(new B.D(r,a7-a9.X))}if(!b3&&a9.aM!==v){q=a9.aM
a9.aM=v
a8=a9.aJ
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.dg.V$.push(new A.lrv(a8,v))}return i},
K(d,e){return this.ht(d,e)},
cF(d,e){return this.hO(d,e)}}
A.eWR.prototype={
aT(d){var x,w,v
this.dK(d)
x=this.a2$
for(w=y.o;x!=null;){x.aT(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aB(){var x,w,v
this.dL()
x=this.a2$
for(w=y.o;x!=null;){x.aB()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.eWU.prototype={}
var z=a.updateTypes(["p(p)"])
A.lrm.prototype={
$2(d,e){return Math.max(d,e.Z(C.ar,1/0,e.gaD()))},
$S:30}
A.lrL.prototype={
$2(d,e){return Math.max(d,e.Z(C.aR,1/0,e.gb4()))},
$S:30}
A.lrn.prototype={
$2(d,e){return Math.max(d,e.Z(C.b3,1/0,e.gbc()))},
$S:30}
A.lro.prototype={
$2(d,e){return d+e.Z(C.b3,this.a,e.gbc())},
$S:30}
A.lrC.prototype={
$2(d,e){var x
if(this.a)x=d.Z(C.aA,e,d.gbU())
else{d.bl(e,!0)
x=d.gH()}return x},
$S:50}
A.lrt.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:173}
A.lru.prototype={
$2(d,e){return d+e.a},
$S:173}
A.lrv.prototype={
$1(d){return this.a.$1(this.b)},
$S:4};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.bBZ.prototype,"gb4","b5",0)
x(w,"gaD","b_",0)
x(w,"gbf","aX",0)
x(w,"gbc","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bnf,B.dp)
v(A.a_U,B.dS)
v(A.eWR,B.H)
v(A.eWU,A.eWR)
v(A.bBZ,A.eWU)
u(B.dQ,[A.lrm,A.lrL,A.lrn,A.lro,A.lrC,A.lrt,A.lru])
v(A.lrv,B.d6)
x(A.eWR,B.ax)
w(A.eWU,B.bg)})()
B.cs(b.typeUniverse,JSON.parse('{"bnf":{"dp":[],"aQ":[],"b":[]},"a_U":{"dS":["H"],"e1":[],"fb":["H"],"eN":[]},"bBZ":{"bg":["H","a_U"],"H":[],"ax":["H","a_U"],"P":[],"aR":[],"ax.1":"a_U","bg.1":"a_U","bg.0":"H","ax.0":"H"}}'))
var y={a:B.M("B"),d:B.M("cz"),n:B.M("ea"),A:B.M("o<D>"),F:B.M("au<cz>"),g:B.M("H"),o:B.M("a_U"),r:B.M("bBZ")}};
(a=>{a["mBw7nwQFsZvvnp/5OSeDGjq7GZc="]=a.current})($__dart_deferred_initializers__);