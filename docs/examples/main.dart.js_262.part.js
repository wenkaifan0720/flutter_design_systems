((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
xN(d,e,f,g,h,i){return new A.b2u(i,h,d,f,g,e,null)},
b2u:function b2u(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
SG:function SG(d,e,f){this.dD$=d
this.ae$=e
this.a=f},
bf2:function bf2(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.J=d
_.W=e
_.U=f
_.ah=g
_.ak=h
_.aw=i
_.aG=null
_.ct$=j
_.Z$=k
_.by$=l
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
jw2:function jw2(){},
jwr:function jwr(){},
jw3:function jw3(){},
jw4:function jw4(d){this.a=d},
jwi:function jwi(d){this.a=d},
jw9:function jw9(){},
jwa:function jwa(){},
jwb:function jwb(d,e){this.a=d
this.b=e},
e84:function e84(){},
e87:function e87(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[343]
A=a.updateHolder(c[263],A)
A.b2u.prototype={
aK(d){var x=this,w=new A.bf2(x.e,x.f,x.r,x.w,d.q(y.n).w,x.x,0,null,null,new B.bc(),B.aS())
w.aI()
return w},
b0(d,e){var x=this
y.r.a(e)
e.snL(x.e)
e.saBx(x.f)
e.siv(x.r)
e.sFb(x.w)
e.aw=x.x
e.sbV(d.q(y.n).w)}}
A.SG.prototype={}
A.bf2.prototype={
snL(d){if(d===this.J)return
this.J=d
this.af()},
saBx(d){if(d===this.W)return
this.W=d
this.af()},
siv(d){if(d===this.U)return
this.U=d
this.af()},
sFb(d){if(d===this.ah)return
this.ah=d
this.af()},
sbV(d){if(d===this.ak)return
this.ak=d
this.af()},
eR(d){if(!(d.b instanceof A.SG))d.b=new A.SG(null,null,C.O)},
gaqO(){var x,w,v,u,t,s,r=this.ht(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.H)(r),++v){t=r[v]
s=C.av.dK(t.dy,1/0,t.gaD())
x+=s
w=Math.max(w,s)}q=this.ah?w*u:x
return q+this.J*Math.max(0,u-1)},
gaKS(){return C.d.aL(this.ht(),0,new A.jw2())},
b1(d){return C.d.aL(this.ht(),0,new A.jwr())},
aS(d){return this.gaqO()},
aQ(d){return this.aGN(d)},
aX(d){return this.aGN(d)},
aGN(d){var x,w,v=this,u=v.ht()
if(u.length===0)return 0
if(v.gaqO()<=d)return C.d.aL(u,0,new A.jw3())
x=C.d.aL(u,0,new A.jw4(isFinite(d)?d:v.gaKS()))
w=u.length
return x+v.W*Math.max(0,w-1)},
i7(d){return this.uW(d)},
cb(d){return this.aGO(d,!0)},
bC(){this.fy=this.aGO(y.a.a(B.N.prototype.ga3.call(this)),!1)},
aGO(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.ht()
if(b1.length===0)return new B.A(B.aa(0,b2.a,b2.b),B.aa(0,b2.c,b2.d))
x=b2.b
w=a9.gaqO()
v=w>x+1e-10
u=new A.jwi(b3)
t=a9.ak===C.E
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ah){q=b1.length
p=(r-a9.J*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.H)(b1),++m){l=b1[m]
if(n)k=B.dn(b0,p)
else{j=C.av.dK(l.dy,1/0,l.gaD())
k=new B.E(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aE(new B.A(r,C.d.aL(q,0,new A.jw9())))
if(!b3){o=C.d.aL(q,0,new A.jwa())
k=b1.length
h=a9.J
g=k-1
f=i.a
e=Math.max(0,f-(o+h*Math.max(0,g)))
if(n)d=new B.w(0,h)
else{switch(a9.U.a){case 0:o=new B.w(0,h)
break
case 1:o=new B.w(e,h)
break
case 2:o=new B.w(e/2,h)
break
case 3:o=k>1?new B.w(0,h+e/g):new B.w(0,h)
break
case 4:o=e/k
o=new B.w(o/2,h+o)
break
case 5:o=e/(k+1)
o=new B.w(o,h+o)
break
default:o=b0}d=o}a0=d.a
a1=d.b
for(o=D.a0(b1,0,y.g),n=J.P(o.a),o=o.b,k=new D.a1(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.w(o+a3,n.gF()):B.M(B.X())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.q(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaKS()
a6=B.dn(b0,r)
for(q=B.aO(b1).l("dA<1>"),o=new B.dA(b1,q),o=new B.dm(o,o.gag(0),q.l("dm<cE.E>")),n=!b3,q=q.l("cE.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.q(0,a7)}a7+=a4.b+a9.W}i=b2.aE(new B.A(r,a7-a9.W))}if(!b3&&a9.aG!==v){q=a9.aG
a9.aG=v
a8=a9.aw
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.eD.U$.push(new A.jwb(a8,v))}return i},
L(d,e){return this.hH(d,e)},
cL(d,e){return this.hS(d,e)}}
A.e84.prototype={
aT(d){var x,w,v
this.dM(d)
x=this.Z$
for(w=y.o;x!=null;){x.aT(d)
v=x.b
v.toString
x=w.a(v).ae$}},
av(){var x,w,v
this.dN()
x=this.Z$
for(w=y.o;x!=null;){x.av()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.e87.prototype={}
var z=a.updateTypes(["r(r)"])
A.jw2.prototype={
$2(d,e){return Math.max(d,e.a0(C.av,1/0,e.gaD()))},
$S:28}
A.jwr.prototype={
$2(d,e){return Math.max(d,e.a0(C.b_,1/0,e.gb5()))},
$S:28}
A.jw3.prototype={
$2(d,e){return Math.max(d,e.a0(C.b8,1/0,e.gbb()))},
$S:28}
A.jw4.prototype={
$2(d,e){return d+e.a0(C.b8,this.a,e.gbb())},
$S:28}
A.jwi.prototype={
$2(d,e){var x
if(this.a)x=d.a0(C.aD,e,d.gc2())
else{d.bn(e,!0)
x=d.gK()}return x},
$S:53}
A.jw9.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:188}
A.jwa.prototype={
$2(d,e){return d+e.a},
$S:188}
A.jwb.prototype={
$1(d){return this.a.$1(this.b)},
$S:6};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.bf2.prototype,"gb5","b1",0)
x(w,"gaD","aS",0)
x(w,"gbh","aQ",0)
x(w,"gbb","aX",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.b2u,B.dd)
v(A.SG,B.dK)
v(A.e84,B.I)
v(A.e87,A.e84)
v(A.bf2,A.e87)
u(B.dX,[A.jw2,A.jwr,A.jw3,A.jw4,A.jwi,A.jw9,A.jwa])
v(A.jwb,B.db)
x(A.e84,B.av)
w(A.e87,B.bh)})()
B.cy(b.typeUniverse,JSON.parse('{"b2u":{"dd":[],"aU":[],"b":[]},"SG":{"dK":["I"],"e5":[],"f0":["I"],"eF":[]},"bf2":{"bh":["I","SG"],"I":[],"av":["I","SG"],"N":[],"aZ":[],"av.1":"SG","bh.1":"SG","bh.0":"I","av.0":"I"}}'))
var y={a:B.L("E"),n:B.L("e3"),A:B.L("o<A>"),g:B.L("I"),o:B.L("SG"),r:B.L("bf2")}};
(a=>{a["4BhcyWNNN9PvIqrszwtWK6O46Ns="]=a.current})($__dart_deferred_initializers__);