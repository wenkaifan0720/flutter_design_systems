((a,b)=>{a[b]=a[b]||{}})(self,"$__dart_deferred_initializers__")
$__dart_deferred_initializers__.current=function(a,b,c,$){var C,B,F,G,A={
yO(d,e,f,g,h,i,j,k,l,m,n,o,p,q){return new A.a0U(p,e,n,m,h,g,q,o,k,i,l,f,!1,j,null)},
w34(d){return Math.max(0,d.b)},
fW:function fW(d,e){this.a=d
this.b=e},
vn:function vn(d,e,f,g,h){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h},
lW:function lW(d,e,f,g,h,i,j,k,l){var _=this
_.a=d
_.b=e
_.c=f
_.d=g
_.e=h
_.f=i
_.r=j
_.w=k
_.x=l},
a0U:function a0U(d,e,f,g,h,i,j,k,l,m,n,o,p,q,r){var _=this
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
dkj:function dkj(d,e,f,g,h,i,j,k,l,m){var _=this
_.d=$
_.e=d
_.r=_.f=null
_.WQ$=e
_.WR$=f
_.AE$=g
_.a3n$=h
_.y3$=i
_.RA$=j
_.RB$=k
_.c5$=l
_.aj$=m
_.c=_.a=null},
olL:function olL(d){this.a=d},
olK:function olK(){},
olS:function olS(d){this.a=d},
olN:function olN(){},
olM:function olM(d,e,f){this.a=d
this.b=e
this.c=f},
olJ:function olJ(){},
olR:function olR(d){this.a=d},
olO:function olO(d,e){this.a=d
this.b=e},
olP:function olP(d,e){this.a=d
this.b=e},
olQ:function olQ(d){this.a=d},
dGt:function dGt(){},
hoP:function hoP(){}},D,H,I,E
C=c[0]
B=c[2]
F=c[455]
G=c[777]
A=a.updateHolder(c[296],A)
D=c[436]
H=c[458]
I=c[453]
E=c[481]
A.fW.prototype={
j(d,e){if(e==null)return!1
return e instanceof A.fW&&e.a===this.a&&e.b===this.b},
gaa(d){return C.aZ(this.a,this.b,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a,B.a)},
W(d){return"RawPieSlice("+this.a+", "+C.aR(this.b)+")"}}
A.vn.prototype={}
A.lW.prototype={}
A.a0U.prototype={
p(){var x=null
return new A.dkj(E.bz,x,!1,!1,!1,x,!1,$,x,x)},
d9(d,e){return this.d.$2(d,e)}}
A.dkj.prototype={
gHj(){var x,w=this,v=w.d
if(v===$){x=C.hV(null,1,w)
x.dI()
x.dn$.G(0,new A.olL(w))
w.d!==$&&C.aJ()
w.d=x
v=x}return v},
gOG(){return this.a.at},
gag8(){return this.f!=null},
QW(){return this.Bw(null,null)},
aO(){this.aZ()
this.ayZ()},
aw(d){var x,w,v,u,t=this
t.aC(d)
t.aBU(d.at)
if(C.by(d.c,t.a.c))return
x=t.gHj()
w=x.x
w===$&&C.r()
t.e=t.a7d(w,d)
x.sq(0)
w=t.c
w.toString
w=D.bn(w)
v=t.a.ay
if(v==null)v=new D.cR(1,400)
D.iZ(x,1,new D.o_(w).Ab(v),G.c5,null)
u=t.f
if(u!=null&&!t.UH(u)){t.f=null
t.sLx(null)
t.AE$=!1
$.az.V$.push(new A.olS(t))}},
m(){this.gHj().m()
this.axL()
this.cfY()},
UH(d){var x
if(d>=0){x=this.a.c
x=d<x.length&&Math.max(0,x[d].b)>0}else x=!1
return x},
a7d(d,e){var x,w,v,u,t=C.a([],y.l)
for(x=e.c,w=d>=1,v=0;v<x.length;++v){if(w)u=Math.max(0,x[v].b)
else{u=this.e
u=v<u.length?u[v]:0
u=C.bM(u,Math.max(0,x[v].b),d)
u.toString}t.push(u)}return t},
aWY(d,e){var x=null,w=this.a.w
w=w==null?x:w.$1(d)
if(w==null){w=this.a.x
w=w==null?x:w.dw(d,e)}return w==null?D.aT(d,D.aE(e.ga8()),x,x):w},
asS(d,e){var x=B.d.b_(this.a.c,0,new A.olN()),w=this.a.c[d],v=x===0?0:Math.max(0,w.b)/x
return e.a25(D.hM(v,D.aE(e.ga8()),0),w.a,this.aWY(Math.max(0,w.b),e))},
aca(d){var x,w,v=this,u=v.a,t=u.y
if(t!=null)return t
x=C.a([d.aZ9(u.c.length)],y.k)
u=v.a.c
if(u.length!==0){w=new C.bi(u,A.ww_(),C.aN(u).n("bi<1,n>"))
x.push(d.K0(v.aWY(w.bF(0,H.cG),d),v.aWY(w.bF(0,E.aZ),d)))}return B.d.ap(x,d.gjx())},
zj(d,e,f){var x,w=this,v=d==null
if(v)w.AE$=!1
x=d==w.f
if(x&&e==w.y3$)return
w.l(new A.olM(w,d,e))
if(x)return
x=w.a.z
if(x!=null)x.$1(d)
if(f&&!v){v=w.c
v.toString
D.Aw(v,w.asS(d,D.S(v)))}},
Bw(d,e){return this.zj(d,e,!1)},
dms(d){var x,w,v,u,t,s,r,q,p,o=this.r
if(o==null)return null
x=d.bd(0,o.b)
w=x.gh6()
if(w>o.c||w<o.d)return null
v=Math.atan2(x.a,-x.b)
if(v<0)v+=6.283185307179586
if(this.c.t(y.o).w===B.E)v=B.i.a7(6.283185307179586-v,6.283185307179586)
for(u=o.e,t=u.length,s=0,r=0;r<t;++r,s=p){q=u[r].c
p=s+q*2*3.141592653589793
if(q>0&&v>=s&&v<p)return r}return null},
yo(d,e){var x,w=d+e,v=this.a
for(;;){x=w>=0
if(!(x&&w<v.c.length))break
if(x){x=v.c
x=w<x.length&&Math.max(0,x[w].b)>0}else x=!1
if(x)return w
w+=e}return null},
UU(d){var x,w,v,u=this,t=u.c.t(y.o).w,s=u.f,r=u.a.c.length
if(d.j(0,B.ij)){if(s==null)return B.aJ
u.Bw(null,null)
return B.bj}else if(d.j(0,B.dg)||d.j(0,B.dE)||d.j(0,B.da)||d.j(0,B.co)){if(!d.j(0,B.co))x=d.j(0,B.dg)!==(t===B.E)&&!d.j(0,B.da)
else x=!0
w=x?1:-1
if(s==null)v=u.yo(w>0?-1:r,w)
else{t=u.yo(s,w)
v=t==null?s:t}}else if(d.j(0,B.eO))v=u.yo(-1,1)
else if(d.j(0,B.eS))v=u.yo(r,-1)
else return B.aJ
if(v!=null)u.zj(v,null,!0)
return B.bj},
aFV(d){var x,w,v,u,t,s,r,q,p,o,n,m=this,l=m.c.t(y.o).w,k=l===B.E,j=m.a.f.a5(l).pN(new C.x(0,0,0+d.a,0+d.b)),i=Math.max(0,Math.min(j.c-j.a,j.d-j.b)/2),h=m.gHj().x
h===$&&C.r()
x=m.a
x.toString
w=m.a7d(h,x)
v=B.d.b_(w,0,new A.olJ())
u=C.a([],y.h)
for(h=v===0,t=0,s=0;s<w.length;++s){r=h?0:w[s]/v
q=k?-1:1
u.push(new A.vn(m.a.c[s].a,w[s],r,-1.5707963267948966+q*t*2*3.141592653589793,q*r*2*3.141592653589793))
t+=r}p=m.f
if(p==null)o=null
else{h=u[p]
o=h.d+h.e/2}h=j.gaR()
x=m.a.r
n=o==null?null:j.gaR().aA(0,new C.q(Math.cos(o),Math.sin(o)).ba(0,i))
return new A.lW(d,h,i,i*x,u,p,n,m.y3$,m.gaAq())},
h(d){var x,w,v,u,t,s,r=this,q=null,p=D.S(d),o=r.f,n=r.a.c.length,m=o==null,l=m?r.yo(-1,1):r.yo(o,1),k=m?r.yo(n,-1):r.yo(o,-1),j=r.a.e
m=m?r.aca(p):r.asS(o,p)
r.a.toString
x=l==null
w=x?q:new A.olO(r,l)
v=k==null
u=v?q:new A.olP(r,k)
x=x?q:r.asS(l,p)
v=v?q:r.asS(k,p)
t=r.a
s=t.as
return r.b4u(!1,new F.a3(new A.olQ(r),q),t.Q,j,x,r.gUT(),w,u,s,new A.olR(r),v,m)}}
A.dGt.prototype={
m(){var x=this,w=x.aj$
if(w!=null)w.a_(x.gcT())
x.aj$=null
x.P()},
bx(){this.bD()
this.bE()
this.cU()}}
A.hoP.prototype={}
var z=a.updateTypes(["hl(bx)","n(n,fW)","n(fW)"])
A.olL.prototype={
$0(){return this.a.l(new A.olK())},
$S:0}
A.olK.prototype={
$0(){},
$S:0}
A.olS.prototype={
$1(d){var x=this.a
if(x.c!=null&&x.f==null){x=x.a.z
if(x!=null)x.$1(null)}},
$S:4}
A.olN.prototype={
$2(d,e){return d+Math.max(0,e.b)},
$S:z+1}
A.olM.prototype={
$0(){var x=this.a,w=this.b
x.f=w
x.sLx(w==null?null:this.c)},
$S:0}
A.olJ.prototype={
$2(d,e){return d+e},
$S:14}
A.olR.prototype={
$2(d,e){var x=this.a
return x.Bw(x.dms(d),e)},
$S:447}
A.olO.prototype={
$0(){return this.a.zj(this.b,null,!0)},
$S:0}
A.olP.prototype={
$0(){return this.a.zj(this.b,null,!0)},
$S:0}
A.olQ.prototype={
$2(d,e){var x,w,v,u=e.b
u=isFinite(u)?u:300
x=e.d
x=isFinite(x)?x:u
w=this.a
v=w.r=w.aFV(new C.F(u,x))
return I.ev(w.a.d9(d,v),v.a)},
$S:35};(function aliases(){var x=A.dGt.prototype
x.cfY=x.m})();(function installTearOffs(){var x=a._static_1,w=a._instance_1u
x(A,"ww_","w34",2)
w(A.dkj.prototype,"gUT","UU",0)})();(function inheritance(){var x=a.mixinHard,w=a.mixin,v=a.inheritMany,u=a.inherit
v(C.ag,[A.fW,A.vn,A.lW])
u(A.a0U,C.k)
u(A.dGt,C.m)
u(A.hoP,A.dGt)
u(A.dkj,A.hoP)
v(C.ej,[A.olL,A.olK,A.olM,A.olO,A.olP])
u(A.olS,C.dp)
v(C.e9,[A.olN,A.olJ,A.olR,A.olQ])
x(A.dGt,C.dr)
w(A.hoP,D.atV)})()
C.cB(b.typeUniverse,JSON.parse('{"a0U":{"k":[],"b":[]},"dkj":{"m":["a0U"]}}'))
var y={o:C.Q("ez"),h:C.Q("o<vn>"),k:C.Q("o<j>"),l:C.Q("o<n>")}};
(a=>{a["KWAw3Yyv/NmdhZCPdL766G4Fa6s="]=a.current})($__dart_deferred_initializers__);