((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var C,B,F,A={
wY(d,e,f,g,h,i,j,k,l,m,n,o,p,q){return new A.a_l(p,e,n,m,h,g,q,o,k,i,l,f,!1,j,null)},
ovD(d){return Math.max(0,d.b)},
h1:function h1(d,e){this.a=d
this.b=e},
tW:function tW(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
kW:function kW(d,e,f,g,h,i,j,k,l){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l},
a_l:function a_l(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var _=this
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
ca4:function ca4(d,e,f,g,h,i,j,k,l,m){var _=this
_.d=$
_.e=d
_.r=_.f=null
_.SY$=e
_.SZ$=f
_.yK$=g
_.a14$=h
_.wo$=i
_.a15$=j
_.Na$=k
_.cp$=l
_.al$=m
_.c=_.a=null},
jVY:function jVY(d){this.a=d},
jVX:function jVX(){},
jW_:function jW_(){},
jVZ:function jVZ(d,e,f){this.a=d
this.b=e
this.c=f},
jVW:function jVW(){},
jW3:function jW3(d){this.a=d},
jW0:function jW0(d,e){this.a=d
this.b=e},
jW1:function jW1(d,e){this.a=d
this.b=e},
jW2:function jW2(d){this.a=d},
cp5:function cp5(){},
erL:function erL(){}},D,G,H,E,I
C=c[0]
B=c[2]
F=c[361]
A=a.updateHolder(c[225],A)
D=c[347]
G=c[364]
H=c[359]
E=c[381]
I=c[637]
A.h1.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.h1&&e.a===this.a&&e.b===this.b},
ga7(d){return C.aH(this.a,this.b,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
N(d){return"RawPieSlice("+this.a+", "+C.aC(this.b)+")"}}
A.tW.prototype={}
A.kW.prototype={}
A.a_l.prototype={
p(){var x=null
return new A.ca4(E.bR,x,!1,!1,!1,x,!1,$,x,x)},
cT(d,e){return this.d.$2(d,e)}}
A.ca4.prototype={
gLt(){var x,w=this,v=w.d
if(v===$){x=C.i0(null,1,w)
x.eb()
x.f3$.E(0,new A.jVY(w))
w.d!==$&&C.aK()
w.d=x
v=x}return v},
ga3I(){return this.a.at},
gaeU(){return this.f!=null},
Mp(){return this.AU(null,null)},
aL(){this.aP()
this.aCz()},
an(d){var x,w,v,u,t=this
t.ar(d)
t.aGd(d.at)
if(C.bt(d.c,t.a.c))return
x=t.gLt()
w=x.x
w===$&&C.q()
t.e=t.VT(w,d)
x.st(0)
w=t.c
w.toString
w=D.bS(w)
v=t.a.ay
if(v==null)v=new D.cg(1,400)
D.h5(x,1,new D.m9(w).z9(v),I.bB,null)
u=t.f
if(u!=null&&!t.c_W(u)){t.f=null
t.sKA(null)
t.yK$=!1
x=t.a.z
if(x!=null)x.$1(null)}},
m(){this.gLt().m()
this.aAR()
this.bwa()},
c_W(d){var x
if(d>=0){x=this.a.c
x=d<x.length&&Math.max(0,x[d].b)>0}else x=!1
return x},
VT(d,e){var x,w,v,u,t=C.a([],y.l)
for(x=e.c,w=d>=1,v=0;v<x.length;++v){if(w)u=Math.max(0,x[v].b)
else{u=this.e
u=v<u.length?u[v]:0
u=C.bm(u,Math.max(0,x[v].b),d)
u.toString}t.push(u)}return t},
axn(d,e){var x=null,w=this.a.w
w=w==null?x:w.$1(d)
if(w==null){w=this.a.x
w=w==null?x:w.cZ(d,e)}return w==null?D.bq(d,D.b4(e.gao()),x,x):w},
aad(d,e){var x=B.d.aM(this.a.c,0,new A.jW_()),w=this.a.c[d],v=x===0?0:Math.max(0,w.b)/x
return e.a_C(D.kf(v,D.b4(e.gao()),0),w.a,this.axn(Math.max(0,w.b),e))},
ZB(d){var x,w,v=this,u=v.a,t=u.y
if(t!=null)return t
x=C.a([d.ayX(u.c.length)],y.k)
u=v.a.c
if(u.length!==0){w=new C.b2(u,A.oSG(),C.aM(u).l("b2<1,r>"))
x.push(d.RX(v.axn(w.bT(0,G.d_),d),v.axn(w.bT(0,E.aV),d)))}return B.d.aC(x,d.gjN())},
x3(d,e,f){var x,w=this,v=d==null
if(v)w.yK$=!1
x=d==w.f
if(x&&e==w.wo$)return
w.n(new A.jVZ(w,d,e))
if(x)return
x=w.a.z
if(x!=null)x.$1(d)
if(f&&!v){v=w.c
v.toString
D.E0(v,w.aad(d,D.T(v)))}},
AU(d,e){return this.x3(d,e,!1)},
cgR(d){var x,w,v,u,t,s,r,q,p,o=this.r
if(o==null)return null
x=d.b9(0,o.b)
w=x.gfZ()
if(w>o.c||w<o.d)return null
v=Math.atan2(x.a,-x.b)
if(v<0)v+=6.283185307179586
if(this.c.q(y.o).w===B.D)v=B.i.a5(6.283185307179586-v,6.283185307179586)
for(u=o.e,t=u.length,s=0,r=0;r<t;++r,s=p){q=u[r].c
p=s+q*2*3.141592653589793
if(q>0&&v>=s&&v<p)return r}return null},
H3(d,e){var x,w=d+e,v=this.a
for(;;){x=w>=0
if(!(x&&w<v.c.length))break
if(x){x=v.c
x=w<x.length&&Math.max(0,x[w].b)>0}else x=!1
if(x)return w
w+=e}return null},
Y5(d){var x,w,v,u=this,t=u.c.q(y.o).w,s=u.f,r=u.a.c.length
if(d.i(0,B.hR)){if(s==null)return B.aA
u.AU(null,null)
return B.b9}else if(d.i(0,B.cX)||d.i(0,B.d6)||d.i(0,B.cw)||d.i(0,B.bT)){if(!d.i(0,B.bT))x=d.i(0,B.cX)!==(t===B.D)&&!d.i(0,B.cw)
else x=!0
w=x?1:-1
if(s==null)v=u.H3(w>0?-1:r,w)
else{t=u.H3(s,w)
v=t==null?s:t}}else if(d.i(0,B.dM))v=u.H3(-1,1)
else if(d.i(0,B.dN))v=u.H3(r,-1)
else return B.aA
if(v!=null)u.x3(v,null,!0)
return B.b9},
bEK(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.c.q(y.o).w,k=l===B.D,j=m.a.f.a_(l).o9(new C.y(0,0,0+d.a,0+d.b)),i=Math.max(0,Math.min(j.c-j.a,j.d-j.b)/2),h=m.gLt().x
h===$&&C.q()
x=m.a
x.toString
w=m.VT(h,x)
v=B.d.aM(w,0,new A.jVW())
u=C.a([],y.h)
for(h=v===0,t=0,s=0;s<w.length;++s){r=h?0:w[s]/v
q=k?-1:1
u.push(new A.tW(m.a.c[s].a,w[s],r,-1.5707963267948966+q*t*2*3.141592653589793,q*r*2*3.141592653589793))
t+=r}p=m.f
if(p==null)o=null
else{h=u[p]
o=h.d+h.e/2}h=j.gb4()
x=m.a.r
n=o==null?null:j.gb4().au(0,new C.p(Math.cos(o),Math.sin(o)).bm(0,i))
return new A.kW(d,h,i,i*x,u,p,n,m.wo$,m.gaEF())},
h(d){var x,w,v,u,t,s,r=this,q=null,p=D.T(d),o=r.f,n=r.a.c.length,m=o==null,l=m?r.H3(-1,1):r.H3(o,1),k=m?r.H3(n,-1):r.H3(o,-1),j=r.a.e
m=m?r.ZB(p):r.aad(o,p)
r.a.toString
x=l==null
w=x?q:new A.jW0(r,l)
v=k==null
u=v?q:new A.jW1(r,k)
x=x?q:r.aad(l,p)
v=v?q:r.aad(k,p)
t=r.a
s=t.as
return r.bjb(!1,new F.a5(new A.jW2(r),q),t.Q,j,x,r.gY4(),w,u,s,new A.jW3(r),v,m)}}
A.cp5.prototype={
m(){var x=this,w=x.al$
if(w!=null)w.a4(x.gd1())
x.al$=null
x.R()},
bC(){this.bQ()
this.bR()
this.d2()}}
A.erL.prototype={}
var z=a.updateTypes(["f4(aS)","r(r,h1)","r(h1)"])
A.jVY.prototype={
$0(){return this.a.n(new A.jVX())},
$S:0}
A.jVX.prototype={
$0(){},
$S:0}
A.jW_.prototype={
$2(d,e){return d+Math.max(0,e.b)},
$S:z+1}
A.jVZ.prototype={
$0(){var x=this.a,w=this.b
x.f=w
x.sKA(w==null?null:this.c)},
$S:0}
A.jVW.prototype={
$2(d,e){return d+e},
$S:15}
A.jW3.prototype={
$2(d,e){var x=this.a
return x.AU(x.cgR(d),e)},
$S:394}
A.jW0.prototype={
$0(){return this.a.x3(this.b,null,!0)},
$S:0}
A.jW1.prototype={
$0(){return this.a.x3(this.b,null,!0)},
$S:0}
A.jW2.prototype={
$2(d,e){var x,w,v,u=e.b
u=isFinite(u)?u:300
x=e.d
x=isFinite(x)?x:u
w=this.a
v=w.r=w.bEK(new C.E(u,x))
return H.e8(w.a.cT(d,v),v.a)},
$S:32};(function aliases(){var x=A.cp5.prototype
x.bwa=x.m})();(function installTearOffs(){var x=a._static_1,w=a._instance_1u
x(A,"oSG","ovD",2)
w(A.ca4.prototype,"gY4","Y5",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inheritMany,u=a.inherit
v(C.a8,[A.h1,A.tW,A.kW])
u(A.a_l,C.k)
u(A.cp5,C.m)
u(A.erL,A.cp5)
u(A.ca4,A.erL)
v(C.dR,[A.jVY,A.jVX,A.jVZ,A.jW0,A.jW1])
v(C.dV,[A.jW_,A.jVW,A.jW3,A.jW2])
x(A.cp5,C.dt)
w(A.erL,D.aVh)})()
C.cy(b.typeUniverse,JSON.parse('{"a_l":{"k":[],"b":[]},"ca4":{"m":["a_l"]}}'))
var y={o:C.L("e2"),h:C.L("o<tW>"),k:C.L("o<l>"),l:C.L("o<r>")}};
(a=>{a["sZpzqCo6ZSgKnUvIkNtPlC4JhQs="]=a.current})($__dart_deferred_initializers__);