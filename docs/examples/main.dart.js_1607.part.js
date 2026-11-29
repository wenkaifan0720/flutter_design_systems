((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var C,B,G,H,A={
RU(d,e,f,g,h,i,j,k,l,m,n,o){return new A.b3C(m,d,k,j,h,g,o,l,i,f,e,n,null)},
klO(d){return Math.max(0,d.b)},
jr:function jr(d,e){this.a=d
this.b=e},
En:function En(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
qv:function qv(d,e,f,g,h,i,j,k,l){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l},
b3C:function b3C(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.y=k
_.z=l
_.as=m
_.ax=n
_.ay=o
_.a=p},
bmb:function bmb(d,e,f,g,h,i,j,k){var _=this
_.d=$
_.e=d
_.r=_.f=null
_.Ua$=e
_.Ub$=f
_.yU$=g
_.a4H$=h
_.w_$=i
_.c2$=j
_.aj$=k
_.c=_.a=null},
hdG:function hdG(d){this.a=d},
hdF:function hdF(){},
hdI:function hdI(){},
hdH:function hdH(d,e,f){this.a=d
this.b=e
this.c=f},
hdE:function hdE(){},
hdM:function hdM(d){this.a=d},
hdJ:function hdJ(d,e){this.a=d
this.b=e},
hdK:function hdK(d,e){this.a=d
this.b=e},
hdL:function hdL(d){this.a=d},
bxW:function bxW(){},
d4O:function d4O(){}},I,D,K,E,F,L
C=c[0]
B=c[2]
G=c[298]
H=c[477]
A=a.updateHolder(c[126],A)
I=c[171]
D=c[284]
K=c[296]
E=c[309]
F=c[304]
L=c[310]
A.jr.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.jr&&e.a===this.a&&e.b===this.b},
ga2(d){return C.aS(this.a,this.b,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
D(d){return"RawPieSlice("+this.a+", "+C.at(this.b)+")"}}
A.En.prototype={}
A.qv.prototype={}
A.b3C.prototype={
p(){var x=null
return new A.bmb(E.b8,x,!1,!1,!1,x,x,x)},
dG(d,e){return this.d.$2(d,e)}}
A.bmb.prototype={
gFW(){var x,w=this,v=w.d
if(v===$){x=C.fu(null,1,w)
x.e9()
x.fu$.I(0,new A.hdG(w))
w.d!==$&&C.aI()
w.d=x
v=x}return v},
ga8m(){return this.a.as},
gaoy(){return this.f!=null},
LD(){return this.Gl(null,null)},
ar(){this.aC()
this.gG1().ah(this.gOZ())},
ai(d){var x,w,v,u,t,s=this
s.am(d)
s.b_N(d.as)
if(C.bM(d.c,s.a.c))return
x=s.gFW()
w=x.x
w===$&&C.m()
s.e=s.Ps(w,d)
x.sq(0)
w=s.c
w.toString
w=D.bl(w)
v=s.a
u=v.ax
v=v.ay
D.et(x,1,C.im(1,w?1:u,v),H.b5,null)
t=s.f
if(t!=null&&!s.bza(t)){s.f=null
s.sOC(null)
s.yU$=!1
x=s.a.z
if(x!=null)x.$1(null)}},
l(){this.gFW().l()
this.aVg()
this.bae()},
bza(d){var x
if(d>=0){x=this.a.c
x=d<x.length&&Math.max(0,x[d].b)>0}else x=!1
return x},
Ps(d,e){var x,w,v,u,t=C.a([],y.l)
for(x=e.c,w=d>=1,v=0;v<x.length;++v){if(w)u=Math.max(0,x[v].b)
else{u=this.e
u=v<u.length?u[v]:0
u=C.bu(u,Math.max(0,x[v].b),d)
u.toString}t.push(u)}return t},
akF(d,e){var x=null,w=this.a.w
w=w==null?x:w.$1(d)
if(w==null){w=this.a.x
w=w==null?x:w.pG(d,e)}return w==null?C.cm(d,C.c_(e.gaT()),x,x):w},
a0V(d,e){var x=B.e.b_(this.a.c,0,new A.hdI()),w=this.a.c[d],v=x===0?0:Math.max(0,w.b)/x
return e.a36(C.u0(v,C.c_(e.gaT()),0),w.a,this.akF(Math.max(0,w.b),e))},
ajn(d){var x,w,v=this,u=v.a,t=u.y
if(t!=null)return t
x=C.a([d.alQ(u.c.length)],y.k)
u=v.a.c
if(u.length!==0){w=new C.aY(u,A.kzt(),C.aE(u).k("aY<1,q>"))
x.push(d.SZ(v.akF(w.cS(0,L.e8),d),v.akF(w.cS(0,E.bx),d)))}return B.e.aL(x,d.gxm())},
Ak(d,e,f){var x,w=this,v=d==null
if(v)w.yU$=!1
x=d==w.f
if(x&&e==w.w_$)return
w.n(new A.hdH(w,d,e))
if(x)return
x=w.a.z
if(x!=null)x.$1(d)
if(f&&!v){v=w.c
v.toString
x=C.V(v,F.J,y.d)
D.Ay(v,w.a0V(d,x==null?B.I:x))}},
Gl(d,e){return this.Ak(d,e,!1)},
bNt(d){var x,w,v,u,t,s,r,q,p,o=this.r
if(o==null)return null
x=d.aX(0,o.b)
w=x.ghi()
if(w>o.c||w<o.d)return null
v=Math.atan2(x.a,-x.b)
if(v<0)v+=6.283185307179586
if(this.c.u(y.o).w===B.E)v=B.i.a5(6.283185307179586-v,6.283185307179586)
for(u=o.e,t=u.length,s=0,r=0;r<t;++r,s=p){q=u[r].c
p=s+q*2*3.141592653589793
if(q>0&&v>=s&&v<p)return r}return null},
Cf(d,e){var x,w=d+e,v=this.a
for(;;){x=w>=0
if(!(x&&w<v.c.length))break
if(x){x=v.c
x=w<x.length&&Math.max(0,x[w].b)>0}else x=!1
if(x)return w
w+=e}return null},
afA(d){var x,w,v,u=this,t=u.c.u(y.o).w,s=u.f,r=u.a.c.length
if(d.i(0,B.fK)){if(s==null)return B.aj
u.Gl(null,null)
return B.aP}else if(d.i(0,B.bZ)||d.i(0,B.cg)||d.i(0,B.bJ)||d.i(0,B.bw)){if(!d.i(0,B.bw))x=d.i(0,B.bZ)!==(t===B.E)&&!d.i(0,B.bJ)
else x=!0
w=x?1:-1
if(s==null)v=u.Cf(w>0?-1:r,w)
else{t=u.Cf(s,w)
v=t==null?s:t}}else if(d.i(0,B.cS))v=u.Cf(-1,1)
else if(d.i(0,B.d0))v=u.Cf(r,-1)
else return B.aj
if(v!=null)u.Ak(v,null,!0)
return B.aP},
bgw(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.c.u(y.o).w===B.E,k=m.a.f.p5(new C.D(0,0,0+d.a,0+d.b)),j=Math.max(0,Math.min(k.c-k.a,k.d-k.b)/2),i=m.gFW().x
i===$&&C.m()
x=m.a
x.toString
w=m.Ps(i,x)
v=B.e.b_(w,0,new A.hdE())
u=C.a([],y.h)
for(i=v===0,t=0,s=0;s<w.length;++s){r=i?0:w[s]/v
q=l?-1:1
u.push(new A.En(m.a.c[s].a,w[s],r,-1.5707963267948966+q*t*2*3.141592653589793,q*r*2*3.141592653589793))
t+=r}p=m.f
if(p==null)o=null
else{i=u[p]
o=i.d+i.e/2}i=k.gbE()
x=m.a.r
n=o==null?null:k.gbE().aG(0,new C.t(Math.cos(o),Math.sin(o)).bl(0,j))
return new A.qv(d,i,j,j*x,u,p,n,m.w_$,m.gaZd())},
h(d){var x,w,v,u,t,s,r,q,p,o,n=this,m=null,l=C.V(d,F.J,y.d)
if(l==null)l=B.I
x=n.f
w=n.a.c.length
v=x==null
u=v?n.Cf(-1,1):n.Cf(x,1)
t=v?n.Cf(w,-1):n.Cf(x,-1)
s=n.a.e
v=v?n.ajn(l):n.a0V(x,l)
n.a.toString
r=u==null
q=r?m:new A.hdJ(n,u)
p=t==null
o=p?m:new A.hdK(n,t)
r=r?m:n.a0V(u,l)
l=p?m:n.a0V(t,l)
n.a.toString
return n.aZc(!1,new G.a6(new A.hdL(n),m),s,r,n.gafz(),q,o,m,new A.hdM(n),l,v)}}
A.bxW.prototype={
l(){var x=this,w=x.aj$
if(w!=null)w.V(x.gcH())
x.aj$=null
x.L()},
bt(){this.bD()
this.bC()
this.cI()}}
A.d4O.prototype={}
var z=a.updateTypes(["ei(aD)","q(q,jr)","q(jr)"])
A.hdG.prototype={
$0(){return this.a.n(new A.hdF())},
$S:0}
A.hdF.prototype={
$0(){},
$S:0}
A.hdI.prototype={
$2(d,e){return d+Math.max(0,e.b)},
$S:z+1}
A.hdH.prototype={
$0(){var x=this.a,w=this.b
x.f=w
x.sOC(w==null?null:this.c)},
$S:0}
A.hdE.prototype={
$2(d,e){return d+e},
$S:13}
A.hdM.prototype={
$2(d,e){var x=this.a
return x.Gl(x.bNt(d),e)},
$S:620}
A.hdJ.prototype={
$0(){return this.a.Ak(this.b,null,!0)},
$S:0}
A.hdK.prototype={
$0(){return this.a.Ak(this.b,null,!0)},
$S:0}
A.hdL.prototype={
$2(d,e){var x,w,v,u=e.b
u=isFinite(u)?u:300
x=e.d
x=isFinite(x)?x:u
w=this.a
v=w.r=w.bgw(new C.K(u,x))
return K.l7(w.a.dG(d,v),v.a)},
$S:62};(function aliases(){var x=A.bxW.prototype
x.bae=x.l})();(function installTearOffs(){var x=a._static_1,w=a._instance_1u
x(A,"kzt","klO",2)
w(A.bmb.prototype,"gafz","afA",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inheritMany,u=a.inherit
v(C.a0,[A.jr,A.En,A.qv])
u(A.b3C,C.k)
u(A.bxW,C.l)
u(A.d4O,A.bxW)
u(A.bmb,A.d4O)
v(C.d9,[A.hdG,A.hdF,A.hdH,A.hdJ,A.hdK])
v(C.d8,[A.hdI,A.hdE,A.hdM,A.hdL])
x(A.bxW,C.d2)
w(A.d4O,I.aKQ)})()
C.bP(b.typeUniverse,JSON.parse('{"b3C":{"k":[],"b":[]},"bmb":{"l":["b3C"]}}'))
var y={o:C.G("dn"),h:C.G("p<En>"),k:C.G("p<n>"),l:C.G("p<q>"),d:C.G("dN")}};
(a=>{a["lhc4gI3fpS0O83Z8llPwiKB51G4="]=a.current})($__dart_deferred_initializers__);