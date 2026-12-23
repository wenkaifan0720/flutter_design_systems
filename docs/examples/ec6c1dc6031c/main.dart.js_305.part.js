((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
yF(d,e,f,g,h,i){return new A.bkj(i,h,d,f,g,e,null)},
bkj:function bkj(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
Zt:function Zt(d,e,f){this.dD$=d
this.ad$=e
this.a=f},
byf:function byf(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.M=d
_.Y=e
_.V=f
_.ai=g
_.au=h
_.aH=i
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
l8L:function l8L(){},
l99:function l99(){},
l8M:function l8M(){},
l8N:function l8N(d){this.a=d},
l90:function l90(d){this.a=d},
l8S:function l8S(){},
l8T:function l8T(){},
l8U:function l8U(d,e){this.a=d
this.b=e},
ePj:function ePj(){},
ePm:function ePm(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[389]
A=a.updateHolder(c[285],A)
A.bkj.prototype={
aJ(d){var x=this,w=null,v=d.q(y.n).w,u=new B.ay(w,y.F)
u.aq(w,y.d)
u=new A.byf(x.e,x.f,x.r,x.w,v,x.x,0,w,w,new B.b5(),u)
u.aI()
return u},
aY(d,e){var x=this
y.r.a(e)
e.spF(x.e)
e.saNq(x.f)
e.sj9(x.r)
e.sIb(x.w)
e.aH=x.x
e.sc0(d.q(y.n).w)}}
A.Zt.prototype={}
A.byf.prototype={
spF(d){if(d===this.M)return
this.M=d
this.ae()},
saNq(d){if(d===this.Y)return
this.Y=d
this.ae()},
sj9(d){if(d===this.V)return
this.V=d
this.ae()},
sIb(d){if(d===this.ai)return
this.ai=d
this.ae()},
sc0(d){if(d===this.au)return
this.au=d
this.ae()},
eB(d){if(!(d.b instanceof A.Zt))d.b=new A.Zt(null,null,C.H)},
gaBt(){var x,w,v,u,t,s,r=this.fS(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.B)(r),++v){t=r[v]
s=C.at.e1(t.dy,1/0,t.gaE())
x+=s
w=Math.max(w,s)}q=this.ai?w*u:x
return q+this.M*Math.max(0,u-1)},
gaXZ(){return C.d.aT(this.fS(),0,new A.l8L())},
b5(d){return C.d.aT(this.fS(),0,new A.l99())},
b0(d){return this.gaBt()},
aV(d){return this.aTu(d)},
b_(d){return this.aTu(d)},
aTu(d){var x,w,v=this,u=v.fS()
if(u.length===0)return 0
if(v.gaBt()<=d)return C.d.aT(u,0,new A.l8M())
x=C.d.aT(u,0,new A.l8N(isFinite(d)?d:v.gaXZ()))
w=u.length
return x+v.Y*Math.max(0,w-1)},
hR(d){return this.wb(d)},
c7(d){return this.aTv(d,!0)},
bw(){this.fy=this.aTv(y.a.a(B.Q.prototype.ga6.call(this)),!1)},
aTv(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.fS()
if(b1.length===0)return new B.D(B.ad(0,b2.a,b2.b),B.ad(0,b2.c,b2.d))
x=b2.b
w=a9.gaBt()
v=w>x+1e-10
u=new A.l90(b3)
t=a9.au===C.C
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ai){q=b1.length
p=(r-a9.M*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.B)(b1),++m){l=b1[m]
if(n)k=B.dr(b0,p)
else{j=C.at.e1(l.dy,1/0,l.gaE())
k=new B.A(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aK(new B.D(r,C.d.aT(q,0,new A.l8S())))
if(!b3){o=C.d.aT(q,0,new A.l8T())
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
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaXZ()
a6=B.dr(b0,r)
for(q=B.aO(b1).m("dz<1>"),o=new B.dz(b1,q),o=new B.d_(o,o.gaf(0),q.m("d_<cc.E>")),n=!b3,q=q.m("cc.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.p(0,a7)}a7+=a4.b+a9.Y}i=b2.aK(new B.D(r,a7-a9.Y))}if(!b3&&a9.aQ!==v){q=a9.aQ
a9.aQ=v
a8=a9.aH
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.dA.V$.push(new A.l8U(a8,v))}return i},
K(d,e){return this.hx(d,e)},
cI(d,e){return this.i3(d,e)}}
A.ePj.prototype={
aZ(d){var x,w,v
this.dO(d)
x=this.a3$
for(w=y.o;x!=null;){x.aZ(d)
v=x.b
v.toString
x=w.a(v).ad$}},
aC(){var x,w,v
this.dP()
x=this.a3$
for(w=y.o;x!=null;){x.aC()
v=x.b
v.toString
x=w.a(v).ad$}}}
A.ePm.prototype={}
var z=a.updateTypes(["q(q)"])
A.l8L.prototype={
$2(d,e){return Math.max(d,e.Z(C.at,1/0,e.gaE()))},
$S:29}
A.l99.prototype={
$2(d,e){return Math.max(d,e.Z(C.aU,1/0,e.gb6()))},
$S:29}
A.l8M.prototype={
$2(d,e){return Math.max(d,e.Z(C.ba,1/0,e.gbd()))},
$S:29}
A.l8N.prototype={
$2(d,e){return d+e.Z(C.ba,this.a,e.gbd())},
$S:29}
A.l90.prototype={
$2(d,e){var x
if(this.a)x=d.Z(C.aE,e,d.gc3())
else{d.bn(e,!0)
x=d.gJ()}return x},
$S:50}
A.l8S.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:190}
A.l8T.prototype={
$2(d,e){return d+e.a},
$S:190}
A.l8U.prototype={
$1(d){return this.a.$1(this.b)},
$S:4};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.byf.prototype,"gb6","b5",0)
x(w,"gaE","b0",0)
x(w,"gbf","aV",0)
x(w,"gbd","b_",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bkj,B.ds)
v(A.Zt,B.dS)
v(A.ePj,B.H)
v(A.ePm,A.ePj)
v(A.byf,A.ePm)
u(B.dX,[A.l8L,A.l99,A.l8M,A.l8N,A.l90,A.l8S,A.l8T])
v(A.l8U,B.d7)
x(A.ePj,B.aA)
w(A.ePm,B.bj)})()
B.cw(b.typeUniverse,JSON.parse('{"bkj":{"ds":[],"aR":[],"b":[]},"Zt":{"dS":["H"],"ed":[],"fd":["H"],"eQ":[]},"byf":{"bj":["H","Zt"],"H":[],"aA":["H","Zt"],"Q":[],"aU":[],"aA.1":"Zt","bj.1":"Zt","bj.0":"H","aA.0":"H"}}'))
var y={a:B.M("A"),d:B.M("cH"),n:B.M("e7"),A:B.M("o<D>"),F:B.M("ay<cH>"),g:B.M("H"),o:B.M("Zt"),r:B.M("byf")}};
(a=>{a["S87OSK5jncRwW9yVkpkvDO2XtlU="]=a.current})($__dart_deferred_initializers__);