((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var C,B,H,A={
xB(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){return new A.bf0(r,k,q,o,g,f,d,h,n,j,i,l,m,e,p,null)},
jI:function jI(d,e){this.a=d
this.b=e},
lF:function lF(d,e,f){this.a=d
this.b=e
this.c=f},
bf0:function bf0(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r,s){var _=this
_.c=d
_.d=e
_.f=f
_.r=g
_.w=h
_.x=i
_.y=j
_.z=k
_.Q=l
_.at=m
_.ax=n
_.ay=o
_.ch=p
_.CW=q
_.cx=r
_.a=s},
byl:function byl(d){var _=this
_.d=d
_.e=null
_.f=1
_.c=_.a=null},
hH4:function hH4(d){this.a=d},
hH5:function hH5(d,e){this.a=d
this.b=e},
hHe:function hHe(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
hHg:function hHg(d,e,f){this.a=d
this.b=e
this.c=f},
hHf:function hHf(d,e,f,g,h,i){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i},
hHd:function hHd(d,e){this.a=d
this.b=e},
hHb:function hHb(d,e){this.a=d
this.b=e},
hHc:function hHc(d,e){this.a=d
this.b=e},
hH7:function hH7(d,e){this.a=d
this.b=e},
hH6:function hH6(d,e){this.a=d
this.b=e},
hH8:function hH8(d,e){this.a=d
this.b=e},
hH9:function hH9(d){this.a=d},
hHa:function hHa(d,e){this.a=d
this.b=e},
xD(d,e,f,g,h,i,j,k,l,m,n,o,p,q){return new A.ccg(i,o,d,j,n,e,h,q,l,k,m,f,p,g,null)},
fC:function fC(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
akt:function akt(d,e){this.a=d
this.b=e},
lm:function lm(d,e,f){this.a=d
this.b=e
this.c=f},
ccg:function ccg(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var _=this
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
ewM:function ewM(d){this.a=d},
ewO:function ewO(d){this.a=d},
ewK:function ewK(d,e){this.a=d
this.b=e},
ewL:function ewL(d,e){this.a=d
this.b=e},
ewN:function ewN(d){this.a=d},
ewI:function ewI(d,e){this.a=d
this.b=e},
ewJ:function ewJ(d,e){this.a=d
this.b=e}},D,I,K,F,L,M,G,N,O,P,E
C=c[0]
B=c[2]
H=c[315]
A=a.updateHolder(c[175],A)
D=c[320]
I=c[339]
K=c[299]
F=c[358]
L=c[270]
M=c[357]
G=c[302]
N=c[313]
O=c[215]
P=c[1132]
E=c[322]
A.jI.prototype={
i(d,e){if(e==null)return!1
return e instanceof A.jI&&e.a===this.a&&e.b===this.b},
ga1(d){return C.aD(this.a,this.b,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
G(d){return"RawRangeValues("+C.at(this.a)+", "+C.at(this.b)+")"}}
A.lF.prototype={}
A.bf0.prototype={
p(){var x=null
return new A.byl(C.a([C.bU(!0,"RawRangeSlider start",!0,!0,x,x,!1),C.bU(!0,"RawRangeSlider end",!0,!0,x,x,!1)],y.k))},
cmR(d,e){return this.f.$2(d,e)},
cm7(d,e,f){return this.r.$3(d,e,f)}}
A.byl.prototype={
l(){var x,w,v,u
for(x=this.d,w=0;w<2;++w){v=x[w]
u=v.ax
if(u!=null)u.aw()
v.dn()}this.R()},
ar(d){this.av(d)
if(this.a.d==null)this.e=null},
aG1(){this.n(new A.hH4(this))
this.a.toString},
aM7(d){if(this.f!==d)this.n(new A.hH5(this,d))},
akZ(d){var x=this.a,w=x.x
x=x.w
w-=x
return w===0?0:(d-x)/w},
al_(d){var x,w,v,u=this.a,t=B.i.K(d,u.w,u.x)
u=this.a
x=u.y
if(x<=0||u.x-u.w===0)return t
w=u.x
u=u.w
v=(w-u)/x
return u+B.i.ak((t-u)/v)*v},
a0a(d,e){var x,w=this.a,v=w.c
if(d===0){x=B.i.K(v.b-w.z,w.w,w.x)
return B.i.K(e,this.a.w,x)}return B.i.K(e,B.i.K(v.a+w.z,w.w,w.x),this.a.x)},
a3v(d,e){var x=this.a,w=x.c,v=d===0?new A.jI(e,w.b):new A.jI(w.a,e)
if(!v.i(0,w)){x=x.d
if(x!=null)x.$1(v)}},
al0(d,e){var x=this.c.q(y.o).w,w=this.a,v=w.cx.a,u=e-v,t=u<=0?0:(d-v/2)/u
if(x===B.J)t=1-t
x=w.w
w=B.i.K(t,0,1)
v=this.a
return x+w*(v.x-v.w)},
aMs(d){var x=this.a.c,w=x.a,v=Math.abs(d-w),u=Math.abs(d-x.b)
if(v!==u)return v<u?0:1
return d<w?0:1},
h(d){var x=this.a,w=x.d,v=x.c
x=d.q(y.o).w
return new H.a8(new A.hHe(this,this.a.cx,x===B.J,v,w!=null),null)}}
A.fC.prototype={}
A.akt.prototype={
a6(){return"RawSplitPart."+this.b}}
A.lm.prototype={}
A.ccg.prototype={
h(d){var x=this
return L.fs(new A.ewM(x),!0,x.at,1,!0,B.aJ,M.bU,null,null,new A.ewN(x),x.ax,x.z,1400,P.Sh,!1)}}
var z=a.updateTypes(["~()","b(c,cQ)","t(c,cW)"])
A.hH4.prototype={
$0(){return this.a.e=null},
$S:0}
A.hH5.prototype={
$0(){return this.a.f=this.b},
$S:0}
A.hHe.prototype={
$2(d,e){var x,w,v,u,t,s,r=this,q=null,p=e.b,o=r.b,n=o.a,m=r.a,l=r.d,k=r.e,j=new A.hHf(m,new A.hHg(m,r.c,p-n),l,o,d,k),i=m.a
i.toString
A:{if(!k)x=B.d2
else x=m.e!=null?I.mU:B.b9
break A}w=!k
v=w?q:new A.hH7(m,p)
u=w?q:new A.hH8(m,p)
t=w?q:new A.hH9(m)
s=w?q:m.gbv5()
w=w?q:new A.hHa(m,p)
n/=2
return C.cu(C.cN(B.aw,new C.u(p,o.b,new C.az(B.S,q,B.a3,B.w,C.a([C.ei(0,C.R(new C.u(1/0,q,new C.a2(!0,i.cmR(d,new A.lF(m.akZ(l.a),m.akZ(l.b),k)),q),q),q,q),q,q,n,n,0,q),j.$1(1-m.f),j.$1(m.f)],y.e),q),q),B.r,!0,q,q,s,q,t,v,u,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,q,w,q,q,q,q,q,q,q,q),x,q,q,q,q,q,!0)},
$S:174}
A.hHg.prototype={
$1(d){var x=this.a.akZ(d),w=this.b?1-x:x
return w*this.c},
$S:4}
A.hHf.prototype={
$1(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=null,k=d===0,j=m.c,i=k?j.a:j.b
i=m.b.$1(i)
x=m.d
w=m.a
v=w.d[d]
j=k?j.a:j.b
u=w.a
t=u.w
s=u.x
r=u.y
q=u.Q
p=w.e
o=p===d
if(p!=null&&!o)p=I.mU
else p=l
if(k){k=u.ch
if(k==null){k=C.N(m.e,E.D,y.d)
k=(k==null?E.C:k).gKC()}}else{k=u.CW
if(k==null){k=C.N(m.e,E.D,y.d)
k=(k==null?E.C:k).gKB()}}u=w.a.ay
n=m.f?new A.hHb(w,d):l
return C.ei(l,G.A5(!1,B.M,new A.hHc(w,d),new A.hHd(w,d),r,o,v,B.jw,s,t,x,p,l,l,n,l,l,u,k,q,j),x.b,new H.ay(d,y.n),i,l,0,x.a)},
$S:41}
A.hHd.prototype={
$1(d){return this.a.a0a(this.b,d)},
$S:4}
A.hHb.prototype={
$1(d){var x=this.a,w=this.b
x.aM7(w)
x.a3v(w,d)},
$S:14}
A.hHc.prototype={
$2(d,e){return this.a.a.cm7(d,this.b,e)},
$S:32}
A.hH7.prototype={
$1(d){var x=this.a,w=x.al0(d.b.a,this.b),v=x.aMs(w)
x.n(new A.hH6(x,v))
x.a.toString
x.a3v(v,x.a0a(v,x.al_(w)))},
$S:48}
A.hH6.prototype={
$0(){var x=this.a
x.f=x.e=this.b},
$S:0}
A.hH8.prototype={
$1(d){var x=this.a,w=x.e
if(w!=null)x.a3v(w,x.a0a(w,x.al_(x.al0(d.b.a,this.b))))},
$S:38}
A.hH9.prototype={
$1(d){return this.a.aG1()},
$S:46}
A.hHa.prototype={
$1(d){var x=this.a,w=x.al0(d.b.a,this.b),v=x.aMs(w)
x.aM7(v)
x.d[v].bZ()
x.a3v(v,x.a0a(v,x.al_(w)))},
$S:65}
A.ewM.prototype={
$2(d,e){var x=null,w=new A.ewO(e),v=this.a,u=v.as,t=v.r,s=G.c2(x,!1,new A.ewK(v,e),!0,x,x,!0,x,!0,x,x,!1,!1,x,!1,!0,u,!1,t,w,x,v.d,x,!1,x,v.c,x,x,x,x,!1,x),r=v.e.length===0?x:e.e,q=e.b,p=G.c2(x,!1,new A.ewL(v,e),!0,x,x,!0,x,!0,q,x,!1,!1,x,!1,!0,u,!1,t,w,x,r,x,q,x,v.z,x,x,x,x,!1,x)
w=v.Q
w=w==null?x:w.$3(d,s,p)
return w==null?N.D(C.a([s,p],y.e),B.h,x,B.b,B.f,0,x,x):w},
$S:z+1}
A.ewO.prototype={
$2(d,e){if(e instanceof C.dN&&e.b.i(0,B.bA)&&!this.a.b){this.a.c.$0()
return B.aV}return B.am},
$S:26}
A.ewK.prototype={
$3(d,e,f){return this.a.w.$2(d,new A.lm(D.hV,e,this.b.b))},
$S:12}
A.ewL.prototype={
$3(d,e,f){return this.a.w.$2(d,new A.lm(D.yv,e,this.b.b))},
$S:12}
A.ewN.prototype={
$2(d,e){var x,w,v,u,t,s,r,q,p,o=null,n=e.b
n=B.i.K(n.c-n.a,0,e.c.a)
x=C.a([],y.e)
for(w=this.a,v=w.e,u=v.length,t=w.ay,s=w.r,r=0;r<v.length;v.length===u||(0,C.J)(v),++r){q=v[r]
p=q.d!=null?new A.ewI(e,q):o
x.push(new O.RG(s,o,p,q.a,o,o,!1,o,t,o,new A.ewJ(w,q),o))}return new C.t(new C.E(n,1/0,0,1/0),w.y.$3(d,e,x),o)},
$S:z+2}
A.ewI.prototype={
$0(){this.a.e.$0()
var x=this.b.d
if(x!=null)x.$0()},
$S:0}
A.ewJ.prototype={
$2(d,e){return this.a.x.$3(d,this.b,e)},
$S:32};(function installTearOffs(){var x=a._instance_0u
x(A.byl.prototype,"gbv5","aG1",0)})();(function inheritance(){var x=a.inheritMany,w=a.inherit
x(C.U,[A.jI,A.lF,A.fC,A.lm])
w(A.bf0,C.k)
w(A.byl,C.m)
x(C.du,[A.hH4,A.hH5,A.hH6,A.ewI])
x(C.dq,[A.hHe,A.hHc,A.ewM,A.ewO,A.ewN,A.ewJ])
x(C.cO,[A.hHg,A.hHf,A.hHd,A.hHb,A.hH7,A.hH8,A.hH9,A.hHa,A.ewK,A.ewL])
w(A.akt,C.f0)
w(A.ccg,C.j)})()
C.ck(b.typeUniverse,JSON.parse('{"bf0":{"k":[],"b":[]},"byl":{"m":["bf0"]},"ccg":{"j":[],"b":[]}}'))
var y={o:C.H("dJ"),k:C.H("o<cc>"),e:C.H("o<b>"),d:C.H("dE"),n:C.H("ay<x>")};(function constants(){D.lY=new K.hf(F.cm,F.w0,4,8,200,F.cU,!0,320)
D.hV=new A.akt(0,"main")
D.yv=new A.akt(1,"toggle")})()};
(a=>{a["ZpU2Cugqv9+e5epPeOdAPGBtvfo="]=a.current})($__dart_deferred_initializers__);