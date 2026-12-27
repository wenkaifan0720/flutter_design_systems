((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
we(d,e,f,g,h,i){return new A.bMT(i,h,d,f,g,e,null)},
bMT:function bMT(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
a6p:function a6p(d,e,f){this.dV$=d
this.ai$=e
this.a=f},
c3z:function c3z(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.N=d
_.a_=e
_.U=f
_.ag=g
_.aq=h
_.aD=i
_.aE=null
_.cG$=j
_.a4$=k
_.br$=l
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
nFj:function nFj(){},
nFI:function nFI(){},
nFk:function nFk(){},
nFl:function nFl(d){this.a=d},
nFz:function nFz(d){this.a=d},
nFq:function nFq(){},
nFr:function nFr(){},
nFs:function nFs(d,e){this.a=d
this.b=e},
fZd:function fZd(){},
fZg:function fZg(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[457]
A=a.updateHolder(c[358],A)
A.bMT.prototype={
aH(d){var x=this,w=null,v=d.t(y.n).w,u=new B.as(w,y.F)
u.am(w,y.d)
u=new A.c3z(x.e,x.f,x.r,x.w,v,x.x,0,w,w,new B.b0(),u)
u.aG()
return u},
aV(d,e){var x=this
y.r.a(e)
e.sq3(x.e)
e.sb0K(x.f)
e.sjI(x.r)
e.sMv(x.w)
e.aD=x.x
e.sct(d.t(y.n).w)}}
A.a6p.prototype={}
A.c3z.prototype={
sq3(d){if(d===this.N)return
this.N=d
this.ae()},
sb0K(d){if(d===this.a_)return
this.a_=d
this.ae()},
sjI(d){if(d===this.U)return
this.U=d
this.ae()},
sMv(d){if(d===this.ag)return
this.ag=d
this.ae()},
sct(d){if(d===this.aq)return
this.aq=d
this.ae()},
eF(d){if(!(d.b instanceof A.a6p))d.b=new A.a6p(null,null,C.J)},
gaOl(){var x,w,v,u,t,s,r=this.fT(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.z)(r),++v){t=r[v]
s=C.av.e3(t.dy,1/0,t.gaJ())
x+=s
w=Math.max(w,s)}q=this.ag?w*u:x
return q+this.N*Math.max(0,u-1)},
gbdo(){return C.d.aY(this.fT(),0,new A.nFj())},
b9(d){return C.d.aY(this.fT(),0,new A.nFI())},
b4(d){return this.gaOl()},
b1(d){return this.b7p(d)},
b2(d){return this.b7p(d)},
b7p(d){var x,w,v=this,u=v.fT()
if(u.length===0)return 0
if(v.gaOl()<=d)return C.d.aY(u,0,new A.nFk())
x=C.d.aY(u,0,new A.nFl(isFinite(d)?d:v.gbdo()))
w=u.length
return x+v.a_*Math.max(0,w-1)},
hd(d){return this.vs(d)},
c6(d){return this.b7q(d,!0)},
bs(){this.fy=this.b7q(y.a.a(B.T.prototype.ga6.call(this)),!1)},
b7q(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.fT()
if(b1.length===0)return new B.F(B.am(0,b2.a,b2.b),B.am(0,b2.c,b2.d))
x=b2.b
w=a9.gaOl()
v=w>x+1e-10
u=new A.nFz(b3)
t=a9.aq===C.G
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ag){q=b1.length
p=(r-a9.N*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.z)(b1),++m){l=b1[m]
if(n)k=B.dr(b0,p)
else{j=C.av.e3(l.dy,1/0,l.gaJ())
k=new B.C(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aL(new B.F(r,C.d.aY(q,0,new A.nFq())))
if(!b3){o=C.d.aY(q,0,new A.nFr())
k=b1.length
h=a9.N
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
for(o=D.a_(b1,0,y.g),n=J.S(o.a),o=o.b,k=new D.a0(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.v(o+a3,n.gF()):B.P(B.Y())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.p(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gbdo()
a6=B.dr(b0,r)
for(q=B.aL(b1).n("dn<1>"),o=new B.dn(b1,q),o=new B.cx(o,o.gab(0),q.n("cx<bR.E>")),n=!b3,q=q.n("bR.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.p(0,a7)}a7+=a4.b+a9.a_}i=b2.aL(new B.F(r,a7-a9.a_))}if(!b3&&a9.aE!==v){q=a9.aE
a9.aE=v
a8=a9.aD
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.dp.U$.push(new A.nFs(a8,v))}return i},
I(d,e){return this.hw(d,e)},
cF(d,e){return this.hX(d,e)}}
A.fZd.prototype={
aK(d){var x,w,v
this.dM(d)
x=this.a4$
for(w=y.o;x!=null;){x.aK(d)
v=x.b
v.toString
x=w.a(v).ai$}},
aA(){var x,w,v
this.dJ()
x=this.a4$
for(w=y.o;x!=null;){x.aA()
v=x.b
v.toString
x=w.a(v).ai$}}}
A.fZg.prototype={}
var z=a.updateTypes(["o(o)"])
A.nFj.prototype={
$2(d,e){return Math.max(d,e.a0(C.av,1/0,e.gaJ()))},
$S:34}
A.nFI.prototype={
$2(d,e){return Math.max(d,e.a0(C.aU,1/0,e.gb7()))},
$S:34}
A.nFk.prototype={
$2(d,e){return Math.max(d,e.a0(C.b6,1/0,e.gbf()))},
$S:34}
A.nFl.prototype={
$2(d,e){return d+e.a0(C.b6,this.a,e.gbf())},
$S:34}
A.nFz.prototype={
$2(d,e){var x
if(this.a)x=d.a0(C.aE,e,d.gc_())
else{d.bq(e,!0)
x=d.gH()}return x},
$S:43}
A.nFq.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:188}
A.nFr.prototype={
$2(d,e){return d+e.a},
$S:188}
A.nFs.prototype={
$1(d){return this.a.$1(this.b)},
$S:4};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.c3z.prototype,"gb7","b9",0)
x(w,"gaJ","b4",0)
x(w,"gbo","b1",0)
x(w,"gbf","b2",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bMT,B.dv)
v(A.a6p,B.e4)
v(A.fZd,B.G)
v(A.fZg,A.fZd)
v(A.c3z,A.fZg)
u(B.dV,[A.nFj,A.nFI,A.nFk,A.nFl,A.nFz,A.nFq,A.nFr])
v(A.nFs,B.db)
x(A.fZd,B.aC)
w(A.fZg,B.bk)})()
B.ci(b.typeUniverse,JSON.parse('{"bMT":{"dv":[],"aS":[],"b":[]},"a6p":{"e4":["G"],"e6":[],"fy":["G"],"f9":[]},"c3z":{"bk":["G","a6p"],"G":[],"aC":["G","a6p"],"T":[],"aV":[],"aC.1":"a6p","bk.1":"a6p","bk.0":"G","aC.0":"G"}}'))
var y={a:B.N("C"),d:B.N("cE"),n:B.N("eo"),A:B.N("n<F>"),F:B.N("as<cE>"),g:B.N("G"),o:B.N("a6p"),r:B.N("c3z")}};
(a=>{a["9U+09mkSNIjjocZHqSMIGGTL7+E="]=a.current})($__dart_deferred_initializers__);