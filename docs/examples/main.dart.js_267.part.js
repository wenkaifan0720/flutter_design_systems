((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var J,B,C,D,A={
yg(d,e,f,g,h,i){return new A.b62(i,h,d,f,g,e,null)},
b62:function b62(d,e,f,g,h,i,j){var _=this
_.e=d
_.f=e
_.r=f
_.w=g
_.x=h
_.c=i
_.a=j},
Tv:function Tv(d,e,f){this.dH$=d
this.ae$=e
this.a=f},
biS:function biS(d,e,f,g,h,i,j,k,l,m,n){var _=this
_.K=d
_.X=e
_.U=f
_.ah=g
_.am=h
_.aA=i
_.aG=null
_.cw$=j
_.a0$=k
_.bz$=l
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
jMX:function jMX(){},
jNl:function jNl(){},
jMY:function jMY(){},
jMZ:function jMZ(d){this.a=d},
jNc:function jNc(d){this.a=d},
jN3:function jN3(){},
jN4:function jN4(){},
jN5:function jN5(d,e){this.a=d
this.b=e},
eh_:function eh_(){},
eh2:function eh2(){}}
J=c[1]
B=c[0]
C=c[2]
D=c[352]
A=a.updateHolder(c[265],A)
A.b62.prototype={
aJ(d){var x=this,w=new A.biS(x.e,x.f,x.r,x.w,d.q(y.n).w,x.x,0,null,null,new B.be(),B.aS())
w.aI()
return w},
aY(d,e){var x=this
y.r.a(e)
e.snV(x.e)
e.saCC(x.f)
e.siB(x.r)
e.sFo(x.w)
e.aA=x.x
e.sbV(d.q(y.n).w)}}
A.Tv.prototype={}
A.biS.prototype={
snV(d){if(d===this.K)return
this.K=d
this.af()},
saCC(d){if(d===this.X)return
this.X=d
this.af()},
siB(d){if(d===this.U)return
this.U=d
this.af()},
sFo(d){if(d===this.ah)return
this.ah=d
this.af()},
sbV(d){if(d===this.am)return
this.am=d
this.af()},
eT(d){if(!(d.b instanceof A.Tv))d.b=new A.Tv(null,null,C.M)},
garO(){var x,w,v,u,t,s,r=this.hy(),q=r.length
if(q===0)return 0
for(x=0,w=0,v=0;u=r.length,v<u;r.length===q||(0,B.H)(r),++v){t=r[v]
s=C.aw.dO(t.dy,1/0,t.gaC())
x+=s
w=Math.max(w,s)}q=this.ah?w*u:x
return q+this.K*Math.max(0,u-1)},
gaM2(){return C.d.aM(this.hy(),0,new A.jMX())},
b2(d){return C.d.aM(this.hy(),0,new A.jNl())},
aT(d){return this.garO()},
aR(d){return this.aHY(d)},
aW(d){return this.aHY(d)},
aHY(d){var x,w,v=this,u=v.hy()
if(u.length===0)return 0
if(v.garO()<=d)return C.d.aM(u,0,new A.jMY())
x=C.d.aM(u,0,new A.jMZ(isFinite(d)?d:v.gaM2()))
w=u.length
return x+v.X*Math.max(0,w-1)},
i9(d){return this.v2(d)},
ce(d){return this.aHZ(d,!0)},
bB(){this.fy=this.aHZ(y.a.a(B.O.prototype.ga5.call(this)),!1)},
aHZ(b2,b3){var x,w,v,u,t,s,r,q,p,o,n,m,l,k,j,i,h,g,f,e,d,a0,a1,a2,a3,a4,a5,a6,a7,a8,a9=this,b0=null,b1=a9.hy()
if(b1.length===0)return new B.D(B.aa(0,b2.a,b2.b),B.aa(0,b2.c,b2.d))
x=b2.b
w=a9.garO()
v=w>x+1e-10
u=new A.jNc(b3)
t=a9.am===C.D
s=!v
if(s){r=isFinite(x)?x:w
if(a9.ah){q=b1.length
p=(r-a9.K*Math.max(0,q-1))/q}else p=b0
q=B.a([],y.A)
for(o=b1.length,n=p!=null,m=0;m<b1.length;b1.length===o||(0,B.H)(b1),++m){l=b1[m]
if(n)k=B.dl(b0,p)
else{j=C.aw.dO(l.dy,1/0,l.gaC())
k=new B.E(0,j,0,1/0)}q.push(u.$2(l,k))}i=b2.aF(new B.D(r,C.d.aM(q,0,new A.jN3())))
if(!b3){o=C.d.aM(q,0,new A.jN4())
k=b1.length
h=a9.K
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
a3=a3>=0?new B.v(o+a3,n.gF()):B.M(B.X())
a4=q[a3.a]
a3=a3.b.b
a3.toString
g.a(a3)
a5=t?f-a2-a4.a:a2
a3.a=new B.q(a5,(h-a4.b)/2)
a2+=a4.a+a1}b3=!1}}else{r=isFinite(x)?x:a9.gaM2()
a6=B.dl(b0,r)
for(q=B.aM(b1).l("dv<1>"),o=new B.dv(b1,q),o=new B.dh(o,o.gag(0),q.l("dh<cx.E>")),n=!b3,q=q.l("cx.E"),k=y.o,a7=0;o.B();){h=o.d
if(h==null)h=q.a(h)
a4=u.$2(h,a6)
if(n){h=h.b
h.toString
k.a(h).a=new B.q(0,a7)}a7+=a4.b+a9.X}i=b2.aF(new B.D(r,a7-a9.X))}if(!b3&&a9.aG!==v){q=a9.aG
a9.aG=v
a8=a9.aA
if(a8!=null)s=!s||q!=null
else s=!1
if(s)$.ez.U$.push(new A.jN5(a8,v))}return i},
M(d,e){return this.hM(d,e)},
cN(d,e){return this.hY(d,e)}}
A.eh_.prototype={
aU(d){var x,w,v
this.dK(d)
x=this.a0$
for(w=y.o;x!=null;){x.aU(d)
v=x.b
v.toString
x=w.a(v).ae$}},
au(){var x,w,v
this.dL()
x=this.a0$
for(w=y.o;x!=null;){x.au()
v=x.b
v.toString
x=w.a(v).ae$}}}
A.eh2.prototype={}
var z=a.updateTypes(["r(r)"])
A.jMX.prototype={
$2(d,e){return Math.max(d,e.a_(C.aw,1/0,e.gaC()))},
$S:28}
A.jNl.prototype={
$2(d,e){return Math.max(d,e.a_(C.aZ,1/0,e.gb5()))},
$S:28}
A.jMY.prototype={
$2(d,e){return Math.max(d,e.a_(C.ba,1/0,e.gbc()))},
$S:28}
A.jMZ.prototype={
$2(d,e){return d+e.a_(C.ba,this.a,e.gbc())},
$S:28}
A.jNc.prototype={
$2(d,e){var x
if(this.a)x=d.a_(C.aD,e,d.gc2())
else{d.bn(e,!0)
x=d.gL()}return x},
$S:53}
A.jN3.prototype={
$2(d,e){return Math.max(d,e.b)},
$S:194}
A.jN4.prototype={
$2(d,e){return d+e.a},
$S:194}
A.jN5.prototype={
$1(d){return this.a.$1(this.b)},
$S:6};(function installTearOffs(){var x=a._instance_1u
var w
x(w=A.biS.prototype,"gb5","b2",0)
x(w,"gaC","aT",0)
x(w,"gbg","aR",0)
x(w,"gbc","aW",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inherit,u=a.inheritMany
v(A.b62,B.dg)
v(A.Tv,B.dM)
v(A.eh_,B.I)
v(A.eh2,A.eh_)
v(A.biS,A.eh2)
u(B.dW,[A.jMX,A.jNl,A.jMY,A.jMZ,A.jNc,A.jN3,A.jN4])
v(A.jN5,B.da)
x(A.eh_,B.ax)
w(A.eh2,B.bj)})()
B.ct(b.typeUniverse,JSON.parse('{"b62":{"dg":[],"aT":[],"b":[]},"Tv":{"dM":["I"],"e8":[],"f6":["I"],"eO":[]},"biS":{"bj":["I","Tv"],"I":[],"ax":["I","Tv"],"O":[],"aZ":[],"ax.1":"Tv","bj.1":"Tv","bj.0":"I","ax.0":"I"}}'))
var y={a:B.L("E"),n:B.L("e5"),A:B.L("o<D>"),g:B.L("I"),o:B.L("Tv"),r:B.L("biS")}};
(a=>{a["AVfX0khsxNzK9VqaN3Res9hJdPg="]=a.current})($__dart_deferred_initializers__);