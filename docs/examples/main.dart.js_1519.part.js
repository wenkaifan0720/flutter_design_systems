((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var C,B,G,H,A={
ax9(d,e,f,g,h,i,j,k,l,m,n,o){return new A.aXP(m,d,k,j,h,g,o,l,i,f,e,n,null)},
jFv(d){return Math.max(0,d.b)},
lL:function lL(d,e){this.a=d
this.b=e},
L5:function L5(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
tw:function tw(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.x=j},
aXP:function aXP(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
bee:function bee(d,e,f,g,h,i,j,k){var _=this
_.d=$
_.e=d
_.r=_.f=null
_.Tw$=e
_.Tx$=f
_.yv$=g
_.a3L$=h
_.wO$=i
_.ca$=j
_.al$=k
_.c=_.a=null},
fN6:function fN6(d){this.a=d},
fN5:function fN5(){},
fN8:function fN8(){},
fN7:function fN7(d,e,f){this.a=d
this.b=e
this.c=f},
fN4:function fN4(){},
fNc:function fNc(d){this.a=d},
fN9:function fN9(d,e){this.a=d
this.b=e},
fNa:function fNa(d,e){this.a=d
this.b=e},
fNb:function fNb(d){this.a=d},
bps:function bps(){},
cQM:function cQM(){}},I,D,K,E,F,L
C=c[0]
B=c[2]
G=c[292]
H=c[469]
A=a.updateHolder(c[110],A)
I=c[152]
D=c[278]
K=c[290]
E=c[303]
F=c[298]
L=c[304]
A.lL.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.lL&&e.a===this.a&&e.b===this.b},
ga2(d){return C.aP(this.a,this.b,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
E(d){return"RawPieSlice("+this.a+", "+C.ap(this.b)+")"}}
A.L5.prototype={}
A.tw.prototype={}
A.aXP.prototype={
p(){var x=null
return new A.bee(E.b5,x,!1,!1,!1,x,x,x)},
e4(d,e){return this.d.$2(d,e)}}
A.bee.prototype={
gFx(){var x,w=this,v=w.d
if(v===$){x=C.fF(null,1,w)
x.e2()
x.fn$.H(0,new A.fN6(w))
w.d!==$&&C.aK()
w.d=x
v=x}return v},
ga7n(){return this.a.as},
ganp(){return this.f!=null},
Lb(){return this.FY(null,null)},
aq(){this.aC()
this.gFD().af(this.gOw())},
ai(d){var x,w,v,u,t,s=this
s.ao(d)
s.aYZ(d.as)
if(C.c_(d.c,s.a.c))return
x=s.gFx()
w=x.x
w===$&&C.i()
s.e=s.OX(w,d)
x.su(0)
w=s.c
w.toString
w=D.bn(w)
v=s.a
u=v.ax
v=v.ay
D.ex(x,1,C.iV(1,w?1:u,v),H.b3,null)
t=s.f
if(t!=null&&!s.bwG(t)){s.f=null
s.sOa(null)
s.yv$=!1
x=s.a.z
if(x!=null)x.$1(null)}},
l(){this.gFx().l()
this.aTq()
this.b8h()},
bwG(d){var x
if(d>=0){x=this.a.c
x=d<x.length&&Math.max(0,x[d].b)>0}else x=!1
return x},
OX(d,e){var x,w,v,u,t=C.a([],y.l)
for(x=e.c,w=d>=1,v=0;v<x.length;++v){if(w)u=Math.max(0,x[v].b)
else{u=this.e
u=v<u.length?u[v]:0
u=C.bs(u,Math.max(0,x[v].b),d)
u.toString}t.push(u)}return t},
ajv(d,e){var x=null,w=this.a.w
w=w==null?x:w.$1(d)
if(w==null){w=this.a.x
w=w==null?x:w.pu(d,e)}return w==null?C.cG(d,C.cd(e.gbf()),x,x):w},
a06(d,e){var x=B.c.bb(this.a.c,0,new A.fN8()),w=this.a.c[d],v=x===0?0:Math.max(0,w.b)/x
return e.a2c(C.zt(v,C.cd(e.gbf()),0),w.a,this.ajv(Math.max(0,w.b),e))},
aid(d){var x,w,v=this,u=v.a,t=u.y
if(t!=null)return t
x=C.a([d.akI(u.c.length)],y.k)
u=v.a.c
if(u.length!==0){w=new C.aX(u,A.jSb(),C.aE(u).k("aX<1,q>"))
x.push(d.Si(v.ajv(w.cW(0,L.ef),d),v.ajv(w.cW(0,E.bt),d)))}return B.c.aM(x,d.gx_())},
zX(d,e,f){var x,w=this,v=d==null
if(v)w.yv$=!1
x=d==w.f
if(x&&e==w.wO$)return
w.n(new A.fN7(w,d,e))
if(x)return
x=w.a.z
if(x!=null)x.$1(d)
if(f&&!v){v=w.c
v.toString
x=C.X(v,F.L,y.d)
D.zy(v,w.a06(d,x==null?B.K:x))}},
FY(d,e){return this.zX(d,e,!1)},
bKK(d){var x,w,v,u,t,s,r,q,p,o=this.r
if(o==null)return null
x=d.aV(0,o.b)
w=x.ghB()
if(w>o.c||w<o.d)return null
v=Math.atan2(x.a,-x.b)
if(v<0)v+=6.283185307179586
if(this.c.t(y.o).w===B.F)v=B.i.a8(6.283185307179586-v,6.283185307179586)
for(u=o.e,t=u.length,s=0,r=0;r<t;++r,s=p){q=u[r].c
p=s+q*2*3.141592653589793
if(q>0&&v>=s&&v<p)return r}return null},
BQ(d,e){var x,w=d+e,v=this.a
for(;;){x=w>=0
if(!(x&&w<v.c.length))break
if(x){x=v.c
x=w<x.length&&Math.max(0,x[w].b)>0}else x=!1
if(x)return w
w+=e}return null},
aez(d){var x,w,v,u=this,t=u.c.t(y.o).w,s=u.f,r=u.a.c.length
if(d.i(0,B.fu)){if(s==null)return B.ai
u.FY(null,null)
return B.aO}else if(d.i(0,B.bT)||d.i(0,B.c1)||d.i(0,B.bF)||d.i(0,B.bs)){if(!d.i(0,B.bs))x=d.i(0,B.bT)!==(t===B.F)&&!d.i(0,B.bF)
else x=!0
w=x?1:-1
if(s==null)v=u.BQ(w>0?-1:r,w)
else{t=u.BQ(s,w)
v=t==null?s:t}}else if(d.i(0,B.cI))v=u.BQ(-1,1)
else if(d.i(0,B.cQ))v=u.BQ(r,-1)
else return B.ai
if(v!=null)u.zX(v,null,!0)
return B.aO},
bek(d){var x,w,v,u,t,s,r,q,p,o,n=this,m=n.c.t(y.o).w===B.F,l=n.a.f.oJ(new C.E(0,0,0+d.a,0+d.b)),k=Math.max(0,Math.min(l.c-l.a,l.d-l.b)/2),j=n.gFx().x
j===$&&C.i()
x=n.a
x.toString
w=n.OX(j,x)
v=B.c.bb(w,0,new A.fN4())
u=C.a([],y.h)
for(j=v===0,t=0,s=0;s<w.length;++s){r=j?0:w[s]/v
q=m?-1:1
u.push(new A.L5(n.a.c[s].a,w[s],r,-1.5707963267948966+q*t*2*3.141592653589793,q*r*2*3.141592653589793))
t+=r}p=n.f
if(p==null)o=null
else{j=u[p]
o=j.d+j.e/2}j=l.gbY()
x=n.a.r
if(o!=null)l.gbY().aF(0,new C.t(Math.cos(o),Math.sin(o)).bo(0,k))
return new A.tw(d,j,k,k*x,u,p,n.gaXp())},
h(d){var x,w,v,u,t,s,r,q,p,o,n=this,m=null,l=C.X(d,F.L,y.d)
if(l==null)l=B.K
x=n.f
w=n.a.c.length
v=x==null
u=v?n.BQ(-1,1):n.BQ(x,1)
t=v?n.BQ(w,-1):n.BQ(x,-1)
s=n.a.e
v=v?n.aid(l):n.a06(x,l)
n.a.toString
r=u==null
q=r?m:new A.fN9(n,u)
p=t==null
o=p?m:new A.fNa(n,t)
r=r?m:n.a06(u,l)
l=p?m:n.a06(t,l)
n.a.toString
return n.aXo(!1,new G.a6(new A.fNb(n),m),s,r,n.gaey(),q,o,m,new A.fNc(n),l,v)}}
A.bps.prototype={
l(){var x=this,w=x.al$
if(w!=null)w.V(x.gcT())
x.al$=null
x.L()},
bx(){this.bE()
this.bD()
this.cU()}}
A.cQM.prototype={}
var z=a.updateTypes(["ec(ax)","q(q,lL)","q(lL)"])
A.fN6.prototype={
$0(){return this.a.n(new A.fN5())},
$S:0}
A.fN5.prototype={
$0(){},
$S:0}
A.fN8.prototype={
$2(d,e){return d+Math.max(0,e.b)},
$S:z+1}
A.fN7.prototype={
$0(){var x=this.a,w=this.b
x.f=w
x.sOa(w==null?null:this.c)},
$S:0}
A.fN4.prototype={
$2(d,e){return d+e},
$S:13}
A.fNc.prototype={
$2(d,e){var x=this.a
return x.FY(x.bKK(d),e)},
$S:611}
A.fN9.prototype={
$0(){return this.a.zX(this.b,null,!0)},
$S:0}
A.fNa.prototype={
$0(){return this.a.zX(this.b,null,!0)},
$S:0}
A.fNb.prototype={
$2(d,e){var x,w,v,u=e.b
u=isFinite(u)?u:300
x=e.d
x=isFinite(x)?x:u
w=this.a
v=w.r=w.bek(new C.I(u,x))
return K.ld(w.a.e4(d,v),v.a)},
$S:61};(function aliases(){var x=A.bps.prototype
x.b8h=x.l})();(function installTearOffs(){var x=a._static_1,w=a._instance_1u
x(A,"jSb","jFv",2)
w(A.bee.prototype,"gaey","aez",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inheritMany,u=a.inherit
v(C.a_,[A.lL,A.L5,A.tw])
u(A.aXP,C.l)
u(A.bps,C.m)
u(A.cQM,A.bps)
u(A.bee,A.cQM)
v(C.da,[A.fN6,A.fN5,A.fN7,A.fN9,A.fNa])
v(C.d9,[A.fN8,A.fN4,A.fNc,A.fNb])
x(A.bps,C.d7)
w(A.cQM,I.aEV)})()
C.bO(b.typeUniverse,JSON.parse('{"aXP":{"l":[],"b":[]},"bee":{"m":["aXP"]}}'))
var y={o:C.G("dr"),h:C.G("o<L5>"),k:C.G("o<n>"),l:C.G("o<q>"),d:C.G("dK")}};
(a=>{a["FwLEngSfM4dWS8igDY1li2kBaDQ="]=a.current})($__dart_deferred_initializers__);