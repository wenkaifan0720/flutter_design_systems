((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,A={
xc(d,e,f,g,h,i){return new A.bPV(i,h,d,f,g,e,null)},
bPV:function bPV(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
H6:function H6(d,e,f){this.dr$=d
this.a6$=e
this.a=f},
aFH:function aFH(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.C=d
_.S=e
_.a4=f
_.ad=g
_.aj=h
_.aG=i
_.aD=null
_.c2$=j
_.X$=k
_.bl$=l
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
fSZ:function fSZ(){},
fTn:function fTn(){},
fT_:function fT_(){},
fT0:function fT0(d){this.a=d},
fTe:function fTe(d){this.a=d},
fT5:function fT5(){},
fT6:function fT6(){},
fT7:function fT7(d,e){this.a=d
this.b=e},
cQR:function cQR(){},
cQU:function cQU(){}},D
J=c[1]
B=c[0]
C=c[2]
A=a.updateHolder(c[234],A)
D=c[290]
A.bPV.prototype={
aA(d){var x=this,w=new A.aFH(x.e,x.f,x.r,x.w,d.t(y.n).w,x.x,0,null,null,new B.aZ(),B.aO())
w.az()
return w},
aI(d,e){var x=this
y.r.a(e)
e.sor(x.e)
e.sapb(x.f)
e.sk6(x.r)
e.sTe(x.w)
e.aG=x.x
e.sbG(d.t(y.n).w)}}
A.H6.prototype={}
A.aFH.prototype={
sor(d){if(d===this.C)return
this.C=d
this.a5()},
sapb(d){if(d===this.S)return
this.S=d
this.a5()},
sk6(d){if(d===this.a4)return
this.a4=d
this.a5()},
sTe(d){if(d===this.ad)return
this.ad=d
this.a5()},
sbG(d){if(d===this.aj)return
this.aj=d
this.a5()},
eI(d){if(!(d.b instanceof A.H6))d.b=new A.H6(null,null,C.M)},
gago(){var x,w,v,u,t,s,r=this.hu(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.F)(r),++v){t=r[v]
s=C.ak.da(t.dy,1/0,t.gaw())
x+=s
w=Math.max(w,s)}q=this.ad?w*u:x
return q+this.C*Math.max(0,u-1)},
gaxm(){return C.c.bb(this.hu(),0,new A.fSZ())},
aU(d){return C.c.bb(this.hu(),0,new A.fTn())},
aJ(d){return this.gago()},
aH(d){return this.au5(d)},
aK(d){return this.au5(d)},
au5(d){var x,w,v=this,u=v.hu()
if(u.length===0)return 0
if(v.gago()<=d)return C.c.bb(u,0,new A.fT_())
x=C.c.bb(u,0,new A.fT0(isFinite(d)?d:v.gaxm()))
w=u.length
return x+v.S*Math.max(0,w-1)},
hU(d){return this.tl(d)},
bU(d){return this.au6(d,!0)},
bs(){this.fy=this.au6(y.a.a(B.H.prototype.gY.call(this)),!1)},
au6(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.hu()
if(b1.length===0)return new B.I(B.a9(0,b2.a,b2.b),B.a9(0,b2.c,b2.d))
x=b2.b
w=a9.gago()
v=w>x+1e-10
u=new A.fTe(b3)
t=a9.aj===C.F
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ad){q=b1.length
p=(r-a9.C*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.F)(b1),++m){l=b1[m]
if(n)k=B.dD(b0,p)
else{j=C.ak.da(l.dy,1/0,l.gaw())
k=new B.y(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aR(new B.I(r,C.c.bb(q,0,new A.fT5())))
if(!b3){o=C.c.bb(q,0,new A.fT6())
k=b1.length
h=a9.C
g=k-1
f=i.a
e=Math.max(0,f-(o+h*Math.max(0,g)))
if(n)d=new B.A(0,h)
else{switch(a9.a4.a){case 0:o=new B.A(0,h)
break
case 1:o=new B.A(e,h)
break
case 2:o=new B.A(e/2,h)
break
case 3:o=k>1?new B.A(0,h+e/g):new B.A(0,h)
break
case 4:o=e/k
o=new B.A(o/2,h+o)
break
case 5:o=e/(k+1)
o=new B.A(o,h+o)
break
default:o=b0}d=o}a0=d.a
a1=d.b
for(o=D.ao(b1,0,y.g),n=J.a2(o.a),o=o.b,k=new D.an(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.A(o+a3,n.gK()):B.O(B.ai())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.t(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaxm()
a6=B.dD(b0,r)
for(q=B.aE(b1).k("cJ<1>"),o=new B.cJ(b1,q),o=new B.cF(o,o.gaa(0),q.k("cF<bS.E>")),n=!b3,q=q.k("bS.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.t(0,a7)}a7+=a4.b+a9.S}i=b2.aR(new B.I(r,a7-a9.S))}if(!b3&&a9.aD!==v){q=a9.aD
a9.aD=v
a8=a9.aG
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.dQ.ok$.push(new A.fT7(a8,v))}return i},
R(d,e){return this.hq(d,e)},
cL(d,e){return this.hA(d,e)}}
A.cQR.prototype={
aE(d){var x,w,v
this.dG(d)
x=this.X$
for(w=y.o;x!=null;){x.aE(d)
v=x.b
v.toString
x=w.a(v).a6$}},
an(){var x,w,v
this.dz()
x=this.X$
for(w=y.o;x!=null;){x.an()
v=x.b
v.toString
x=w.a(v).a6$}}}
A.cQU.prototype={}
var z=a.updateTypes(["q(q)"])
A.fSZ.prototype={
$2(d,e){return Math.max(d,e.a_(C.ak,1/0,e.gaw()))},
$S:27}
A.fTn.prototype={
$2(d,e){return Math.max(d,e.a_(C.aV,1/0,e.gb4()))},
$S:27}
A.fT_.prototype={
$2(d,e){return Math.max(d,e.a_(C.b1,1/0,e.gb8()))},
$S:27}
A.fT0.prototype={
$2(d,e){return d+e.a_(C.b1,this.a,e.gb8())},
$S:27}
A.fTe.prototype={
$2(d,e){var x
if(this.a)x=d.a_(C.au,e,d.gc6())
else{d.bj(e,!0)
x=d.gF()}return x},
$S:40}
A.fT5.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:161}
A.fT6.prototype={
$2(d,e){return d+e.a},
$S:161}
A.fT7.prototype={
$1(d){return this.a.$1(this.b)},
$S:4};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.aFH.prototype,"gb4","aU",0)
x(w,"gaw","aJ",0)
x(w,"gbd","aH",0)
x(w,"gb8","aK",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bPV,B.db)
v(A.H6,B.dv)
v(A.cQR,B.w)
v(A.cQU,A.cQR)
v(A.aFH,A.cQU)
u(B.d9,[A.fSZ,A.fTn,A.fT_,A.fT0,A.fTe,A.fT5,A.fT6])
v(A.fT7,B.cj)
x(A.cQR,B.al)
w(A.cQU,B.ba)})()
B.bO(b.typeUniverse,JSON.parse('{"H6":{"dv":["w"],"dA":[],"eB":["w"],"ea":[]},"bPV":{"db":[],"aQ":[],"b":[]},"aFH":{"ba":["w","H6"],"w":[],"al":["w","H6"],"H":[],"aU":[],"al.1":"H6","ba.1":"H6","ba.0":"w","al.0":"w"}}'))
var y={a:B.G("y"),n:B.G("dr"),A:B.G("o<I>"),g:B.G("w"),o:B.G("H6"),r:B.G("aFH")}};
(a=>{a["aOc8Eqxl3beLDBFWtKaGC/9q5aM="]=a.current})($__dart_deferred_initializers__);