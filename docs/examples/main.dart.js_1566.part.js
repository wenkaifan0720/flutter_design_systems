((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var C,B,F,A={
oR(d){var x=d.gVJ()/255,w=d.gO1()/255,v=d.gSQ()/255,u=Math.max(x,Math.max(w,v)),t=u-Math.min(x,Math.min(w,v)),s=d.gks(),r=D.jTI(x,w,v,u,t),q=u===0?0:t/u
return new A.cV(s/255,r,q,u)},
cV:function cV(d,e,f,g){var _=this
_.a=d
_.b=e
_.c=f
_.d=g},
jVN(d,e,f){var x,w
switch(e.a){case 0:x=d.a
w=B.i.G(f,0,360)
d.sq(new A.cV(x.a,w,x.c,x.d))
break
case 1:x=d.a
w=B.i.G(f,0,1)
d.sq(new A.cV(x.a,x.b,w,x.d))
break
case 2:x=d.a
w=B.i.G(f,0,1)
d.sq(new A.cV(x.a,x.b,x.c,w))
break
case 3:x=d.a
d.sq(new A.cV(B.i.G(f,0,1),x.b,x.c,x.d))
break}},
jKq(d,e,f){return new A.b3l(e,d,f,null)},
kfD(d,e,f,g,h){return new A.ada(e,d,h,f,g,null)},
qs:function qs(d,e){var _=this
_.a=d
_.N$=0
_.R$=e
_.au$=_.av$=0},
e8s:function e8s(){},
fR:function fR(d,e){this.a=d
this.b=e},
b3l:function b3l(d,e,f,g){var _=this
_.c=d
_.d=e
_.e=f
_.a=g},
bm1:function bm1(){var _=this
_.d=!1
_.e=$
_.r=_.f=!1
_.c=_.a=null},
hbv:function hbv(d){this.a=d},
hbu:function hbu(d,e){this.a=d
this.b=e},
hbs:function hbs(d,e,f){this.a=d
this.b=e
this.c=f},
hbt:function hbt(d,e){this.a=d
this.b=e},
hbr:function hbr(d,e){this.a=d
this.b=e},
hbq:function hbq(d,e){this.a=d
this.b=e},
hbo:function hbo(d){this.a=d},
hbh:function hbh(d){this.a=d},
hbp:function hbp(d){this.a=d},
hbg:function hbg(d){this.a=d},
hbn:function hbn(d,e,f){this.a=d
this.b=e
this.c=f},
hbj:function hbj(d,e){this.a=d
this.b=e},
hbl:function hbl(d){this.a=d},
hbd:function hbd(d){this.a=d},
hbm:function hbm(d,e){this.a=d
this.b=e},
hbk:function hbk(d){this.a=d},
hbe:function hbe(d){this.a=d},
hbi:function hbi(d){this.a=d},
hbf:function hbf(d){this.a=d},
ada:function ada(d,e,f,g,h,i){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.w=h
_.a=i},
cGL:function cGL(){this.d=!1
this.c=this.a=null},
hbI:function hbI(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
hbG:function hbG(d,e,f,g,h,i,j){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j},
hbH:function hbH(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
hbC:function hbC(d){this.a=d},
hbE:function hbE(d){this.a=d},
hbw:function hbw(d){this.a=d},
hbF:function hbF(d){this.a=d},
hbD:function hbD(d){this.a=d},
hbx:function hbx(d){this.a=d},
hbB:function hbB(d){this.a=d},
hby:function hby(d){this.a=d},
hbz:function hbz(d){this.a=d},
hbA:function hbA(d,e){this.a=d
this.b=e}},E,I,K,G,D,H
C=c[0]
B=c[2]
F=c[298]
A=a.updateHolder(c[162],A)
E=c[361]
I=c[282]
K=c[321]
G=c[284]
D=c[296]
H=c[304]
A.cV.prototype={
bH(){var x=this,w=x.d,v=x.c*w,u=x.b
return C.jSx(x.a,u,v,v*(1-Math.abs(B.i.a5(u/60,2)-1)),w-v)},
i(d,e){var x=this
if(e==null)return!1
if(x===e)return!0
return e instanceof A.cV&&e.a===x.a&&e.b===x.b&&e.c===x.c&&e.d===x.d},
ga2(d){var x=this
return C.aS(x.a,x.b,x.c,x.d,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
D(d){var x=this
return"HSVColor("+C.at(x.a)+", "+C.at(x.b)+", "+C.at(x.c)+", "+C.at(x.d)+")"}}
A.qs.prototype={
sh4(d){var x=A.oR(d),w=x.c
this.sq(w===0||x.d===0?new A.cV(x.a,this.a.b,w,x.d):x)},
gn8(){var x=this.a.bH(),w=new A.e8s(),v="#"+C.at(w.$1(x.b))+C.at(w.$1(x.c))+C.at(w.$1(x.d)),u=x.a
return u>=1?v:v+C.at(w.$1(u))},
Oc(d){var x,w,v,u,t,s,r=B.r.bS(d)
if(B.r.h_(r,"#"))r=B.r.h1(r,1)
x=C.eX("^[0-9a-fA-F]+$",!0,!1)
if(!x.b.test(r))return!1
if(r.length===3){x=C.a([],y.x)
for(w=r.split(""),v=w.length,u=0;u<v;++u){t=w[u]
x.push(t+t)}r=B.e.lD(x)}if(r.length===6)r+="FF"
if(r.length!==8)return!1
s=C.qP(r,16)
this.sh4(C.dh(((s&255)<<24|B.p.op(s,8))>>>0))
return!0}}
A.fR.prototype={}
A.b3l.prototype={
p(){return new A.bm1()},
dG(d,e){return this.d.$2(d,e)},
arz(d,e){return this.e.$2(d,e)}}
A.bm1.prototype={
ar(){var x,w=this
w.aC()
x=G.nz()
w.e!==$&&C.ds()
w.e=new G.ne(new A.hbv(w),x)},
l(){var x=this.e
x===$&&C.m()
x.l()
this.L()},
aw7(d,e){var x,w,v=e.a
if(v<=0||e.b<=0)return
x=this.a.c
w=x.a
v=B.i.G(d.a/v,0,1)
x.sq(new A.cV(w.a,w.b,v,B.i.G(1-d.b/e.b,0,1)))},
bib(d,e){var x,w,v,u,t,s,r=this
if(!(e instanceof C.dJ)&&!(e instanceof C.hl))return B.aj
r.a.toString
x=$.eQ.fD$
x===$&&C.m()
x=x.a
w=C.a4(x).k("bg<2>")
v=0.01*(new C.bg(x,w).m(0,B.kU)||new C.bg(x,w).m(0,B.ll)?10:1)
u=r.a.c.a
t=e.b
if(t.i(0,B.bZ)){x=r.a.c
w=u.c
s=x.a
w=B.i.G(w+v,0,1)
x.sq(new A.cV(s.a,s.b,w,s.d))}else if(t.i(0,B.cg)){x=r.a.c
w=u.c
s=x.a
w=B.i.G(w-v,0,1)
x.sq(new A.cV(s.a,s.b,w,s.d))}else if(t.i(0,B.bJ)){x=r.a.c
w=u.d
s=x.a
w=B.i.G(w+v,0,1)
x.sq(new A.cV(s.a,s.b,s.c,w))}else if(t.i(0,B.bw)){x=r.a.c
w=u.d
s=x.a
w=B.i.G(w-v,0,1)
x.sq(new A.cV(s.a,s.b,s.c,w))}else return B.aj
return B.aP},
h(d){var x,w=C.V(d,H.J,y.t)
if(w==null)w=B.I
x=C.cS(d)
return C.hd(new D.eC(this.a.c,new A.hbs(this,w,x),null,null,y.q),B.Q)}}
A.ada.prototype={
p(){return new A.cGL()},
caC(d,e,f){return this.e.$3(d,e,f)}}
A.cGL.prototype={
h(d){var x,w=this.a,v=w.d,u=w.c
w=C.V(d,H.J,y.t)
if(w==null)w=B.I
x=d.u(y.o).w
return new D.eC(u,new A.hbI(this,this.a.w,x===B.E,u,v,w),null,null,y.q)}}
var z=a.updateTypes(["x(n)","ei(bJ,dD)","a6(c,cV,b?)"])
A.e8s.prototype={
$1(d){return B.r.du(B.p.mz(B.i.af(d*255),16),2,"0").toUpperCase()},
$S:16}
A.hbv.prototype={
$1(d){var x=this.a
return x.n(new A.hbu(x,d))},
$S:3}
A.hbu.prototype={
$0(){return this.a.d=this.b},
$S:0}
A.hbs.prototype={
$3(d,e,f){var x,w,v,u,t=null,s=y.k,r=C.aG(s),q=this.a
if(q.d)r.I(0,B.v)
if(q.f)r.I(0,B.V)
if(q.r)r.C(0,C.cU([B.D,B.dD],s))
s=this.b
x=new A.hbt(s,e)
q.a.toString
s=s.gam0()
w=e.d
v=x.$1(w)
u=x.$1(B.i.G(w+0.1,0,1))
w=x.$1(B.i.G(w-0.1,0,1))
q.a.toString
x=q.e
x===$&&C.m()
return C.B(t,t,t,C.di(!1,!1,D.qh(t,!1,C.c8(new F.a6(new A.hbn(q,new A.fR(e,r),e),t),B.ak,t,t,new A.hbo(q),new A.hbp(q),t,!0),!0,t,!0,E.aG9,x.gr2(),t,t,t),t,t,t,t,!1,t,t,t,q.gbia(),t,!0),!0,t,t,t,w,t,!1,t,!1,t,t,t,t,t,t,t,t,u,t,t,t,s,t,t,t,t,t,t,t,t,t,t,t,t,new A.hbq(q,e),t,t,t,t,t,new A.hbr(q,e),t,t,t,t,t,t,t,t,t,!0,t,t,this.c,t,t,t,t,B.l,v)},
$S:1097}
A.hbt.prototype={
$1(d){var x=this.a
return B.e.aL(C.a([x.T6(B.dne)+" "+C.u0(this.b.c,C.c_(x.gaT()),0),x.T6(B.dnf)+" "+C.u0(d,C.c_(x.gaT()),0)],y.x),x.gxm())},
$S:16}
A.hbr.prototype={
$0(){var x=this.a.a.c,w=this.b.d+0.1,v=x.a,u=B.i.G(w,0,1)
x.sq(new A.cV(v.a,v.b,v.c,u))
return w},
$S:0}
A.hbq.prototype={
$0(){var x=this.a.a.c,w=this.b.d-0.1,v=x.a,u=B.i.G(w,0,1)
x.sq(new A.cV(v.a,v.b,v.c,u))
return w},
$S:0}
A.hbo.prototype={
$1(d){var x=this.a
return x.n(new A.hbh(x))},
$S:19}
A.hbh.prototype={
$0(){return this.a.f=!0},
$S:0}
A.hbp.prototype={
$1(d){var x=this.a
return x.n(new A.hbg(x))},
$S:20}
A.hbg.prototype={
$0(){return this.a.f=!1},
$S:0}
A.hbn.prototype={
$2(d,e){var x=null,w=e.b,v=e.d,u=new C.K(w,v),t=this.a,s=this.b,r=this.c
return C.ct(B.au,new C.aB(B.R,x,B.a1,B.x,C.a([C.d0(0,t.a.dG(d,s),0,0,0),C.ed(x,C.P(t.a.arz(d,s),x,x),40,x,r.c*w-20,x,(1-r.d)*v-20,40)],y.u),x),B.q,!1,x,x,x,x,x,x,x,x,x,x,x,x,new A.hbi(t),new A.hbj(t,u),new A.hbk(t),new A.hbl(t),new A.hbm(t,u),x,x,x,x,x,x,x,x,x,x,x,x,x,x,x,x)},
$S:166}
A.hbj.prototype={
$1(d){return this.a.aw7(d.b,this.b)},
$S:223}
A.hbl.prototype={
$1(d){var x=this.a
return x.n(new A.hbd(x))},
$S:46}
A.hbd.prototype={
$0(){return this.a.r=!0},
$S:0}
A.hbm.prototype={
$1(d){return this.a.aw7(d.b,this.b)},
$S:36}
A.hbk.prototype={
$1(d){var x=this.a
return x.n(new A.hbe(x))},
$S:45}
A.hbe.prototype={
$0(){return this.a.r=!1},
$S:0}
A.hbi.prototype={
$0(){var x=this.a
return x.n(new A.hbf(x))},
$S:0}
A.hbf.prototype={
$0(){return this.a.r=!1},
$S:0}
A.hbI.prototype={
$3(d,e,f){var x=this
return new F.a6(new A.hbG(x.a,x.b,x.c,x.d,x.e,e,x.f),null)},
$S:z+2}
A.hbG.prototype={
$2(a2,a3){var x,w,v,u,t,s,r,q,p,o=this,n=null,m=a3.b,l=o.b,k=l.a,j=m-k,i=o.c,h=o.d,g=o.e,f=new A.hbH(j,l,i,h,g),e=o.f,d=g.bi(e),a0=g===B.uW,a1=d/(a0?360:1)
d=o.a
x=d.d?K.mO:B.b_
w=l.b
v=k/2
v=C.ed(0,C.P(new C.u(1/0,n,new C.a2(!0,d.a.caC(a2,g,e),n),n),n,n),n,n,v,v,0,n)
i=i?1-a1:a1
e=g.bi(e)
u=a0?360:1
t=a0?1:0.01
s=a0?10:0.1
r=d.d
d.a.toString
q=o.r
p=q.T6(g)
a0=a0?new A.hbz(q):q.gc1o()
return C.c8(C.ct(B.au,new C.u(m,w,new C.aB(B.R,n,B.a1,B.x,C.a([v,C.ed(n,I.yf(!1,B.H,d.a.f,n,n,r,n,B.jW,u,0,l,n,n,n,new A.hbA(h,g),n,s,a0,p,t,e),w,n,i*j,n,0,k)],y.u),n),n),B.q,!1,n,n,new A.hbB(d),new A.hbC(f),new A.hbD(d),new A.hbE(d),new A.hbF(f),n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n,n),x,n,n,n,n,n,!0)},
$S:167}
A.hbH.prototype={
$1(d){var x,w,v=this,u=v.a
if(u<=0)return
x=B.i.G((d-v.b.a/2)/u,0,1)
if(v.c)x=1-x
u=v.e
w=u===B.uW?360:1
A.jVN(v.d,u,x*w)},
$S:14}
A.hbC.prototype={
$1(d){return this.a.$1(d.b.a)},
$S:223}
A.hbE.prototype={
$1(d){var x=this.a
return x.n(new A.hbw(x))},
$S:46}
A.hbw.prototype={
$0(){return this.a.d=!0},
$S:0}
A.hbF.prototype={
$1(d){return this.a.$1(d.b.a)},
$S:36}
A.hbD.prototype={
$1(d){var x=this.a
return x.n(new A.hbx(x))},
$S:45}
A.hbx.prototype={
$0(){return this.a.d=!1},
$S:0}
A.hbB.prototype={
$0(){var x=this.a
return x.n(new A.hby(x))},
$S:0}
A.hby.prototype={
$0(){return this.a.d=!1},
$S:0}
A.hbz.prototype={
$1(d){return C.cm(B.i.af(d),C.c_(this.a.gaT()),null,null)+"\xb0"},
$S:16}
A.hbA.prototype={
$1(d){return A.jVN(this.a,this.b,d)},
$S:14};(function installTearOffs(){var x=a._instance_1u,w=a._instance_2u
x(A.qs.prototype,"gb28","Oc",0)
w(A.bm1.prototype,"gbia","bib",1)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.a0,[A.cV,A.fR])
w(A.qs,C.bw)
x(C.ck,[A.e8s,A.hbv,A.hbs,A.hbt,A.hbo,A.hbp,A.hbj,A.hbl,A.hbm,A.hbk,A.hbI,A.hbH,A.hbC,A.hbE,A.hbF,A.hbD,A.hbz,A.hbA])
x(C.k,[A.b3l,A.ada])
x(C.l,[A.bm1,A.cGL])
x(C.d9,[A.hbu,A.hbr,A.hbq,A.hbh,A.hbg,A.hbd,A.hbe,A.hbi,A.hbf,A.hbw,A.hbx,A.hbB,A.hby])
x(C.d8,[A.hbn,A.hbG])})()
C.bP(b.typeUniverse,JSON.parse('{"b3l":{"k":[],"b":[]},"ada":{"k":[],"b":[]},"qs":{"bw":["cV"],"a1":[]},"bm1":{"l":["b3l"]},"cGL":{"l":["ada"]}}'))
var y={o:C.G("dn"),x:C.G("p<n>"),u:C.G("p<b>"),t:C.G("dN"),q:C.G("eC<cV>"),k:C.G("Q")};(function constants(){E.l5=new C.e(1,0.19607843137254902,0.3843137254901961,0.5490196078431373,B.c)
E.aG9=new C.tO("precise")})()};
(a=>{a["15X3UJgT+7lSL0nPvZmd9Tlneew="]=a.current})($__dart_deferred_initializers__);