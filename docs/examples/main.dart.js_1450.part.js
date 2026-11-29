((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var C,B,I,A={
xg(d,e,f,g,h,i,j,k,l,m,n,o,p,q){return new A.aXT(q,k,p,n,g,f,d,h,j,i,l,m,e,o,null)},
jR:function jR(d,e){this.a=d
this.b=e},
l9:function l9(d,e,f){this.a=d
this.b=e
this.c=f},
aXT:function aXT(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var _=this
_.c=d
_.d=e
_.e=f
_.f=g
_.r=h
_.w=i
_.x=j
_.y=k
_.as=l
_.at=m
_.ax=n
_.ay=o
_.ch=p
_.CW=q
_.a=r},
bef:function bef(d){var _=this
_.d=d
_.e=null
_.f=1
_.c=_.a=null},
fNd:function fNd(d){this.a=d},
fNe:function fNe(d,e){this.a=d
this.b=e},
fNn:function fNn(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
fNp:function fNp(d,e,f){this.a=d
this.b=e
this.c=f},
fNo:function fNo(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
fNm:function fNm(d,e){this.a=d
this.b=e},
fNk:function fNk(d,e){this.a=d
this.b=e},
fNl:function fNl(d,e){this.a=d
this.b=e},
fNg:function fNg(d,e){this.a=d
this.b=e},
fNf:function fNf(d,e){this.a=d
this.b=e},
fNh:function fNh(d,e){this.a=d
this.b=e},
fNi:function fNi(d){this.a=d},
fNj:function fNj(d,e){this.a=d
this.b=e},
xh(d,e,f,g,h,i,j,k,l,m,n,o){return new A.bQs(i,m,d,e,h,o,k,j,l,f,n,g,null)},
fC:function fC(d,e,f){this.a=d
this.b=e
this.c=f},
kf:function kf(d,e){this.a=d
this.b=e},
bQs:function bQs(d,e,f,g,h,i,j,k,l,m,n,o,p){var _=this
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
_.a=p},
dSt:function dSt(d){this.a=d},
dSv:function dSv(d){this.a=d},
dSr:function dSr(d,e){this.a=d
this.b=e},
dSs:function dSs(d,e){this.a=d
this.b=e},
dSu:function dSu(d){this.a=d},
dSp:function dSp(d,e){this.a=d
this.b=e},
dSq:function dSq(d,e){this.a=d
this.b=e}},D,K,L,E,M,N,F,O,P,G,Q,H
C=c[0]
B=c[2]
I=c[292]
A=a.updateHolder(c[162],A)
D=c[296]
K=c[275]
L=c[273]
E=c[335]
M=c[249]
N=c[334]
F=c[314]
O=c[200]
P=c[971]
G=c[278]
Q=c[290]
H=c[298]
A.jR.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.jR&&e.a===this.a&&e.b===this.b},
ga2(d){return C.aP(this.a,this.b,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
E(d){return"RawRangeValues("+C.ap(this.a)+", "+C.ap(this.b)+")"}}
A.l9.prototype={}
A.aXT.prototype={
p(){var x=null
return new A.bef(C.a([C.bG(!0,"RawRangeSlider start",!0,!0,x,x,!1),C.bG(!0,"RawRangeSlider end",!0,!0,x,x,!1)],y.k))},
c7x(d,e){return this.e.$2(d,e)},
c6O(d,e,f){return this.f.$3(d,e,f)}}
A.bef.prototype={
l(){var x,w,v,u
for(x=this.d,w=0;w<2;++w){v=x[w]
u=v.ax
if(u!=null)u.an()
v.d0()}this.L()},
ai(d){this.ao(d)
if(this.a.d==null)this.e=null},
azC(){this.n(new A.fNd(this))
this.a.toString},
aFn(d){if(this.f!==d)this.n(new A.fNe(this,d))},
afO(d){var x=this.a,w=x.w
x=x.r
w-=x
return w===0?0:(d-x)/w},
ahR(d){var x,w,v,u=this.a,t=B.i.J(d,u.r,u.w)
u=this.a
x=u.x
if(x<=0||u.w-u.r===0)return t
w=u.w
u=u.r
v=(w-u)/x
return u+B.i.ah((t-u)/v)*v},
Xh(d,e){var x,w=this.a,v=w.c
if(d===0){x=B.i.J(v.b-w.y,w.r,w.w)
return B.i.J(e,this.a.r,x)}return B.i.J(e,B.i.J(v.a+w.y,w.r,w.w),this.a.w)},
a_o(d,e){var x=this.a,w=x.c,v=d===0?new A.jR(e,w.b):new A.jR(w.a,e)
if(!v.i(0,w)){x=x.d
if(x!=null)x.$1(v)}},
afP(d,e){var x=this.c.t(y.o).w,w=this.a,v=w.CW.a,u=e-v,t=u<=0?0:(d-v/2)/u
if(x===B.F)t=1-t
x=w.r
w=B.i.J(t,0,1)
v=this.a
return x+w*(v.w-v.r)},
aFF(d){var x=this.a.c,w=x.a,v=Math.abs(d-w),u=Math.abs(d-x.b)
if(v!==u)return v<u?0:1
return d<w?0:1},
h(d){var x=this.a,w=x.d,v=x.c
x=d.t(y.o).w
return new I.a6(new A.fNn(this,this.a.CW,x===B.F,v,w!=null),null)}}
A.fC.prototype={}
A.kf.prototype={
a1(){return"RawSplitPart."+this.b}}
A.bQs.prototype={
h(d){var x=this
return M.fv(new A.dSt(x),!0,x.Q,1,!0,B.aP,N.c0,null,null,new A.dSu(x),x.as,x.x,1400,P.OW,!1)}}
var z=a.updateTypes(["~()","b(c,d2)","r(c,cX)"])
A.fNd.prototype={
$0(){return this.a.e=null},
$S:0}
A.fNe.prototype={
$0(){return this.a.f=this.b},
$S:0}
A.fNn.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=e.b,o=r.b,n=o.a,m=r.a,l=r.d,k=r.e,j=new A.fNo(m,new A.fNp(m,r.c,p-n),l,o,d,k),i=!k
if(i)x=B.cO
else x=m.e!=null?F.m9:B.b0
w=i?q:new A.fNg(m,p)
v=i?q:new A.fNh(m,p)
u=i?q:new A.fNi(m)
t=i?q:m.gbkJ()
i=i?q:new A.fNj(m,p)
n/=2
s=m.a
s.toString
return C.cg(C.cE(B.at,new C.u(p,o.b,new C.aB(B.P,q,B.a_,B.u,C.a([C.e_(0,C.P(new C.u(1/0,q,new C.a1(!0,s.c7x(d,new A.l9(m.afO(l.a),m.afO(l.b),k)),q),q),q,q),q,q,n,n,0,q),j.$1(1-m.f),j.$1(m.f)],y.e),q),q),B.q,!0,q,q,t,q,u,w,v,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,i,q,q,q,q,q,q,q,q),x,q,q,q,q,q,!0)},
$S:191}
A.fNp.prototype={
$1(d){var x=this.a.afO(d),w=this.b?1-x:x
return w*this.c},
$S:5}
A.fNo.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o,n=this,m=null,l=d===0,k=n.c,j=l?k.a:k.b
j=n.b.$1(j)
x=n.d
w=n.a
v=w.d[d]
k=l?k.a:k.b
u=w.a
t=u.r
s=u.w
r=u.x
q=w.e
p=q===d
q=q!=null&&!p?F.m9:m
if(l){l=u.ay
if(l==null){l=C.X(n.e,H.L,y.d)
l=(l==null?B.K:l).gI2()}}else{l=u.ch
if(l==null){l=C.X(n.e,H.L,y.d)
l=(l==null?B.K:l).gI1()}}u=w.a.ax
o=n.f?new A.fNk(w,d):m
return C.e_(m,K.AU(!1,B.J,new A.fNl(w,d),new A.fNm(w,d),r,p,v,B.kn,s,t,x,q,m,m,o,m,m,u,l,m,k),x.b,new C.au(d,y.n),j,m,0,x.a)},
$S:36}
A.fNm.prototype={
$1(d){return this.a.Xh(this.b,d)},
$S:5}
A.fNk.prototype={
$1(d){var x=this.a,w=this.b
x.aFn(w)
x.a_o(w,d)},
$S:18}
A.fNl.prototype={
$2(d,e){return this.a.a.c6O(d,this.b,e)},
$S:35}
A.fNg.prototype={
$1(d){var x=this.a,w=x.afP(d.b.a,this.b),v=x.aFF(w)
x.n(new A.fNf(x,v))
x.a.toString
x.a_o(v,x.Xh(v,x.ahR(w)))},
$S:45}
A.fNf.prototype={
$0(){var x=this.a
x.f=x.e=this.b},
$S:0}
A.fNh.prototype={
$1(d){var x=this.a,w=x.e
if(w!=null)x.a_o(w,x.Xh(w,x.ahR(x.afP(d.b.a,this.b))))},
$S:37}
A.fNi.prototype={
$1(d){return this.a.azC()},
$S:43}
A.fNj.prototype={
$1(d){var x=this.a,w=x.afP(d.b.a,this.b),v=x.aFF(w)
x.aFn(v)
x.d[v].bF()
x.a_o(v,x.Xh(v,x.ahR(w)))},
$S:62}
A.dSt.prototype={
$2(d,e){var x=null,w=new A.dSv(e),v=this.a,u=v.z,t=G.bT(x,!1,new A.dSr(v,e),!0,x,x,!0,x,!0,x,x,!1,!1,x,!1,!0,u,!1,x,w,x,v.d,x,!1,x,v.c,x,x,x,x,!1,x),s=v.e.length===0?x:e.e,r=e.b,q=G.bT(x,!1,new A.dSs(v,e),!0,x,x,!0,x,!0,r,x,!1,!1,x,!1,!0,u,!1,x,w,x,s,x,r,x,v.x,x,x,x,x,!1,x)
w=v.y
w=w==null?x:w.$3(d,t,q)
return w==null?Q.z(C.a([t,q],y.e),B.h,x,B.b,B.f,0,x,x):w},
$S:z+1}
A.dSv.prototype={
$2(d,e){if(e instanceof C.dG&&e.b.i(0,B.bs)&&!this.a.b){this.a.c.$0()
return B.aO}return B.ai},
$S:26}
A.dSr.prototype={
$3(d,e,f){return this.a.f.$4(d,D.jS,e,this.b.b)},
$S:29}
A.dSs.prototype={
$3(d,e,f){return this.a.f.$4(d,D.wy,e,this.b.b)},
$S:29}
A.dSu.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p=null,o=e.b
o=B.i.J(o.c-o.a,0,e.c.a)
x=C.a([],y.e)
for(w=this.a,v=w.e,u=v.length,t=w.at,s=0;s<v.length;v.length===u||(0,C.F)(v),++s){r=v[s]
q=r.b!=null?new A.dSp(e,r):p
x.push(new O.L2(p,q,r.a,p,p,!1,p,t,p,new A.dSq(w,r),p))}return new C.r(new C.y(o,1/0,0,1/0),w.w.$3(d,e,x),p)},
$S:z+2}
A.dSp.prototype={
$0(){this.a.e.$0()
var x=this.b.b
if(x!=null)x.$0()},
$S:0}
A.dSq.prototype={
$2(d,e){return this.a.r.$3(d,this.b,e)},
$S:35};(function installTearOffs(){var x=a._instance_0u
x(A.bef.prototype,"gbkJ","azC",0)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.a_,[A.jR,A.l9,A.fC])
w(A.aXT,C.l)
w(A.bef,C.m)
x(C.da,[A.fNd,A.fNe,A.fNf,A.dSp])
x(C.d9,[A.fNn,A.fNl,A.dSt,A.dSv,A.dSu,A.dSq])
x(C.cj,[A.fNp,A.fNo,A.fNm,A.fNk,A.fNg,A.fNh,A.fNi,A.fNj,A.dSr,A.dSs])
w(A.kf,C.er)
w(A.bQs,C.k)})()
C.bO(b.typeUniverse,JSON.parse('{"aXT":{"l":[],"b":[]},"bef":{"m":["aXT"]},"bQs":{"k":[],"b":[]}}'))
var y={o:C.G("dr"),k:C.G("o<bI>"),e:C.G("o<b>"),d:C.G("dK"),n:C.G("au<v>")};(function constants(){D.mP=new L.h7(E.cn,E.wx,4,8,200,E.d3,!0,320)
D.jS=new A.kf(0,"main")
D.wy=new A.kf(1,"toggle")
D.lv=new C.aj("Reset count",null,null,null,null,null,null,null,null,null,null,null,null,null,null)})()};
(a=>{a["lgR//NmTIFwCk2FwRQfXAe07lq8="]=a.current})($__dart_deferred_initializers__);