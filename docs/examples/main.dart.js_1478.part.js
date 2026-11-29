((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var C,B,F,A={
qn(d){var x=d.gV4()/255,w=d.gNA()/255,v=d.gS9()/255,u=Math.max(x,Math.max(w,v)),t=u-Math.min(x,Math.min(w,v)),s=d.gk7(),r=D.jdy(x,w,v,u,t),q=u===0?0:t/u
return new A.d_(s/255,r,q,u)},
d_:function d_(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
jfs(d,e,f){var x,w
switch(e.a){case 0:x=d.a
w=B.i.J(f,0,360)
d.su(new A.d_(x.a,w,x.c,x.d))
break
case 1:x=d.a
w=B.i.J(f,0,1)
d.su(new A.d_(x.a,x.b,w,x.d))
break
case 2:x=d.a
w=B.i.J(f,0,1)
d.su(new A.d_(x.a,x.b,x.c,w))
break
case 3:x=d.a
d.su(new A.d_(B.i.J(f,0,1),x.b,x.c,x.d))
break}},
j4N(d,e,f){return new A.aXy(e,d,f,null)},
jzz(d,e,f,g,h){return new A.a9L(e,d,h,f,g,null)},
r5:function r5(d,e){var _=this
_.a=d
_.M$=0
_.P$=e
_.ar$=_.au$=0},
dRf:function dRf(){},
hi:function hi(d,e){this.a=d
this.b=e},
aXy:function aXy(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
be4:function be4(){var _=this
_.d=!1
_.e=$
_.r=_.f=!1
_.c=_.a=null},
fKW:function fKW(d){this.a=d},
fKV:function fKV(d,e){this.a=d
this.b=e},
fKT:function fKT(d,e,f){this.a=d
this.b=e
this.c=f},
fKU:function fKU(d,e){this.a=d
this.b=e},
fKS:function fKS(d,e){this.a=d
this.b=e},
fKR:function fKR(d,e){this.a=d
this.b=e},
fKP:function fKP(d){this.a=d},
fKI:function fKI(d){this.a=d},
fKQ:function fKQ(d){this.a=d},
fKH:function fKH(d){this.a=d},
fKO:function fKO(d,e,f){this.a=d
this.b=e
this.c=f},
fKK:function fKK(d,e){this.a=d
this.b=e},
fKM:function fKM(d){this.a=d},
fKE:function fKE(d){this.a=d},
fKN:function fKN(d,e){this.a=d
this.b=e},
fKL:function fKL(d){this.a=d},
fKF:function fKF(d){this.a=d},
fKJ:function fKJ(d){this.a=d},
fKG:function fKG(d){this.a=d},
a9L:function a9L(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.w=h
_.a=i},
ctU:function ctU(){this.d=!1
this.c=this.a=null},
fL8:function fL8(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
fL6:function fL6(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
fL7:function fL7(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
fL2:function fL2(d){this.a=d},
fL4:function fL4(d){this.a=d},
fKX:function fKX(d){this.a=d},
fL5:function fL5(d){this.a=d},
fL3:function fL3(d){this.a=d},
fKY:function fKY(d){this.a=d},
fL1:function fL1(d){this.a=d},
fKZ:function fKZ(d){this.a=d},
fL_:function fL_(d){this.a=d},
fL0:function fL0(d,e){this.a=d
this.b=e}},E,I,K,G,D,H
C=c[0]
B=c[2]
F=c[292]
A=a.updateHolder(c[157],A)
E=c[354]
I=c[275]
K=c[314]
G=c[278]
D=c[290]
H=c[298]
A.d_.prototype={
bQ(){var x=this,w=x.d,v=x.c*w,u=x.b
return C.jcr(x.a,u,v,v*(1-Math.abs(B.i.a8(u/60,2)-1)),w-v)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.d_&&e.a===x.a&&e.b===x.b&&e.c===x.c&&e.d===x.d},
ga2(d){var x=this
return C.aP(x.a,x.b,x.c,x.d,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
E(d){var x=this
return"HSVColor("+C.ap(x.a)+", "+C.ap(x.b)+", "+C.ap(x.c)+", "+C.ap(x.d)+")"}}
A.r5.prototype={
sh_(d){var x=A.qn(d),w=x.c
this.su(w===0||x.d===0?new A.d_(x.a,this.a.b,w,x.d):x)},
gnG(){var x=this.a.bQ(),w=new A.dRf(),v="#"+C.ap(w.$1(x.b))+C.ap(w.$1(x.c))+C.ap(w.$1(x.d)),u=x.a
return u>=1?v:v+C.ap(w.$1(u))},
NL(d){var x,w,v,u,t,s,r=B.r.c_(d)
if(B.r.fW(r,"#"))r=B.r.fX(r,1)
x=C.eW("^[0-9a-fA-F]+$",!0,!1)
if(!x.b.test(r))return!1
if(r.length===3){x=C.a([],y.x)
for(w=r.split(""),v=w.length,u=0;u<v;++u){t=w[u]
x.push(t+t)}r=B.c.m_(x)}if(r.length===6)r+="FF"
if(r.length!==8)return!1
s=C.q5(r,16)
this.sh_(C.dd(((s&255)<<24|B.p.nW(s,8))>>>0))
return!0}}
A.hi.prototype={}
A.aXy.prototype={
p(){return new A.be4()},
e4(d,e){return this.d.$2(d,e)},
aqo(d,e){return this.e.$2(d,e)}}
A.be4.prototype={
aq(){var x,w=this
w.aC()
x=G.ol()
w.e!==$&&C.dg()
w.e=new G.nP(new A.fKW(w),x)},
l(){var x=this.e
x===$&&C.i()
x.l()
this.L()},
auU(d,e){var x,w,v=e.a
if(v<=0||e.b<=0)return
x=this.a.c
w=x.a
v=B.i.J(d.a/v,0,1)
x.su(new A.d_(w.a,w.b,v,B.i.J(1-d.b/e.b,0,1)))},
bfS(d,e){var x,w,v,u,t,s,r=this
if(!(e instanceof C.dG)&&!(e instanceof C.h5))return B.ai
r.a.toString
x=$.eD.fv$
x===$&&C.i()
x=x.a
w=C.a0(x).k("be<2>")
v=0.01*(new C.be(x,w).m(0,B.kd)||new C.be(x,w).m(0,B.kQ)?10:1)
u=r.a.c.a
t=e.b
if(t.i(0,B.bT)){x=r.a.c
w=u.c
s=x.a
w=B.i.J(w+v,0,1)
x.su(new A.d_(s.a,s.b,w,s.d))}else if(t.i(0,B.c1)){x=r.a.c
w=u.c
s=x.a
w=B.i.J(w-v,0,1)
x.su(new A.d_(s.a,s.b,w,s.d))}else if(t.i(0,B.bF)){x=r.a.c
w=u.d
s=x.a
w=B.i.J(w+v,0,1)
x.su(new A.d_(s.a,s.b,s.c,w))}else if(t.i(0,B.bs)){x=r.a.c
w=u.d
s=x.a
w=B.i.J(w-v,0,1)
x.su(new A.d_(s.a,s.b,s.c,w))}else return B.ai
return B.aO},
h(d){var x,w=C.X(d,H.L,y.t)
if(w==null)w=B.K
x=C.cP(d)
return C.h9(new D.eu(this.a.c,new A.fKT(this,w,x),null,null,y.q),B.O)}}
A.a9L.prototype={
p(){return new A.ctU()},
c7y(d,e,f){return this.e.$3(d,e,f)}}
A.ctU.prototype={
h(d){var x,w=this.a,v=w.d,u=w.c
w=C.X(d,H.L,y.t)
if(w==null)w=B.K
x=d.t(y.o).w
return new D.eu(u,new A.fL8(this,this.a.w,x===B.F,u,v,w),null,null,y.q)}}
var z=a.updateTypes(["x(n)","ec(bI,dx)","a6(c,d_,b?)"])
A.dRf.prototype={
$1(d){return B.r.dC(B.p.ms(B.i.ah(d*255),16),2,"0").toUpperCase()},
$S:16}
A.fKW.prototype={
$1(d){var x=this.a
return x.n(new A.fKV(x,d))},
$S:3}
A.fKV.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.fKT.prototype={
$3(d,e,f){var x,w,v,u,t=null,s=y.k,r=C.aD(s),q=this.a
if(q.d)r.H(0,B.w)
if(q.f)r.H(0,B.X)
if(q.r)r.D(0,C.cR([B.E,B.dA],s))
s=this.b
x=new A.fKU(s,e)
q.a.toString
s=s.gakT()
w=e.d
v=x.$1(w)
u=x.$1(B.i.J(w+0.1,0,1))
w=x.$1(B.i.J(w-0.1,0,1))
q.a.toString
x=q.e
x===$&&C.i()
return C.C(t,t,t,C.dj(!1,!1,D.pG(t,!1,C.cg(new F.a6(new A.fKO(q,new A.hi(e,r),e),t),B.aj,t,t,new A.fKP(q),new A.fKQ(q),t,!0),!0,t,!0,E.aDv,x.gqO(),t,t,t),t,t,t,t,!1,t,t,t,q.gbfR(),t,!0),!0,t,t,t,w,t,!1,t,!1,t,t,t,t,t,t,t,t,u,t,t,t,s,t,t,t,t,t,t,t,t,t,t,t,t,new A.fKR(q,e),t,t,t,t,t,new A.fKS(q,e),t,t,t,t,t,t,t,t,t,!0,t,t,this.c,t,t,t,t,B.l,v)},
$S:1086}
A.fKU.prototype={
$1(d){var x=this.a
return B.c.aM(C.a([x.Sr(B.dd1)+" "+C.zt(this.b.c,C.cd(x.gbf()),0),x.Sr(B.dd2)+" "+C.zt(d,C.cd(x.gbf()),0)],y.x),x.gx_())},
$S:16}
A.fKS.prototype={
$0(){var x=this.a.a.c,w=this.b.d+0.1,v=x.a,u=B.i.J(w,0,1)
x.su(new A.d_(v.a,v.b,v.c,u))
return w},
$S:0}
A.fKR.prototype={
$0(){var x=this.a.a.c,w=this.b.d-0.1,v=x.a,u=B.i.J(w,0,1)
x.su(new A.d_(v.a,v.b,v.c,u))
return w},
$S:0}
A.fKP.prototype={
$1(d){var x=this.a
return x.n(new A.fKI(x))},
$S:19}
A.fKI.prototype={
$0(){return this.a.f=!0},
$S:0}
A.fKQ.prototype={
$1(d){var x=this.a
return x.n(new A.fKH(x))},
$S:20}
A.fKH.prototype={
$0(){return this.a.f=!1},
$S:0}
A.fKO.prototype={
$2(d,e){var x=null,w=e.b,v=e.d,u=new C.I(w,v),t=this.a,s=this.b,r=this.c
return C.cE(B.at,new C.aB(B.P,x,B.a_,B.u,C.a([C.d6(0,t.a.e4(d,s),0,0,0),C.e_(x,C.P(t.a.aqo(d,s),x,x),40,x,r.c*w-20,x,(1-r.d)*v-20,40)],y.u),x),B.q,!1,x,x,x,x,x,x,x,x,x,x,x,x,new A.fKJ(t),new A.fKK(t,u),new A.fKL(t),new A.fKM(t),new A.fKN(t,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)},
$S:154}
A.fKK.prototype={
$1(d){return this.a.auU(d.b,this.b)},
$S:215}
A.fKM.prototype={
$1(d){var x=this.a
return x.n(new A.fKE(x))},
$S:45}
A.fKE.prototype={
$0(){return this.a.r=!0},
$S:0}
A.fKN.prototype={
$1(d){return this.a.auU(d.b,this.b)},
$S:37}
A.fKL.prototype={
$1(d){var x=this.a
return x.n(new A.fKF(x))},
$S:43}
A.fKF.prototype={
$0(){return this.a.r=!1},
$S:0}
A.fKJ.prototype={
$0(){var x=this.a
return x.n(new A.fKG(x))},
$S:0}
A.fKG.prototype={
$0(){return this.a.r=!1},
$S:0}
A.fL8.prototype={
$3(d,e,f){var x=this
return new F.a6(new A.fL6(x.a,x.b,x.c,x.d,x.e,e,x.f),null)},
$S:z+2}
A.fL6.prototype={
$2(a2,a3){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=a3.b,l=o.b,k=l.a,j=m-k,i=o.c,h=o.d,g=o.e,f=new A.fL7(j,l,i,h,g),e=o.f,d=g.be(e),a0=g===B.wu,a1=d/(a0?360:1)
d=o.a
x=d.d?K.m9:B.b0
w=l.b
v=k/2
v=C.e_(0,C.P(new C.u(1/0,n,new C.a1(!0,d.a.c7y(a2,g,e),n),n),n,n),n,n,v,v,0,n)
i=i?1-a1:a1
e=g.be(e)
u=a0?360:1
t=a0?1:0.01
s=a0?10:0.1
r=d.d
d.a.toString
q=o.r
p=q.Sr(g)
a0=a0?new A.fL_(q):q.gbZm()
return C.cg(C.cE(B.at,new C.u(m,w,new C.aB(B.P,n,B.a_,B.u,C.a([v,C.e_(n,I.AU(!1,B.J,d.a.f,n,n,r,n,B.kn,u,0,l,n,n,n,new A.fL0(h,g),n,s,a0,p,t,e),w,n,i*j,n,0,k)],y.u),n),n),B.q,!1,n,n,new A.fL1(d),new A.fL2(f),new A.fL3(d),new A.fL4(d),new A.fL5(f),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),x,n,n,n,n,n,!0)},
$S:191}
A.fL7.prototype={
$1(d){var x,w,v=this,u=v.a
if(u<=0)return
x=B.i.J((d-v.b.a/2)/u,0,1)
if(v.c)x=1-x
u=v.e
w=u===B.wu?360:1
A.jfs(v.d,u,x*w)},
$S:18}
A.fL2.prototype={
$1(d){return this.a.$1(d.b.a)},
$S:215}
A.fL4.prototype={
$1(d){var x=this.a
return x.n(new A.fKX(x))},
$S:45}
A.fKX.prototype={
$0(){return this.a.d=!0},
$S:0}
A.fL5.prototype={
$1(d){return this.a.$1(d.b.a)},
$S:37}
A.fL3.prototype={
$1(d){var x=this.a
return x.n(new A.fKY(x))},
$S:43}
A.fKY.prototype={
$0(){return this.a.d=!1},
$S:0}
A.fL1.prototype={
$0(){var x=this.a
return x.n(new A.fKZ(x))},
$S:0}
A.fKZ.prototype={
$0(){return this.a.d=!1},
$S:0}
A.fL_.prototype={
$1(d){return C.cG(B.i.ah(d),C.cd(this.a.gbf()),null,null)+"\xb0"},
$S:16}
A.fL0.prototype={
$1(d){return A.jfs(this.a,this.b,d)},
$S:18};(function installTearOffs(){var x=a._instance_1u,w=a._instance_2u
x(A.r5.prototype,"gb0g","NL",0)
w(A.be4.prototype,"gbfR","bfS",1)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.a_,[A.d_,A.hi])
w(A.r5,C.bu)
x(C.cj,[A.dRf,A.fKW,A.fKT,A.fKU,A.fKP,A.fKQ,A.fKK,A.fKM,A.fKN,A.fKL,A.fL8,A.fL7,A.fL2,A.fL4,A.fL5,A.fL3,A.fL_,A.fL0])
x(C.l,[A.aXy,A.a9L])
x(C.m,[A.be4,A.ctU])
x(C.da,[A.fKV,A.fKS,A.fKR,A.fKI,A.fKH,A.fKE,A.fKF,A.fKJ,A.fKG,A.fKX,A.fKY,A.fL1,A.fKZ])
x(C.d9,[A.fKO,A.fL6])})()
C.bO(b.typeUniverse,JSON.parse('{"aXy":{"l":[],"b":[]},"a9L":{"l":[],"b":[]},"r5":{"bu":["d_"],"a4":[]},"be4":{"m":["aXy"]},"ctU":{"m":["a9L"]}}'))
var y={o:C.G("dr"),x:C.G("o<n>"),u:C.G("o<b>"),t:C.G("dK"),q:C.G("eu<d_>"),k:C.G("S")};(function constants(){E.lG=new C.e(1,0.19607843137254902,0.3843137254901961,0.5490196078431373,B.d)
E.aDv=new C.rV("precise")})()};
(a=>{a["Ss3wKcF4itsPc4nFFOMDs9cO/0k="]=a.current})($__dart_deferred_initializers__);