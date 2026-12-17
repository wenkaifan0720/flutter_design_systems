((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
yI(d,e,f,g,h,i){return new A.b9L(i,h,d,f,g,e,null)},
b9L:function b9L(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
UA:function UA(d,e,f){this.dH$=d
this.ae$=e
this.a=f},
bnb:function bnb(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.M=d
_.Y=e
_.U=f
_.ah=g
_.am=h
_.aB=i
_.aJ=null
_.cA$=j
_.a3$=k
_.bA$=l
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
k60:function k60(){},
k6p:function k6p(){},
k61:function k61(){},
k62:function k62(d){this.a=d},
k6g:function k6g(d){this.a=d},
k67:function k67(){},
k68:function k68(){},
k69:function k69(d,e){this.a=d
this.b=e},
erR:function erR(){},
erU:function erU(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[361]
A=a.updateHolder(c[265],A)
A.b9L.prototype={
aK(d){var x=this,w=new A.bnb(x.e,x.f,x.r,x.w,d.q(y.n).w,x.x,0,null,null,new B.be(),B.aT())
w.aI()
return w},
b_(d,e){var x=this
y.r.a(e)
e.so3(x.e)
e.saEf(x.f)
e.siM(x.r)
e.sFS(x.w)
e.aB=x.x
e.sbU(d.q(y.n).w)}}
A.UA.prototype={}
A.bnb.prototype={
so3(d){if(d===this.M)return
this.M=d
this.ag()},
saEf(d){if(d===this.Y)return
this.Y=d
this.ag()},
siM(d){if(d===this.U)return
this.U=d
this.ag()},
sFS(d){if(d===this.ah)return
this.ah=d
this.ag()},
sbU(d){if(d===this.am)return
this.am=d
this.ag()},
eR(d){if(!(d.b instanceof A.UA))d.b=new A.UA(null,null,C.J)},
gatd(){var x,w,v,u,t,s,r=this.h4(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.H)(r),++v){t=r[v]
s=C.aw.dP(t.dy,1/0,t.gaF())
x+=s
w=Math.max(w,s)}q=this.ah?w*u:x
return q+this.M*Math.max(0,u-1)},
gaO3(){return C.d.aM(this.h4(),0,new A.k60())},
b1(d){return C.d.aM(this.h4(),0,new A.k6p())},
aV(d){return this.gatd()},
aT(d){return this.aJP(d)},
aZ(d){return this.aJP(d)},
aJP(d){var x,w,v=this,u=v.h4()
if(u.length===0)return 0
if(v.gatd()<=d)return C.d.aM(u,0,new A.k61())
x=C.d.aM(u,0,new A.k62(isFinite(d)?d:v.gaO3()))
w=u.length
return x+v.Y*Math.max(0,w-1)},
ia(d){return this.vb(d)},
ce(d){return this.aJQ(d,!0)},
bB(){this.fy=this.aJQ(y.a.a(B.O.prototype.ga6.call(this)),!1)},
aJQ(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.h4()
if(b1.length===0)return new B.E(B.aa(0,b2.a,b2.b),B.aa(0,b2.c,b2.d))
x=b2.b
w=a9.gatd()
v=w>x+1e-10
u=new A.k6g(b3)
t=a9.am===C.D
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ah){q=b1.length
p=(r-a9.M*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.H)(b1),++m){l=b1[m]
if(n)k=B.dp(b0,p)
else{j=C.aw.dP(l.dy,1/0,l.gaF())
k=new B.D(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aG(new B.E(r,C.d.aM(q,0,new A.k67())))
if(!b3){o=C.d.aM(q,0,new A.k68())
k=b1.length
h=a9.M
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
a3=a3>=0?new B.v(o+a3,n.gF()):B.M(B.Z())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.p(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaO3()
a6=B.dp(b0,r)
for(q=B.aM(b1).l("dv<1>"),o=new B.dv(b1,q),o=new B.dg(o,o.gaf(0),q.l("dg<cp.E>")),n=!b3,q=q.l("cp.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.p(0,a7)}a7+=a4.b+a9.Y}i=b2.aG(new B.E(r,a7-a9.Y))}if(!b3&&a9.aJ!==v){q=a9.aJ
a9.aJ=v
a8=a9.aB
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.ez.U$.push(new A.k69(a8,v))}return i},
J(d,e){return this.hO(d,e)},
cM(d,e){return this.i_(d,e)}}
A.erR.prototype={
aU(d){var x,w,v
this.dM(d)
x=this.a3$
for(w=y.o;x!=null;){x.aU(d)
v=x.b
v.toString
x=w.a(v).ae$}},
aw(){var x,w,v
this.dN()
x=this.a3$
for(w=y.o;x!=null;){x.aw()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.erU.prototype={}
var z=a.updateTypes(["r(r)"])
A.k60.prototype={
$2(d,e){return Math.max(d,e.a2(C.aw,1/0,e.gaF()))},
$S:28}
A.k6p.prototype={
$2(d,e){return Math.max(d,e.a2(C.aZ,1/0,e.gb8()))},
$S:28}
A.k61.prototype={
$2(d,e){return Math.max(d,e.a2(C.ba,1/0,e.gbb()))},
$S:28}
A.k62.prototype={
$2(d,e){return d+e.a2(C.ba,this.a,e.gbb())},
$S:28}
A.k6g.prototype={
$2(d,e){var x
if(this.a)x=d.a2(C.aE,e,d.gc5())
else{d.bo(e,!0)
x=d.gL()}return x},
$S:52}
A.k67.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:192}
A.k68.prototype={
$2(d,e){return d+e.a},
$S:192}
A.k69.prototype={
$1(d){return this.a.$1(this.b)},
$S:6};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.bnb.prototype,"gb8","b1",0)
x(w,"gaF","aV",0)
x(w,"gbe","aT",0)
x(w,"gbb","aZ",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.b9L,B.dj)
v(A.UA,B.dO)
v(A.erR,B.I)
v(A.erU,A.erR)
v(A.bnb,A.erU)
u(B.dV,[A.k60,A.k6p,A.k61,A.k62,A.k6g,A.k67,A.k68])
v(A.k69,B.d7)
x(A.erR,B.ay)
w(A.erU,B.bj)})()
B.cy(b.typeUniverse,JSON.parse('{"b9L":{"dj":[],"aU":[],"b":[]},"UA":{"dO":["I"],"e9":[],"fc":["I"],"eU":[]},"bnb":{"bj":["I","UA"],"I":[],"ay":["I","UA"],"O":[],"aY":[],"ay.1":"UA","bj.1":"UA","bj.0":"I","ay.0":"I"}}'))
var y={a:B.L("D"),n:B.L("e2"),A:B.L("o<E>"),g:B.L("I"),o:B.L("UA"),r:B.L("bnb")}};
(a=>{a["lnhNrSNNQU/ucjc9UI3o0GqOWDM="]=a.current})($__dart_deferred_initializers__);