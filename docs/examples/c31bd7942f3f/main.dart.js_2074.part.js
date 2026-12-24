((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var C,B,F,G,A={
xM(d,e,f,g,h,i,j,k,l,m,n,o,p,q){return new A.Ta(p,e,n,m,h,g,q,o,k,i,l,f,!1,j,null)},
qct(d){return Math.max(0,d.b)},
hu:function hu(d,e){this.a=d
this.b=e},
ue:function ue(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lc:function lc(d,e,f,g,h,i,j,k,l){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l},
Ta:function Ta(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.y=k
_.z=l
_.Q=m
_.as=n
_.at=o
_.ax=p
_.ay=q
_.a=r},
cq3:function cq3(d,e,f,g,h,i,j,k,l,m){var _=this
_.d=$
_.e=d
_.r=_.f=null
_.WM$=e
_.WN$=f
_.AL$=g
_.a68$=h
_.yk$=i
_.a69$=j
_.Qi$=k
_.c_$=l
_.aj$=m
_.c=_.a=null},
l_e:function l_e(d){this.a=d},
l_d:function l_d(){},
l_g:function l_g(){},
l_f:function l_f(d,e,f){this.a=d
this.b=e
this.c=f},
l_c:function l_c(){},
l_k:function l_k(d){this.a=d},
l_h:function l_h(d,e){this.a=d
this.b=e},
l_i:function l_i(d,e){this.a=d
this.b=e},
l_j:function l_j(d){this.a=d},
cH7:function cH7(){},
ePP:function ePP(){}},D,H,I,E
C=c[0]
B=c[2]
F=c[610]
G=c[391]
A=a.updateHolder(c[247],A)
D=c[365]
H=c[394]
I=c[388]
E=c[405]
A.hu.prototype={
j(d,e){if(e==null)return!1
return e instanceof A.hu&&e.a===this.a&&e.b===this.b},
ga8(d){return C.aM(this.a,this.b,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
N(d){return"RawPieSlice("+this.a+", "+C.aJ(this.b)+")"}}
A.ue.prototype={}
A.lc.prototype={}
A.Ta.prototype={
p(){var x=null
return new A.cq3(E.bQ,x,!1,!1,!1,x,!1,$,x,x)},
d4(d,e){return this.d.$2(d,e)}}
A.cq3.prototype={
gOm(){var x,w=this,v=w.d
if(v===$){x=C.i1(null,1,w)
x.e5()
x.dL$.G(0,new A.l_e(w))
w.d!==$&&C.aF()
w.d=x
v=x}return v},
ga95(){return this.a.at},
galS(){return this.f!=null},
Ps(){return this.D4(null,null)},
aM(){this.aV()
this.aLK()},
ao(d){var x,w,v,u,t=this
t.az(d)
t.aQ2(d.at)
if(C.bA(d.c,t.a.c))return
x=t.gOm()
w=x.x
w===$&&C.r()
t.e=t.a_1(w,d)
x.st(0)
w=t.c
w.toString
w=D.c2(w)
v=t.a.ay
if(v==null)v=new D.ct(1,400)
D.hA(x,1,new D.mR(w).Bb(v),F.bG,null)
u=t.f
if(u!=null&&!t.cjM(u)){t.f=null
t.sNp(null)
t.AL$=!1
x=t.a.z
if(x!=null)x.$1(null)}},
l(){this.gOm().l()
this.aJW()
this.bMW()},
cjM(d){var x
if(d>=0){x=this.a.c
x=d<x.length&&Math.max(0,x[d].b)>0}else x=!1
return x},
a_1(d,e){var x,w,v,u,t=C.a([],y.l)
for(x=e.c,w=d>=1,v=0;v<x.length;++v){if(w)u=Math.max(0,x[v].b)
else{u=this.e
u=v<u.length?u[v]:0
u=C.bt(u,Math.max(0,x[v].b),d)
u.toString}t.push(u)}return t},
aGy(d,e){var x=null,w=this.a.w
w=w==null?x:w.$1(d)
if(w==null){w=this.a.x
w=w==null?x:w.d7(d,e)}return w==null?D.by(d,D.bg(e.gar()),x,x):w},
agL(d,e){var x=B.d.aT(this.a.c,0,new A.l_g()),w=this.a.c[d],v=x===0?0:Math.max(0,w.b)/x
return e.a4B(D.kv(v,D.bg(e.gar()),0),w.a,this.aGy(Math.max(0,w.b),e))},
a3l(d){var x,w,v=this,u=v.a,t=u.y
if(t!=null)return t
x=C.a([d.aI2(u.c.length)],y.k)
u=v.a.c
if(u.length!==0){w=new C.ba(u,A.qB3(),C.aO(u).m("ba<1,q>"))
x.push(d.HM(v.aGy(w.bQ(0,H.d_),d),v.aGy(w.bQ(0,E.aX),d)))}return B.d.an(x,d.gkg())},
z0(d,e,f){var x,w=this,v=d==null
if(v)w.AL$=!1
x=d==w.f
if(x&&e==w.yk$)return
w.n(new A.l_f(w,d,e))
if(x)return
x=w.a.z
if(x!=null)x.$1(d)
if(f&&!v){v=w.c
v.toString
D.Gp(v,w.agL(d,D.W(v)))}},
D4(d,e){return this.z0(d,e,!1)},
cDc(d){var x,w,v,u,t,s,r,q,p,o=this.r
if(o==null)return null
x=d.b3(0,o.b)
w=x.gfM()
if(w>o.c||w<o.d)return null
v=Math.atan2(x.a,-x.b)
if(v<0)v+=6.283185307179586
if(this.c.q(y.o).w===B.B)v=B.h.a7(6.283185307179586-v,6.283185307179586)
for(u=o.e,t=u.length,s=0,r=0;r<t;++r,s=p){q=u[r].c
p=s+q*2*3.141592653589793
if(q>0&&v>=s&&v<p)return r}return null},
JD(d,e){var x,w=d+e,v=this.a
for(;;){x=w>=0
if(!(x&&w<v.c.length))break
if(x){x=v.c
x=w<x.length&&Math.max(0,x[w].b)>0}else x=!1
if(x)return w
w+=e}return null},
a1D(d){var x,w,v,u=this,t=u.c.q(y.o).w,s=u.f,r=u.a.c.length
if(d.j(0,B.hX)){if(s==null)return B.aA
u.D4(null,null)
return B.bb}else if(d.j(0,B.cK)||d.j(0,B.d5)||d.j(0,B.cu)||d.j(0,B.bU)){if(!d.j(0,B.bU))x=d.j(0,B.cK)!==(t===B.B)&&!d.j(0,B.cu)
else x=!0
w=x?1:-1
if(s==null)v=u.JD(w>0?-1:r,w)
else{t=u.JD(s,w)
v=t==null?s:t}}else if(d.j(0,B.dY))v=u.JD(-1,1)
else if(d.j(0,B.e0))v=u.JD(r,-1)
else return B.aA
if(v!=null)u.z0(v,null,!0)
return B.bb},
bWc(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.c.q(y.o).w,k=l===B.B,j=m.a.f.a4(l).op(new C.x(0,0,0+d.a,0+d.b)),i=Math.max(0,Math.min(j.c-j.a,j.d-j.b)/2),h=m.gOm().x
h===$&&C.r()
x=m.a
x.toString
w=m.a_1(h,x)
v=B.d.aT(w,0,new A.l_c())
u=C.a([],y.h)
for(h=v===0,t=0,s=0;s<w.length;++s){r=h?0:w[s]/v
q=k?-1:1
u.push(new A.ue(m.a.c[s].a,w[s],r,-1.5707963267948966+q*t*2*3.141592653589793,q*r*2*3.141592653589793))
t+=r}p=m.f
if(p==null)o=null
else{h=u[p]
o=h.d+h.e/2}h=j.gaW()
x=m.a.r
n=o==null?null:j.gaW().av(0,new C.p(Math.cos(o),Math.sin(o)).bj(0,i))
return new A.lc(d,h,i,i*x,u,p,n,m.yk$,m.gaOl())},
h(d){var x,w,v,u,t,s,r=this,q=null,p=D.W(d),o=r.f,n=r.a.c.length,m=o==null,l=m?r.JD(-1,1):r.JD(o,1),k=m?r.JD(n,-1):r.JD(o,-1),j=r.a.e
m=m?r.a3l(p):r.agL(o,p)
r.a.toString
x=l==null
w=x?q:new A.l_h(r,l)
v=k==null
u=v?q:new A.l_i(r,k)
x=x?q:r.agL(l,p)
v=v?q:r.agL(k,p)
t=r.a
s=t.as
return r.bxY(!1,new G.a5(new A.l_j(r),q),t.Q,j,x,r.ga1C(),w,u,s,new A.l_k(r),v,m)}}
A.cH7.prototype={
l(){var x=this,w=x.aj$
if(w!=null)w.a0(x.gcV())
x.aj$=null
x.R()},
bq(){this.bB()
this.bC()
this.cW()}}
A.ePP.prototype={}
var z=a.updateTypes(["fj(b0)","q(q,hu)","q(hu)"])
A.l_e.prototype={
$0(){return this.a.n(new A.l_d())},
$S:0}
A.l_d.prototype={
$0(){},
$S:0}
A.l_g.prototype={
$2(d,e){return d+Math.max(0,e.b)},
$S:z+1}
A.l_f.prototype={
$0(){var x=this.a,w=this.b
x.f=w
x.sNp(w==null?null:this.c)},
$S:0}
A.l_c.prototype={
$2(d,e){return d+e},
$S:14}
A.l_k.prototype={
$2(d,e){var x=this.a
return x.D4(x.cDc(d),e)},
$S:491}
A.l_h.prototype={
$0(){return this.a.z0(this.b,null,!0)},
$S:0}
A.l_i.prototype={
$0(){return this.a.z0(this.b,null,!0)},
$S:0}
A.l_j.prototype={
$2(d,e){var x,w,v,u=e.b
u=isFinite(u)?u:300
x=e.d
x=isFinite(x)?x:u
w=this.a
v=w.r=w.bWc(new C.E(u,x))
return I.ej(w.a.d4(d,v),v.a)},
$S:33};(function aliases(){var x=A.cH7.prototype
x.bMW=x.l})();(function installTearOffs(){var x=a._static_1,w=a._instance_1u
x(A,"qB3","qct",2)
w(A.cq3.prototype,"ga1C","a1D",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inheritMany,u=a.inherit
v(C.a8,[A.hu,A.ue,A.lc])
u(A.Ta,C.k)
u(A.cH7,C.l)
u(A.ePP,A.cH7)
u(A.cq3,A.ePP)
v(C.dY,[A.l_e,A.l_d,A.l_f,A.l_h,A.l_i])
v(C.dU,[A.l_g,A.l_c,A.l_k,A.l_j])
x(A.cH7,C.dq)
w(A.ePP,D.b4D)})()
C.cv(b.typeUniverse,JSON.parse('{"Ta":{"k":[],"b":[]},"cq3":{"l":["Ta"]}}'))
var y={o:C.M("e7"),h:C.M("o<ue>"),k:C.M("o<m>"),l:C.M("o<q>")}};
(a=>{a["qOqCIVRVwQ8gYlcK1Sc9LQeOlk0="]=a.current})($__dart_deferred_initializers__);