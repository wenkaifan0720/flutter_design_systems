((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
yK(d,e,f,g,h,i){return new A.ba_(i,h,d,f,g,e,null)},
ba_:function ba_(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
UG:function UG(d,e,f){this.dm$=d
this.ad$=e
this.a=f},
bnr:function bnr(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.L=d
_.Y=e
_.U=f
_.ah=g
_.am=h
_.aC=i
_.aK=null
_.cq$=j
_.Z$=k
_.bb$=l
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
k6W:function k6W(){},
k7k:function k7k(){},
k6X:function k6X(){},
k6Y:function k6Y(d){this.a=d},
k7b:function k7b(d){this.a=d},
k72:function k72(){},
k73:function k73(){},
k74:function k74(d,e){this.a=d
this.b=e},
esy:function esy(){},
esB:function esB(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[362]
A=a.updateHolder(c[266],A)
A.ba_.prototype={
aJ(d){var x=this,w=new A.bnr(x.e,x.f,x.r,x.w,d.q(y.n).w,x.x,0,null,null,new B.bc(),B.aR())
w.aI()
return w},
b_(d,e){var x=this
y.r.a(e)
e.so7(x.e)
e.saEk(x.f)
e.siL(x.r)
e.sFK(x.w)
e.aC=x.x
e.sbU(d.q(y.n).w)}}
A.UG.prototype={}
A.bnr.prototype={
so7(d){if(d===this.L)return
this.L=d
this.af()},
saEk(d){if(d===this.Y)return
this.Y=d
this.af()},
siL(d){if(d===this.U)return
this.U=d
this.af()},
sFK(d){if(d===this.ah)return
this.ah=d
this.af()},
sbU(d){if(d===this.am)return
this.am=d
this.af()},
ex(d){if(!(d.b instanceof A.UG))d.b=new A.UG(null,null,C.J)},
gath(){var x,w,v,u,t,s,r=this.h3(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.H)(r),++v){t=r[v]
s=C.at.dQ(t.dy,1/0,t.gaB())
x+=s
w=Math.max(w,s)}q=this.ah?w*u:x
return q+this.L*Math.max(0,u-1)},
gaO8(){return C.d.aM(this.h3(),0,new A.k6W())},
b0(d){return C.d.aM(this.h3(),0,new A.k7k())},
aU(d){return this.gath()},
aP(d){return this.aJU(d)},
aW(d){return this.aJU(d)},
aJU(d){var x,w,v=this,u=v.h3()
if(u.length===0)return 0
if(v.gath()<=d)return C.d.aM(u,0,new A.k6X())
x=C.d.aM(u,0,new A.k6Y(isFinite(d)?d:v.gaO8()))
w=u.length
return x+v.Y*Math.max(0,w-1)},
hR(d){return this.vd(d)},
c9(d){return this.aJV(d,!0)},
bA(){this.fy=this.aJV(y.a.a(B.O.prototype.ga6.call(this)),!1)},
aJV(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.h3()
if(b1.length===0)return new B.E(B.aa(0,b2.a,b2.b),B.aa(0,b2.c,b2.d))
x=b2.b
w=a9.gath()
v=w>x+1e-10
u=new A.k7b(b3)
t=a9.am===C.D
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ah){q=b1.length
p=(r-a9.L*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.H)(b1),++m){l=b1[m]
if(n)k=B.dl(b0,p)
else{j=C.at.dQ(l.dy,1/0,l.gaB())
k=new B.C(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aF(new B.E(r,C.d.aM(q,0,new A.k72())))
if(!b3){o=C.d.aM(q,0,new A.k73())
k=b1.length
h=a9.L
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
for(o=D.a_(b1,0,y.g),n=J.P(o.a),o=o.b,k=new D.a0(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.v(o+a3,n.gF()):B.M(B.Y())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.p(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaO8()
a6=B.dl(b0,r)
for(q=B.aN(b1).l("dv<1>"),o=new B.dv(b1,q),o=new B.dh(o,o.gag(0),q.l("dh<cs.E>")),n=!b3,q=q.l("cs.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.p(0,a7)}a7+=a4.b+a9.Y}i=b2.aF(new B.E(r,a7-a9.Y))}if(!b3&&a9.aK!==v){q=a9.aK
a9.aK=v
a8=a9.aC
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.ez.U$.push(new A.k74(a8,v))}return i},
J(d,e){return this.hB(d,e)},
cM(d,e){return this.hH(d,e)}}
A.esy.prototype={
aS(d){var x,w,v
this.dI(d)
x=this.Z$
for(w=y.o;x!=null;){x.aS(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aw(){var x,w,v
this.dJ()
x=this.Z$
for(w=y.o;x!=null;){x.aw()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.esB.prototype={}
var z=a.updateTypes(["r(r)"])
A.k6W.prototype={
$2(d,e){return Math.max(d,e.a0(C.at,1/0,e.gaB()))},
$S:28}
A.k7k.prototype={
$2(d,e){return Math.max(d,e.a0(C.aU,1/0,e.gb2()))},
$S:28}
A.k6X.prototype={
$2(d,e){return Math.max(d,e.a0(C.ba,1/0,e.gba()))},
$S:28}
A.k6Y.prototype={
$2(d,e){return d+e.a0(C.ba,this.a,e.gba())},
$S:28}
A.k7b.prototype={
$2(d,e){var x
if(this.a)x=d.a0(C.aC,e,d.gc1())
else{d.bl(e,!0)
x=d.gM()}return x},
$S:45}
A.k72.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:184}
A.k73.prototype={
$2(d,e){return d+e.a},
$S:184}
A.k74.prototype={
$1(d){return this.a.$1(this.b)},
$S:6};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.bnr.prototype,"gb2","b0",0)
x(w,"gaB","aU",0)
x(w,"gbf","aP",0)
x(w,"gba","aW",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.ba_,B.dg)
v(A.UG,B.dB)
v(A.esy,B.I)
v(A.esB,A.esy)
v(A.bnr,A.esB)
u(B.dV,[A.k6W,A.k7k,A.k6X,A.k6Y,A.k7b,A.k72,A.k73])
v(A.k74,B.d8)
x(A.esy,B.ax)
w(A.esB,B.bh)})()
B.cz(b.typeUniverse,JSON.parse('{"ba_":{"dg":[],"aT":[],"b":[]},"UG":{"dB":["I"],"e1":[],"f1":["I"],"eL":[]},"bnr":{"bh":["I","UG"],"I":[],"ax":["I","UG"],"O":[],"aY":[],"ax.1":"UG","bh.1":"UG","bh.0":"I","ax.0":"I"}}'))
var y={a:B.L("C"),n:B.L("e3"),A:B.L("o<E>"),g:B.L("I"),o:B.L("UG"),r:B.L("bnr")}};
(a=>{a["hCaAbWrsDEEUlRkXNsVQbaR66bM="]=a.current})($__dart_deferred_initializers__);