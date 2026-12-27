((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
x2(d,e,f,g,h,i){return new A.bBv(i,h,d,f,g,e,null)},
bBv:function bBv(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
a3R:function a3R(d,e,f){this.dP$=d
this.af$=e
this.a=f},
bSb:function bSb(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.M=d
_.Y=e
_.W=f
_.ag=g
_.ap=h
_.aF=i
_.aE=null
_.cF$=j
_.a4$=k
_.bn$=l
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
mEO:function mEO(){},
mFc:function mFc(){},
mEP:function mEP(){},
mEQ:function mEQ(d){this.a=d},
mF3:function mF3(d){this.a=d},
mEV:function mEV(){},
mEW:function mEW(){},
mEX:function mEX(d,e){this.a=d
this.b=e},
fud:function fud(){},
fug:function fug(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[434]
A=a.updateHolder(c[328],A)
A.bBv.prototype={
aI(d){var x=this,w=null,v=d.q(y.n).w,u=new B.av(w,y.F)
u.an(w,y.d)
u=new A.bSb(x.e,x.f,x.r,x.w,v,x.x,0,w,w,new B.b0(),u)
u.aH()
return u},
aU(d,e){var x=this
y.r.a(e)
e.sp_(x.e)
e.saXt(x.f)
e.sjp(x.r)
e.sLz(x.w)
e.aF=x.x
e.sck(d.q(y.n).w)}}
A.a3R.prototype={}
A.bSb.prototype={
sp_(d){if(d===this.M)return
this.M=d
this.ae()},
saXt(d){if(d===this.Y)return
this.Y=d
this.ae()},
sjp(d){if(d===this.W)return
this.W=d
this.ae()},
sLz(d){if(d===this.ag)return
this.ag=d
this.ae()},
sck(d){if(d===this.ap)return
this.ap=d
this.ae()},
eK(d){if(!(d.b instanceof A.a3R))d.b=new A.a3R(null,null,C.H)},
gaKG(){var x,w,v,u,t,s,r=this.fP(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.z)(r),++v){t=r[v]
s=C.au.e4(t.dy,1/0,t.gaJ())
x+=s
w=Math.max(w,s)}q=this.ag?w*u:x
return q+this.M*Math.max(0,u-1)},
gb8p(){return C.d.aY(this.fP(),0,new A.mEO())},
b8(d){return C.d.aY(this.fP(),0,new A.mFc())},
b4(d){return this.gaKG()},
b1(d){return this.b3_(d)},
b2(d){return this.b3_(d)},
b3_(d){var x,w,v=this,u=v.fP()
if(u.length===0)return 0
if(v.gaKG()<=d)return C.d.aY(u,0,new A.mEP())
x=C.d.aY(u,0,new A.mEQ(isFinite(d)?d:v.gb8p()))
w=u.length
return x+v.Y*Math.max(0,w-1)},
hk(d){return this.wG(d)},
c7(d){return this.b30(d,!0)},
bx(){this.fy=this.b30(y.a.a(B.S.prototype.ga6.call(this)),!1)},
b30(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.fP()
if(b1.length===0)return new B.F(B.af(0,b2.a,b2.b),B.af(0,b2.c,b2.d))
x=b2.b
w=a9.gaKG()
v=w>x+1e-10
u=new A.mF3(b3)
t=a9.ap===C.E
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ag){q=b1.length
p=(r-a9.M*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.z)(b1),++m){l=b1[m]
if(n)k=B.ds(b0,p)
else{j=C.au.e4(l.dy,1/0,l.gaJ())
k=new B.D(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aL(new B.F(r,C.d.aY(q,0,new A.mEV())))
if(!b3){o=C.d.aY(q,0,new A.mEW())
k=b1.length
h=a9.M
g=k-1
f=i.a
e=Math.max(0,f-(o+h*Math.max(0,g)))
if(n)d=new B.v(0,h)
else{switch(a9.W.a){case 0:o=new B.v(0,h)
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
for(o=D.a_(b1,0,y.g),n=J.R(o.a),o=o.b,k=new D.a0(n,o),h=i.b,g=y.o,a2=a0;k.B();){a3=k.c
a3=a3>=0?new B.v(o+a3,n.gF()):B.P(B.Y())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.q(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gb8p()
a6=B.ds(b0,r)
for(q=B.aK(b1).m("dr<1>"),o=new B.dr(b1,q),o=new B.cJ(o,o.gac(0),q.m("cJ<c3.E>")),n=!b3,q=q.m("c3.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.q(0,a7)}a7+=a4.b+a9.Y}i=b2.aL(new B.F(r,a7-a9.Y))}if(!b3&&a9.aE!==v){q=a9.aE
a9.aE=v
a8=a9.aF
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.dl.W$.push(new A.mEX(a8,v))}return i},
J(d,e){return this.hq(d,e)},
cM(d,e){return this.hR(d,e)}}
A.fud.prototype={
aR(d){var x,w,v
this.dW(d)
x=this.a4$
for(w=y.o;x!=null;){x.aR(d)
v=x.b
v.toString
x=w.a(v).af$}},
az(){var x,w,v
this.dT()
x=this.a4$
for(w=y.o;x!=null;){x.az()
v=x.b
v.toString
x=w.a(v).af$}}}
A.fug.prototype={}
var z=a.updateTypes(["o(o)"])
A.mEO.prototype={
$2(d,e){return Math.max(d,e.a0(C.au,1/0,e.gaJ()))},
$S:32}
A.mFc.prototype={
$2(d,e){return Math.max(d,e.a0(C.aV,1/0,e.gb7()))},
$S:32}
A.mEP.prototype={
$2(d,e){return Math.max(d,e.a0(C.b6,1/0,e.gbg()))},
$S:32}
A.mEQ.prototype={
$2(d,e){return d+e.a0(C.b6,this.a,e.gbg())},
$S:32}
A.mF3.prototype={
$2(d,e){var x
if(this.a)x=d.a0(C.aD,e,d.gc0())
else{d.br(e,!0)
x=d.gH()}return x},
$S:49}
A.mEV.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:187}
A.mEW.prototype={
$2(d,e){return d+e.a},
$S:187}
A.mEX.prototype={
$1(d){return this.a.$1(this.b)},
$S:4};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.bSb.prototype,"gb7","b8",0)
x(w,"gaJ","b4",0)
x(w,"gbm","b1",0)
x(w,"gbg","b2",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.bBv,B.dn)
v(A.a3R,B.dW)
v(A.fud,B.H)
v(A.fug,A.fud)
v(A.bSb,A.fug)
u(B.dR,[A.mEO,A.mFc,A.mEP,A.mEQ,A.mF3,A.mEV,A.mEW])
v(A.mEX,B.db)
x(A.fud,B.aB)
w(A.fug,B.bh)})()
B.cq(b.typeUniverse,JSON.parse('{"bBv":{"dn":[],"aT":[],"b":[]},"a3R":{"dW":["H"],"e6":[],"fp":["H"],"f2":[]},"bSb":{"bh":["H","a3R"],"H":[],"aB":["H","a3R"],"S":[],"aU":[],"aB.1":"a3R","bh.1":"a3R","bh.0":"H","aB.0":"H"}}'))
var y={a:B.M("D"),d:B.M("cH"),n:B.M("ek"),A:B.M("p<F>"),F:B.M("av<cH>"),g:B.M("H"),o:B.M("a3R"),r:B.M("bSb")}};
(a=>{a["zw9ZVAGbUfBe1AYYXcfwZfzh4i4="]=a.current})($__dart_deferred_initializers__);